# Implementation Plan: Núcleo SNES (via libretro) + jogo curado (Yoshi's Island)

**Branch**: `SDD-003-nucleo-snes-multi-rom` | **Date**: 2026-12-26 | **Spec**: ./spec.md

**Input**: Feature specification from `docs/specs/SDD-003-nucleo-snes-multi-rom/spec.md`

## Summary

Adicionar ao DaveGames **um segundo jogo — o Yoshi's Island** — executado por um **núcleo emulador de SNES** (modelo RetroArch), integrado por uma **ponte libretro ↔ core-abi** reaproveitável, e evoluir a `core-abi` de núcleo único para um **registro multi-núcleo (vtable)** para que o emulador conviva com o núcleo dedicado do Zelda 3 (que fica **inalterado**). O app é uma **lista curada**: nesta entrega, exatamente Zelda 3 + Yoshi's Island; **não** é um navegador genérico de ROMs — cada jogo de SNES curado espera uma ROM específica (validada por identidade). Reaproveita toda a base da SDD-002 (host SwiftUI+Metal, input, save, importação por Arquivos, capas). Não usa o snesrecomp (licença PolyForm Noncommercial, incompatível com GPL).

## Technical Context

**Language/Version**: Swift 5 (SwiftUI) + C11 (core-abi) + C/C++ (ponte libretro e core de SNES).

**Primary Dependencies**: SwiftUI, MetalKit, GameController (reaproveitados da SDD-002); um **core de SNES GPL com Super FX** (candidatos: bsnes/bsnes-jg, Mesen2, bsnes2014/bsnes-mercury via libretro — escolha travada no início da Fase 1, ver research R3); a API **libretro** (`libretro.h`) como contrato da ponte. XcodeGen para gerar o projeto no CI.

**Storage**: ROMs e saves (SRAM) na pasta Documents do app (exposta no app Arquivos). ROMs de SNES numa subpasta dedicada (ex.: `Documents/snes/`). Saves por jogo. Preferências em UserDefaults (reaproveitado).

**Testing**: Build no CI (GitHub Actions macOS / Codemagic); validação manual no iPhone; harness de desktop do core/ponte (rodar alguns quadros do Yoshi e conferir pixels não-zero e áudio), para isolar problemas do núcleo dos de UI — análogo ao harness do adapter do zelda3.

**Target Platform**: iOS 14+ (iPhone do usuário). Android em fase posterior (mesma core-abi/ponte).

**Project Type**: mobile-app (UI nativa + núcleos nativos compartilhados).

**Performance Goals**: 60 fps no Yoshi's Island (incl. cenas com Super FX) no iPhone-alvo; inicialização do jogo em poucos segundos; UI fluida.

**Constraints**: builds iOS só no CI macOS (usuário no Windows, sem Mac); distribuição por sideload; estritamente legal (nenhuma ROM/BIOS/dado protegido no repo); **GPL-3.0** — o core de SNES precisa ser de licença compatível (Snes9x e snesrecomp excluídos); não regredir o Zelda 3.

**Scale/Scope**: uso pessoal; 2 tipos de núcleo (zelda3 dedicado + SNES emulador); biblioteca com poucos a algumas dezenas de ROMs; arquitetura preparada para outros sistemas emulados depois.

## Constitution Check

*GATE*: Não há `memory/constitution.md` no repo. Princípios implícitos (DECISIONS.md / SDD-002) respeitados:
- **Legalidade**: nenhuma ROM/BIOS/dado protegido no repositório; usuário fornece a ROM. ✔
- **Aberto (GPL-3.0)**: código do app GPL-3.0; o core de SNES incorporado precisa ser de licença compatível (gate explícito em FR-009). ✔ (a verificar na escolha do core)
- **Build no CI**: sem dependência de Mac/compilador local do usuário. ✔
- **Modelo de cores (RetroArch)**: núcleos compilados no app; só dados/ROMs importados. ✔
- **Sem regressão**: o Zelda 3 continua funcionando após a evolução multi-núcleo (FR-011). ✔ (gate de aceite)

Sem violações a justificar.

## Project Structure

### Documentation (esta feature)

