import MetalKit

final class Renderer: NSObject, MTKViewDelegate {
  var dataDir: String = ""
  // Nucleo selecionado (core-abi multi-nucleo). Default zelda3 p/ compatibilidade.
  var coreId: String = "zelda3"
  // Conteudo/ROM p/ nucleos emuladores (DM_CORE_CAP_CONTENT); nil p/ dedicados.
  var contentPath: String? = nil

  private var core: UnsafePointer<DmCore>?
  private var device: MTLDevice!
  private var queue: MTLCommandQueue?
  private var pipeline: MTLRenderPipelineState?
  private var texture: MTLTexture?
  private var vbuf: MTLBuffer?
  private var coreW = 256     // resolução corrente (pode mudar em runtime no SNES)
  private var coreH = 224
  private var maxW = 512      // teto p/ dimensionar textura/buffer (hi-res do SNES)
  private var maxH = 480
  private var pitch = 512 * 4
  private var buffer: UnsafeMutableRawPointer?
  private var started = false
  private var ready = false
  private var logged = false
  private var frames = 0                                   // medição de fps (T025)
  private var fpsT0: CFAbsoluteTime = CFAbsoluteTimeGetCurrent()

  func setup(view: MTKView) {
    dlog("setup: inicio (core=\(coreId))")
    guard let dev = view.device ?? MTLCreateSystemDefaultDevice() else { dlog("setup: SEM MTLDevice"); return }
    device = dev; view.device = dev
    guard let q = device.makeCommandQueue() else { dlog("setup: sem commandQueue"); return }
    queue = q

    guard let c = dm_core_get(coreId) else { dlog("setup: nucleo '\(coreId)' nao encontrado no registro"); return }
    core = c

    let docs = dataDir.isEmpty ? CoreSetup.documentsDir() : dataDir
    let load = c.pointee.load!
    let r: Int32
    if let content = contentPath {
      r = docs.withCString { d in content.withCString { p in load(d, p) } }
    } else {
      r = docs.withCString { d in load(d, nil) }
    }
    dlog("setup: \(coreId).load => \(r)")
    if r == 0 {
      var d = DmFramebufferDesc(); c.pointee.framebuffer_desc!(&d)
      coreW = Int(d.width); coreH = Int(d.height); started = true
    }
    if coreW <= 0 { coreW = 256 }
    if coreH <= 0 { coreH = 224 }
    // Dimensiona textura/buffer pelo MÁXIMO possível (SNES hi-res 512x480; widescreen do
    // zelda3) e, a cada quadro, envia só a região da resolução corrente.
    maxW = max(coreW, 512); maxH = max(coreH, 480)
    pitch = maxW * 4
    // Taxa de áudio do núcleo (vtable; NULL => 44100). SNES ~32040; o AVAudioEngine reamostra.
    let audioRate = c.pointee.audio_rate.map { $0() } ?? 44100.0
    dlog("setup: core \(coreW)x\(coreH) (máx \(maxW)x\(maxH)) started=\(started) audio=\(Int(audioRate))Hz")

    let bytes = pitch * (maxH + 8)
    buffer = malloc(bytes)
    if let b = buffer { memset(b, 0, bytes) } else { dlog("setup: malloc falhou") }

    let td = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: maxW, height: maxH, mipmapped: false)
    td.usage = [.shaderRead]; td.storageMode = .shared
    texture = device.makeTexture(descriptor: td)
    if texture == nil { dlog("setup: makeTexture nil") }

    let verts: [Float] = [-1, 1, 0, 0,  -1, -1, 0, 1,  1, 1, 1, 0,  1, -1, 1, 1]
    vbuf = device.makeBuffer(length: MemoryLayout<Float>.stride * verts.count, options: .storageModeShared)
    if let v = vbuf { memcpy(v.contents(), verts, MemoryLayout<Float>.stride * verts.count) } else { dlog("setup: makeBuffer nil") }

    guard let lib = device.makeDefaultLibrary() else { dlog("setup: makeDefaultLibrary nil"); return }
    guard let vf = lib.makeFunction(name: "v_main"), let ff = lib.makeFunction(name: "f_main") else { dlog("setup: funcoes de shader ausentes"); return }
    let desc = MTLRenderPipelineDescriptor()
    desc.vertexFunction = vf; desc.fragmentFunction = ff
    desc.colorAttachments[0].pixelFormat = view.colorPixelFormat
    do { pipeline = try device.makeRenderPipelineState(descriptor: desc) } catch { dlog("setup: pipeline erro \(error)"); return }

