# Tasks: DaveGames — Emulador/Gerenciador de Jogos Nativos (estilo console)

**Input**: Design documents from `docs/specs/SDD-002-davegames-console-nativo/`

**Prerequisites**: plan.md, spec.md (obrigatórios); research.md, data-model.md, contracts/core-abi.md, quickstart.md

> Sem tarefas de teste automatizado (decisão: validação por build no CI + teste no iPhone + harness de desktop do núcleo). iOS é prioridade; Android é pós-entrega.

## Phase 1: Setup (Infraestrutura Compartilhada)

- [ ] T001 Aposentar o shell Flutter do caminho do DaveGames: remover/arquivar `lib/` e `pubspec.yaml`; desativar os workflows Flutter `.github/workflows/ios.yml` e `android.yml` (ou apontar para a nova base). Não afeta `native/` nem `apps/ios`.
- [x] T002 Confirmar e organizar a estrutura do app em `apps/ios/Sources/` nas pastas `App/`, `Shell/`, `Game/`, `Model/`, `Support/`; manter `native/core-abi`, `native/cores/zelda3(-adapter)` e `native/ios` (fallback).
- [x] T003 [P] Ajustar CI do DaveGames: `.github/workflows/ios-app.yml` (nome/artefato `davimag-nativo-ipa`) e `codemagic.yaml` conferidos para o app SwiftUI atual.

---

## Phase 2: Foundational (Pré-requisitos Bloqueantes)

**⚠️ CRÍTICO**: Nenhuma user story começa antes desta fase.

- [x] T004 [P] Modelo `GameEntry` (id, título, coreId, status pronto/faltam_dados, tamanho, capa, últimaVezJogado, caminho dos dados) em `apps/ios/Sources/Model/GameEntry.swift`.
- [x] T005 [P] `CoreRegistry` (descreve os núcleos do build; zelda3: id, framebuffer 256x224 ARGB8888, arquivos de dados exigidos, orientação paisagem) em `apps/ios/Sources/Model/CoreRegistry.swift`.
- [x] T006 `LibraryModel`: carregar/salvar a biblioteca em JSON em Documents + pasta de arte; popular a partir do CoreRegistry em `apps/ios/Sources/Model/LibraryModel.swift` (depende T004, T005).
- [x] T007 [P] `Theme` (claro/escuro, padrão escuro) e `Settings` (UserDefaults) em `apps/ios/Sources/Model/Theme.swift` e `Model/Settings.swift`.
- [x] T008 Roteamento de telas e app shell (Início/Biblioteca/Detalhe/Config/Jogo) em `apps/ios/Sources/App/` (aplica o Theme).
- [x] T009 Adaptar `Game/Renderer.swift` e `Game/GameView.swift` (host core-abi já validado) para receber o núcleo selecionado e o `dataDir` do `GameEntry` (sem reescrever o render correto).

**Checkpoint**: fundação pronta — user stories podem iniciar.

---

## Phase 3: User Story 1 — Biblioteca + jogar o Zelda (Priority: P1) 🎯 MVP

**Goal**: abrir o app, ver a biblioteca estilo console, tocar no Zelda, jogar em paisagem e voltar.
**Independent Test**: com dados presentes, abrir → tocar no Zelda → jogar → voltar.

- [x] T010 [P] [US1] Componentes de UI console (tema glass/glow, `GameTile` com foco, `HeroBanner`, carrossel) em `apps/ios/Sources/Shell/Components/`.
- [x] T011 [US1] Tela Início/Biblioteca (hero + carrosséis "Continuar jogando"/"Meus jogos" a partir do `LibraryModel`) em `apps/ios/Sources/Shell/HomeView.swift` (depende T006, T010).
- [x] T012 [US1] Tela Detalhe do jogo (capa, status, botão Jogar, info) em `apps/ios/Sources/Shell/DetailView.swift` (depende T006, T010).
- [x] T013 [US1] Navegação Biblioteca→Jogo→Voltar: apresentar `GameView` em tela cheia (paisagem) e encerrar o núcleo (`dm_core_deinit`) ao voltar, em `apps/ios/Sources/App/` + `Shell/`.
- [x] T014 [US1] Integrar execução: `GameView`/`Renderer` iniciam o núcleo do `GameEntry` com seu `dataDir` (`dm_core_init`) e rodam o loop; voltar à biblioteca encerra limpo (depende T009, T013).

**Checkpoint**: US1 funcional — jogar o Zelda pela biblioteca (MVP).

---

## Phase 4: User Story 2 — Controles (toque + Xbox) (Priority: P2)

**Goal**: jogar por controle Xbox e por controles de toque, coexistindo.
**Independent Test**: com o jogo rodando, usar Xbox e depois o toque.

