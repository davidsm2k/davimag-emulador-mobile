# core-abi

Contrato C entre o host nativo (iOS SwiftUI / Android Compose) e um core de jogo.
Ver `core.h` e `docs/specs/SDD-001-launcher-nativo-cores/contracts/core-abi.md`.

Princípio: o host é dono de janela, loop (ex.: CADisplayLink/Choreographer),
áudio e input; o core só avança um quadro e produz pixels/áudio.
