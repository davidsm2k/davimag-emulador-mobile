# Feature Specification: DaveGames — Emulador/Gerenciador de Jogos Nativos (estilo console)

**Feature Branch**: `SDD-002-davegames-console-nativo`

**Project**: davimag-emulador-mobile (projeto único)

**Created**: 2026-12-24

**Status**: Draft

**Supersedes**: SDD-001-launcher-nativo-cores

**Input**: Demanda refinada na Etapa 0 (SDD Demanda Inicial). DaveGames: emulador/gerenciador mobile (iOS/Android) no estilo console que exibe e executa jogos convertidos em núcleos nativos, começando pelo zelda3. Steam/x86 fora de escopo; Madeira apenas como referência de UI.

## Visão Geral

DaveGames é um aplicativo mobile que centraliza, numa interface de **estilo console** (inspirada em Xbox, PlayStation e Steam), os jogos que o usuário converteu para o celular na forma de **núcleos nativos**. O primeiro (e único nesta entrega) núcleo é o **zelda3**. O usuário fornece apenas os **arquivos de dados** do jogo que ele possui (ex.: `zelda3_assets.dat`); o app lê esses dados e executa o jogo no núcleo nativo já embutido no app.

O modelo é o do RetroArch: os motores (núcleos) são compilados dentro do app; o usuário importa dados, nunca executáveis (exigência do iOS). Adicionar um jogo que ainda não tenha núcleo exige adicionar o núcleo ao app e recompilar — portanto, nesta entrega, a biblioteca lista o zelda3, e a arquitetura é desenhada para receber novos núcleos no futuro sem reescrever o launcher.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Abrir a biblioteca e jogar o Zelda (Priority: P1) 🎯 MVP

Ao abrir o DaveGames, o usuário vê uma biblioteca no estilo console com o zelda3 em destaque. Tocar no jogo o inicia em tela cheia (paisagem); ao terminar, o usuário volta à biblioteca.

**Why this priority**: É o coração do produto — sem exibir e executar um jogo pela biblioteca, não há produto. Entrega valor sozinha (jogar o Zelda a partir de uma interface própria).

**Independent Test**: Instalar o app com os dados do Zelda presentes, abrir, tocar no jogo, confirmar que ele roda e que dá para voltar à biblioteca.

**Acceptance Scenarios**:
1. **Given** o app instalado e os dados do Zelda presentes, **When** o usuário abre o app, **Then** vê a biblioteca estilo console com o zelda3 listado e com status "Pronto".
2. **Given** a biblioteca aberta, **When** o usuário toca no card do Zelda (ou em "Jogar"), **Then** o jogo inicia em tela cheia, em paisagem.
3. **Given** o jogo em execução, **When** o usuário aciona "Voltar/Sair", **Then** retorna à biblioteca com o app estável.

---

### User Story 2 - Jogar por controle físico e por toque (Priority: P2)

O usuário joga o Zelda usando um controle Xbox (Bluetooth) e/ou controles de toque na tela (D-pad + A/B/X/Y + Start/Select), que coexistem.

**Why this priority**: Sem input, o jogo não é jogável. O controle físico já existia na base; os controles de toque tornam o app utilizável sem acessório.

**Independent Test**: Com o jogo rodando, mover o personagem e acionar botões tanto pelo controle Xbox quanto pelos controles de toque.

**Acceptance Scenarios**:
1. **Given** um controle Xbox pareado, **When** o usuário usa o direcional e os botões, **Then** o jogo responde corretamente.
2. **Given** nenhum controle físico, **When** o usuário usa os controles de toque na tela, **Then** o jogo responde corretamente.
3. **Given** controle físico e toque disponíveis, **When** ambos são usados, **Then** não há conflito e o jogo responde aos dois.

---

### User Story 3 - Importar os dados do jogo e ver o status (Priority: P2)

O usuário coloca o arquivo de dados do jogo (ex.: `zelda3_assets.dat`) na área de documentos do app; a biblioteca reflete o status "Pronto" (dados presentes) ou "Faltam dados".

**Why this priority**: Sem os dados, o jogo não roda; o usuário precisa de um caminho claro para fornecê-los e de um retorno visual do estado.

**Independent Test**: Abrir o app sem os dados (status "Faltam dados"), fornecer o arquivo pela área de documentos, voltar ao app e ver o status virar "Pronto".

**Acceptance Scenarios**:
1. **Given** os dados ausentes, **When** o usuário abre a biblioteca, **Then** o jogo aparece com status "Faltam dados" e orientação de como fornecê-los.
2. **Given** o usuário colocou o arquivo de dados na área de documentos do app, **When** ele volta à biblioteca, **Then** o jogo passa a "Pronto" e pode ser iniciado.
3. **Given** dados "Faltam dados", **When** o usuário toca em Jogar, **Then** o app orienta a importar os dados em vez de travar.

---

### User Story 4 - Aparência e orientação (Priority: P3)

O usuário escolhe tema claro ou escuro (padrão escuro) e usa a interface tanto em retrato quanto em paisagem.

**Why this priority**: Conforto e identidade do produto; não bloqueia jogar, mas faz parte do layout aprovado.

**Independent Test**: Alternar tema em Configurações e girar o dispositivo, confirmando que a interface se adapta.

