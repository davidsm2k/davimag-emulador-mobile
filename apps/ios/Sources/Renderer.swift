import MetalKit

final class Renderer: NSObject, MTKViewDelegate {
  private var device: MTLDevice!
  private var queue: MTLCommandQueue!
  private var pipeline: MTLRenderPipelineState!
  private var texture: MTLTexture!
  private var coreW = 256
  private var coreH = 224
  private var pitch = 256 * 4
  private var buffer: UnsafeMutableRawPointer!
  private var started = false

  func setup(view: MTKView) {
    device = view.device
    queue = device.makeCommandQueue()
    let docs = CoreSetup.documentsDir()
    let r = docs.withCString { dm_core_init($0) }
    if r == 0 {
      var d = DmFramebufferDesc()
      dm_core_framebuffer_desc(&d)
      coreW = Int(d.width); coreH = Int(d.height)
      started = true
    }
    pitch = coreW * 4
    buffer = malloc(pitch * coreH)
    memset(buffer, 0, pitch * coreH)
    let td = MTLTextureDescriptor.texture2DDescriptor(
      pixelFormat: .bgra8Unorm, width: coreW, height: coreH, mipmapped: false)
    td.usage = [.shaderRead]
    texture = device.makeTexture(descriptor: td)
    let lib = device.makeDefaultLibrary()
    let desc = MTLRenderPipelineDescriptor()
    desc.vertexFunction = lib?.makeFunction(name: "v_main")
    desc.fragmentFunction = lib?.makeFunction(name: "f_main")
    desc.colorAttachments[0].pixelFormat = view.colorPixelFormat
    pipeline = try? device.makeRenderPipelineState(descriptor: desc)
  }

  func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

  func draw(in view: MTKView) {
    guard let rpd = view.currentRenderPassDescriptor,
          let drawable = view.currentDrawable,
          let pipeline = pipeline else { return }
    if started {
      var inp = gInput
      dm_core_set_input(&inp)
      _ = dm_core_run_frame(buffer, Int32(pitch), nil, nil)
      texture.replace(region: MTLRegionMake2D(0, 0, coreW, coreH),
                      mipmapLevel: 0, withBytes: buffer, bytesPerRow: pitch)
    }
    let dw = Double(view.drawableSize.width)
    let dh = Double(view.drawableSize.height)
    let ar = Double(coreW) / Double(coreH)
    let dar = dw / dh
    var sx = 1.0, sy = 1.0
    if dar > ar { sx = ar / dar } else { sy = dar / ar }
    let verts: [Float] = [
      Float(-sx), Float( sy), 0, 0,
      Float(-sx), Float(-sy), 0, 1,
      Float( sx), Float( sy), 1, 0,
      Float( sx), Float(-sy), 1, 1,
    ]
    rpd.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1)
    guard let cb = queue.makeCommandBuffer(),
          let enc = cb.makeRenderCommandEncoder(descriptor: rpd) else { return }
    enc.setRenderPipelineState(pipeline)
    verts.withUnsafeBytes { enc.setVertexBytes($0.baseAddress!, length: $0.count, index: 0) }
    enc.setFragmentTexture(texture, index: 0)
    enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
    enc.endEncoding()
    cb.present(drawable)
    cb.commit()
  }
}
