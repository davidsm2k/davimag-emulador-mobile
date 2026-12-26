# Quickstart Validation: Núcleo SNES + jogo curado (Yoshi's Island)

## Pré-requisitos
- iPhone (iOS 14+) com o app instalado por sideload (desenvolvedor confiado, Modo Desenvolvedor ligado).
- A ROM do Yoshi's Island (USA) que o usuário possui (ex.: `Super Mario World 2 - Yoshis Island (USA).sfc`), disponível para importar.
- O `zelda3_assets.dat` do Zelda 3 (como na SDD-002), para validar a convivência dos dois jogos.
- (Opcional) controle Xbox pareado por Bluetooth.

## Cenários de Validação

### Cenário 1 — Jogar o Yoshi pela biblioteca (US1) 🎯
- **Setup**: app instalado; ROM do Yoshi em `Documents/snes/` (app Arquivos → DaveGames).
- **Execução**: abrir o app; tocar no card do Yoshi's Island (ou "Jogar").
- **Esperado**: biblioteca estilo console mostrando o Yoshi "Pronto" ao lado do Zelda 3; o jogo abre em tela cheia (paisagem), com vídeo e áudio corretos, **inclusive nas cenas com Super FX** (ex.: intro/rotação de sprites); dá para voltar à biblioteca.

### Cenário 2 — Sem regressão do Zelda 3 (US1/FR-011)
- **Execução**: abrir o Zelda 3 pela biblioteca.
- **Esperado**: o Zelda 3 roda, é jogável e encerra normalmente, igual à SDD-002 (a evolução multi-núcleo não o quebrou).

### Cenário 3 — Lista curada (US2)
- **Setup**: app instalado (Zelda com `zelda3_assets.dat` e Yoshi com a ROM esperada).
- **Execução**: abrir a lista; iniciar o Zelda e depois o Yoshi.
- **Esperado**: a lista mostra exatamente os jogos curados (Zelda 3 e Yoshi's Island), não uma varredura de ROMs; cada um roda pelo seu núcleo (Zelda dedicado, Yoshi emulado); saves independentes por jogo.

### Cenário 4 — Fornecer a ROM do Yoshi + status (US3)
- **Setup**: app instalado, sem a ROM do Yoshi.
- **Execução**: abrir (a lista mostra Zelda 3 "Pronto" e Yoshi "Faltam dados" com orientação); colocar a ROM esperada pela app Arquivos; voltar.
- **Esperado**: o Yoshi passa a "Pronto" e pode iniciar. Uma ROM que não corresponde (hash diferente) é marcada "ROM incorreta", sem travar.

### Cenário 5 — Controles e save no SNES (US4)
- **Setup**: jogo de SNES em execução.
- **Execução**: usar Xbox e depois o toque; fechar e reabrir o jogo.
- **Esperado**: responde aos dois sem conflito; progresso (SRAM) preservado.

### Validação do núcleo (desenvolvimento, sem device)
- Harness de desktop da ponte libretro + core de SNES: carregar a ROM do Yoshi, rodar alguns quadros e conferir pixels não-zero e saída de áudio — para isolar problemas do núcleo/ponte dos de UI (análogo ao harness do adapter do zelda3).
- Checagem de licença do core escolhido registrada (GPL-compatível) antes de integrar ao app (gate de FR-009).