```text
docs/specs/SDD-003-nucleo-snes-multi-rom/
├── plan.md              # Este arquivo
├── research.md          # Fase 0
├── data-model.md        # Fase 1
├── quickstart.md        # Fase 1
├── contracts/
│   └── core-abi.md      # core-abi multi-núcleo (vtable) + ponte libretro
├── checklists/
│   └── requirements.md
└── tasks.md             # Gerado por /sdd-tasks
```

### Source Code (deltas sobre a base da SDD-002)

```text
native/
  core-abi/
    core.h                      # EVOLUI: vtable DmCore + registro (dm_core_get/registry)
  cores/
    zelda3/                     # submódulo (MIT) — inalterado
    zelda3-adapter/             # ADAPTA: expõe um DmCore (zelda3) em vez de globais
    libretro-bridge/            # NOVO: ponte libretro -> core-abi (reaproveitável)
    snes/                       # NOVO: core de SNES GPL (fontes ou submódulo) + cola
apps/ios/
  project.yml                   # inclui a ponte + o core de SNES no target (XcodeGen)
  Sources/
    Renderer.swift              # usa o DmCore* do núcleo selecionado (não globais)
    Model/
      GameCore.swift            # CoreRegistry: + núcleo "snes"
      GameCatalog.swift         # NOVO: lista curada de jogos (Zelda + CuratedGame de SNES)
      LibraryModel.swift        # EVOLUI: entradas = catálogo curado (não varredura de pasta)
      GameEntry.swift           # EVOLUI: entrada pode derivar de um jogo curado (ROM esperada)
    Shell/                      # ajustes de UI p/ "Faltam jogos de SNES" / importar ROM
third_party/ (CI)               # libretro.h e, se necessário, o core como lib estática
```

**Structure Decision**: manter o host SwiftUI+Metal e a core-abi como contrato central; introduzir a vtable multi-núcleo e uma camada libretro isolada em `native/cores/libretro-bridge`, para que o núcleo de SNES (e futuros sistemas) entre sem tocar o launcher. A lista de jogos vem de um **catálogo curado** (`GameCatalog`), não de uma varredura de pasta. O núcleo dedicado do Zelda 3 só muda a forma de exposição (globais → `DmCore`), não o comportamento.

## Fases de implementação (resumo; detalhe em tasks.md)

- **Fase 0 — core-abi multi-núcleo**: vtable `DmCore` + registro; zelda3-adapter vira `DmCore`; `Renderer.swift` passa a usar `DmCore*`. Gate: Zelda 3 roda igual.
- **Fase 1 — ponte libretro + core de SNES**: escolher o core GPL (R3); `libretro-bridge` implementa a core-abi chamando o core libretro; validar no harness de desktop com o Yoshi.
- **Fase 2 — lista curada**: `GameCatalog` + `LibraryModel` geram a entrada do Yoshi (jogo curado) ao lado do Zelda 3; validar a ROM esperada.
- **Fase 3 — importação, status e validação de ROM**: fornecer a ROM pela área Arquivos; "Pronto"/"Faltam dados"/"ROM incorreta" (validada contra a identidade esperada do jogo curado).
- **Fase 4 — input e save no SNES**: mapear `DmInputState` → botões SNES; SRAM por jogo.
- **Fase 5 — build/CI**: integrar fontes/lib do core no XcodeGen; build iOS no CI; sideload.
- **Polish**: desempenho (Super FX), docs, limites de coprocessador, validação no iPhone.

## Complexity Tracking

Riscos registrados (ver research):
- **Licença do core** (R3/FR-009): gate obrigatório; escolher GPL-compatível (Snes9x/snesrecomp fora).
- **Build do core no iOS** (R7): se o core tiver build CMake próprio, pré-compilar como lib estática/XCFramework em CI em vez de espelhar no XcodeGen.
- **Desempenho do Super FX** (FR-007): validar 60 fps no iPhone-alvo; se o core "accuracy" for pesado, usar perfil/variante mais leve.
- **Formato de pixel/áudio da ponte** (R2): confirmar conversão para ARGB8888/bgra8Unorm e reamostragem do áudio.
