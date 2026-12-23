# Decisoes — DAVIMAG

Registro curto das decisoes tomadas no inicio do projeto.

## D1 — UI em Flutter
Um so codigo para Android e iOS, boa base para UI "futurista", integra com C via FFI/plataforma.

## D2 — Licenca GPL-3.0-or-later
Projeto aberto, uso pessoal. A Fase 2 reaproveita Madeira/Wine/FEX (copyleft), o que ja obrigaria GPL — entao adotada desde o inicio. O core zelda3 permanece MIT (compativel).

## D3 — Builds no GitHub Actions
Sem Mac disponivel: iOS compila em runner macOS do CI; Android compila em runner Linux. Flutter nao e exigido localmente.

## D4 — Distribuicao iOS via sideload
App nao vai para a App Store (sideload + JIT na Fase 2). Instalacao via SideStore (renova a assinatura no proprio aparelho por Wi-Fi). Conta Apple gratis = reassinar a cada 7 dias; conta paga (US$99/ano) = 1 ano.

## D5 — Modelo de "cores"
Engines compilados dentro do app; usuario importa dados do jogo, nao executaveis (exigencia do iOS). Primeiro core: Zelda 3.

## D6 — Comecar pelo Zelda 3
Codigo C/SDL2 (MIT), portavel, do proprio David. Melhor relacao risco/retorno para o primeiro jogo rodando.
