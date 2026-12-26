// Ponte libretro -> core-abi do DAVIMAG (SDD-003 Fase 1).
// Expoe um DmCore ("snes") que dirige um nucleo libretro (bsnes-mercury) quadro
// a quadro: carrega a ROM, converte o framebuffer p/ ARGB8888, empurra o audio
// pelo DmAudioSink, traduz DmInputState -> joypad do libretro e persiste a SRAM.
//
// O nucleo e SDL-free: o host (SwiftUI+Metal) e dono de janela/loop/audio/input.
// Este arquivo e nosso codigo; `libretro.h` vem do submodulo do core
// (native/cores/snes/bsnes-mercury/target-libretro) via HEADER_SEARCH_PATHS.
//
// Estado: ponte INERTE ate o build linkar o core (ver README.md desta pasta e
// SDD-003 tasks T008/T010/T024). Nao esta no registro nem no project.yml ainda.
#include "core.h"
#include "libretro.h"
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdbool.h>

// --- estado global (nucleo libretro e de instancia unica) ---
static int  s_fmt    = RETRO_PIXEL_FORMAT_0RGB1555; // default do libretro
static int  s_fb_w   = 256;
static int  s_fb_h   = 224;
static double s_sample_rate = 32040.0;              // SNES ~32040 Hz (T009a: host reamostra/reconfigura)
static DmInputState s_input;
static char s_data_dir[1024];
static char s_sram_path[1200];

// alvo do quadro atual (preenchido antes de cada retro_run)
static void       *s_out;
static int         s_out_pitch;   // bytes por linha no buffer do host
static DmAudioSink s_audio;
static void       *s_audio_user;

// --- util ---
static uint8_t *read_whole_file(const char *path, size_t *out_len) {
  FILE *f = fopen(path, "rb");
  if (!f) return NULL;
  fseek(f, 0, SEEK_END);
  long n = ftell(f);
  fseek(f, 0, SEEK_SET);
  if (n <= 0) { fclose(f); return NULL; }
  uint8_t *buf = (uint8_t *)malloc((size_t)n);
  if (!buf) { fclose(f); return NULL; }
  size_t rd = fread(buf, 1, (size_t)n, f);
  fclose(f);
  if (rd != (size_t)n) { free(buf); return NULL; }
  *out_len = (size_t)n;
  return buf;
}

// Monta data_dir/saves/<base-da-rom>.srm em s_sram_path.
static void build_sram_path(const char *data_dir, const char *rom_path) {
  const char *base = rom_path;
  for (const char *p = rom_path; *p; p++) if (*p == '/' || *p == '\\') base = p + 1;
  char name[512]; size_t i = 0;
  for (; base[i] && i < sizeof(name) - 1; i++) name[i] = base[i];
  name[i] = 0;
  char *dot = strrchr(name, '.'); if (dot) *dot = 0;  // tira a extensao
  snprintf(s_sram_path, sizeof(s_sram_path), "%s/saves/%s.srm", data_dir ? data_dir : ".", name);
}

// --- conversao de pixel -> ARGB8888 (0xAARRGGBB; little-endian => bgra8Unorm no Metal) ---
static inline uint32_t argb_from_0rgb1555(uint16_t p) {
  uint32_t r = (p >> 10) & 0x1F, g = (p >> 5) & 0x1F, b = p & 0x1F;
  r = (r << 3) | (r >> 2); g = (g << 3) | (g >> 2); b = (b << 3) | (b >> 2);
  return 0xFF000000u | (r << 16) | (g << 8) | b;
}
static inline uint32_t argb_from_rgb565(uint16_t p) {
  uint32_t r = (p >> 11) & 0x1F, g = (p >> 5) & 0x3F, b = p & 0x1F;
  r = (r << 3) | (r >> 2); g = (g << 2) | (g >> 4); b = (b << 3) | (b >> 2);
  return 0xFF000000u | (r << 16) | (g << 8) | b;
}
static inline uint32_t argb_from_xrgb8888(uint32_t p) {
  return 0xFF000000u | (p & 0x00FFFFFFu);
}

