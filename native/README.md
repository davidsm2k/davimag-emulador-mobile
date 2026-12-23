# native/ — Cores nativos

Engines de jogo compilados dentro do app. Cada core e uma biblioteca nativa (arm64) que o shell Flutter carrega e controla.

## Estrutura prevista
- `cores/zelda3/` — submodulo do fork `davidsm2k/zelda3` (MIT).
- (futuros cores entram como novas pastas em `cores/`.)

## Adicionar o submodulo zelda3
Rode na raiz do repositorio (na sua maquina, nao aqui):

    git submodule add https://github.com/davidsm2k/zelda3.git native/cores/zelda3
    git commit -m "Add zelda3 core as submodule"

## Build do core (plano M1)
- Fontes: `src/*.c`, `snes/*.c`, `third_party/` do zelda3, com SDL2.
- Hoje o zelda3 compila como executavel SDL (ver Makefile). Para mobile:
  - Android: usar o projeto Android do SDL2 (NDK) para compilar o core em `.so` arm64-v8a.
  - iOS: compilar via Xcode no runner macOS do CI, linkando SDL2.
- Integracao com o Flutter: superficie de render + injecao de input via platform channel / FFI (detalhe do M1).

## Dados do jogo (assets)
O zelda3 precisa de `zelda3_assets.dat`, extraido UMA vez da ROM USA (`zelda3.sfc`) que voce possui:

    python3 native/cores/zelda3/assets/restool.py --extract-from-rom

Gere no PC e importe o `.dat` no app (M2). Nao versione a ROM nem o `.dat`.
