# Implementation Plan: Launcher nativo com cores de jogos (DAVIMAG)

**Branch**: `SDD-001-launcher-nativo-cores` | **Date**: 2026-12-23 | **Spec**: ./spec.md

**Input**: Feature specification from `docs/specs/SDD-001-launcher-nativo-cores/spec.md`

## Summary

Construir o DAVIMAG como dois launchers nativos (SwiftUI no iOS, Jetpack Compose no Android) que listam os jogos e hospedam a execução de cores nativos de jogo, começando pelo zelda3. A UI nativa é dona do app; o jogo roda sob ela. Para isso, definimos uma **camada de core (core-abi)**: o host controla janela, loop e input, e o core apenas produz quadro/áudio e recebe input — o que resolve o conflito de ciclo de vida com o SDL no iOS e, ao mesmo tempo, torna novos cores plugáveis (FR-012). Inclui controles de toque (M4) e polimento de sideload iOS (M5). Reaproveita a base validada (M0 CI; M1 zelda3 rodando nativo).

## Technical Context

**Language/Version**: Swift 5.9+ (host iOS), Kotlin (host Android), C11 (cores + adaptadores + core-abi)

**Primary Dependencies**: SDL2 (uso restrito: áudio/timing; não como dono do app), Metal (render iOS), OpenGL ES/`SurfaceView` (render Android), CMake (nativo), Xcode/SPM (iOS), Gradle + Android NDK (Android)

**Storage**: pasta de dados do app (Documents no iOS via app Arquivos; armazenamento do app no Android) para `zelda3_assets.dat`, `zelda3.ini` e saves. Sem banco de dados.

**Testing**: validação manual em device (iPhone do usuário); checagem de build no CI; testes nativos unitários onde fizer sentido (ex.: parser de expiração de assinatura). Android sem device real nesta entrega.

**Target Platform**: iOS 13+ (arm64), Android arm64-v8a

**Project Type**: mobile-app (dois hosts nativos + camada nativa de cores compartilhada)

**Performance Goals**: 60 fps para o core zelda3 em aparelhos modernos; início do jogo em poucos segundos

**Constraints**: builds iOS só em CI macOS (sem Mac local); nada de ROM/assets/DRM no repositório; GPL-3.0 (core zelda3 MIT); reaproveitar M0/M1

**Scale/Scope**: 1 core (zelda3) nesta entrega; arquitetura preparada para N cores

## Constitution Check

*GATE: Deve passar antes da Fase 0.*

Não há `memory/constitution.md` neste repositório — sem gates formais bloqueantes. Princípios implícitos adotados como critério:
- **Legalidade**: nenhum conteúdo protegido (ROMs/assets/DRM) no repo ou no pacote. ✅ coberto por FR-008.
- **Aberto (GPL-3.0)**; dependências com licença compatível. ✅
- **Reaproveitar o validado** (M0/M1) em vez de reescrever. ✅
Recomendação (opcional): rodar `/sdd-constitution` para formalizar esses princípios.

## Project Structure

### Documentation (esta feature)

```text
docs/specs/SDD-001-launcher-nativo-cores/
├── plan.md              # Este arquivo
├── research.md          # Fase 0
├── data-model.md        # Fase 1
├── quickstart.md        # Fase 1
├── contracts/           # Fase 1 (core-abi)
└── tasks.md             # Gerado por /sdd-tasks
```

### Source Code (proposta — migração a partir do atual)

```text
davimag-emulador-mobile/
├── apps/
│   ├── ios/             # app SwiftUI (host): biblioteca, tela de jogo, overlay de toque, aviso de assinatura
│   └── android/         # app Jetpack Compose (host): biblioteca, Activity de jogo, overlay de toque
├── native/
│   ├── core-abi/        # header C da interface de core (contrato host<->core)
│   └── cores/
│       └── zelda3/      # submodulo (MIT) + adaptador que implementa a core-abi
├── docs/
├── .github/workflows/   # ios (Xcode) + android (Gradle/NDK)
└── (lib/ Flutter -> removido; native/ios atual migra para apps/ios + adaptador)
```

**Structure Decision**: separar `apps/` (hosts por plataforma) de `native/` (cores + contrato) deixa o core reutilizável pelos dois hosts e por cores futuros. O conteúdo atual de `native/ios` (ios_glue, orientação, chdir) é reaproveitado no adaptador iOS / host iOS.

## Complexity Tracking

| Violação (complexidade adicionada) | Por que é necessária | Alternativa mais simples rejeitada porque |
|---|---|---|
| Camada core-abi + refatorar o loop do zelda3 para "um quadro por vez" | Permite host nativo dono da janela/loop (resolve conflito SDL×UI no iOS) e cores plugáveis (FR-012) | Manter SDL dono da janela (M1) foi rejeitado: no iOS conflita com a UI nativa dona do app e não escala para novos cores |
| Dois hosts nativos (Swift + Kotlin) em vez de um código único | Decisão do usuário por UI nativa (modelo Madeira), melhor no iOS | Flutter único (D1) rejeitado: Flutter e SDL disputam o ciclo de vida do app no iOS |
