# Data Model: Núcleo SNES + jogo curado (Yoshi's Island)

Evolui o data model da SDD-002 para suportar múltiplos núcleos e uma **lista curada** de jogos (Zelda dedicado + jogos de SNES curados; nesta entrega, o Yoshi).

## Entidades

### Core (descritor de núcleo) — EVOLUI
- **Campos**: id (ex.: "zelda3", "snes"); nome; **tipo** (dedicado | emulador_de_sistema); formato/tamanho do framebuffer (ex.: 256x224 ARGB8888; SNES pode chegar a 512x448 em hi-res); orientação preferida (paisagem).
- **Para emulador**: sistema emulado (ex.: SNES); extensão(ões) de ROM aceitas (ex.: `.sfc`, `.smc`); diretório de ROMs (ex.: `Documents/snes/`).
- **Relações**: *dedicado* → 1 GameEntry; *emulador_de_sistema* → N GameEntry (uma por **jogo curado**; nesta entrega, 1 = Yoshi).
- **Regras**: compilado no app; exposto pela core-abi (vtable `DmCore`); licença compatível com GPL-3.0.

### DmCore (vtable do núcleo) — NOVO (contrato C)
- **Campos**: info (id/nome); ponteiros de função init / framebuffer_desc / set_input / run_frame / deinit.
- **Regras**: cada núcleo registra um `DmCore`; o host obtém por id (`dm_core_get`) ou itera o registro. Ver `contracts/core-abi.md`.

### GameEntry (entrada da lista) — EVOLUI
- **Campos**: id; título; coreId (núcleo que a executa); **origem** (nucleo_dedicado | jogo_curado_rom); caminho da ROM/dados (relativo a Documents, quando origem=jogo_curado_rom); status (pronto | faltam_dados | rom_incorreta); tamanhoBytes; capa; últimaVezJogado.
- **Relações**: referencia um Core; quando origem=jogo_curado_rom, referencia um CuratedGame (e a ROM esperada).
- **Regras**: para núcleo dedicado, deriva do Core (como na SDD-002); para jogo de SNES, deriva do **registro curado** e fica "Pronto" quando a ROM esperada está presente e válida; remover a ROM não apaga saves.
- **Transições**: faltam_dados → pronto (ROM esperada aparece e valida); pronto → faltam_dados (ROM removida); ROM presente mas identidade diferente → rom_incorreta.

### ROM (dados do jogo de SNES) — NOVO
- **Campos**: arquivo fornecido pelo usuário (ex.: `Super Mario World 2 - Yoshis Island (USA).sfc`) em `Documents/snes/`; identidade (tamanho, hash, cabeçalho SNES).
- **Relações**: pertence a uma GameEntry; lida pelo core em tempo de execução; casada a um RomTitle quando reconhecida.
- **Regras**: nunca versionada no repositório; o app apenas lê; pode ter cabeçalho de copiador (512 bytes) a tratar.

### CuratedGame (jogo de SNES curado) — NOVO
- **Campos**: id; título amigável; sistema (SNES); coreId do emulador; **identidade esperada da ROM** (ex.: sha1/crc32 + tamanho); nome esperado do arquivo (opcional); capa padrão (opcional).
- **Único nesta entrega**: *Yoshi's Island (USA)* — sha1 `c807f2856f44fb84326fac5b462340dcdd0471f8`, crc32 `d138f224` (de `rom_identity.txt`).
- **Regras**: a lista de jogos de SNES é **curada** (registro no app), não uma varredura de pasta. Só há entrada para jogos curados; uma ROM fora do catálogo não vira jogo. Adicionar um jogo no futuro = acrescentar um `CuratedGame`.

### Save (progresso) — reaproveitado
- **Campos**: SRAM por jogo, em `Documents/saves` (por coreId/ROM).
- **Regras**: preservado entre sessões; escrito ao sair do jogo.

### Preferences — reaproveitado
- Tema, controles de toque, vibração (UserDefaults), como na SDD-002.

### CoreRegistry + GameCatalog (registros) — EVOLUI
- **CoreRegistry**: lista de Core disponíveis no build: `zelda3` (dedicado) + `snes` (emulador).
- **GameCatalog**: lista curada de jogos. Zelda 3 (do núcleo dedicado) + os `CuratedGame` de SNES (nesta entrega, Yoshi). Fonte da verdade para popular a lista e validar a ROM esperada de cada jogo; ponto de extensão para novos jogos curados.