// --- callbacks libretro ---
static bool env_cb(unsigned cmd, void *data) {
  switch (cmd) {
    case RETRO_ENVIRONMENT_SET_PIXEL_FORMAT: {
      const enum retro_pixel_format *f = (const enum retro_pixel_format *)data;
      if (f) s_fmt = (int)*f;
      return true;
    }
    case RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY:
    case RETRO_ENVIRONMENT_GET_SAVE_DIRECTORY: {
      *(const char **)data = s_data_dir[0] ? s_data_dir : ".";
      return true;
    }
    default:
      return false;
  }
}

static void video_cb(const void *data, unsigned width, unsigned height, size_t pitch) {
  if (!data || !s_out) return;
  s_fb_w = (int)width;
  s_fb_h = (int)height;
  const uint8_t *src = (const uint8_t *)data;
  for (unsigned y = 0; y < height; y++) {
    uint32_t *dst = (uint32_t *)((uint8_t *)s_out + (size_t)y * (size_t)s_out_pitch);
    if (s_fmt == RETRO_PIXEL_FORMAT_XRGB8888) {
      const uint32_t *s = (const uint32_t *)(src + (size_t)y * pitch);
      for (unsigned x = 0; x < width; x++) dst[x] = argb_from_xrgb8888(s[x]);
    } else if (s_fmt == RETRO_PIXEL_FORMAT_RGB565) {
      const uint16_t *s = (const uint16_t *)(src + (size_t)y * pitch);
      for (unsigned x = 0; x < width; x++) dst[x] = argb_from_rgb565(s[x]);
    } else { // 0RGB1555 (default)
      const uint16_t *s = (const uint16_t *)(src + (size_t)y * pitch);
      for (unsigned x = 0; x < width; x++) dst[x] = argb_from_0rgb1555(s[x]);
    }
  }
}

static void audio_sample_cb(int16_t left, int16_t right) {
  if (s_audio) { int16_t f[2] = { left, right }; s_audio(s_audio_user, f, 1); }
}
static size_t audio_batch_cb(const int16_t *data, size_t frames) {
  if (s_audio && frames) s_audio(s_audio_user, data, (int)frames);
  return frames;
}

static void input_poll_cb(void) {}
static int16_t input_state_cb(unsigned port, unsigned device, unsigned index, unsigned id) {
  (void)index;
  if (port != 0 || device != RETRO_DEVICE_JOYPAD) return 0;
  const DmInputState *in = &s_input;
  switch (id) {
    case RETRO_DEVICE_ID_JOYPAD_UP:     return in->up;
    case RETRO_DEVICE_ID_JOYPAD_DOWN:   return in->down;
    case RETRO_DEVICE_ID_JOYPAD_LEFT:   return in->left;
    case RETRO_DEVICE_ID_JOYPAD_RIGHT:  return in->right;
    case RETRO_DEVICE_ID_JOYPAD_A:      return in->a;
    case RETRO_DEVICE_ID_JOYPAD_B:      return in->b;
    case RETRO_DEVICE_ID_JOYPAD_X:      return in->x;
    case RETRO_DEVICE_ID_JOYPAD_Y:      return in->y;
    case RETRO_DEVICE_ID_JOYPAD_L:      return in->l;
    case RETRO_DEVICE_ID_JOYPAD_R:      return in->r;
    case RETRO_DEVICE_ID_JOYPAD_START:  return in->start;
    case RETRO_DEVICE_ID_JOYPAD_SELECT: return in->select;
    default: return 0;
  }
}

