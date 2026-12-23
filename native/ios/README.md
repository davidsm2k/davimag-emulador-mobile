# native/ios — build do zelda3 para iOS (etapa 2)

Compila o core zelda3 (submodulo em `native/cores/zelda3`) como app iOS,
usando SDL2 (renderer Metal). Gera um IPA nao assinado no CI, instalado via
sideload — igual ao spike que ja validamos.

## Pecas
- `CMakeLists.txt` — build: fontes do zelda3 (sem o caminho OpenGL desktop) + opus + SDL2.
- `ios_glue.m` — aponta o diretorio de trabalho para a pasta Documents do app.
- `gl_stub.c` — stub do unico simbolo GL referenciado (nunca chamado; output = SDL).
- `zelda3.ini` — config padrao empacotado (OutputMethod = SDL).
- `Info.plist.in` — habilita o compartilhamento de arquivos (pasta Documents no app Arquivos).

## Como rodar o jogo depois de instalar
O `zelda3_assets.dat` NAO vai no repositorio (e derivado do jogo original).
Depois de instalar o app no iPhone:
1. Abra o app **Arquivos** no iPhone.
2. Va em **No meu iPhone > DavimagZelda3**.
3. Copie para la o seu `zelda3_assets.dat` (o mesmo que esta em `game-data/zelda3/`).
4. Abra o app. Um controle Bluetooth e recomendado (controles de toque vem depois).
