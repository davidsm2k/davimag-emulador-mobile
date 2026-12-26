# Feature Specification: Núcleo SNES (via libretro) + jogo curado (Yoshi's Island)

**Feature Branch**: `SDD-003-nucleo-snes-multi-rom`

**Project**: davimag-emulador-mobile (DaveGames)

**Created**: 2026-12-26

**Status**: Concluída (MVP entregue e validado no device: Yoshi jogável em tela cheia, controle físico+toque, save ok; Zelda intacto. FR-008/validação por hash da ROM deixada fora por decisão do usuário.)

**Builds on**: SDD-002-davegames-console-nativo

**Input**: Decisão do usuário (2026-12-26) de incluir o jogo *Super Mario World 2: Yoshi's Island* no DaveGames. A pasta `yoshisisland-0.2.9-windows-x64` que o usuário possui é uma **recompilação estática de SNES** (toolchain `snesrecomp`), só Windows, sob licença **PolyForm Noncommercial** (incompatível com o GPL-3.0 do projeto). Decisão: **não** portar o snesrecomp; em vez disso adicionar ao DaveGames um **núcleo emulador de SNES** (modelo RetroArch), com licença compatível com GPL, que roda a ROM que o usuário possui. Modelo definido com o usuário: o DaveGames é uma **lista curada** de jogos — nesta entrega, **exatamente dois**: o Zelda 3 (inalterado) e o Yoshi's Island; **não** é um navegador genérico de ROMs.

## Visão Geral

Hoje o DaveGames roda um único jogo, o Zelda 3, por um **núcleo dedicado** (reimplementação em C embutida no app). Esta feature acrescenta ao app **um segundo jogo — o Yoshi's Island** — executado por um **núcleo emulador de SNES**, a partir da ROM que o usuário possui. Ao final, o app apresenta uma **lista curada de dois jogos**: Zelda 3 e Yoshi's Island.

Decisões de escopo acordadas com o usuário:

- **O Zelda 3 não muda.** Continua pelo seu núcleo dedicado (com `zelda3_assets.dat`), exatamente como hoje. Não há regressão.
- **"Somente mais um jogo": o Yoshi.** O Yoshi's Island é a única adição desta entrega.
- **Lista curada, não biblioteca genérica.** O app **não** varre uma pasta listando qualquer ROM que apareça. Os jogos são **definidos por curadoria** no app; cada jogo de SNES curado espera uma **ROM específica** (identificada por hash/nome). Adicionar um novo jogo de SNES no futuro é um ato de curadoria (registrar mais uma entrada), não algo automático.

Para suportar os dois jogos, é preciso um movimento de arquitetura:

1. **Arquitetura multi-núcleo.** A interface host↔núcleo atual (`core-abi`) é de núcleo único (funções globais). Ela evolui para um **registro de núcleos**, permitindo que o núcleo dedicado do Zelda 3 e o núcleo de SNES coexistam no mesmo app sem conflito. O Zelda 3 continua funcionando exatamente como hoje.