**Acceptance Scenarios**:
1. **Given** o app aberto pela primeira vez, **When** nada foi configurado, **Then** o tema é escuro por padrão.
2. **Given** o usuário em Configurações, **When** troca para tema claro, **Then** toda a interface adota o tema claro.
3. **Given** a biblioteca aberta, **When** o usuário gira o dispositivo, **Then** a interface se adapta entre retrato e paisagem (o jogo sempre em paisagem).

---

### User Story 5 - Distribuição no iPhone (Priority: P3)

O usuário consegue instalar o app no iPhone por sideload e sabe quando a instalação vai expirar.

**Why this priority**: Sem um caminho de instalação, nada chega ao aparelho; a validade de 7 dias precisa ser visível.

**Independent Test**: Gerar o app no CI, instalar por sideload e abrir no iPhone.

**Acceptance Scenarios**:
1. **Given** um build gerado no CI, **When** o usuário faz o sideload, **Then** o app instala e abre no iPhone.
2. **Given** o app instalado por conta Apple grátis, **When** o usuário consulta o app, **Then** há indicação de quando a assinatura expira.

### Edge Cases

- Arquivo de dados ausente, corrompido ou incompleto → o jogo não inicia e o app informa o problema sem travar.
- Controle físico desconecta durante o jogo → o jogo continua jogável pelos controles de toque.
- App fechado/aberto novamente → o progresso salvo (save) é preservado.
- Dispositivo girado durante o jogo → o jogo permanece em paisagem, legível.
- Nenhum jogo com dados prontos → a biblioteca ainda abre e orienta a importar.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O sistema DEVE abrir numa biblioteca estilo console que lista os jogos com núcleo disponível (nesta entrega, o zelda3), com capa, nome e status.
- **FR-002**: O sistema DEVE permitir iniciar um jogo a partir da biblioteca e executá-lo em tela cheia, em paisagem.
- **FR-003**: O usuário DEVE poder voltar da execução do jogo para a biblioteca, com o app estável.
- **FR-004**: O sistema DEVE executar o jogo em um núcleo nativo embutido no app, lendo os dados fornecidos pelo usuário (não executáveis).
- **FR-005**: O sistema DEVE aceitar input de controle físico (Xbox/Bluetooth) e de controles de toque na tela, coexistindo.
- **FR-006**: O usuário DEVE poder fornecer os arquivos de dados do jogo pela área de documentos do app.
- **FR-007**: O sistema DEVE indicar, por jogo, o status "Pronto" (dados presentes) ou "Faltam dados", e orientar quando faltarem.
- **FR-008**: O sistema DEVE preservar o progresso salvo (save) entre sessões.
- **FR-009**: O sistema DEVE oferecer tema claro e escuro, com escuro como padrão.
- **FR-010**: O sistema DEVE suportar a interface em retrato e em paisagem (jogo sempre em paisagem).
- **FR-011**: O sistema DEVE ser instalável no iPhone por sideload e indicar a expiração da assinatura.
- **FR-012**: O sistema NÃO DEVE incluir, distribuir ou exigir ROMs, executáveis ou dados protegidos no repositório; apenas o usuário fornece os dados dos jogos que possui.
- **FR-013**: A arquitetura DEVE permitir adicionar novos núcleos no futuro sem reescrever o launcher.

### Key Entities *(se a feature envolve dados)*

- **Jogo (entrada da biblioteca)**: representa um jogo listado; atributos: nome, núcleo associado, status (Pronto/Faltam dados), metadados (tamanho, capa), referência aos dados.
- **Núcleo (core)**: o motor nativo que executa um jogo (ex.: zelda3); embutido no app; expõe uma interface comum para ser hospedado pelo launcher.
- **Dados do jogo**: os arquivos fornecidos pelo usuário (ex.: `zelda3_assets.dat`) que o núcleo lê para rodar; vivem na área de documentos do app, fora do repositório.
- **Save**: o progresso do jogo, persistido entre sessões.
- **Preferências**: tema (claro/escuro), opções de controle.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A partir do app instalado e com os dados presentes, o usuário inicia o Zelda em até 2 toques desde a biblioteca.
- **SC-002**: O jogo roda de forma jogável (vídeo e input respondendo) por controle físico e por toque.
- **SC-003**: Com os dados ausentes, 100% dos casos mostram status "Faltam dados" e orientação, sem travar o app.
- **SC-004**: O progresso salvo é preservado em 100% dos ciclos fechar/reabrir testados.
- **SC-005**: O tema inicia escuro por padrão e a troca para claro afeta toda a interface.
- **SC-006**: O build iOS sai no CI e é instalável por sideload no iPhone do usuário.

## Assumptions

- O usuário possui legalmente os jogos e gera os arquivos de dados por conta própria (fora do app e do repositório).
- Nesta entrega há um único núcleo (zelda3); novos núcleos são trabalho futuro.
- iOS é a plataforma de teste em device real; Android é fase posterior (mesma arquitetura, sem device real por ora) e não é critério de aceite desta entrega.
- Builds iOS ocorrem no CI (sem Mac local); distribuição por sideload com validade de 7 dias (conta Apple grátis).
- O visual segue o protótipo DaveGames já aprovado (estilo console, tema claro/escuro, retrato/paisagem).
- O Madeira é referência de UI/UX e de arquitetura de launcher; seu motor x86 (Wine/FEX/DXMT) e Steam estão fora de escopo.
- A base já existente (M0/M1 e o host core-abi) é reaproveitada, não refeita.