// --- ciclo de vida (DmCore) ---
static int snes_load(const char *data_dir, const char *content_path) {
  if (!content_path || !*content_path) return -1;  // emulador exige a ROM

  s_data_dir[0] = 0;
  if (data_dir && *data_dir) { strncpy(s_data_dir, data_dir, sizeof(s_data_dir) - 1); }
  build_sram_path(data_dir, content_path);

  // Callbacks antes de init (SET_PIXEL_FORMAT chega pelo env no load_game).
  retro_set_environment(env_cb);
  retro_set_video_refresh(video_cb);
  retro_set_audio_sample(audio_sample_cb);
  retro_set_audio_sample_batch(audio_batch_cb);
  retro_set_input_poll(input_poll_cb);
  retro_set_input_state(input_state_cb);
  retro_init();

  size_t rom_len = 0;
  uint8_t *rom = read_whole_file(content_path, &rom_len);  // cobre need_fullpath=false
  struct retro_game_info gi;
  memset(&gi, 0, sizeof(gi));
  gi.path = content_path;
  gi.data = rom;
  gi.size = rom_len;
  bool ok = retro_load_game(&gi);
  if (rom) free(rom);  // o core copia o que precisa em load_game
  if (!ok) { retro_deinit(); return -2; }

  struct retro_system_av_info av;
  memset(&av, 0, sizeof(av));
  retro_get_system_av_info(&av);
  if (av.geometry.base_width)  s_fb_w = (int)av.geometry.base_width;
  if (av.geometry.base_height) s_fb_h = (int)av.geometry.base_height;
  if (av.timing.sample_rate > 0) s_sample_rate = av.timing.sample_rate;

  // Carrega a SRAM salva, se houver, para a memoria do core.
  void  *sram = retro_get_memory_data(RETRO_MEMORY_SAVE_RAM);
  size_t sram_sz = retro_get_memory_size(RETRO_MEMORY_SAVE_RAM);
  if (sram && sram_sz) {
    size_t have = 0;
    uint8_t *saved = read_whole_file(s_sram_path, &have);
    if (saved) { memcpy(sram, saved, have < sram_sz ? have : sram_sz); free(saved); }
  }
  return 0;
}

static void snes_framebuffer_desc(DmFramebufferDesc *o) {
  o->width = s_fb_w; o->height = s_fb_h; o->format = DM_PIXELFORMAT_ARGB8888;
  // NOTA (T013a): o SNES pode mudar de resolucao em runtime (hi-res 512x448).
  // O host dimensiona a textura uma vez; tratar a troca dinamica fica na Fase 2.
}

static void snes_set_input(const DmInputState *in) { s_input = *in; }

static int snes_run_frame(void *pixels, int pitch, DmAudioSink audio, void *user) {
  s_out = pixels; s_out_pitch = pitch; s_audio = audio; s_audio_user = user;
  retro_run();  // dispara video_cb (converte p/ pixels) e audio_batch_cb
  s_out = NULL; s_audio = NULL; s_audio_user = NULL;
  return 0;
}

static void snes_unload(void) {
  // Persiste a SRAM.
  void  *sram = retro_get_memory_data(RETRO_MEMORY_SAVE_RAM);
  size_t sram_sz = retro_get_memory_size(RETRO_MEMORY_SAVE_RAM);
  if (sram && sram_sz && s_sram_path[0]) {
    FILE *f = fopen(s_sram_path, "wb");
    if (f) { fwrite(sram, 1, sram_sz, f); fclose(f); }
  }
  retro_unload_game();
  retro_deinit();
}

// Taxa de amostragem do nucleo (Hz) p/ o host configurar o AudioOut (T009a).
static double snes_audio_rate(void) { return s_sample_rate; }

const DmCore dm_core_snes = {
  .info             = { "snes", "Super Nintendo (bsnes-mercury)" },
  .caps             = DM_CORE_CAP_CONTENT,
  .load             = snes_load,
  .framebuffer_desc = snes_framebuffer_desc,
  .set_input        = snes_set_input,
  .run_frame        = snes_run_frame,
  .unload           = snes_unload,
  .audio_rate       = snes_audio_rate,
};
