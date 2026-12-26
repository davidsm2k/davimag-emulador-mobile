import AVFoundation

// Saida de audio do jogo. O core entrega amostras int16 intercaladas (stereo)
// a cada quadro via o sink; aqui guardamos num ring buffer e um AVAudioSourceNode
// drena em 44100 Hz. (O host nao tocava som porque passava sink nil ao core.)
final class AudioOut {
  static let shared = AudioOut()
  private let engine = AVAudioEngine()
  private var src: AVAudioSourceNode?
  private let rate = 44100.0
  private let cap = 44100 * 2 * 2          // ~2s stereo
  private var ring: [Int16]
  private var wi = 0, ri = 0
  private let lock = NSLock()
  private var running = false

  init() { ring = [Int16](repeating: 0, count: cap) }

  func start(sampleRate: Double = 44100) {
    lock.lock(); let on = running; lock.unlock()
    if on { return }
    // Formato do nó na taxa do núcleo (SNES ~32040; zelda3 44100); o AVAudioEngine
    // reamostra do nó para a saída do hardware. O ring buffer é dimensionado com folga.
    guard let fmt = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: sampleRate,
                                  channels: 2, interleaved: false) else { return }
    let node = AVAudioSourceNode(format: fmt) { [weak self] _, _, frameCount, abl -> OSStatus in
      guard let self = self else { return noErr }
      let bufs = UnsafeMutableAudioBufferListPointer(abl)
      let n = Int(frameCount)
      let L = bufs[0].mData?.assumingMemoryBound(to: Float.self)
      let R = (bufs.count > 1 ? bufs[1].mData : bufs[0].mData)?.assumingMemoryBound(to: Float.self)
      self.lock.lock()
      var r = self.ri; let w = self.wi
      for i in 0..<n {
        if r != w {
          L?[i] = Float(self.ring[r]) / 32768.0
          R?[i] = Float(self.ring[r + 1]) / 32768.0
          r = (r + 2) % self.cap
        } else { L?[i] = 0; R?[i] = 0 }
      }
      self.ri = r
      self.lock.unlock()
      return noErr
    }
    src = node
    engine.attach(node)
    engine.connect(node, to: engine.mainMixerNode, format: fmt)
    do {
      let sess = AVAudioSession.sharedInstance()
      try sess.setCategory(.playback, mode: .default, options: [])
      try sess.setActive(true)
      try engine.start()
      lock.lock(); running = true; lock.unlock()
      dlog("audio: engine iniciado (\(Int(sampleRate)) Hz stereo)")
    } catch {
      dlog("audio: falha ao iniciar \(error)")
    }
  }

  func stop() {
    lock.lock(); let on = running; running = false; ri = 0; wi = 0; lock.unlock()
    if !on { return }
    engine.stop()
    if let n = src { engine.detach(n); src = nil }
    try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    dlog("audio: engine parado")
  }

  // Empurra 1 quadro de audio (int16 intercalado L,R,L,R...). Thread do Metal.
  func push(_ s: UnsafePointer<Int16>, _ frames: Int) {
    lock.lock()
    var w = wi; let r = ri
    for i in 0..<frames {
      let n1 = (w + 1) % cap
      let n2 = (n1 + 1) % cap
      if n1 == r || n2 == r { break }   // sem espaco pro par -> descarta resto
      ring[w] = s[i * 2]
      ring[n1] = s[i * 2 + 1]
      w = n2
    }
    wi = w
    lock.unlock()
  }
}

// Sink C-compativel passado ao core; empurra o audio do quadro.
func davimagAudioSink(_ user: UnsafeMutableRawPointer?, _ samples: UnsafePointer<Int16>?, _ frames: Int32) {
  guard let s = samples else { return }
  AudioOut.shared.push(s, Int(frames))
}
