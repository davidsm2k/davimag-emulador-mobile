# Tasks: Núcleo SNES (via libretro) + jogo curado (Yoshi's Island)

**Input**: Design documents from `docs/specs/SDD-003-nucleo-snes-multi-rom/`

**Prerequisites**: plan.md, spec.md (obrigatórios); research.md, data-model.md, contracts/core-abi.md, quickstart.md

> Sem tarefas de teste automatizado (decisão da SDD-002 mantida: validação por build no CI + teste no iPhone + harness de desktop do núcleo/ponte). iOS é prioridade; Android é pós-entrega.

## Phase 0: core-abi multi-núcleo (Pré-requisito BLOQUEANTE)

**⚠️ CRÍTICO**: nenhuma user story começa antes desta fase. Gate: o Zelda 3 roda exatamente como hoje.

> **Status (2026-12-26): Fase 0 CONCLUÍDA.** Código T001–T005 escrito; CI iOS compilou verde; testado no iPhone — o Zelda 3 roda normalmente (sem regressão). Gate T006 fechado.

- [x] T001 Evoluir `native/core-abi/core.h`: struct `DmCore` (vtable: **`load(data_dir, content_path)`**/framebuffer_desc/set_input/run_frame/**`unload`**), campo **`caps` (DM_CORE_CAP_CONTENT)** e registro (`dm_core_get`/`dm_core_count`/`dm_core_at`). Tipos existentes mantidos. *(Nomes `load`/`unload` em vez de `init`/`deinit` — palavras reservadas do Swift.)*
- [x] T002 `native/cores/zelda3-adapter/zelda3_core.c`: funções entry agora `static` (`z3_load`/`z3_framebuffer_desc`/`z3_set_input`/`z3_run_frame`/`z3_deinit`); expõe `const DmCore dm_core_zelda3` (caps=0). Comportamento inalterado.
- [x] T003 `native/core-abi/core_registry.c`: lista estática dos núcleos; `dm_core_get`/`dm_core_count`/`dm_core_at`.
- [x] T004 `apps/ios/Sources/Renderer.swift`: resolve `dm_core_get(coreId)` e chama pela vtable (`load`/`framebuffer_desc`/`set_input`/`run_frame`/`unload`); `coreId`/`contentPath` propagados por `GameView`/`GameHostView`.
- [x] T005 `apps/ios/project.yml`: inclui `core_registry.c` no target. (Bridging-Header.h não precisou mudar — já inclui `core.h`.)
- [x] T006 **Gate de não-regressão**: CI iOS compilou verde + testado no iPhone (2026-12-26) — Zelda 3 roda normalmente, sem regressão.

**Checkpoint**: ✅ base multi-núcleo pronta e validada; Zelda 3 intacto.

---

## Phase 1: Ponte libretro + core de SNES (Fundacional para as user stories)

- [x] T007 **Core de SNES TRAVADO**: **bsnes2014 (bsnes-mercury) via libretro, perfil balanced** (GPL, Super FX, comprovado em iOS/ARM). Fallback: Mesen2. Snes9x/snesrecomp descartados por licença. Registrado em research R3. *Perf (60 fps) e forma de build permanecem gate em T008/T024/T025.*
- [x] T008 Core como submódulo `native/cores/snes/bsnes-mercury` (libretro, GPL, Super FX via `processor/gsu`, libco `aarch64`); `libretro.h` vem de `target-libretro/`. Sem ROMs/BIOS no repo.
- [x] T009 Ponte `native/cores/libretro-bridge/snes_core.c` expondo `const DmCore dm_core_snes`: `retro_init`/`load_game` (passa path+bytes), `get_system_av_info`→framebuffer_desc; conversão 0RGB1555/RGB565/XRGB8888→ARGB8888; `audio_sample_batch`→DmAudioSink; `input_state`←DmInputState (mapa SNES); SRAM load/save. *(Escrita; só compila/valida quando o build linkar o core — T024. Ainda INERTE.)*
- [x] T010 `dm_core_snes` registrado em `core-abi/core_registry.c` (junto com o build do core — T024).
- [x] T009a `AudioOut` (host): `start(sampleRate:)` cria o nó na taxa do núcleo (via vtable `audio_rate`; NULL⇒44100; SNES⇒`snes_audio_rate()`); o `AVAudioEngine` reamostra p/ a saída. `Renderer` lê a taxa e passa. *(Pendente validação no CI/device.)*
- [ ] T011 **Harness de desktop**: carregar a ROM do Yoshi, rodar alguns quadros, conferir pixels não-zero e áudio (isola núcleo/ponte da UI). Validar cena com Super FX.

**Checkpoint**: Yoshi renderiza quadros corretos fora do app (prova do núcleo/ponte).

---

## Phase 2: User Story 1 — Jogar o Yoshi pela biblioteca (P1) 🎯 MVP

**Goal**: abrir o app, ver o Yoshi na biblioteca, jogar em paisagem e voltar; Zelda 3 intacto.

- [x] T012 [US1] `GameCore.swift`: `CoreRegistry` + núcleo `snes` (isEmulator); `GameCatalog` com o Yoshi (coreId `snes`, pasta `snes/`, exts `sfc/smc`, nome preferido).
- [x] T013 [US1] Lançamento do `snes` plumado: `RootView`→`GameHostView`→`GameView`→`Renderer` passam `coreId`+`contentPath` (ROM); o `Renderer` chama `dm_core_get("snes")` e `load(dataDir, romPath)`.
- [x] T014 [US1] Entrada do Yoshi na lista a partir da ROM presente (`LibraryModel`); Detalhe + Jogar + navegação reaproveitam o Shell (HomeView é genérico sobre `library.games`).
- [x] T013a [US1] `Renderer`: textura/buffer no tamanho MÁX (512x480); a cada quadro consulta `framebuffer_desc` e envia a região corrente (trata hi-res do SNES sem recriar o núcleo).
- [x] T015 [US1] **Gate VALIDADO (device, 2026-12-26)**: Yoshi inicia pela lista, roda em **tela cheia** (após fix do aspect/sub-região), jogável com controle físico e de toque; Zelda intacto. ✅ MVP.

**Checkpoint**: MVP — jogar o Yoshi's Island pelo DaveGames.

---

## Phase 3: User Story 2 — Lista curada (Zelda + Yoshi) (P2)

**Goal**: o app mostra uma lista curada fixa — Zelda 3 (dedicado) e Yoshi's Island (SNES) — convivendo, cada um no seu núcleo.

- [~] T016 [US2] `GameCatalog` (em `GameCore.swift`): registro curado — Yoshi (coreId `snes`). Presença por nome/extensão feita. **Falta a identidade por hash** (sha1/crc32 + header de copiador) → segue em T020/FR-008 (status "ROM incorreta").
- [x] T017 [US2] `LibraryModel`: entradas derivadas do catálogo curado (não varredura); Zelda (dedicado) + Yoshi (ROM em `snes/`); cria a pasta `snes/`; SRAM por jogo (bridge grava em `saves/<rom>.srm`).
- [x] T018 [US2] UI curada: `HomeView` é genérico sobre `library.games` → mostra Zelda + Yoshi; a lista abre mesmo com a ROM ausente (Yoshi "Faltam dados" com orientação).

**Checkpoint**: lista curada com os dois jogos, dois núcleos convivendo.

---

## Phase 4: User Story 3 — Fornecer a ROM do Yoshi e status (P2)

- [ ] T019 [US3] Garantir a pasta do jogo curado de SNES em Documents (onde a ROM do Yoshi é esperada), exposta pelo app Arquivos (Info.plist já tem UIFileSharingEnabled/LSSupportsOpeningDocumentsInPlace).
- [ ] T019a Hygiene de repositório: garantir no `.gitignore` os padrões de ROM (`*.sfc`, `*.smc`, `*.bin`) e a pasta de ROMs do SNES; nenhum conteúdo protegido entra no repo (FR-010).
- [ ] T020 [US3] Status por jogo: **migrar o `GameEntry` da SDD-002 (status binário `dataPresent`) para tri-estado** (pronto | faltam_dados | rom_incorreta), ajustando `statusText` e a UI. "Pronto" (ROM esperada presente e válida), "ROM incorreta" (arquivo presente mas identidade diferente), orientação de fornecer a ROM quando ausente — sem travar.
- [ ] T021 [US3] Tratar `init` do núcleo retornando erro (ROM ausente/corrompida/coprocessador não suportado) com mensagem, sem crash.

**Checkpoint**: importação e status funcionando.

---

## Phase 5: User Story 4 — Controles e save no SNES (P3)

- [x] T022 [US4] Mapa `DmInputState`→joypad SNES na ponte (input_state_cb); **validado no device** (Xbox + toque coexistindo).
- [x] T023 [US4] Persistência da SRAM por jogo: ponte grava `saves/<rom>.srm` no `unload` e carrega no `load`. **Validado no device (2026-12-26)** — progresso preservado ao fechar/reabrir.

**Checkpoint**: jogável com controle/toque e com save.

---

## Phase 6: Build/CI & Polish

- [x] T024 Build integrado: passo no CI `ios-app.yml` compila o core como `.a` (`make platform=ios-arm64 PROFILE=balanced STATIC_LINKING=1`); `project.yml` linka a `.a` + `-lc++`, adiciona `target-libretro` ao header path e compila a ponte. *(Pendente 1ª validação no CI via workflow_dispatch; esperam-se iterações.)*
- [x] T025 [P] Desempenho: medidor de fps no `Renderer` loga a taxa real (~a cada 2s) em `davimag.log` p/ aferir 60 fps no Yoshi (Super FX). Core em `balanced`; trocar p/ `performance` se cair. *(Confirmar o número no device/log.)*
- [x] Polimento US4/US5: tema claro/escuro e orientação **já existiam** (SDD-002). Adicionado o indicador de **expiração do sideload** (`Provisioning.swift` lê `embedded.mobileprovision` → Configurações › Sobre › "Assinatura"). Validação por hash da ROM (FR-008) **deixada fora** por decisão do usuário.
- [ ] T026 [P] Limites conhecidos: coprocessadores não suportados / regiões — mensagem clara.
- [ ] T027 [P] Atualizar docs de topo (`docs/ARCHITECTURE.md`, `ROADMAP.md`, `DECISIONS.md`): multi-núcleo, núcleo emulador de SNES, snesrecomp fora por licença.
- [ ] T028 Validar os cenários do `quickstart.md` no iPhone.
- [ ] T029 [P] (Pós-entrega) Preparar a ponte para outros sistemas (NES, Mega Drive, GB) reaproveitando `libretro-bridge`.

---

## Dependencies & Execution Order

### Phase Dependencies
- **Fase 0 (core-abi)**: BLOQUEIA tudo; gate de não-regressão do Zelda 3.
- **Fase 1 (ponte + core)**: depende da Fase 0; T007 (escolha do core) BLOQUEIA T008–T011.
- **T007 pode/deve rodar ANTES ou em paralelo à Fase 0**: é pesquisa (licença GPL, Super FX, desempenho no iPhone, forma de build) e carrega o maior risco externo; travá-la cedo evita retrabalho na Fase 1. É o primeiro item executável recomendado.
- **User Stories (Fases 2–5)**: dependem da Fase 1.
- **Build/Polish (Fase 6)**: depende das user stories desejadas.

### User Story Dependencies
- **US1 (P1)**: após Fase 1; base das demais (a execução do jogo).
- **US2 (P2)**: após US1 (precisa do núcleo de SNES executando).
- **US3 (P2)**: após US1; independente de US2.
- **US4 (P3)**: após US1 (precisa do jogo rodando para testar input/save).

### Parallel Opportunities
- Fase 6: T025, T026, T027, T029 [P].
- T016 (catálogo) pode andar em paralelo com T013/T014 após a Fase 1.

---

## Implementation Strategy

### MVP primeiro (US1)
1. Fase 0 (core-abi multi-núcleo) → **gate Zelda 3** → 2. Fase 1 (ponte + core, harness) → 3. US1 → **PARAR E VALIDAR no iPhone** (jogar o Yoshi) → build/demo.

### Entrega incremental
1. Fase 0 + Fase 1 → fundação (dois núcleos, Yoshi renderizando no harness).
2. US1 → validar → MVP (jogar o Yoshi pela biblioteca, sem regressão do Zelda).
3. US2 (lista curada: Zelda + Yoshi) → validar.
4. US3 (importação/status) → validar.
5. US4 (controles/save) → validar.
6. Build/CI + Polish; outros sistemas emulados como fase posterior.
