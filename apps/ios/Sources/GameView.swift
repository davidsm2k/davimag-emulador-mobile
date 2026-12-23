import SwiftUI
import MetalKit

struct GameView: UIViewRepresentable {
  func makeCoordinator() -> Renderer { Renderer() }
  func makeUIView(context: Context) -> MTKView {
    let v = MTKView(frame: .zero, device: MTLCreateSystemDefaultDevice())
    v.colorPixelFormat = .bgra8Unorm
    v.preferredFramesPerSecond = 60
    v.autoResizeDrawable = true          // drawableSize acompanha o bounds
    v.framebufferOnly = true
    v.isOpaque = true
    v.contentScaleFactor = UIScreen.main.scale  // pixels fisicos
    v.delegate = context.coordinator
    context.coordinator.setup(view: v)
    return v
  }
  func updateUIView(_ uiView: MTKView, context: Context) {}
}
