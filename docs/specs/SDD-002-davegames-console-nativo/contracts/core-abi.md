# Contrato: core-abi (host SwiftUI <-> núcleo nativo)

Arquivo de referência: `native/core-abi/core.h` (C11). O host chama estas funções; o núcleo (ex.: adaptador zelda3) as implementa. Núcleo SDL-free.

## Tipos
- `DmCoreInfo { id; name; }` — identificação do núcleo.
- `DmFramebufferDesc { width; height; format }` — `DM_PIXELFORMAT_ARGB8888 = 0` (little-endian → bgra8Unorm no Metal).
- `DmInputState { up,down,left,right,a,b,x,y,start,select,l,r }` — estado de input (0/1 por botão).
- `DmAudioSink = void(*)(void *user, const int16_t *samples, int frames)` — callback de áudio.

## Funções
- `int dm_core_init(const char *data_dir)` — inicializa; `data_dir` é a pasta dos dados (Documents). Retorna 0 em sucesso; <0 em falha (ex.: faltam dados).
- `void dm_core_info(DmCoreInfo *out)` — preenche identificação.
- `void dm_core_framebuffer_desc(DmFramebufferDesc *out)` — tamanho/format do framebuffer.
- `void dm_core_set_input(const DmInputState *in)` — define o input do próximo quadro.
- `int dm_core_run_frame(void *out_pixels, int pitch, DmAudioSink audio, void *audio_user)` — roda um quadro: escreve pixels em `out_pixels` (stride `pitch`) e, se `audio` != NULL, entrega áudio pelo sink.
- `void dm_core_deinit(void)` — encerra; persiste save.

## Observações
- Nesta entrega a core-abi é de **núcleo único** (funções globais). O lado Swift (CoreRegistry) descreve os núcleos disponíveis. Evolução futura: vtable/registro em C para 2+ núcleos no mesmo build.
- Render validado: 256x224 ARGB8888, centralizado por viewport (aspect-fit) no MTKView.
