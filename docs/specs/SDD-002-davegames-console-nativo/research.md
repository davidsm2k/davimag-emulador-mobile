# Research: DaveGames

## D1 — Host nativo SDL-free via core-abi (modelo RetroArch)
- **Decisão**: a UI nativa é dona do app e hospeda o núcleo via a interface C `core-abi`; o núcleo não usa SDL e apenas produz framebuffer/áudio e recebe input.
- **Racional**: no iOS, SDL e a UI nativa disputam o ciclo de vida do app. Tornar o núcleo SDL-free resolve isso e permite múltiplos núcleos sob um mesmo launcher. Já validado: o host SwiftUI+Metal renderizou o zelda3 corretamente.
- **Alternativas**: SDL dono do app (rejeitado — conflito de ciclo de vida, foi o que quebrou); Flutter (rejeitado — aposentado, FFI/superfície complicam o loop de vídeo).

## D2 — Render em Metal com aspect-fit por viewport
- **Decisão**: MTKView desenhando o framebuffer do núcleo (ARGB8888 → bgra8Unorm), centralizado via `setViewport` (aspect-fit) no espaço de pixels.
- **Racional**: medição confirmou a imagem centralizada corretamente (tarjas iguais, altura cheia). Viewport em pixels evita erros de posicionamento.
- **Alternativas**: cálculo de quad em NDC (rejeitado — mais sujeito a erro); esticar/cortar (rejeitado — distorce o 256x224).

## D3 — Controle físico via GameController (corrigir)
- **Decisão**: usar o framework GameController (controle Xbox é compatível) e mapear o `extendedGamepad` para `DmInputState`. Corrigir o bug atual de não reconhecimento.
- **Racional**: o Xbox é MFi-compatível; o GameController entrega input sem SDL. O log atual mostrou "0 controles conectados" — provavelmente o controle não estava conectado no teste ou há questão de timing de binding. Plano: logar conexão, fazer bind em `GCControllerDidConnect`, varrer os já conectados no início, `startWirelessControllerDiscovery`, e tratar `extendedGamepad` ausente.
- **Alternativas**: SDL para controle (rejeitado — reintroduz o conflito); só toque (rejeitado — usuário quer o Xbox).

## D4 — Controles de toque na tela
- **Decisão**: overlay nativo (D-pad + A/B/X/Y + Start/Select) sobre a view do jogo, alimentando o mesmo estado de input; coexiste com o físico (físico tem precedência quando ativo).
- **Racional**: joga sem acessório; é o que o Madeira e consoles fazem.
- **Alternativas**: editor de layout completo (adiado — fase posterior).

## D5 — Registro de núcleos (extensibilidade)
- **Decisão**: a core-abi atual é de núcleo único (funções globais `dm_core_*`). Nesta entrega há um núcleo (zelda3). O lado Swift tem um `CoreRegistry` que descreve os núcleos disponíveis e os dados que cada um exige.
- **Racional**: atende o escopo (1 núcleo) sem reescrever a core-abi; mantém o caminho para evoluir a um vtable/registro em C quando houver 2+ núcleos no mesmo build.
- **Alternativas**: já migrar a core-abi para vtable (adiado — YAGNI nesta entrega).

## D6 — Persistência da biblioteca
- **Decisão**: biblioteca em JSON em Documents; capas em pasta de arte; preferências em UserDefaults.
- **Racional**: leve, inspeccionável, igual ao modelo do Madeira (`madeira-library.json` + pasta de arte).
- **Alternativas**: Core Data/SQLite (rejeitado — overkill para poucos itens).

## D7 — Importação de dados e status
- **Decisão**: dados na pasta Documents exposta no app Arquivos (`UIFileSharingEnabled` + `LSSupportsOpeningDocumentsInPlace`). Status "Pronto"/"Faltam dados" pela presença dos arquivos exigidos pelo núcleo.
- **Racional**: caminho nativo do iOS sem servidores; já está no Info.plist.
- **Alternativas**: document picker de importação (pode complementar depois).

## D8 — Tema e orientação
- **Decisão**: tema claro/escuro (padrão escuro) via SwiftUI; UI em retrato e paisagem; a tela do jogo força paisagem.
- **Racional**: layout do protótipo aprovado.

## D9 — Expiração do sideload
- **Decisão**: ler a data de expiração do `embedded.mobileprovision` e exibir dias restantes em Configurações/Detalhe.
- **Racional**: conta Apple grátis reassina a cada 7 dias; o usuário precisa saber.

## D10 — CI e distribuição
- **Decisão**: iOS no GitHub Actions (XcodeGen + xcodebuild, IPA não assinado) e Codemagic como alternativa (fila menor; `codemagic.yaml` já existe). Artefato `davimag-nativo-ipa`. Android depois (Gradle + NDK).
- **Racional**: sem Mac local; Codemagic reduz a espera de fila do macOS.
