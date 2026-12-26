# Como adicionar jogos ao DaveGames

Guia prático de inclusão de jogos, destilado da SDD-003 (Yoshi's Island / núcleo
SNES). Dois cenários, do mais fácil ao mais trabalhoso:

- **A.** Novo jogo em um **sistema que já existe** (ex.: outro jogo de SNES) — só configuração.
- **B.** Um **novo sistema/núcleo** (ex.: NES, Mega Drive, Game Boy, ou outra reimplementação como o zelda3) — mexe no build.

> Antes de tudo, 3 regras do projeto (inegociáveis):
> 1. **Licença**: todo núcleo embutido precisa ser **compatível com GPL-3.0**. (Fora: Snes9x — licença não-comercial; snesrecomp — PolyForm Noncommercial.)
> 2. **Nada de ROM/BIOS/dados protegidos no repositório**. O usuário fornece; o `.gitignore` barra `*.sfc/*.smc/*.bin`.
> 3. **Build e validação só no CI iOS** (sem Mac/toolchain local). Na branch, dispare pelo **Run workflow** (`workflow_dispatch`) do `.github/workflows/ios-app.yml`; teste final por sideload no iPhone.

---

## Arquitetura em 30 segundos (o que você precisa saber)

- **`native/core-abi/core.h`** — contrato C `DmCore` (vtable: `load/framebuffer_desc/set_input/run_frame/unload` + `audio_rate`, campo `caps`). O host chama o núcleo por aqui. (Nomes `load/unload` porque `init/deinit` são reservados no Swift.)
- **`native/core-abi/core_registry.c`** — lista estática dos núcleos (`dm_core_get(id)`). Cada núcleo expõe um `const DmCore`.
- **Dois tipos de núcleo:**
  - *Dedicado* (ex.: `zelda3`): reimplementação em C própria. Padrão em `native/cores/zelda3-adapter/zelda3_core.c` (expõe `dm_core_zelda3`, `caps=0`).
  - *Emulador* (ex.: `snes`): core **libretro** dirigido pela ponte `native/cores/libretro-bridge/snes_core.c` (expõe `dm_core_snes`, `caps=DM_CORE_CAP_CONTENT`).
- **Host SwiftUI/Metal** (`apps/ios/Sources/`):
  - `Model/GameCore.swift` — `CoreRegistry` (núcleos) **e** `GameCatalog` (lista **curada** de jogos). **É aqui que jogos entram.**
  - `Model/LibraryModel.swift` — monta a lista a partir do `GameCatalog` e localiza a ROM/dados.
  - `Renderer.swift` — loop Metal; chama a vtable; converte framebuffer; trata resolução dinâmica.
  - `Shell/RootView.swift` → `Game/GameHostView.swift` → `GameView.swift` → `Renderer` — levam `coreId` + `contentPath` (ROM) até o núcleo.
- **CI** `.github/workflows/ios-app.yml` — compila o(s) core(s) e o app; gera IPA não assinado.

---

## Cenário A — novo jogo em um sistema existente (ex.: outro jogo de SNES)

**Só configuração; sem mudança de build.**

1. Em `apps/ios/Sources/Model/GameCore.swift`, acrescente um `CatalogGame` em `GameCatalog.all`:
   ```swift
   CatalogGame(id: "chronotrigger", title: "Chrono Trigger", subtitle: "SNES",
               coreId: "snes", coverStyle: 3,
               dataFile: nil,
               romFolder: "snes/chronotrigger",   // ⚠️ veja a nota abaixo
               romExtensions: ["sfc", "smc"],
               preferredRomName: "Chrono Trigger (USA).sfc"),
   ```
2. O usuário coloca a ROM em `Arquivos › DaveGames › <romFolder>` (a pasta é criada no 1º launch por `LibraryModel.ensureFolders`).
3. Valide: Run workflow (o build não muda estruturalmente) + device.

> ⚠️ **ROMs ambíguas:** hoje `LibraryModel.findRom` usa o `preferredRomName`; se não achar, cai no **1º arquivo** com a extensão aceita na pasta. Com 2+ jogos de SNES **na mesma pasta** isso embaralha. **Use uma subpasta por jogo** (`romFolder: "snes/<jogo>"`) ou garanta nomes exatos. A solução robusta é validar por **hash** (FR-008, não implementada — ver DECISÕES).

---

## Cenário B — novo sistema / novo núcleo

### B1. Núcleo emulador (libretro) — ex.: NES, Mega Drive, Game Boy

1. **Escolha um core libretro GPL** com o recurso necessário. Verifique a **licença** (gate). Confirme que ele é SDL/GL-free na emulação (só framebuffer/áudio/input).
2. **Submódulo**: `git submodule add <url> native/cores/<sys>/<core>`.
3. **Ponte**: a `libretro-bridge/snes_core.c` é o molde. **Porém, atenção ao item de colisão de símbolos abaixo** antes de adicionar um 2º core libretro.
4. **Build no CI** (`ios-app.yml`): compile o core como static lib arm64 via o Makefile dele, no padrão:
   ```
   make -C native/cores/<sys>/<core> platform=ios-arm64 PROFILE=<perfil> STATIC_LINKING=1 TARGET=<nome>.a -j3
   ```
   (A regra de link vira `ar rcs` com `STATIC_LINKING=1`. Nem todo Makefile de core aceita `platform=ios-arm64` — confira; pode precisar de flags próprias.)