O modelo legal e de dados do projeto é preservado: **nenhuma ROM, BIOS ou dado protegido vai ao repositório**; o usuário fornece a ROM que possui (no caso do Yoshi's Island, extraída do próprio cartucho). O núcleo emulador adotado deve ter **licença compatível com GPL-3.0** e suportar o coprocessador **Super FX 2 (GSU-2)** que o Yoshi's Island exige.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Jogar o Yoshi's Island pela biblioteca (Priority: P1) 🎯 MVP

Com a ROM do Yoshi's Island presente, o usuário abre o DaveGames, vê o jogo na lista (estilo console, ao lado do Zelda 3) e o inicia em tela cheia (paisagem); ao terminar, volta à lista. O Zelda 3 continua funcionando normalmente.

**Why this priority**: É o coração da entrega — provar que um jogo de SNES roda dentro do DaveGames por um núcleo emulador, incluindo o Super FX do Yoshi, e que isso não quebra o jogo que já existia.

**Independent Test**: Instalar o app com a ROM do Yoshi presente, abrir, tocar no jogo, confirmar que ele roda jogável e que dá para voltar à lista; abrir o Zelda 3 e confirmar que continua funcionando.

**Acceptance Scenarios**:
1. **Given** o app instalado e a ROM do Yoshi presente, **When** o usuário abre o app, **Then** vê o Yoshi's Island na lista com status "Pronto", ao lado do Zelda 3.
2. **Given** a lista aberta, **When** o usuário toca no Yoshi (ou em "Jogar"), **Then** o jogo inicia em tela cheia, em paisagem, com imagem e áudio corretos (incluindo cenas que usam o Super FX).
3. **Given** o jogo em execução, **When** o usuário aciona "Voltar/Sair", **Then** retorna à lista com o app estável.
4. **Given** o novo núcleo de SNES no build, **When** o usuário abre o Zelda 3, **Then** o Zelda 3 roda como antes (a evolução multi-núcleo não o quebrou).

---

### User Story 2 - Lista curada com Zelda e Yoshi (Priority: P2)

O app apresenta uma **lista fixa de jogos definidos por curadoria** — nesta entrega, o Zelda 3 (núcleo dedicado) e o Yoshi's Island (núcleo de SNES) — convivendo numa mesma interface, cada um executado pelo seu núcleo.

**Why this priority**: É a forma do produto acordada com o usuário: um console pessoal com uma seleção curada, não um navegador genérico de ROMs. Garante que os dois núcleos coexistem e que a arquitetura aceita novos jogos curados no futuro sem reescrever o launcher.

**Independent Test**: Abrir o app e confirmar que a lista mostra exatamente os jogos curados (Zelda 3 e Yoshi's Island), cada um iniciando o jogo correto pelo seu núcleo.

**Acceptance Scenarios**:
1. **Given** o app instalado, **When** o usuário abre a lista, **Then** vê exatamente os jogos curados (Zelda 3 e Yoshi's Island), não uma varredura de ROMs arbitrárias.
2. **Given** os dois jogos curados, **When** o usuário inicia um e depois o outro, **Then** cada um roda pelo seu núcleo (Zelda dedicado, Yoshi emulado) e o save é independente por jogo.
3. **Given** a arquitetura de registro de núcleos/jogos, **When** um novo jogo de SNES curado é acrescentado no futuro, **Then** isso é feito registrando uma entrada (que espera sua ROM), sem reescrever o launcher.

---

### User Story 3 - Fornecer a ROM do Yoshi e ver o status (Priority: P2)

O usuário coloca a ROM do Yoshi's Island na área de documentos do app (app Arquivos); a lista reflete o status "Pronto" para o jogo quando a ROM esperada está presente, e orienta/informa quando ela falta ou não corresponde.

**Why this priority**: Sem um caminho claro para fornecer a ROM e um retorno visual do estado, o usuário não consegue habilitar o jogo.

**Independent Test**: Abrir o app sem a ROM do Yoshi (status "Faltam dados"); colocar a ROM pela área de documentos; voltar e ver o status virar "Pronto". Colocar um arquivo que não é a ROM esperada e ver que o app informa em vez de travar.

**Acceptance Scenarios**:
1. **Given** a ROM do Yoshi ausente, **When** o usuário abre a lista, **Then** o Yoshi aparece com status "Faltam dados" e orientação de como fornecê-la.
2. **Given** o usuário colocou a ROM esperada do Yoshi na área de documentos, **When** volta ao app, **Then** o Yoshi passa a "Pronto" e pode ser iniciado.
3. **Given** um arquivo que não é a ROM esperada do Yoshi (hash/identidade diferente), **When** o usuário tenta usá-lo, **Then** o app informa "ROM incorreta/ausente" sem travar.

---

### User Story 4 - Controles e save no SNES (Priority: P3)

O usuário joga o Yoshi's Island por controle Xbox (Bluetooth) e por controles de toque, e o progresso (save na SRAM) é preservado entre sessões — reaproveitando a infraestrutura de input e de save já existente no DaveGames.

**Why this priority**: O input e o save já existem para o Zelda 3; aqui é garantir que funcionam igualmente para o núcleo de SNES (mapeamento de botões do SNES e persistência da SRAM por jogo).

**Independent Test**: Com o Yoshi rodando, mover o personagem e acionar botões pelo Xbox e pelo toque; fechar e reabrir o jogo e confirmar que o save foi mantido.

**Acceptance Scenarios**:
1. **Given** o Yoshi em execução, **When** o usuário usa o controle Xbox e os controles de toque, **Then** o jogo responde aos dois, sem conflito.
2. **Given** o Yoshi com progresso salvo, **When** o usuário fecha e reabre, **Then** o progresso (SRAM) é preservado.

### Edge Cases

- ROM do Yoshi ausente, corrompida ou de região incompatível → o jogo não inicia e o app informa o problema sem travar.
- Arquivo fornecido não corresponde à ROM esperada do jogo curado (hash diferente) → o app informa "ROM incorreta/ausente", sem listar lixo nem travar.
- Jogo com Super FX ou outro coprocessador que o núcleo não suporte → o app informa a limitação em vez de exibir tela corrompida.
- Dispositivo com desempenho insuficiente para um título pesado → degrada de forma visível (queda de fps), sem travar o app.
- Conviver com o núcleo dedicado do Zelda 3 → ambos iniciam e encerram de forma independente e estável.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O sistema DEVE executar o jogo de SNES (nesta entrega, o Yoshi's Island) por meio de um **núcleo emulador embutido no app**, lendo a ROM que o usuário fornece (não executáveis, não código baixado).
- **FR-002**: A arquitetura DEVE permitir que **múltiplos núcleos coexistam no mesmo build** (o núcleo dedicado do Zelda 3 e o núcleo de SNES), selecionáveis pela lista de jogos, sem conflito entre si.
- **FR-003**: O app DEVE apresentar uma **lista curada de jogos** (nesta entrega: Zelda 3 e Yoshi's Island). O núcleo de SNES DEVE executar os jogos de SNES **definidos por curadoria no app**, cada um associado a uma ROM esperada; o app NÃO DEVE varrer pastas listando ROMs arbitrárias como jogos.
- **FR-004**: O usuário DEVE poder fornecer a ROM pela área de documentos do app, e o sistema DEVE indicar, por jogo, o status "Pronto" (ROM esperada presente) ou "Faltam dados".
- **FR-005**: O sistema DEVE iniciar um jogo a partir da lista, executá-lo em tela cheia (paisagem) e permitir voltar à lista com o app estável.
- **FR-006**: O sistema DEVE aceitar input de controle físico (Xbox/Bluetooth) e de toque para o jogo de SNES, coexistindo, e DEVE preservar o progresso salvo (SRAM) entre sessões, por jogo.
- **FR-007**: O sistema DEVE rodar o *Super Mario World 2: Yoshi's Island* (USA) de forma jogável, incluindo as cenas que usam o coprocessador **Super FX 2 (GSU-2)**, sem artefatos que impeçam o jogo.
- **FR-008**: O sistema DEVE validar que a ROM fornecida corresponde ao jogo curado esperado (ex.: por identidade/hash do arquivo); uma ROM ausente ou que não corresponde DEVE ser informada sem travar.
- **FR-009**: O núcleo emulador adotado DEVE ter **licença compatível com GPL-3.0**; núcleos sob licença não-comercial (ex.: Snes9x) ou de uso restrito (ex.: snesrecomp/PolyForm Noncommercial) NÃO DEVEM ser incorporados ao app.
- **FR-010**: O sistema NÃO DEVE incluir, distribuir ou exigir ROMs, BIOS ou dados protegidos no repositório; apenas o usuário fornece as ROMs que possui.
- **FR-011**: A evolução da arquitetura multi-núcleo NÃO DEVE regredir o funcionamento atual do Zelda 3 (que permanece no núcleo dedicado, inalterado).
- **FR-012**: A arquitetura DEVE permitir, no futuro, adicionar **novos jogos curados** — de SNES e de outros sistemas emulados (ex.: NES, Mega Drive, Game Boy) — reaproveitando a mesma ponte, sem reescrever o launcher.

### Key Entities *(se a feature envolve dados)*

- **Núcleo (core)**: o motor embutido que executa jogos. Dois tipos: *dedicado* (Zelda 3) e *emulador de sistema* (SNES). Exposto ao host por uma interface comum (core-abi).
- **Jogo curado (entrada da lista)**: um item jogável definido por curadoria no app. Zelda 3 → núcleo dedicado + `zelda3_assets.dat`; Yoshi's Island → núcleo de SNES + ROM esperada. Atributos: título, núcleo associado, status, capa, tamanho, referência aos dados/ROM.
- **ROM**: o arquivo do jogo de SNES fornecido pelo usuário para um jogo curado; vive na área de documentos, fora do repositório; lido pelo núcleo em tempo de execução; validado contra a identidade esperada.
- **Save**: o progresso do jogo (SRAM), por jogo, persistido entre sessões.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A partir do app instalado e com a ROM presente, o usuário inicia o Yoshi's Island em até 2 toques desde a lista, e ele roda de forma jogável (vídeo e input respondendo, incluindo cenas com Super FX).
- **SC-002**: O app apresenta a lista curada (Zelda 3 e Yoshi's Island); ambos iniciam o jogo correto pelo seu núcleo; acrescentar um novo jogo curado não exige reescrever o launcher.
- **SC-003**: Com a ROM do Yoshi ausente ou não correspondente, 100% dos casos informam o estado (faltam dados / ROM incorreta) sem travar o app.
- **SC-004**: O progresso salvo (SRAM) é preservado em 100% dos ciclos fechar/reabrir testados, por jogo.
- **SC-005**: Após a evolução multi-núcleo, o Zelda 3 continua iniciando, jogável e encerrando normalmente (nenhuma regressão).
- **SC-006**: O núcleo de SNES incorporado é de licença compatível com GPL-3.0 (verificado e registrado).
- **SC-007**: O build iOS (com os dois núcleos) sai no CI e é instalável por sideload.

## Assumptions

- O usuário possui legalmente o jogo de SNES e fornece a ROM por conta própria (no caso do Yoshi's Island, extraída do próprio cartucho); nada disso vive no repositório.
- Existe um núcleo emulador de SNES de **licença compatível com GPL-3.0** e com suporte a **Super FX** adequado para embutir e portar para ARM/iOS (ex.: bsnes/bsnes-jg, Mesen2, bsnes2014 via libretro); a escolha final é confirmada no planejamento/pesquisa.
- A integração usa uma **ponte libretro ↔ core-abi** reaproveitável, pois a API frame-a-frame do libretro espelha o core-abi do DaveGames. (Reaproveitável para novos jogos/sistemas curados no futuro.)
- O Zelda 3 **permanece inalterado** no núcleo dedicado; esta entrega não o reescreve nem o emula.
- iOS é a plataforma de teste em device real; Android é fase posterior (mesma arquitetura), não é critério de aceite desta entrega.
- A base existente (SDD-002: host SwiftUI+Metal, core-abi, input, save, importação por Arquivos, capas) é reaproveitada; esta feature a estende, não a refaz.
- A recompilação estática (snesrecomp / pasta `yoshisisland-0.2.9-windows-x64`) fica **fora de escopo** por incompatibilidade de licença e esforço desproporcional; serve apenas como referência de que o jogo roda no PC.
