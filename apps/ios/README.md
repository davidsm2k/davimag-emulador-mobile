# apps/ios — host SwiftUI (DAVIMAG)

App nativo iOS dono do ciclo de vida. Hospeda a execução do core via core-abi:
biblioteca → tela de jogo (MTKView + CADisplayLink desenhando o framebuffer do core)
→ voltar. Overlay de toque e aviso de expiração de assinatura entram aqui.
Reaproveita o que foi validado em `native/ios/` (chdir Documents, orientação paisagem).
