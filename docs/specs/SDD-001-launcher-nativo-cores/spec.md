> **STATUS: SUPERSEDED por SDD-002-davegames-console-nativo (2026-12-24).** Mantida como histórico; não usar para implementação.

# Feature Specification: Launcher nativo com cores de jogos (DAVIMAG)

**Feature Branch**: `SDD-001-launcher-nativo-cores`

**Project**: davimag-emulador-mobile

**Created**: 2026-12-23

**Status**: Draft

**Input**: Transformar o protótipo validado (zelda3 nativo no iPhone) no app DAVIMAG real: um launcher nativo (por plataforma) que lista os jogos e hospeda a execução de cores nativos, com controles de toque, em iOS e Android. Escopo M3 (launcher + integração) + M4 (controles de toque) + M5 (polimento de distribuição iOS). Modelo de UX de referência: Madeira (app nativo). Reaproveita a base já validada (M0 pipeline de build; M1 zelda3 rodando nativo).

## User Scenarios & Testing

### User Story 1 - Jogar um jogo que já tenho (Priority: P1)

O usuário abre o app, vê sua biblioteca de jogos, toca no Zelda 3 e joga em tela cheia; ao terminar, volta para a biblioteca.

**Why this priority**: É o coração do produto — colocar na tela o jogo que o usuário possui, no celular.

**Independent Test**: Com o core e os dados presentes, abrir → tocar → jogar → voltar, sem depender dos controles de toque nem do fluxo de importação.

**Acceptance Scenarios**:

1. **Given** o app instalado e o zelda3 disponível na biblioteca, **When** o usuário toca no zelda3, **Then** o jogo inicia em tela cheia (paisagem).
2. **Given** o jogo em execução, **When** o usuário aciona "voltar", **Then** retorna à biblioteca com o app estável.
3. **Given** um controle Bluetooth pareado, **When** o usuário joga, **Then** o controle comanda o jogo.

---

### User Story 2 - Jogar sem controle físico (Priority: P1)

O usuário sem controle Bluetooth joga usando controles de toque na tela (direcional + botões).

**Why this priority**: A maioria vai jogar só com o celular; sem isso o app é inutilizável sem acessório.

**Independent Test**: Jogar uma sessão completa usando apenas toques na tela.

**Acceptance Scenarios**:

1. **Given** o jogo em execução sem controle físico, **When** o usuário usa os controles na tela, **Then** o personagem responde (direções, A/B, Start/Select).
2. **Given** um controle Bluetooth conectado, **When** o usuário prefere o físico, **Then** toque e controle coexistem.

---

### User Story 3 - Trazer os dados do meu jogo (Priority: P2)

O usuário fornece ao app o arquivo de dados do jogo que ele possui (extraído da sua cópia original), para o jogo poder rodar.

**Why this priority**: Por legalidade e tamanho, os dados não acompanham o app; o usuário traz os seus.

**Independent Test**: Importar o arquivo e ver o jogo sair de "faltam dados" para jogável.

**Acceptance Scenarios**:

1. **Given** o jogo sem os dados, **When** o usuário coloca o arquivo de dados na área do app, **Then** o jogo passa a iniciar normalmente.
2. **Given** dados ausentes, **When** o usuário tenta jogar, **Then** o app explica claramente que faltam os dados e como fornecê-los.

---

### User Story 4 - Instalar e manter no iPhone (Priority: P3)

Como o app não está na App Store, o usuário instala por sideload; o app avisa quando a instalação está perto de expirar.

**Why this priority**: No iPhone, com conta grátis, a instalação expira em 7 dias; o usuário precisa saber antes de o app parar de abrir.

**Acceptance Scenarios**:

1. **Given** o app instalado por conta grátis, **When** faltam poucos dias para expirar, **Then** o app mostra um aviso com os dias restantes.

### Edge Cases

