# Tasks: Launcher nativo com cores de jogos (DAVIMAG)

**Input**: Design documents from `docs/specs/SDD-001-launcher-nativo-cores/`

**Prerequisites**: plan.md, spec.md (obrigatórios), research.md, data-model.md, contracts/core-abi.md

> Sem tarefas de teste automatizado (não solicitado). Validação é manual em device (iPhone) + checagem de build no CI. iOS é prioridade de teste; Android sem device real nesta entrega (risco).

## Phase 1: Setup (Infraestrutura Compartilhada)

- [x] T001 Reestruturar o repositório conforme plan.md: criar `apps/ios/`, `apps/android/`, `native/core-abi/`; manter `native/cores/zelda3/` (submódulo)
- [ ] T002 [P] Migrar o conteúdo atual de `native/ios/` (ios_glue, Info.plist, config de orientação/Documents) para o host iOS / adaptador, preservando chdir para Documents e paisagem
- [ ] T003 [P] Esboçar o workspace de build: CMake para `native/` (core-abi + adaptador), projeto Xcode em `apps/ios/`, projeto Gradle em `apps/android/`

---

## Phase 2: Foundational (Pré-requisitos Bloqueantes)

**⚠️ CRÍTICO**: nenhuma user story inicia antes desta fase.

- [x] T004 Definir a core-abi em `native/core-abi/core.h` (core_info/init/framebuffer_desc/run_frame/set_input/save/load/deinit + `InputState`) conforme `contracts/core-abi.md`
- [x] T005 **SPIKE (maior risco)**: refatorar o loop do zelda3 para expor "avançar um quadro" (`zelda3_game_step`) sem o `while`/`SDL_PollEvent` dono do loop — via patch aplicado no build sobre `native/cores/zelda3/src/main.c`
- [x] T006 Implementar o adaptador zelda3 em `native/cores/zelda3-adapter/`: `HostRenderer` (RendererFuncs que escreve em `out_pixels`), ponte de áudio, `core_set_input` mapeando `InputState` para as teclas/gamepad do zelda3
- [ ] T007 Remover o shell Flutter (`lib/`, `pubspec.yaml`, `analysis_options.yaml`, workflows Flutter) — decisão D1 superada

**Checkpoint**: core-abi e adaptador prontos; o core avança quadros fora do seu loop próprio.

---

## Phase 3: User Story 1 - Jogar um jogo que já tenho (Priority: P1) 🎯 MVP [iOS]

**Goal**: abrir o app, ver a biblioteca, tocar no Zelda 3, jogar em tela cheia e voltar.

**Independent Test**: com assets presentes e um controle, abrir → tocar → jogar → voltar.

- [ ] T008 [US1] App iOS SwiftUI dono do ciclo de vida (`apps/ios/`): estrutura do app, cena, navegação biblioteca↔jogo
- [ ] T009 [US1] View de jogo: `MTKView` + `CADisplayLink` desenhando o framebuffer do core a 60fps; saída de áudio
- [ ] T010 [US1] Tela de biblioteca nativa listando o zelda3 com status (`pronto`/`faltam_dados`), estética escura "futurista"
- [ ] T011 [US1] Fluxo tocar→jogar→voltar: apresentar a view de jogo e retornar à biblioteca sem reiniciar o app; reaproveitar chdir Documents + paisagem
- [ ] T012 [US1] Input de controle Bluetooth → `InputState` (físico tem precedência)
- [ ] T013 [US1] Atualizar workflow iOS: compilar app SwiftUI + core (CMake/Xcode) e empacotar IPA não assinado

**Checkpoint**: MVP — abrir app, tocar no zelda3, jogar com controle, voltar.

---

## Phase 4: User Story 2 - Jogar sem controle físico (Priority: P1) [iOS]

**Goal**: jogar só com a tela.

**Independent Test**: completar uma sessão usando apenas o overlay de toque.

- [ ] T014 [US2] Overlay de toque na view de jogo (`apps/ios/`): D-pad + A/B/X/Y + Start/Select
- [ ] T015 [US2] Mapear toques → `InputState`; coexistir com Bluetooth (físico tem precedência)
- [ ] T016 [US2] Layout e responsividade do overlay em paisagem (áreas de toque confortáveis)

**Checkpoint**: zelda3 jogável só com toque.

---

## Phase 5: User Story 3 - Trazer os dados do meu jogo (Priority: P2) [iOS]

**Goal**: usuário fornece o `zelda3_assets.dat`; o jogo sai de "faltam dados" para jogável.

