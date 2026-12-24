# Data Model: DaveGames

## Entidades

### GameEntry (entrada da biblioteca)
- **Campos**: id; título; coreId (núcleo associado); status (pronto | faltam_dados); tamanhoBytes; capa (caminho/arte); últimaVezJogado; caminho dos dados (relativo a Documents).
- **Relações**: referencia um Core (por coreId); aponta para um conjunto de GameData.
- **Regras**: status = pronto somente se todos os arquivos de dados exigidos pelo Core existem; remover entrada não apaga dados/saves.
- **Transições**: faltam_dados → pronto (quando os dados aparecem); pronto → faltam_dados (se removidos).

### Core (descritor de núcleo)
- **Campos**: id (ex.: "zelda3"); nome; formato/tamanho do framebuffer (ex.: 256x224 ARGB8888); lista de arquivos de dados exigidos (ex.: zelda3_assets.dat); orientação preferida (paisagem).
- **Relações**: 1 Core → N GameEntry (nesta entrega, 1 núcleo).
- **Regras**: compilado no app; exposto pela core-abi.

### GameData (dados do jogo)
- **Campos**: arquivos fornecidos pelo usuário na pasta Documents (ex.: zelda3_assets.dat).
- **Relações**: pertence a um GameEntry; lido pelo Core em tempo de execução.
- **Regras**: nunca versionados no repositório; o app apenas lê.

### Save (progresso)
- **Campos**: dados de save por jogo (ex.: SRAM), em Documents/saves.
- **Regras**: preservado entre sessões; escrito ao sair do jogo.

### Preferences (preferências)
- **Campos**: tema (escuro | claro, padrão escuro); controles de toque (on/off); vibração (on/off).
- **Armazenamento**: UserDefaults.

### CoreRegistry (registro de núcleos)
- **Campos**: lista de Core disponíveis no build (nesta entrega: zelda3).
- **Regras**: fonte da verdade para popular a biblioteca e validar dados; ponto de extensão para novos núcleos.
