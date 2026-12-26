# libretro-bridge — ponte libretro → core-abi (SDD-003)

`snes_core.c` expõe `const DmCore dm_core_snes`, que dirige um núcleo **libretro**
(bsnes-mercury) pela interface `core-abi` do DaveGames (sem SDL/OpenGL): carrega a
ROM, converte o framebuffer p/ ARGB8888, entrega áudio pelo `DmAudioSink`, traduz
`DmInputState` → joypad do libretro e persiste a SRAM em `Documents/saves/<rom>.srm`.

Reaproveitável: qualquer core libretro GPL (SNES, NES, Mega Drive, GB…) pluga aqui.

## Estado

Ponte **ligada ao build** (não mais inerte). Falta a **1ª validação no CI iOS** —
esperam-se iterações de link até fechar.

## Integração (feita — SDD-003 T008/T009/T009a/T010/T024)

Core: submódulo `native/cores/snes/bsnes-mercury` (libretro, GPL, Super FX via
`processor/gsu`, libco `aarch64`). Perfil: **balanced** (research R3).

1. **Core como `.a`** no CI (`.github/workflows/ios-app.yml`), via o Makefile dele:
   `make -C native/cores/snes/bsnes-mercury platform=ios-arm64 PROFILE=balanced STATIC_LINKING=1 TARGET=bsnes_mercury_balanced_libretro_ios.a`
   (a regra de link vira `ar rcs` com `STATIC_LINKING=1`).
2. **Link** no target DaveGames: `project.yml` → `OTHER_LDFLAGS` com a `.a` + `-lc++`;
   `target-libretro` no `HEADER_SEARCH_PATHS`.
3. **Ponte** `snes_core.c` compilada pelo target (`sources: ../../native/cores/libretro-bridge`).
4. **Registro**: `dm_core_snes` listado em `core-abi/core_registry.c`.
5. **AudioOut (T009a)**: o núcleo expõe a taxa pela vtable `audio_rate` (`snes_audio_rate`);
   o `Renderer` lê e chama `AudioOut.start(sampleRate:)` (SNES ≈ 32040 Hz; o
   `AVAudioEngine` reamostra p/ a saída).

Validação: só no CI iOS (sem toolchain/Mac local). Na branch de feature, disparar
pelo botão **Run workflow** (workflow_dispatch) do `ios-app.yml`.

## Limitações conhecidas
- **Resolução dinâmica** (hi-res 512x448): a ponte reporta o tamanho corrente, mas o
  host dimensiona a textura uma vez — tratar troca em runtime é a T013a (Fase 2).
- `need_fullpath`: a ponte passa `path` **e** os bytes da ROM em `load_game`, cobrindo
  os dois modos.
