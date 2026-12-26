# libretro-bridge — ponte libretro → core-abi (SDD-003)

`snes_core.c` expõe `const DmCore dm_core_snes`, que dirige um núcleo **libretro**
(bsnes-mercury) pela interface `core-abi` do DaveGames (sem SDL/OpenGL): carrega a
ROM, converte o framebuffer p/ ARGB8888, entrega áudio pelo `DmAudioSink`, traduz
`DmInputState` → joypad do libretro e persiste a SRAM em `Documents/saves/<rom>.srm`.

Reaproveitável: qualquer core libretro GPL (SNES, NES, Mega Drive, GB…) pluga aqui.

## Estado

Ponte **escrita, mas ainda INERTE**: não está no `project.yml` nem registrada em
`core-abi/core_registry.c`. A `main`/CI seguem compilando só o zelda3 até o build
do core ser ligado (evita quebrar a esteira enquanto a integração não fecha).

## Integração pendente (SDD-003 — T008/T010/T024)

Core: submódulo `native/cores/snes/bsnes-mercury` (libretro, GPL, Super FX via
`processor/gsu`, libco `aarch64`). Perfil travado: **balanced** (research R3).

Plano de build (decidido pela viabilidade do Makefile, que suporta `platform=ios-arm64`):

1. **Compilar o core como biblioteca estática** no CI, via o Makefile dele:
   `make -C native/cores/snes/bsnes-mercury platform=ios-arm64 PROFILE=balanced`
   (produzir um `.a` arm64; ajustar STATIC_LINKING se o alvo iOS gerar `.dylib`).
2. **Linkar** o `.a` no target DaveGames (xcodebuild/XcodeGen: `LIBRARY_SEARCH_PATHS`
   + `-l`/`OTHER_LDFLAGS`), e adicionar `target-libretro` ao `HEADER_SEARCH_PATHS`.
3. **Compilar a ponte** `native/cores/libretro-bridge/snes_core.c` no target.
4. **Registrar** o núcleo: descomentar `dm_core_snes` em `core-abi/core_registry.c`.
5. **AudioOut (T009a)**: o host deve tocar na taxa do core (`dm_core_snes_sample_rate()`,
   SNES ≈ 32040 Hz) — reconfigurar/reamostrar.

Validação: só no CI iOS (sem toolchain/Mac local). Na branch de feature, disparar
pelo botão **Run workflow** (workflow_dispatch) do `ios-app.yml`.

## Limitações conhecidas
- **Resolução dinâmica** (hi-res 512x448): a ponte reporta o tamanho corrente, mas o
  host dimensiona a textura uma vez — tratar troca em runtime é a T013a (Fase 2).
- `need_fullpath`: a ponte passa `path` **e** os bytes da ROM em `load_game`, cobrindo
  os dois modos.
