import SwiftUI
import MetalKit

struct GameView: UIViewRepresentable {
  func makeCoordinator() -> Renderer { Renderer() }
  func makeUIView(context: Context) -> MTKView {
    let v = MTKView()
    v.device = MTLCreateSystemDefaultDevice()
    v.colorPixelFormat = .bgra8Unorm
    v.preferredFramesPerSecond = 60
    v.delegate = context.coordinator
    context.coordinator.setup(view: v)
    return v
  }
  func updateUIView(_ uiView: MTKView, context: Context) {}
}
