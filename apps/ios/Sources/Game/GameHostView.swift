import SwiftUI

// Tela cheia do jogo: framebuffer do nucleo (via GameView/Metal) em PAISAGEM,
// com controles de toque opcionais. O controle fisico passa a alimentar o jogo
// (gMenuMode=false). Ao sair, volta a navegar o menu.
struct GameHostView: View {
  @EnvironmentObject var settings: AppSettings
  let coreId: String
  let dataDir: String
  var contentPath: String? = nil
  var exit: () -> Void

  var body: some View {
    ZStack {
      Color.black.ignoresSafeArea()
      GameView(dataDir: dataDir, coreId: coreId, contentPath: contentPath).ignoresSafeArea()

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
      gMenuMode = false
      OrientationGate.game(menuMode: settings.orientationMode)
    }
    .onDisappear {
      gTouch = DmInputState(); gPad = DmInputState(); recomputeInput()
      gMenuMode = true
      InputController.shared.resetEdges()
      OrientationGate.apply(mode: settings.orientationMode)
    }
  }
}
