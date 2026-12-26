# Research: Núcleo SNES + jogo curado (Yoshi's Island)

## R0 — Por que NÃO portar o snesrecomp (a pasta que o usuário tem)
- **Contexto**: a pasta `yoshisisland-0.2.9-windows-x64` é uma **recompilação estática de SNES** (toolchain `snesrecomp`): o código 65816 + Super FX é traduzido para C e compilado num programa nativo sobre um runtime de hardware SNES, com host desktop SDL+OpenGL+ImGui, netplay e mods. Alvo: só Windows x64. O código do jogo (`src/gen/`) é gerado na máquina do jogador a partir da ROM dele e não é versionado.
- **Decisão**: não incorporar ao DaveGames.
- **Racional**:
  1. **Licença**: o runtime `snesrecomp` é **PolyForm Noncommercial License 1.0.0** — não-livre e **incompatível com GPL-3.0** (licença do DaveGames). (O port `yoshi` e o `recomp-ui` são MIT, mas o runtime obrigatório não é.)
  2. **Esforço desproporcional**: portar centenas de fontes do runner (PPU, APU/SPC700, interpretador, Super FX, threads) para ARM/iOS e Metal, arrancando SDL/OpenGL/ImGui, para **um único jogo**.
  3. **Fluxo incompatível com iOS**: o modelo gera código a partir da ROM e **compila na máquina**; iOS não compila em runtime e a Apple proíbe código baixado. Exigiria gerar no PC e injetar o C derivado da ROM no build de CI.
- **Observação**: há uma costura técnica real (o `src/host_contract.c` mostra que o runner é "a library, not an application", com símbolos deixados para o host, como o adapter do zelda3 faz) — mas as três razões acima pesam mais.

## R1 — Arquitetura multi-núcleo (core-abi vira registro)
- **Decisão**: evoluir a `core-abi` de **núcleo único** (funções globais `dm_core_*`) para um **registro com vtable**: cada núcleo expõe uma struct `DmCore` (ponteiros de função) e o host obtém o núcleo por id (`dm_core_get("zelda3")`, `dm_core_get("snes")`). O adapter do zelda3 passa a expor um `DmCore` em vez de globais; o `Renderer.swift` chama via o `DmCore*` selecionado.
- **Racional**: dois adapters definindo as mesmas funções globais colidiriam no link. A vtable é o passo mínimo e já previsto (SDD-002 research D5) para 2+ núcleos no mesmo build. O `CoreRegistry` (Swift) já existe como ponto de extensão.
- **Alternativas**: manter global e compilar um app por jogo (rejeitado — mata o conceito de launcher); namespacing por macro/prefixo (rejeitado — frágil, não escala para N).

## R2 — Ponte libretro ↔ core-abi (escolhida)
- **Decisão**: integrar o núcleo de SNES através de uma **ponte entre a API libretro e a core-abi**, em vez de um adapter acoplado a um core específico. A API libretro é frame-a-frame e espelha a core-abi: `retro_run()` ≈ `dm_core_run_frame`; `retro_set_video_refresh`/`audio_sample_batch`/`input_state` ≈ framebuffer/áudio/input do DaveGames.
- **Racional**: a ponte é **reaproveitável** — qualquer core libretro GPL (SNES, NES, Mega Drive, GB…) pluga nela, realizando de fato o modelo RetroArch que o DaveGames assume. Cores libretro já rodam em iOS/ARM (RetroArch iOS).
- **Alternativas**: embutir um core direto como biblioteca sem libretro (ex.: bsnes-jg) — mais simples agora, menos reaproveitável; adiado como plano B se a camada libretro atrapalhar o build iOS.
- **A confirmar na implementação**: formato de pixel entregue pelo core (RGB565/XRGB8888) e conversão para ARGB8888/bgra8Unorm; taxa de áudio (tipicamente 32040 Hz no SNES) e reamostragem; ausência de dependências desktop (SDL/GL) no core escolhido.

## R3 — Escolha do core de SNES (GPL + Super FX) — **TRAVADO (2026-12-26)**
- **Decisão (travada)**: **bsnes2014 (bsnes-mercury)** via **libretro**, perfil **balanced**.
- **Racional**:
  - **Licença GPL** → compatível com o GPL-3.0 do DaveGames (atende FR-009).
  - **Super FX 2 (GSU-2)** suportado → roda o Yoshi's Island.
  - **Comprovado em iOS/ARM** (core libretro já usado no RetroArch iOS) → menor risco de porte.
  - **Build autossuficiente** (C/C++), com três perfis (performance/balanced/accuracy): começamos em "balanced" e caímos para "performance" se faltar fps, ou subimos para "accuracy" se sobrar CPU.
  - Casa com a ponte libretro (R2): `retro_run` por quadro, framebuffer + áudio + input.