    ready = (pipeline != nil && texture != nil && vbuf != nil && buffer != nil)
    dlog("setup: ready=\(ready)")
    if ready { AudioOut.shared.start(sampleRate: audioRate) }
  }

  func teardown() {
    AudioOut.shared.stop()
    if started, let c = core { c.pointee.unload!(); started = false; dlog("teardown: core encerrado") }
    if let b = buffer { free(b); buffer = nil }
  }

  func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

  func draw(in view: MTKView) {
    guard let rpd = view.currentRenderPassDescriptor, let drawable = view.currentDrawable,
          let cb = queue?.makeCommandBuffer() else { return }
    rpd.colorAttachments[0].loadAction = .clear

    // Medição de fps (T025): loga a taxa real ~a cada 2s em davimag.log.
    frames += 1
    let fnow = CFAbsoluteTimeGetCurrent()
    if fnow - fpsT0 >= 2.0 {
      dlog(String(format: "fps: %.1f (%dx%d)", Double(frames) / (fnow - fpsT0), coreW, coreH))
      frames = 0; fpsT0 = fnow
    }

    guard ready, let pipeline = pipeline, let texture = texture, let vbuf = vbuf else {
      rpd.colorAttachments[0].clearColor = MTLClearColorMake(0.05, 0.08, 0.20, 1)
      cb.makeRenderCommandEncoder(descriptor: rpd)?.endEncoding()
      cb.present(drawable); cb.commit(); return
    }
    rpd.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1)

    if started, let c = core, let buffer = buffer {
      var inp = gInput
      c.pointee.set_input!(&inp)
      _ = c.pointee.run_frame!(buffer, Int32(pitch), davimagAudioSink, nil)
      // Resolução corrente (o SNES pode trocar em runtime); limita ao máximo alocado.
      var d = DmFramebufferDesc(); c.pointee.framebuffer_desc!(&d)
      var w = Int(d.width), h = Int(d.height)
      if w <= 0 { w = coreW }; if h <= 0 { h = coreH }
      if w > maxW { w = maxW }; if h > maxH { h = maxH }
      coreW = w; coreH = h
      texture.replace(region: MTLRegionMake2D(0, 0, w, h), mipmapLevel: 0, withBytes: buffer, bytesPerRow: pitch)
      // O conteúdo ocupa só a sub-região (w×h) da textura (maxW×maxH). Ajusta as
      // coords de textura do quad p/ amostrar exatamente essa sub-região (senão o
      // jogo aparece pequeno no canto, amostrando a textura inteira).
      let u = Float(w) / Float(maxW), v = Float(h) / Float(maxH)
      let tv: [Float] = [-1, 1, 0, 0,  -1, -1, 0, v,  1, 1, u, 0,  1, -1, u, v]
      memcpy(vbuf.contents(), tv, MemoryLayout<Float>.stride * tv.count)
    }

    let dw = Double(view.drawableSize.width), dh = Double(view.drawableSize.height)
    if !logged { logged = true; dlog("draw: drawable \(Int(dw))x\(Int(dh)) bounds \(Int(view.bounds.width))x\(Int(view.bounds.height))") }
    guard dw > 0, dh > 0 else { cb.commit(); return }

    let ar = Double(coreW) / Double(coreH)
    var vw = dw, vh = dw / ar
    if vh > dh { vh = dh; vw = dh * ar }
    let vx = (dw - vw) / 2, vy = (dh - vh) / 2

    guard let enc = cb.makeRenderCommandEncoder(descriptor: rpd) else { cb.commit(); return }
    enc.setViewport(MTLViewport(originX: vx, originY: vy, width: vw, height: vh, znear: 0, zfar: 1))
    enc.setRenderPipelineState(pipeline)
    enc.setVertexBuffer(vbuf, offset: 0, index: 0)
    enc.setFragmentTexture(texture, index: 0)
    enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
    enc.endEncoding()
    cb.present(drawable); cb.commit()
  }
}
