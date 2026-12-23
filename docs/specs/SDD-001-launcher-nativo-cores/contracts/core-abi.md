# Contrato: core-abi (host ↔ core)

Interface C mínima que todo core implementa e o host consome. Princípio: o **host** é dono de janela, loop, áudio e input; o **core** não tem UI.

## Funções (conceitual)

- `core_info() -> { id, nome, dados_requeridos[] }`
- `core_init(const char* data_dir) -> ok|erro` — localiza/carrega os dados (ex.: `zelda3_assets.dat`) e prepara o estado
- `core_framebuffer_desc() -> { largura, altura, formato }` — geometria do quadro (ex.: 256×224, ARGB8888)
- `core_run_frame(void* out_pixels, int pitch, AudioSink audio) -> ok` — avança um quadro: escreve pixels e empurra áudio
- `core_set_input(const InputState* in)` — estado de input do quadro atual
- `core_save() / core_load()` — persistência na área do app (opcional; zelda3 já trata SRAM)
- `core_deinit()` — encerra e libera

## Notas de implementação

- **Adaptador zelda3**: implementa `core_run_frame` reusando o passo de quadro do zelda3 e seu `RendererFuncs` (um `HostRenderer` que escreve em `out_pixels`); áudio via o mixer existente; input mapeado para as teclas/gamepad que o zelda3 espera. Reaproveitar `native/ios` atual (chdir para o `data_dir`, orientação).
- **Threading**: o host decide (ex.: `CADisplayLink` a 60 fps no iOS; `Choreographer`/loop no Android).
- **Multi-core futuro**: evitar símbolos globais conflitantes; prefixar por core. Esta entrega só exige o zelda3, mas a ABI não pode presumir core único.
