# Quickstart Validation: Launcher nativo com cores de jogos (DAVIMAG)

## Pré-requisitos
- Build gerado no CI (IPA no iOS / APK no Android). iOS instalado por sideload (Sideloadly/SideStore) com Modo de Desenvolvedor ligado.
- `zelda3_assets.dat` do usuário disponível para importar.

## Cenário 1 — Jogar (US1)
- **Setup**: app instalado, assets importados.
- **Execução**: abrir o app → tocar no Zelda 3.
- **Esperado**: jogo abre em tela cheia (paisagem); voltar retorna à biblioteca; app estável ao abrir outro jogo.

## Cenário 2 — Controles de toque (US2)
- **Setup**: sem controle Bluetooth.
- **Execução**: jogar usando o overlay de toque; depois conectar um controle Bluetooth.
- **Esperado**: direcional e botões respondem no toque; com o controle, ambos funcionam (físico tem precedência).

## Cenário 3 — Importar dados (US3)
- **Setup**: app recém-instalado, sem assets.
- **Execução**: biblioteca mostra "faltam dados"; importar `zelda3_assets.dat` pela área do app; abrir o jogo.
- **Esperado**: status vira "pronto"; o jogo abre.

## Cenário 4 — Expiração iOS (US4)
- **Setup**: instalado por conta Apple grátis.
- **Execução**: abrir o app perto do fim dos 7 dias.
- **Esperado**: aviso com os dias restantes.

## Checagem de CI
- **Esperado**: workflows iOS (IPA) e Android (APK) concluem e publicam os artefatos.
