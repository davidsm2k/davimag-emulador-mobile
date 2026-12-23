# DAVIMAG — Emulador / Launcher Mobile

App cross-platform (Android + iOS, em Flutter) para rodar no celular jogos que você já possui. O primeiro alvo é o core nativo do **Zelda 3** (reimplementação em C do *A Link to the Past*); a Fase 2 adiciona jogos de PC/Steam via tradução (Wine/FEX), no estilo do emulador Madeira.

> **Status:** M0 — scaffold inicial. Ainda não compila um jogo. Veja `docs/ROADMAP.md`.

## Como funciona (resumo)
O app é um **launcher com motores (cores) compilados dentro dele**. Você não injeta executáveis — você importa os **dados** do jogo que já possui. No iOS isso é obrigatório (a Apple não deixa rodar código baixado). Detalhes em `docs/ARCHITECTURE.md`.

## Estrutura
- `lib/` — app Flutter (interface / shell).
- `native/` — camada de cores nativos (C/SDL2). O Zelda 3 entra como submódulo.
- `docs/` — arquitetura, roadmap e decisões.
- `.github/workflows/` — CI que compila APK (Android) e iOS no GitHub Actions.
- `tools/` — bootstrap e scripts auxiliares.

## Build
Os builds rodam no **GitHub Actions** (não exigem Flutter instalado localmente). Para rodar localmente, veja `tools/BOOTSTRAP.md`.

## Licença
Projeto sob **GPL-3.0-or-later** (`LICENSE`). O core `native/cores/zelda3` permanece sob a licença MIT original (snesrev / elzo_d) — veja `NOTICE`.
