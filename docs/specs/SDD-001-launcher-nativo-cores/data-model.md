# Data Model: Launcher nativo com cores de jogos (DAVIMAG)

## Core (jogo)
- **Campos**: id (ex.: "zelda3"), nome, status (`pronto` | `faltam_dados`), referência ao adaptador nativo
- **Relações**: 1 Core usa 1 conjunto de Dados do jogo; gera N Saves
- **Validação**: status `pronto` só quando os Dados existem e são válidos
- **Transições**: `faltam_dados` → `pronto` ao importar dados válidos

## Dados do jogo (GameData)
- **Campos**: coreId, arquivo(s) requeridos (ex.: `zelda3_assets.dat`), caminho no diretório do app
- **Regras**: nunca versionado; fornecido pelo usuário; validação mínima (existe; tamanho/assinatura plausível)

## Biblioteca / LibraryEntry
- **Campos**: coreId, nome exibido, arte (opcional), status
- **Relações**: coleção de Cores apresentada ao usuário

## Save
- **Campos**: coreId, progresso (formato do core), caminho no diretório do app
- **Regras**: gravado na área do app; preservado entre sessões (zelda3 já gerencia SRAM)

## InputState
- **Campos**: direcional (up/down/left/right), botões (A, B, X, Y, Start, Select), fonte (`toque` | `bluetooth`)
- **Uso**: entregue ao core por quadro via core-abi

## SignatureInfo (iOS)
- **Campos**: dataExpiracao, diasRestantes
- **Origem**: `embedded.mobileprovision`
