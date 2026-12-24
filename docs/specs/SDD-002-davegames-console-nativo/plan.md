# Implementation Plan: DaveGames — Emulador/Gerenciador de Jogos Nativos (estilo console)

**Branch**: `SDD-002-davegames-console-nativo` | **Date**: 2026-12-24 | **Spec**: ./spec.md

**Input**: Feature specification from `docs/specs/SDD-002-davegames-console-nativo/spec.md`

## Summary

Transformar o host nativo validado (SwiftUI+Metal rodando o zelda3 via core-abi) no app **DaveGames**: um launcher de estilo console (iOS primeiro, Android depois) que lista jogos com núcleo nativo, inicia-os pela biblioteca e os executa em tela cheia, com controle físico e de toque, importação de dados pelo app Arquivos e tema claro/escuro em retrato e paisagem. Reaproveita M0/M1 e o host atual; não usa Steam/x86. O Madeira é referência de UI/arquitetura, não motor.

## Technical Context

**Language/Version**: Swift 5 (SwiftUI) + C/Obj-C (núcleo zelda3 e adaptador); C11 para a core-abi.

**Primary Dependencies**: SwiftUI, MetalKit (render), GameController (controle físico), zelda3 (submódulo, MIT), opus (áudio do zelda3). XcodeGen para gerar o projeto no CI. Sem SDL no app DaveGames (SDL só na base de fallback native/ios).

**Storage**: Arquivos locais. Dados do jogo e saves na pasta Documents do app (exposta no app Arquivos). Biblioteca em JSON em Documents; capas em pasta de arte. Preferências em UserDefaults.

**Testing**: Build no CI (GitHub Actions macOS / Codemagic); validação manual no iPhone do usuário; validação do núcleo em build de desktop (harness que já renderizou frames corretos). Checagens leves por script no CI (ex.: presença de símbolos/arquivos).

**Target Platform**: iOS 14+ (iPhone do usuário). Android (Jetpack Compose + NDK) em fase posterior, sem device real por ora.

**Project Type**: mobile-app (UI nativa por plataforma + núcleos nativos compartilhados).

**Performance Goals**: 60 fps na execução do jogo (zelda3 é leve); inicialização do jogo em poucos segundos; UI fluida.

**Constraints**: builds iOS só no CI macOS (usuário no Windows, sem Mac); distribuição por sideload com validade de 7 dias; estritamente legal (nada de ROM/assets/DRM no repo); GPL-3.0 (zelda3 MIT); a UI deve seguir o protótipo DaveGames aprovado.

**Scale/Scope**: uso pessoal; 1 núcleo nesta entrega (zelda3); poucos jogos na biblioteca; arquitetura preparada para novos núcleos.

## Constitution Check

*GATE*: Não há `memory/constitution.md` no repo. Princípios implícitos adotados do projeto (DECISIONS.md) e respeitados por este plano:
- **Legalidade**: nenhum ROM/asset/executável de jogo no repositório; usuário fornece dados. ✔
- **Aberto (GPL-3.0)**: código do app GPL-3.0; zelda3 permanece MIT (compatível). ✔
- **Build no CI**: sem dependência de Mac local. ✔
- **Modelo de cores (RetroArch)**: núcleos compilados no app; só dados importados. ✔
Sem violações a justificar.

## Project Structure

### Documentation (esta feature)

```text
docs/specs/SDD-002-davegames-console-nativo/
├── plan.md              # Este arquivo
├── research.md          # Fase 0
├── data-model.md        # Fase 1
├── quickstart.md        # Fase 1
├── contracts/
│   └── core-abi.md      # Contrato host <-> núcleo
├── checklists/
│   └── requirements.md
└── tasks.md             # Gerado por /sdd-tasks
```

### Source Code

```text
apps/ios/                         # App DaveGames (SwiftUI)
  project.yml                     # XcodeGen
  Info.plist                      # orientações, UIFileSharingEnabled, etc.
  Sources/
    App/                          # @main, tema, roteamento de telas
    Shell/                        # UI console: Home, Library, Detail, Settings
    Game/                         # GameView (MTKView), Renderer (Metal), Input (GameController + toque)
    Model/                        # LibraryModel, GameEntry, CoreRegistry, GameData/status, Theme, Settings
    Support/                      # logging, utilidades, Bridging-Header
  Resources/                      # zelda3.ini, capas padrão, assets de UI
native/
  core-abi/                       # core.h (contrato C) — reaproveitado
  cores/
    zelda3/                       # submódulo (MIT) — SDL-free na emulação
    zelda3-adapter/               # adaptador zelda3 -> core-abi — reaproveitado
  ios/                            # base SDL (M1) — mantida como fallback comprovado
.github/workflows/ios-app.yml     # build iOS (XcodeGen + xcodebuild, IPA nao assinado)
codemagic.yaml                    # build iOS alternativo (fila menor)
lib/ , pubspec.yaml               # shell Flutter antigo -> APOSENTAR (retirar do build)
```

**Structure Decision**: UI nativa por plataforma hospedando núcleos SDL-free via core-abi. iOS (SwiftUI) é a entrega desta spec; Android (Compose) reusa a mesma core-abi depois. A base SDL (native/ios) é mantida como fallback. O shell Flutter (lib/) é aposentado (não faz parte do DaveGames).

## Complexity Tracking

Sem violações de constitution. Complexidade registrada como risco (ver research.md): core-abi hoje é de núcleo único (funções globais) — o registro de múltiplos núcleos é tratado no lado Swift (CoreRegistry) sem reescrever a core-abi nesta entrega.
