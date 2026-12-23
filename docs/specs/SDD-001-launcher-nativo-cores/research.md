# Research: Launcher nativo com cores de jogos (DAVIMAG)

## R1 — Como a UI nativa hospeda a execução do jogo (iOS, ponto crítico)

- **Decisão**: adotar uma **camada de core** (inspirada em libretro). O host nativo é dono da janela, do loop e do input; o core expõe: inicializar(dataDir), produzir um quadro (framebuffer) e áudio, receber estado de input, encerrar. No iOS o host (SwiftUI) desenha o quadro numa MTKView (Metal). O SDL deixa de ser dono do app (usamos SDL_SetMainReady e só onde ajudar, ex.: áudio); o render do SNES vai pelo `RendererFuncs` do zelda3 escrevendo num framebuffer entregue ao host.
- **Racional**: elimina o conflito "SDL dono do app" × "SwiftUI dono do app" (fonte de instabilidade no iOS) e é o mesmo modelo que torna novos cores plugáveis (FR-012). O zelda3 já abstrai render em `RendererFuncs` (`SdlRenderer_*`), então um `HostRenderer` que entrega pixels é viável.
- **Alternativas consideradas**:
  - (a) SDL cria a própria UIWindow sobre o SwiftUI (reuso direto do M1): mais rápido, mas arriscado no ciclo de vida (SDL_Init/Quit num app vivo, foco de janela) e não resolve extensibilidade. **Mantido como fallback interino** se a refatoração do loop atrasar.
  - (b) Modelo RetroArch (UI desenhada pelo core): rejeitado na demanda (usuário quer UI nativa).
- **Risco**: o loop do zelda3 é monolítico (`while` com `SDL_PollEvent`); refatorar para "avançar um quadro" exige cuidado. Mitigar com um **spike no início do M3** antes de construir a UI em volta.

## R2 — Hospedagem no Android

- **Decisão**: usar a **mesma core-abi** do iOS (host Compose dono do loop/render via `SurfaceView`/GL).
- **Racional**: consistência cross-platform e extensibilidade — um só contrato de core.
- **Alternativa considerada**: Compose lança uma `SDLActivity` separada (template Android do SDL) via Intent — mais rápido e "limpo" no Android, mas cria dois estilos de integração (SDL-dono no Android, host-dono no iOS) e complica cores futuros. **Aceitável como caminho interino** se precisarmos de um Android jogável rápido; migrar para a core-abi depois.

## R3 — Controles de toque (M4)

- **Decisão**: overlay desenhado pelo host nativo por cima da view do jogo; o host converte toques num **estado de input** (direcional + A/B/X/Y + Start/Select) e entrega ao core a cada quadro (`core_set_input`). Controle Bluetooth alimenta o mesmo estado; o físico tem precedência quando conectado.
- **Racional**: alinhado à core-abi (input vem do host), sem depender de injetar eventos SDL; separa UI de lógica.
- **Alternativa considerada**: `SDL_PushEvent` (teclado/gamepad virtual) — viável no caminho SDL-dono, porém acoplado ao SDL e frágil; rejeitado como solução principal.

## R4 — Aviso de expiração da assinatura (iOS, M5)

- **Decisão**: ler a data de expiração do `embedded.mobileprovision` do bundle em runtime (campo ExpirationDate), calcular dias restantes e avisar no launcher quando faltarem poucos dias.
- **Racional**: a validade (7 dias em conta grátis; 1 ano em conta paga) está no perfil embarcado; não depende de rede.
- **Alternativa considerada**: data de build + 7 dias fixos — rejeitada (imprecisa; ignora conta paga e reassinaturas).

## R5 — Importação e localização dos dados do jogo

- **Decisão**: o host expõe um diretório de dados por core (iOS: Documents, já com UIFileSharing/OpenInPlace; Android: armazenamento do app / SAF) e passa o caminho em `core_init(dataDir)`. O launcher detecta ausência e mostra "faltam dados" com orientação.
- **Racional**: mantém assets fora do repo (FR-008) e dá fluxo claro ao usuário (US3).
- **Alternativa considerada**: empacotar assets no app — rejeitado (derivado de obra protegida).