**Independent Test**: importar o arquivo e abrir o jogo.

- [ ] T017 [US3] Área de dados por core (iOS Documents, com UIFileSharing/OpenInPlace já no Info.plist); passar `dataDir` em `core_init`
- [ ] T018 [US3] Detecção de dados ausentes → status `faltam_dados`; validação mínima do arquivo
- [ ] T019 [US3] Tela/aviso de importação orientando o usuário a colocar o `zelda3_assets.dat` (via app Arquivos)

**Checkpoint**: importar dados e jogar.

---

## Phase 6: User Story 4 - Instalar e manter no iPhone (Priority: P3 / M5)

**Goal**: avisar sobre a expiração da assinatura; documentar o sideload.

**Independent Test**: com conta grátis, abrir perto do fim dos 7 dias e ver o aviso.

- [ ] T020 [US4] Ler a expiração do `embedded.mobileprovision` do bundle e calcular dias restantes
- [ ] T021 [US4] Banner/aviso de expiração no launcher quando faltarem poucos dias
- [ ] T022 [US4] [P] Documentar o fluxo de sideload (Sideloadly/SideStore) em `docs/`

**Checkpoint**: aviso de expiração funcionando; sideload documentado.

---

## Phase 7: Android (mesma core-abi) — sem teste em device real (risco)

**Goal**: paridade no Android reusando a core-abi.

- [ ] T023 [P] Host Android em Jetpack Compose dono do ciclo (`apps/android/`): `SurfaceView`/GL desenhando o framebuffer do core; loop (Choreographer)
- [ ] T024 [P] Build do core + adaptador como `.so` (arm64-v8a) via NDK
- [ ] T025 [Android] Biblioteca + fluxo tocar→jogar→voltar (equivalente à US1) no Compose
- [ ] T026 [Android] Overlay de toque (equivalente à US2)
- [ ] T027 [Android] Área de dados (storage do app / SAF) + `core_init` (equivalente à US3)
- [ ] T028 [Android] Atualizar workflow Android: Gradle + NDK, APK

> Caminho interino aceitável se a core-abi no Android atrasar: Compose lança uma `SDLActivity` via Intent; migrar depois.

**Checkpoint**: build Android saindo no CI (validação em device fica pendente).

---

## Phase 8: Polish & Cross-Cutting

- [ ] T029 [P] Atualizar docs: `ARCHITECTURE.md`, `ROADMAP.md` (marcar M3/M4/M5) e `DECISIONS.md` (D1 superada por UI nativa por plataforma)
- [ ] T030 [P] Validar os cenários do `quickstart.md` (iOS)
- [ ] T031 Limpeza: remover restos do Flutter e do app standalone antigo
- [ ] T032 Revisar `.gitignore` para garantir que nenhum asset/ROM entre no repo

---

## Dependencies & Execution Order

### Phase Dependencies
- **Setup (P1)**: sem dependências.
- **Foundational (P2)**: depende do Setup — **bloqueia todas as user stories** (é onde vive o spike e a core-abi).
- **US1/US2/US3/US4 (P3–P6)**: dependem da Foundational.
- **Android (P7)**: depende da core-abi estável (T004–T006) e se espelha nas US1–US3.
- **Polish (P8)**: depende das stories desejadas concluídas.

### User Story Dependencies
- **US1 (P1)**: após Foundational — é o MVP.
- **US2 (P1)**: após Foundational; integra com a view de jogo da US1, mas testável isolada.
- **US3 (P2)**: após Foundational; US1 fica plenamente útil com ela (dados reais).
- **US4 (P3)**: após ter um app iOS instalável (após US1).

### Parallel Opportunities
- Setup: T002 e T003 em paralelo.
- Foundational: T004 e T007 podem andar em paralelo; T005→T006 são sequenciais (adaptador depende do spike).
- Após Foundational: US2 e US3 podem ser tocadas em paralelo por serem áreas distintas.
- Android (P7): T023 e T024 em paralelo.

---

## Implementation Strategy

### MVP primeiro (até US1)
1. Phase 1 (Setup) → 2. Phase 2 (Foundational — inclui o SPIKE) → 3. Phase 3 (US1) → **PARAR E VALIDAR no iPhone** (abrir, tocar, jogar com controle, voltar) → demo.

### Entrega incremental
- Foundational pronto → US1 (MVP, com controle) → US2 (toque) → US3 (dados) → US4 (expiração/sideload) → Android → Polish.
- iOS é validado a cada etapa no device; Android acumula para validação futura.
