import SwiftUI
import MetalKit

struct GameView: UIViewRepresentable {
  let dataDir: String
  var coreId: String = "zelda3"
  var contentPath: String? = nil

  func makeCoordinator() -> Renderer { Renderer() }

  func makeUIView(context: Context) -> MTKView {
    let v = MTKView(frame: .zero, device: MTLCreateSystemDefaultDevice())
    v.colorPixelFormat = .bgra8Unorm
    v.preferredFramesPerSecond = 60
    v.autoResizeDrawable = true
    v.framebufferOnly = true
    v.isOpaque = true
    v.contentScaleFactor = UIScreen.main.scale
    // A tela do jogo nao deve capturar toques: senao a MTKView (UIView) engole
    // todos os toques e o overlay de controles de toque (SwiftUI) nunca recebe.
    v.isUserInteractionEnabled = false
    v.delegate = context.coordinator
    context.coordinator.dataDir = dataDir
    context.coordinator.coreId = coreId
    context.coordinator.contentPath = contentPath
    context.coordinator.setup(view: v)
    return v
  }

  func updateUIView(_ uiView: MTKView, context: Context) {}

  static func dismantleUIView(_ uiView: MTKView, coordinator: Renderer) {
    uiView.isPaused = true
    uiView.delegate = nil
    coordinator.teardown()
  }
}
