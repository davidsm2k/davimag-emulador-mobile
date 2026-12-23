import MetalKit

final class Renderer: NSObject, MTKViewDelegate {
  private var device: MTLDevice!
  private var queue: MTLCommandQueue?
  private var pipeline: MTLRenderPipelineState?
  private var texture: MTLTexture?
  private var vbuf: MTLBuffer?
  private var coreW = 256
  private var coreH = 224
  private var pitch = 256 * 4
  private var buffer: UnsafeMutableRawPointer?
  private var started = false
  private var ready = false

  func setup(view: MTKView) {
    dlog("setup: inicio")
    guard let dev = view.device ?? MTLCreateSystemDefaultDevice() else {
      dlog("setup: SEM MTLDevice"); return
    }
    device = dev
    view.device = dev
    guard let q = device.makeCommandQueue() else { dlog("setup: sem commandQueue"); return }
    queue = q

    let docs = CoreSetup.documentsDir()
    let r = docs.withCString { dm_core_init($0) }
    dlog("setup: dm_core_init => \(r)")
    if r == 0 {
      var d = DmFramebufferDesc()
      dm_core_framebuffer_desc(&d)
      coreW = Int(d.width); coreH = Int(d.height)
      started = true
    }
    if coreW <= 0 { coreW = 256 }
    if coreH <= 0 { coreH = 224 }
    pitch = coreW * 4
    dlog("setup: core \(coreW)x\(coreH) started=\(started)")

    // buffer de pixels do core, com folga de seguranca
    let bytes = pitch * (coreH + 8)
    buffer = malloc(bytes)
    if let b = buffer { memset(b, 0, bytes) } else { dlog("setup: malloc falhou") }

    // textura (ARGB8888 LE == bgra8Unorm)
    let td = MTLTextureDescriptor.texture2DDescriptor(
      pixelFormat: .bgra8Unorm, width: coreW, height: coreH, mipmapped: false)
    td.usage = [.shaderRead]
    td.storageMode = .shared
    texture = device.makeTexture(descriptor: td)
    if texture == nil { dlog("setup: makeTexture nil") }

    // quad em buffer persistente (x, y, u, v) — posicoes recalculadas por quadro
    let verts: [Float] = [-1, 1, 0, 0,  -1, -1, 0, 1,  1, 1, 1, 0,  1, -1, 1, 1]
    vbuf = device.makeBuffer(length: MemoryLayout<Float>.stride * verts.count,
                             options: .storageModeShared)
    if let v = vbuf { memcpy(v.contents(), verts, MemoryLayout<Float>.stride * verts.count) }
    else { dlog("setup: makeBuffer nil") }

    // pipeline
    guard let lib = device.makeDefaultLibrary() else { dlog("setup: makeDefaultLibrary nil"); return }
    guard let vf = lib.makeFunction(name: "v_main"),
          let ff = lib.makeFunction(name: "f_main") else {
      dlog("setup: funcoes de shader ausentes"); return
    }
    let desc = MTLRenderPipelineDescriptor()
    desc.vertexFunction = vf
    desc.fragmentFunction = ff
    desc.colorAttachments[0].pixelFormat = view.colorPixelFormat
    do { pipeline = try device.makeRenderPipelineState(descriptor: desc) }
    catch { dlog("setup: pipeline erro \(error)"); return }

    ready = (pipeline != nil && texture != nil && vbuf != nil && buffer != nil)
    dlog("setup: ready=\(ready)")
  }

  func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

  func draw(in view: MTKView) {
    guard let rpd = view.currentRenderPassDescriptor,
          let drawable = view.currentDrawable,
          let cb = queue?.makeCommandBuffer() else { return }
    rpd.colorAttachments[0].loadAction = .clear

    // Core/Metal nao prontos: limpa para azul-escuro (app vivo) e sai sem desenhar.
    guard ready, let pipeline = pipeline, let texture = texture, let vbuf = vbuf else {
      rpd.colorAttachments[0].clearColor = MTLClearColorMake(0.05, 0.08, 0.20, 1)
      cb.makeRenderCommandEncoder(descriptor: rpd)?.endEncoding()
      cb.present(drawable); cb.commit(); return
    }
    rpd.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1)

    if started, let buffer = buffer {
      var inp = gInput
      dm_core_set_input(&inp)
      _ = dm_core_run_frame(buffer, Int32(pitch), nil, nil)
      texture.replace(region: MTLRegionMake2D(0, 0, coreW, coreH),
                      mipmapLevel: 0, withBytes: buffer, bytesPerRow: pitch)
    }

    let dw = Double(view.drawableSize.width), dh = Double(view.drawableSize.height)
    guard dw > 0, dh > 0 else { cb.commit(); return }
    let ar = Double(coreW) / Double(coreH), dar = dw / dh
    var sx = 1.0, sy = 1.0
    if dar > ar { sx = ar / dar } else { sy = dar / ar }
    let verts: [Float] = [
      Float(-sx), Float( sy), 0, 0,
      Float(-sx), Float(-sy), 0, 1,
      Float( sx), Float( sy), 1, 0,
      Float( sx), Float(-sy), 1, 1,
    ]
    memcpy(vbuf.contents(), verts, MemoryLayout<Float>.stride * verts.count)

    guard let enc = cb.makeRenderCommandEncoder(descriptor: rpd) else { cb.commit(); return }
    enc.setRenderPipelineState(pipeline)
    enc.setVertexBuffer(vbuf, offset: 0, index: 0)
    enc.setFragmentTexture(texture, index: 0)
    enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
    enc.endEncoding()
    cb.present(drawable)
    cb.commit()
  }
}
