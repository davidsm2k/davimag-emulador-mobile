// Adaptador zelda3 -> core-abi (DAVIMAG). Substitui o main.c do zelda3:
// chama a API publica da emulacao (ZeldaInitialize/RunFrame/DrawPpuFrame/
// RenderAudio) e fornece os simbolos que o main.c normalmente define.
// NAO compila main.c/opengl.c/glsl_shader.c.
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include "core.h"
#include "src/types.h"
#include "src/config.h"
#include "src/assets.h"
#include "src/zelda_rtl.h"
#include "src/util.h"
#include "src/audio.h"
#include "snes/ppu.h"

// --- Globais e funcoes normalmente fornecidos por main.c ---
int g_snes_width = 256;
int g_snes_height = 224;
uint32 g_ppu_render_flags = 0;
const uint8 *g_asset_ptrs[kNumberOfAssets];
uint32 g_asset_sizes[kNumberOfAssets];

void Die(const char *error) {
  fprintf(stderr, "[zelda3] %s\n", error ? error : "erro fatal");
  exit(1);
}
// Sem thread de audio separada no host (render de audio e feito no mesmo
// passo do quadro), entao os locks do APU sao no-op aqui.
void ZeldaApuLock(void) {}
void ZeldaApuUnlock(void) {}

static uint16 s_input = 0;
static int s_initialized = 0;

// O PPU do zelda3 SEMPRE renderiza numa largura interna de
// kPpuXPixels (= 256 + kPpuExtraLeftRight*2, p.ex. 448 com kEnableLargeScreen),
// com o conteudo 4:3 centralizado e as laterais zeradas. O host, porem, so
// conhece a largura VISIVEL (g_snes_width). Por isso mantemos um framebuffer
// interno do tamanho real e copiamos a janela central para o buffer do host.
// (Passar o pitch do host direto pro PPU fazia ele escrever 448px/linha num
// buffer de 256px -> estouro de memoria: meia tela, cenas corrompidas e crash.)
#define DM_FB_INTERNAL_W kPpuXPixels
#define DM_FB_INTERNAL_H 240
static uint8 *s_fb_internal = NULL;

// O jogo le o joypad invertendo a ordem dos 16 bits (ver NMI_ReadJoypads).
// Portanto o valor entregue a ZeldaRunFrame precisa estar na ordem "crua"
// (bit-reversed) para que, apos a inversao interna, caia nos bits logicos
// corretos. Sem isso, nenhum input (fisico ou toque) chega ao jogo.
static uint16 dm_reverse16(uint16 v) {
  uint16 r = 0;
  for (int i = 0; i < 16; i++) { r = (uint16)((r << 1) | (v & 1)); v >>= 1; }
  return r;
}

static int adapter_load_assets(void) {
  size_t length = 0;
  uint8 *data = ReadWholeFile("zelda3_assets.dat", &length);
  if (!data) return -1;
  static const char kAssetsSig[] = { kAssets_Sig };
  if (length < 16 + 32 + 32 + 8 + kNumberOfAssets * 4 ||
      memcmp(data, kAssetsSig, 48) != 0 ||
      *(uint32 *)(data + 80) != kNumberOfAssets)
    return -2;
  uint32 offset = 88 + kNumberOfAssets * 4 + *(uint32 *)(data + 84);
  for (size_t i = 0; i < kNumberOfAssets; i++) {
    uint32 size = *(uint32 *)(data + 88 + i * 4);
    offset = (offset + 3) & ~3u;
    g_asset_sizes[i] = size;
    g_asset_ptrs[i] = data + offset;
    offset += size;
  }
  return 0;
}

