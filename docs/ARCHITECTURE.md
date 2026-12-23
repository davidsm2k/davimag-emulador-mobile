# Arquitetura — DAVIMAG

## Objetivo
Rodar no celular (Android/iOS) jogos que o usuario ja possui, comecando por cores nativos (Zelda 3) e evoluindo para jogos de PC/Steam via traducao.

## A regra que define tudo (iOS)
O iOS nao permite baixar e executar codigo nativo arbitrario. Logo:
- Os **motores de jogo (cores) sao compilados dentro do app**.
- O usuario importa **dados** do jogo (ex.: assets do Zelda extraidos da ROM que ele possui), nunca um executavel.
- Adicionar um jogo que nao seja um core existente = adicionar o core ao app e recompilar (modelo do RetroArch).

## Camadas
1. **Shell / UI (Flutter, `lib/`)** — biblioteca de jogos, importacao, configuracoes, controles. Codigo unico para Android e iOS.
2. **Cores nativos (`native/`)** — engines em C/SDL2 compilados como biblioteca por plataforma (arm64). Primeiro core: Zelda 3.
3. **Ponte UI-core** — Flutter lanca o core, passa o caminho dos dados, recebe o video numa superficie e envia input.
4. **Armazenamento e input** — importacao de dados, saves, config por jogo; controle Bluetooth/MFi + overlay de toque.

## Diferencas por plataforma
| Aspecto | Android | iOS |
|---|---|---|
| Tradutor de CPU (Fase 2) | Box64 | FEX |
| Backend grafico (Fase 2) | Vulkan (DXVK/VKD3D) | Metal (DXMT) |
| JIT (Fase 2) | permitido | so com debugger (StikJIT) |
| Distribuicao | APK direto | sideload (SideStore) + reassinatura |

A camada Wine e comum as duas plataformas na Fase 2.

## Core Zelda 3 — integracao (M1)
- Fonte: submodulo `native/cores/zelda3` (fork `davidsm2k/zelda3`, MIT).
- Build: fontes C de `src/` + `snes/` + `third_party/`, usando SDL2. Hoje o zelda3 compila como executavel SDL; para mobile compilamos como biblioteca e/ou usamos o template Android/iOS do SDL2.
- Assets: o jogo precisa de `zelda3_assets.dat`, gerado uma vez a partir da ROM USA (`zelda3.sfc`) via `python3 assets/restool.py --extract-from-rom`. Em mobile nao roda Python facilmente, entao a extracao e feita no PC e o `.dat` e importado no app.
- Spike M1: provar o core rodando em ARM (Android primeiro), depois integrar sob o shell Flutter.

## Fase 2 — Steam (futuro)
Pilha de traducao (Wine + FEX no iOS, Wine + Box64 no Android) nos moldes do Madeira (GPL). Limites conhecidos: DRM (CEG) e anti-cheat quebram; AAA pesado costuma ser inviavel no mobile; iOS exige JIT via debugger e sideload.
