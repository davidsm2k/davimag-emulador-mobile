import SwiftUI

// Tela cheia do jogo: framebuffer do nucleo (via GameView/Metal) forcando
// PAISAGEM, com controles de toque opcionais. Input fisico (Xbox) tambem
// funciona pelo InputController.
struct GameHostView: View {
  @EnvironmentObject var settings: AppSettings
  let coreId: String
  let dataDir: String
  var exit: () -> Void

  var body: some View {
    ZStack {
      Color.black.ignoresSafeArea()
      GameView(dataDir: dataDir).ignoresSafeArea()

      if settings.touchControls {
        TouchControls().ignoresSafeArea()
      }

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
    .onAppear {
      gTouch = DmInputState(); gPad = DmInputState(); recomputeInput()
      OrientationGate.game()
    }
    .onDisappear {
      gTouch = DmInputState(); recomputeInput()
      OrientationGate.menu(landscape: settings.menuLandscape)
    }
  }
}
