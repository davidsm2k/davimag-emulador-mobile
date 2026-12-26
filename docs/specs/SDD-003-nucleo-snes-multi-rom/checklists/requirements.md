# Specification Quality Checklist: Núcleo SNES + jogo curado (Yoshi's Island)

**Purpose**: Validar completude e qualidade da especificação antes do planejamento
**Created**: 2026-12-26
**Feature**: ../spec.md

## Content Quality
- [x] Sem detalhes de implementação (linguagens, frameworks, APIs) no corpo dos requisitos
- [x] Focado no valor para o usuário e necessidades de negócio
- [x] Escrito para stakeholders não-técnicos
- [x] Todas as seções obrigatórias preenchidas

## Requirement Completeness
- [x] Sem marcadores [NEEDS CLARIFICATION] restantes
- [x] Requisitos são testáveis e não-ambíguos
- [x] Critérios de sucesso são mensuráveis
- [x] Todos os acceptance scenarios estão definidos
- [x] Edge cases identificados
- [x] Escopo claramente delimitado (inclui/exclui)
- [x] Dependências e suposições identificadas

## Feature Readiness
- [x] Todos os requisitos funcionais têm critérios de aceitação claros
- [x] User scenarios cobrem os fluxos primários (P1–P3)
- [x] Nenhum detalhe de implementação vaza para a especificação

## Notes
- Recompilação estática (snesrecomp) explicitamente **fora de escopo**: licença PolyForm Noncommercial incompatível com GPL-3.0 e esforço de porte desproporcional (ver research R0).
- Gate de licença (FR-009): o core de SNES incorporado precisa ser GPL-compatível; Snes9x (não-comercial) excluído.
- Gate de não-regressão (FR-011): o Zelda 3 deve continuar funcionando após a evolução multi-núcleo.
- Modelo confirmado com o usuário (2026-12-26): **lista curada** (Zelda 3 dedicado + Yoshi's Island no SNES), **não** navegador genérico de ROMs; "somente mais um jogo = Yoshi"; Zelda inalterado; o usuário fornece a ROM que possui; nada protegido no repositório.
- A escolha do core específico de SNES (bsnes/bsnes-jg, Mesen2, bsnes2014) fica para o início da Fase 1 do plano, com verificação de licença, Super FX e desempenho no iPhone.
