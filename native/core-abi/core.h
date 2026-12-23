// DAVIMAG core-abi: contrato host <-> core.
// O HOST e dono de janela, loop, audio e input. O CORE nao tem UI:
// inicializa com um diretorio de dados, avanca um quadro por vez
// (escrevendo pixels e empurrando audio) e recebe o estado de input.
#ifndef DAVIMAG_CORE_ABI_H
#define DAVIMAG_CORE_ABI_H

#include <stdint.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct {
  const char *id;    // ex.: "zelda3"
  const char *name;  // ex.: "The Legend of Zelda: A Link to the Past"
} DmCoreInfo;

enum { DM_PIXELFORMAT_ARGB8888 = 0 };

typedef struct {
  int width;   // ex.: 256 (pode crescer com widescreen)
  int height;  // ex.: 224
  int format;  // DM_PIXELFORMAT_*
} DmFramebufferDesc;

typedef struct {
  uint8_t up, down, left, right;          // direcional
  uint8_t a, b, x, y;                     // botoes de acao
  uint8_t start, select, l, r;            // start/select/ombros
} DmInputState;

// Callback de audio: o core entrega amostras intercaladas (stereo) int16.
typedef void (*DmAudioSink)(void *user, const int16_t *samples, int frames);

// --- ciclo de vida ---
// Localiza/carrega os dados (ex.: zelda3_assets.dat) a partir de data_dir.
// Retorna 0 em sucesso, !=0 em erro.
int  dm_core_init(const char *data_dir);
void dm_core_info(DmCoreInfo *out);
void dm_core_framebuffer_desc(DmFramebufferDesc *out);

// Define o input do quadro atual (chamar antes de run_frame).
void dm_core_set_input(const DmInputState *in);

// Avanca exatamente 1 quadro: escreve pixels em out_pixels (pitch em bytes)
// e, se audio != NULL, empurra o audio do quadro. Retorna 0 em sucesso.
int  dm_core_run_frame(void *out_pixels, int pitch, DmAudioSink audio, void *audio_user);

void dm_core_deinit(void);

#ifdef __cplusplus
}
#endif

#endif // DAVIMAG_CORE_ABI_H
