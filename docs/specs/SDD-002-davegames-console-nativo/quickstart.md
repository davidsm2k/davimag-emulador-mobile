# Quickstart Validation: DaveGames

## Pré-requisitos
- iPhone (iOS 14+) com o app instalado por sideload (Sideloadly), desenvolvedor confiado, Modo Desenvolvedor ligado.
- Arquivo de dados do Zelda (`zelda3_assets.dat`) disponível para importar.
- (Opcional) controle Xbox pareado por Bluetooth.

## Cenários de Validação

### Cenário 1 — Biblioteca + jogar (US1)
- **Setup**: app instalado, `zelda3_assets.dat` já na pasta Documents (app Arquivos → DaveGames).
- **Execução**: abrir o app; tocar no card do Zelda (ou "Jogar").
- **Esperado**: biblioteca estilo console com o Zelda "Pronto"; o jogo abre em tela cheia (paisagem); dá para voltar à biblioteca.

### Cenário 2 — Controles (US2)
- **Setup**: jogo em execução.
- **Execução**: usar o controle Xbox; depois usar os controles de toque.
- **Esperado**: o jogo responde aos dois; sem conflito.

### Cenário 3 — Importar dados + status (US3)
- **Setup**: app instalado SEM os dados.
- **Execução**: abrir (status "Faltam dados"); colocar `zelda3_assets.dat` pela app Arquivos; voltar.
- **Esperado**: status vira "Pronto" e o jogo pode iniciar; tocar em Jogar sem dados orienta a importar (não trava).

### Cenário 4 — Tema e orientação (US4)
- **Execução**: primeira abertura (tema escuro por padrão); trocar para claro em Config; girar o aparelho.
- **Esperado**: tema aplica em toda a UI; interface adapta retrato/paisagem; jogo sempre paisagem.

### Cenário 5 — Save e distribuição (US1/US5)
- **Execução**: jogar, fechar e reabrir; conferir indicação de expiração do sideload.
- **Esperado**: progresso preservado; dias restantes da assinatura visíveis.

### Validação do núcleo (desenvolvimento, sem device)
- Build de desktop do adaptador zelda3 renderizando alguns quadros e conferindo pixels não-zero (harness já usado), para isolar problemas do núcleo dos problemas de UI.