- [x] T015 [US2] Corrigir controle físico `GameController` (logar conexão; `bind` em `GCControllerDidConnect`; varrer já conectados; `startWirelessControllerDiscovery`; tratar `extendedGamepad` ausente; mapear para `DmInputState`) em `apps/ios/Sources/Game/Input.swift`.
- [ ] T016 [P] [US2] Overlay de controles de toque (D-pad + A/B/X/Y + Start/Select) sobre a view do jogo em `apps/ios/Sources/Game/TouchControls.swift`.
- [ ] T017 [US2] Combinar toque + físico no estado de input (físico tem precedência quando ativo) em `apps/ios/Sources/Game/Input.swift` (depende T015, T016).

**Checkpoint**: US2 — jogo jogável sem acessório e com Xbox.

---

## Phase 5: User Story 3 — Importar dados + status (Priority: P2)

**Goal**: fornecer os dados pelo app Arquivos; status Pronto/Faltam dados.
**Independent Test**: abrir sem dados (Faltam) → colocar arquivo → status vira Pronto.

- [ ] T018 [US3] Verificação de dados por núcleo (arquivos exigidos pelo `CoreRegistry`) definindo `status` no `LibraryModel` em `apps/ios/Sources/Model/LibraryModel.swift`.
- [ ] T019 [US3] UI de "Faltam dados" + orientação de importar pelo app Arquivos (na Biblioteca e no Detalhe) em `apps/ios/Sources/Shell/`.
- [ ] T020 [US3] Passar o `dataDir` do `GameEntry` no `dm_core_init` e tratar retorno < 0 (faltam dados) sem travar, orientando o usuário, em `apps/ios/Sources/Game/Renderer.swift` (depende T014, T018).

**Checkpoint**: US3 — importação e status funcionando.

---

## Phase 6: User Story 4 — Aparência e orientação (Priority: P3)

- [ ] T021 [US4] Config: alternar tema (claro/escuro, padrão escuro) aplicado em toda a UI em `apps/ios/Sources/Shell/SettingsView.swift` (depende T007).
- [ ] T022 [US4] Orientação: UI em retrato e paisagem; jogo força paisagem (ajustar `Info.plist` e lógica de orientação).

---

## Phase 7: User Story 5 — Distribuição iOS (Priority: P3)

- [ ] T023 [US5] Ler expiração do `embedded.mobileprovision` e exibir dias restantes (Config/Detalhe) em `apps/ios/Sources/`.
- [ ] T024 [P] [US5] Documentar o fluxo de sideload em `docs/`.

---

## Phase 8: Polish & Cross-Cutting

- [ ] T025 [P] Confirmar persistência de save (ciclo fechar/reabrir) — `dm_core_deinit` grava, `dm_core_init` carrega.
- [ ] T026 [P] Atualizar docs de topo (`docs/DECISIONS.md`, `ROADMAP.md`, `ARCHITECTURE.md`) para o DaveGames (SwiftUI/core-abi, sem Fase 2 Steam, Madeira como referência de UI).
- [ ] T027 [P] Configurações completas (controles de toque on/off, vibração) em `apps/ios/Sources/Shell/SettingsView.swift`.
- [ ] T028 Validar os cenários do `quickstart.md` no iPhone.
- [ ] T029 [P] (Pós-entrega / risco) Android: host Jetpack Compose + NDK reusando a `core-abi`; marcar como futuro, sem device real.

---

## Dependencies & Execution Order

### Phase Dependencies
- **Setup (F1)**: sem dependências.
- **Foundational (F2)**: depende do Setup — BLOQUEIA as user stories.
- **User Stories (F3+)**: dependem da Foundational concluída.
- **Polish (F8)**: depende das user stories desejadas.

### User Story Dependencies
- **US1 (P1)**: após Foundational; base para as demais (a tela do jogo).
- **US2 (P2)**: após US1 (precisa do jogo rodando para testar input).
- **US3 (P2)**: após US1 (usa o fluxo de iniciar o jogo); independente de US2.
- **US4 (P3)**: após Foundational (tema) + US1 (orientação do jogo).
- **US5 (P3)**: independente; pode ir ao final.

### Parallel Opportunities
- Setup: T003 [P].
- Foundational: T004, T005, T007 [P] (arquivos distintos); T006 e T008/T009 depois.
- US1: T010 [P] junto com T011/T012 em paralelo após os componentes.
- US2: T016 [P] junto com T015.
- Polish: T025, T026, T027, T029 [P].

---

## Implementation Strategy

### MVP primeiro (US1)
1. F1 Setup → 2. F2 Foundational → 3. F3 US1 → **PARAR E VALIDAR no iPhone** (jogar o Zelda pela biblioteca) → build/demo.

### Entrega incremental
1. Setup + Foundational → fundação.
2. US1 → validar → MVP (jogar pela biblioteca).
3. US2 (controles) → validar.
4. US3 (dados/status) → validar.
5. US4 (tema/orientação) + US5 (sideload) → validar.
6. Polish + docs; Android como fase posterior.
