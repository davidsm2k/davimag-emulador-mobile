# Contrato: core-abi multi-núcleo + ponte libretro

Evolui o contrato da SDD-002 (`native/core-abi/core.h`). Mantém os tipos de dados; troca as **funções globais** por uma **vtable por núcleo** e um **registro**. Acrescenta o contrato da ponte libretro.

## 1. Tipos (inalterados da SDD-002)
- `DmCoreInfo { id; name; }`
- `DmFramebufferDesc { width; height; format }` — `DM_PIXELFORMAT_ARGB8888 = 0` (→ bgra8Unorm no Metal).
- `DmInputState { up,down,left,right,a,b,x,y,start,select,l,r }`.
- `DmAudioSink = void(*)(void *user, const int16_t *samples, int frames)`.

## 2. Vtable do núcleo (substitui as funções globais)

```c
enum { DM_CORE_CAP_CONTENT = 1u << 0 };   // o núcleo exige um conteúdo (ROM) em content_path

typedef struct DmCore {
  DmCoreInfo info;
  uint32_t   caps;                                    // bitfield DM_CORE_CAP_*
  // content_path: caminho do conteúdo (ROM) a carregar, para núcleos emuladores;
  // NULL para núcleos dedicados (ex.: zelda3), que ignoram o parâmetro.
  int  (*load)(const char *data_dir, const char *content_path);  // 0 = ok; <0 = erro
  void (*framebuffer_desc)(DmFramebufferDesc *out);
  void (*set_input)(const DmInputState *in);
  int  (*run_frame)(void *out_pixels, int pitch, DmAudioSink audio, void *audio_user);
  void (*unload)(void);
} DmCore;
```
> **Nota de implementação:** os ponteiros chamam-se **`load`/`unload`** (não `init`/`deinit`) porque `init` e `deinit` são palavras reservadas do Swift e colidiriam ao importar a struct na ponte SwiftUI. A semântica é a mesma (load = inicializa/carrega; unload = encerra/persiste save).

- A semântica de cada função é a mesma da SDD-002 (o host é dono de janela/loop/áudio/input; o núcleo avança 1 quadro por vez, escreve ARGB8888 e empurra áudio).
- **Carregamento de conteúdo (decidido na Fase 0):** `load` recebe dois argumentos. Núcleos dedicados (zelda3) recebem `content_path = NULL` e o ignoram. Núcleos emuladores declaram `DM_CORE_CAP_CONTENT` em `caps` e recebem em `content_path` a ROM a carregar (resolvida pelo host a partir do `GameEntry`). Isso evita estado global ("ROM atual") e mantém a vtable uniforme para os dois tipos de núcleo.

## 3. Registro de núcleos

```c
// Opção A — por id:
const DmCore *dm_core_get(const char *id);   // "zelda3", "snes"; NULL se não existir
// Opção B — iteração:
int           dm_core_count(void);
const DmCore *dm_core_at(int index);
```

- Cada adapter registra seu `DmCore` (ex.: `dm_core_zelda3`, `dm_core_snes`). O registro é montado em C (lista estática dos núcleos compilados no build).
- O lado Swift (`CoreRegistry`) descreve os núcleos para a UI; o `Renderer` obtém o `DmCore*` do núcleo selecionado e chama `core->run_frame(...)` etc.

## 4. Migração do zelda3
- O `zelda3-adapter` deixa de expor `dm_core_init/...` globais e passa a exportar um `DmCore dm_core_zelda3` cujos ponteiros apontam para as funções atuais (renomeadas/estáticas). Comportamento idêntico.

## 5. Ponte libretro ↔ core-abi (`native/cores/libretro-bridge`)
A ponte implementa um `DmCore` chamando um core **libretro**:
- **init**: `retro_init`; `retro_load_game({ path = rom })`; lê `retro_get_system_av_info` → framebuffer_desc (dimensões, fps, sample rate).
- **framebuffer_desc**: dimensões do core; formato convertido para ARGB8888 (o core costuma entregar RGB565 ou XRGB8888 via `RETRO_ENVIRONMENT_SET_PIXEL_FORMAT`).
- **set_input**: guarda o `DmInputState`; o callback `input_state` traduz para `RETRO_DEVICE_ID_JOYPAD_*` (mapa SNES: B/Y/Select/Start/↑↓←→/A/X/L/R).
- **run_frame**: `retro_run()`; o callback `video_refresh` converte o framebuffer do core para ARGB8888 em `out_pixels` (stride `pitch`), espelhando a técnica do zelda3-adapter (buffer interno + recorte/conversão); `audio_sample_batch` acumula e entrega pelo `DmAudioSink`.
- **deinit**: salva a SRAM (`retro_get_memory_data(RETRO_MEMORY_SAVE_RAM)` → arquivo em `Documents/saves`); `retro_unload_game`; `retro_deinit`.
- **Observações**: a ponte NÃO usa SDL/OpenGL; o core precisa ser SDL-free na emulação (só framebuffer/áudio/input). Formato de pixel e reamostragem de áudio (ex.: 32040 Hz → taxa do host) são responsabilidade da ponte.

## 6. Observações gerais
- Render validado na SDD-002: ARGB8888 centralizado por viewport (aspect-fit) no MTKView — reutilizado para o SNES (dimensões variam: 256x224, hi-res 512x448).
- **Resolução variável:** núcleos de SNES podem mudar a resolução em runtime (ex.: 256x224 ↔ 512x448 hi-res/interlace). O host DEVE reconsultar `framebuffer_desc` quando a dimensão do quadro mudar e realocar a textura/buffer — o `Renderer` da SDD-002 dimensiona uma única vez.
- A vtable é o passo mínimo previsto na SDD-002 (research D5) para 2+ núcleos no mesmo build.