- Arquivo de dados inválido/corrompido → mensagem clara, sem travar.
- App aberto sem nenhum jogo com dados → biblioteca mostra o estado "faltam dados".
- Interrupção durante o jogo (ligação, troca de app) → retomar sem crash.
- Rotação do aparelho → jogo acompanha entre as duas paisagens.

## Requirements

### Functional Requirements

- **FR-001**: O app DEVE exibir uma biblioteca listando os jogos disponíveis, indicando o status de cada um (pronto para jogar / faltam dados).
- **FR-002**: O usuário DEVE poder iniciar um jogo a partir da biblioteca com um toque.
- **FR-003**: O jogo DEVE rodar em tela cheia, em paisagem, acompanhando a orientação do aparelho.
- **FR-004**: O usuário DEVE poder voltar do jogo para a biblioteca sem reiniciar o app.
- **FR-005**: O app DEVE oferecer controles de toque na tela (direcional, A/B/X/Y, Start/Select) suficientes para jogar o zelda3 por completo.
- **FR-006**: Controles de toque e controle Bluetooth DEVEM funcionar, com o físico tendo precedência quando conectado.
- **FR-007**: O usuário DEVE poder fornecer ao app o arquivo de dados do jogo; o app DEVE localizá-lo e usá-lo para rodar o jogo.
- **FR-008**: O app NÃO DEVE conter dados de jogo derivados de obra protegida — nem no repositório, nem no pacote distribuído.
- **FR-009**: Quando faltarem os dados, o app DEVE informar claramente e orientar como fornecê-los.
- **FR-010**: O app DEVE funcionar em iOS e Android.
- **FR-011**: No iOS, o app DEVE ser instalável por sideload e DEVE avisar sobre a expiração da assinatura, mostrando os dias restantes.
- **FR-012**: A arquitetura DEVE permitir adicionar novos jogos (cores) no futuro sem reescrever o launcher.
- **FR-013**: O processo de build DEVE produzir os instaladores de iOS e Android de forma automatizada.

### Key Entities

- **Jogo (core)**: um título jogável (ex.: Zelda 3); tem nome, status e o motor que o executa.
- **Dados do jogo**: o arquivo que o usuário fornece (ex.: zelda3_assets.dat), necessário para o jogo rodar; vive na área do app, nunca no repositório.
- **Biblioteca**: a coleção de jogos apresentada ao usuário.
- **Saves**: o progresso do jogo, gravado na área do app.

## Success Criteria

### Measurable Outcomes

- **SC-001**: A partir da biblioteca, o usuário inicia o jogo e vê a tela de título em poucos segundos.
- **SC-002**: É possível completar uma sessão de jogo usando apenas os controles de toque, sem acessório.
- **SC-003**: Fornecer os dados e pôr o jogo para rodar leva poucos passos, sem ferramentas externas além de transferir o arquivo para o aparelho.
- **SC-004**: Voltar do jogo para a biblioteca e abrir outro jogo funciona sem fechar o app.
- **SC-005**: No iOS, o usuário é avisado da expiração antes de o app parar de abrir.

## Assumptions

- O usuário possui legalmente os jogos cujos dados fornece; o app não distribui jogos nem seus dados.
- Esta entrega cobre apenas o zelda3 como jogo; a arquitetura de cores deve acomodar novos jogos depois.
- Decisão arquitetural desta feature (detalhada no /sdd-plan): a interface é nativa por plataforma e hospeda a execução do jogo, substituindo a decisão anterior de usar Flutter (D1 em docs/DECISIONS.md). O shell Flutter atual (lib/) será aposentado.
- Builds de iOS acontecem em ambiente macOS automatizado (o usuário desenvolve no Windows, sem Mac) e o usuário testa em iPhone; Android fica sem teste em device real nesta entrega.
- A base validada (M0/M1) é reaproveitada: pipeline de build, core zelda3 e sua execução nativa.
- Projeto aberto sob GPL-3.0; o core zelda3 permanece sob sua licença MIT.