5. **Linkar** em `apps/ios/project.yml`: a `.a` em `OTHER_LDFLAGS` (+ `-lc++` se o core for C++), e o header `libretro.h` do core no `HEADER_SEARCH_PATHS`.
6. **Registrar**: `extern const DmCore dm_core_<sys>;` + entrada no array em `core_registry.c`.
7. **Catálogo**: `CoreRegistry` ganha o núcleo; `GameCatalog` ganha os jogos (como no Cenário A).

> 🔴 **COLISÃO DE SÍMBOLOS libretro (crítico para VÁRIOS SISTEMAS):** todo core libretro exporta os **mesmos** símbolos globais (`retro_init`, `retro_run`, …). Linkar **dois cores libretro diferentes** no mesmo binário = **símbolos duplicados**. O RetroArch contorna carregando cores como `.dylib` (`dlopen`) — **proibido no iOS**. Opções para o DaveGames:
> - **(a)** Um core libretro **multi-sistema** (o próprio `bsnes-mercury` já traz `fc`=NES, `gb`, `gba` além do `sfc`) — habilite outro sistema do mesmo core sem 2º conjunto de `retro_*`.
> - **(b)** **Renomear os símbolos** de cada core no build (ex.: `objcopy --redefine-sym retro_run=snes_retro_run`) e a ponte chama os nomes prefixados.
> - **(c)** Um sistema por build (pior para um launcher).
> Enquanto houver **um só** core libretro (hoje: `snes`), nada disso é problema.

### B2. Núcleo dedicado (reimplementação em C, estilo zelda3)

1. Traga as fontes (submódulo). Confirme **licença** compatível.
2. Escreva um adaptador no padrão de `zelda3-adapter/zelda3_core.c`: forneça os símbolos que o `main.c` original daria, implemente as funções `static` e exponha `const DmCore dm_core_<jogo>` (`caps=0` se não usa ROM; `DM_CORE_CAP_CONTENT` se lê um arquivo de dados por `content_path`).
3. Compile as fontes no `project.yml` (como o zelda3: `sources:` apontando os diretórios, com `excludes` do `main.c`/render próprio).
4. Registre no `core_registry.c` e adicione ao `GameCatalog` (geralmente `dataFile:` em vez de `romFolder:`).
   *(Núcleos dedicados não têm o problema de colisão do libretro.)*

---

## Checklist de inclusão (copie e marque)

- [ ] Licença do núcleo é GPL-compatível (gate).
- [ ] Nada de ROM/BIOS no repo; `.gitignore` cobre as extensões.
- [ ] (Novo sistema) submódulo + build da `.a` no CI + link no `project.yml` + `extern`/array no `core_registry.c`.
- [ ] (libretro, 2º+ sistema) resolvida a colisão de símbolos `retro_*` (ver acima).
- [ ] `CoreRegistry` (se novo núcleo) e `GameCatalog` (o jogo) atualizados em `GameCore.swift`.
- [ ] Pasta de ROM por jogo (evita ambiguidade do `findRom`).
- [ ] Validado no CI (Run workflow) e no device (abre, joga, input, **save** fecha/reabre).

---

## Armadilhas já resolvidas (não repita)

- **Pixel format**: cores libretro entregam `0RGB1555` (default), `RGB565` ou `XRGB8888`; a ponte converte os três → ARGB8888 (= bgra8Unorm no Metal). Trate `RETRO_ENVIRONMENT_SET_PIXEL_FORMAT` no env callback.
- **Áudio**: cada núcleo tem sua taxa (SNES ≈ 32040 Hz; zelda3 44100). Exponha via `audio_rate` na vtable; `AudioOut.start(sampleRate:)` cria o nó nessa taxa e o `AVAudioEngine` reamostra.
- **Resolução dinâmica**: o SNES muda de resolução em runtime (hi-res 512×448). O `Renderer` dimensiona textura/buffer no **máximo** (512×480) e, por quadro, **amostra só a sub-região corrente** (`[0..w/maxW]×[0..h/maxH]`). Esquecer isso = jogo pequeno no canto da tela.
- **Swift vs C**: a vtable usa `load/unload` (não `init/deinit`, reservados no Swift). Em Swift, ponteiros de função da struct são opcionais → chame com `!`.
- **Portabilidade ARM**: cores C/C++ costumam ter backends por arquitetura (ex.: `libco/aarch64.c`); confirme suporte a arm64. C++ exige `-lc++` no link.
- **ROM**: a ponte passa `path` **e** os bytes em `retro_load_game` (cobre `need_fullpath` true/false).

---

## Decisões e escopo (contexto)

- O caminho é **emulação via libretro** (modelo RetroArch), não recompilação estática (snesrecomp ficou fora por licença PolyForm NC + esforço).
- A lista é **curada** (não varre pastas): cada jogo é uma entrada explícita no `GameCatalog`.
- **FR-008 (validar ROM por hash)** foi deixada fora por decisão do usuário — hoje aceita qualquer ROM com a extensão certa. É a melhoria natural para robustez e para desambiguar múltiplas ROMs.
- Referência completa: `docs/specs/SDD-003-nucleo-snes-multi-rom/` (spec, plan, research, data-model, contracts, tasks).