- **Fallback**: **Mesen2** (GPL-3.0, Super FX, moderno) se o bsnes2014 der problema de build no XcodeGen/CI ou de desempenho.
- **Descartados**: **Snes9x** e derivados (licença não-comercial, incompatível com GPL); **snesrecomp** (PolyForm Noncommercial — ver R0).
- **Verificação que permanece como gate na integração** (não bloqueia a decisão): confirmar a string exata da licença da revisão usada, medir 60 fps no iPhone-alvo (T025) e fechar a forma de build — fontes no XcodeGen vs. lib estática/XCFramework no CI (R7/T008/T024).

## R4 — Modelo "lista curada" (não varredura de ROMs) — DECISÃO DO USUÁRIO
- **Decisão**: o app é uma **lista curada** de jogos, não um navegador genérico de ROMs. A lista tem duas fontes: (a) núcleos dedicados (Zelda 3 → 1 entrada), (b) **jogos de SNES curados** — entradas registradas no app, cada uma associada a uma ROM esperada (nesta entrega, só o Yoshi's Island). O `LibraryModel` deriva as entradas desse **registro curado**, não de uma varredura de pasta.
- **Racional**: definição do produto acordada com o usuário (2026-12-26): "DaveGames deve ter somente mais um jogo, o Yoshi"; Zelda inalterado. Um registro curado é previsível, dá título/capa corretos e evita listar lixo; a dissociação Core↔GameEntry continua valendo (um núcleo emulador pode servir vários jogos curados no futuro).
- **Alternativas rejeitadas**: varredura de pasta listando qualquer ROM como jogo (modelo RetroArch amplo) — descartado a pedido do usuário; tratar cada ROM como um "núcleo" no registro (mistura conceitos).

## R5 — Validação da ROM contra o jogo curado
- **Decisão**: cada jogo de SNES curado declara a **identidade esperada** da sua ROM (tamanho + hash, ex.: sha1/crc32, tratando o cabeçalho de copiador de 512 bytes). Ao fornecer a ROM, o app a valida contra essa identidade: confere → "Pronto"; não confere/ausente → "Faltam dados / ROM incorreta".
- **Racional**: no modelo curado (R4) não se lista ROM arbitrária; valida-se a ROM contra o jogo esperado. O próprio `rom_identity.txt` da pasta do usuário traz o hash de referência do Yoshi (sha1 `c807f2856f44fb84326fac5b462340dcdd0471f8`, crc32 `d138f224`), usado como identidade esperada do jogo curado Yoshi's Island (USA).
- **Alternativas**: aceitar qualquer arquivo pela extensão (frágil); banco de dados online de ROMs (overkill, fora de escopo).

## R6 — ROM como dado do usuário (legalidade preservada)
- **Decisão**: a ROM vive na área de documentos do app (app Arquivos), como o `zelda3_assets.dat` já faz; nunca no repositório. Status "Pronto" pela presença da ROM reconhecida.
- **Racional**: mantém o modelo legal do projeto (FR-010) e o caminho de importação nativo do iOS já estabelecido na SDD-002 (D7).

## R7 — Integração dos fontes do core no build iOS
- **Decisão**: compilar o core de SNES para ARM64 no app. Duas opções a avaliar na Fase 1: (a) incluir os fontes do core diretamente no target XcodeGen (como já é feito com o zelda3); (b) pré-compilar o core como **biblioteca estática** (`.a`/XCFramework) num passo de CI e linká-la.
- **Racional**: o XcodeGen direto é o padrão atual do projeto (SDD-002); a lib estática pode ser necessária se o core tiver build próprio (CMake) difícil de espelhar no Xcode. Decisão travada quando o core for escolhido (R3).
- **Restrição**: builds iOS só no CI macOS (usuário no Windows); sem compilar na máquina do usuário em runtime.

## R8 — Reaproveitar input, save, UI e importação da SDD-002
- **Decisão**: reutilizar o input combinado (GameController + toque, `DmInputState`), a persistência de save, as telas da biblioteca/detalhe e o fluxo de importação por Arquivos já entregues na SDD-002. Mapear `DmInputState` → botões do SNES na ponte.
- **Racional**: evita retrabalho; a feature é incremental sobre a base aprovada.
