import SwiftUI

// Tela cheia do jogo: desenha o framebuffer do nucleo (via GameView/Metal)
// forcando PAISAGEM. Input fisico (Xbox) ja funciona pelo InputController.
// (Controles de toque = US2, proximo marco.)
struct GameHostView: View {
  let coreId: String
  let dataDir: String
  var exit: () -> Void

  var body: some View {
    ZStack {
      Color.black.ignoresSafeArea()
      GameView(dataDir: dataDir).ignoresSafeArea()
      VStack {
        HStack {
          Button(action: exit) {
            Label("Sair", systemImage: "chevron.left").font(.system(size: 13, weight: .bold))
              .padding(.horizontal, 13).padding(.vertical, 8)
              .background(Color.white.opacity(0.14)).foregroundColor(.white)
              .overlay(Capsule().stroke(Color.white.opacity(0.28), lineWidth: 1)).clipShape(Capsule())
          }
          Spacer()
        }.padding(.top, 14).padding(.leading, 14)
        Spacer()
      }
    }
    .statusBarHidden()
    .onAppear { OrientationGate.lockLandscape() }
    .onDisappear { OrientationGate.unlock() }
  }
}