static int z3_load(const char *data_dir, const char *content_path) {
  (void)content_path;  // zelda3 e nucleo dedicado: ignora content_path
  // O nucleo do zelda3 e de instancia unica e com estado global; reinicializar
  // sobre um estado ja montado vaza memoria e pode travar. Inicializamos uma
  // vez e, nas aberturas seguintes, apenas retomamos o nucleo ja vivo.
  if (s_initialized) return 0;

  if (data_dir && *data_dir) { if (chdir(data_dir) != 0) return -10; }
  ParseConfigFile(NULL);
  if (adapter_load_assets() != 0) return -1;
  ZeldaInitialize();
  // CRITICO: define g_zenv.dialogue_blk/dialogue_font_blk/dialogue_flags a partir
  // do idioma. Sem esta chamada a fonte de dialogo fica nula e TODO texto de
  // dialogo (legendas, caixas de mensagem, historia do attract) sai em branco.
  // Normalmente o main.c faz isto; como o adaptador substitui o main.c, fazemos
  // aqui. Se o idioma configurado nao existir nos assets, cai no padrao (indice 0).
  ZeldaSetLanguage(g_config.language);
  g_wanted_zelda_features = g_config.features0;
  g_snes_width  = (g_config.extended_aspect_ratio * 2 + 256);
  g_snes_height = (g_config.extend_y ? 240 : 224);
  // NOTA: o flag 4x4Mode7 faz o PpuGetCurrentRenderScale retornar 4 em cenas de
  // modo 7, exigindo um buffer 4x maior e variavel por quadro; como ainda nao
  // tratamos escala dinamica no host, ele fica DESLIGADO aqui para a saida ser
  // sempre do tamanho visivel. (TODO: suportar escala 4x do modo 7 p/ a intro.)
  g_ppu_render_flags =
      g_config.new_renderer     * kPpuRenderFlags_NewRenderer |
      g_config.extend_y         * kPpuRenderFlags_Height240 |
      g_config.no_sprite_limits * kPpuRenderFlags_NoSpriteLimits;
  ZeldaReadSram();

  s_fb_internal = (uint8 *)calloc(1, (size_t)DM_FB_INTERNAL_W * DM_FB_INTERNAL_H * 4);
  if (!s_fb_internal) return -20;

  s_initialized = 1;
  return 0;
}

// (a identificacao do nucleo agora e o campo .info da struct DmCore no fim do arquivo)

static void z3_framebuffer_desc(DmFramebufferDesc *o) {
  o->width = g_snes_width; o->height = g_snes_height; o->format = DM_PIXELFORMAT_ARGB8888;
}

static void z3_set_input(const DmInputState *in) {
  uint16 m = 0;
  if (in->a) m |= kJoypadL_A; if (in->x) m |= kJoypadL_X;
  if (in->l) m |= kJoypadL_L; if (in->r) m |= kJoypadL_R;
  if (in->b) m |= (uint16)(kJoypadH_B << 8); if (in->y) m |= (uint16)(kJoypadH_Y << 8);
  if (in->select) m |= (uint16)(kJoypadH_Select << 8); if (in->start) m |= (uint16)(kJoypadH_Start << 8);
  if (in->up) m |= (uint16)(kJoypadH_Up << 8); if (in->down) m |= (uint16)(kJoypadH_Down << 8);
  if (in->left) m |= (uint16)(kJoypadH_Left << 8); if (in->right) m |= (uint16)(kJoypadH_Right << 8);
  s_input = m;
}

static int z3_run_frame(void *pixels, int pitch, DmAudioSink audio, void *user) {
  // Entrega o input na ordem crua (invertida), pois o jogo re-inverte internamente.
  ZeldaRunFrame((int)dm_reverse16(s_input));

  // Renderiza na largura interna REAL e recorta a janela visivel central.
  ZeldaDrawPpuFrame(s_fb_internal, (size_t)DM_FB_INTERNAL_W * 4, g_ppu_render_flags);
  int off = (DM_FB_INTERNAL_W - g_snes_width) / 2;
  if (off < 0) off = 0;
  for (int y = 0; y < g_snes_height; y++) {
    memcpy((uint8 *)pixels + (size_t)y * pitch,
           s_fb_internal + (size_t)y * DM_FB_INTERNAL_W * 4 + (size_t)off * 4,
           (size_t)g_snes_width * 4);
  }

  if (audio) {
    enum { kChannels = 2, kFrames = 735 };
    static int16 tmp[kFrames * kChannels];
    ZeldaRenderAudio(tmp, kFrames, kChannels);
    audio(user, tmp, kFrames);
  }
  return 0;
}

static void z3_deinit(void) {
  // Mantemos o nucleo vivo entre aberturas (ver z3_load). Apenas
  // persistimos o save; nao desmontamos o estado global.
  if (s_initialized) ZeldaWriteSram();
}

// Helper do main.c usado por varios modulos (load_gfx, messaging, ...).
MemBlk FindInAssetArray(int asset, int idx) {
  return FindIndexInMemblk((MemBlk){ g_asset_ptrs[asset], g_asset_sizes[asset] }, idx);
}

// --- vtable do nucleo (core-abi multi-nucleo) ---
// Exposta ao host e ao registro (core-abi/core_registry.c). zelda3 e um
// nucleo DEDICADO: caps = 0 (nao exige content/ROM).
const DmCore dm_core_zelda3 = {
  .info             = { "zelda3", "The Legend of Zelda: A Link to the Past" },
  .caps             = 0,
  .load             = z3_load,
  .framebuffer_desc = z3_framebuffer_desc,
  .set_input        = z3_set_input,
  .run_frame        = z3_run_frame,
  .unload           = z3_deinit,
};
