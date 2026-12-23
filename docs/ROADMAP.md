# Roadmap — DAVIMAG

## Fase 1 — Core nativo (Zelda 3)
- [x] **M0 — Scaffold** (concluido): estrutura do repo, shell Flutter, CI, docs, licenca.
- [x] **M1 — Spike do core** (concluido): zelda3 compilando e rodando em ARM (Android primeiro). Maior risco do projeto.
- [ ] **M2 — Importar dados**: fluxo para fornecer `zelda3_assets.dat` (extraido no PC a partir da ROM do usuario).
- [ ] **M3 — Interface**: biblioteca, importacao, botao jogar (UI futurista).
- [ ] **M4 — Input**: controle Bluetooth + overlay de toque.
- [ ] **M5 — iOS**: build/sideload via SideStore; contador de expiracao da assinatura.

## Fase 2 — Jogos de PC/Steam (futuro)
- [ ] Integracao da pilha de traducao (Wine/FEX/Box64) estilo Madeira.
- [ ] Secao "Steam" na biblioteca.
- [ ] Ajustes por jogo (graficos, controle), dentro dos limites de DRM/anti-cheat.

## Formalizacao
Quando o M1 validar a viabilidade, formalizar no fluxo SDD (spec/plan/tasks).
