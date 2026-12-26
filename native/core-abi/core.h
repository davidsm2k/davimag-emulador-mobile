// DAVIMAG core-abi: contrato host <-> core (MULTI-NUCLEO).
// O HOST e dono de janela, loop, audio e input. O CORE nao tem UI:
// carrega com um diretorio de dados (e, p/ emuladores, um conteudo/ROM),
// avanca um quadro por vez (escrevendo pixels e empurrando audio) e recebe
// o estado de input. Cada nucleo compilado no app expoe um DmCore; o host
// obtem o nucleo pelo registro (dm_core_get / dm_core_at).
#ifndef DAVIMAG_CORE_ABI_H
#define DAVIMAG_CORE_ABI_H

#include <stdint.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct {
  const char *id;    // ex.: "zelda3", "snes"
  const char *name;  // ex.: "The Legend of Zelda: A Link to the Past"
} DmCoreInfo;

enum { DM_PIXELFORMAT_ARGB8888 = 0 };

typedef struct {
  int width;   // ex.: 256 (pode crescer: widescreen / hi-res do SNES)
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

// Capacidades do nucleo (bitfield).
enum {
  DM_CORE_CAP_CONTENT = 1u << 0  // exige um conteudo (ROM) em content_path no load
};

// vtable de um nucleo. NOTA: 'load'/'unload' no lugar de 'init'/'deinit'
// porque 'init' e 'deinit' sao palavras reservadas do Swift e colidiriam
// ao importar a struct na ponte SwiftUI.
typedef struct DmCore {
  DmCoreInfo info;
  uint32_t   caps;  // DM_CORE_CAP_*

  // Carrega/inicializa. data_dir = pasta de dados (Documents). content_path =
  // caminho do conteudo (ROM) p/ nucleos emuladores (DM_CORE_CAP_CONTENT);
  // NULL p/ nucleos dedicados, que o ignoram. Retorna 0 em sucesso, !=0 em erro.
  int  (*load)(const char *data_dir, const char *content_path);

  void (*framebuffer_desc)(DmFramebufferDesc *out);

  // Define o input do quadro atual (chamar antes de run_frame).
  void (*set_input)(const DmInputState *in);

  // Avanca exatamente 1 quadro: escreve pixels em out_pixels (pitch em bytes)
  // e, se audio != NULL, empurra o audio do quadro. Retorna 0 em sucesso.
  int  (*run_frame)(void *out_pixels, int pitch, DmAudioSink audio, void *audio_user);

  // Encerra; persiste save.
  void (*unload)(void);

  // Taxa de amostragem (Hz) do audio que o core entrega ao DmAudioSink.
  // Pode ser NULL -> o host assume 44100. (zelda3 = 44100; SNES ~32040.)
  double (*audio_rate)(void);
} DmCore;

// --- Registro dos nucleos compilados no build ---
// Implementado em core-abi/core_registry.c (lista estatica dos nucleos).
const DmCore *dm_core_get(const char *id);  // NULL se o id nao existir
int           dm_core_count(void);
const DmCore *dm_core_at(int index);         // NULL fora do intervalo

#ifdef __cplusplus
}
#endif

#endif // DAVIMAG_CORE_ABI_H
