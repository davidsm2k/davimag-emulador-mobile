import Foundation
import GameController

// Estado de input lido pelo Renderer a cada quadro. E a combinacao (OR) do
// controle fisico (gPad) com os controles de toque (gTouch), para os dois
// coexistirem como num console.
var gInput = DmInputState()
var gPad = DmInputState()
var gTouch = DmInputState()

func recomputeInput() {
  var s = DmInputState()
  s.up     = gPad.up     | gTouch.up
  s.down   = gPad.down   | gTouch.down
  s.left   = gPad.left   | gTouch.left
  s.right  = gPad.right  | gTouch.right
  s.a      = gPad.a      | gTouch.a
  s.b      = gPad.b      | gTouch.b
  s.x      = gPad.x      | gTouch.x
  s.y      = gPad.y      | gTouch.y
  s.l      = gPad.l      | gTouch.l
  s.r      = gPad.r      | gTouch.r
  s.start  = gPad.start  | gTouch.start
  s.select = gPad.select | gTouch.select
  gInput = s
}

func dlog(_ s: String) {
  print("[davimag] \(s)")
  NSLog("[davimag] %@", s)
}

enum CoreSetup {
  static func documentsDir() -> String {
    return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].path
  }

  static func startLogging() {
    let docs = documentsDir()
    let logPath = (docs as NSString).appendingPathComponent("davimag.log")
    logPath.withCString { _ = freopen($0, "w", stdout) }
    setvbuf(stdout, nil, _IOLBF, 0)
    dup2(fileno(stdout), fileno(stderr))
    setvbuf(stderr, nil, _IOLBF, 0)
    dlog("log iniciado em \(logPath)")
  }

  static func prepare() {
    startLogging()
    let docs = documentsDir()
    if let src = Bundle.main.path(forResource: "zelda3", ofType: "ini") {
      let dst = (docs as NSString).appendingPathComponent("zelda3.ini")
      if !FileManager.default.fileExists(atPath: dst) {
        try? FileManager.default.copyItem(atPath: src, toPath: dst)
      }
    }
    let saves = (docs as NSString).appendingPathComponent("saves")
    try? FileManager.default.createDirectory(atPath: saves, withIntermediateDirectories: true)
    let assets = (docs as NSString).appendingPathComponent("zelda3_assets.dat")
    dlog("prepare: assets presentes=\(FileManager.default.fileExists(atPath: assets))")
    InputController.shared.start()
  }
}

final class InputController {
  static let shared = InputController()
  private var gotInput = false

  func start() {
    let nc = NotificationCenter.default
    nc.addObserver(self, selector: #selector(connected(_:)),
                   name: .GCControllerDidConnect, object: nil)
    nc.addObserver(self, selector: #selector(disconnected(_:)),
                   name: .GCControllerDidDisconnect, object: nil)
    let existing = GCController.controllers()
    dlog("controle: \(existing.count) ja conectado(s) no start")
    existing.forEach { bind($0) }
    GCController.startWirelessControllerDiscovery(completionHandler: {})
  }

  @objc private func connected(_ n: Notification) {
    dlog("controle: evento DidConnect")
    if let c = n.object as? GCController { bind(c) }
  }

  @objc private func disconnected(_ n: Notification) {
    dlog("controle: evento DidDisconnect")
    gPad = DmInputState()
    recomputeInput()
  }

  private func bind(_ c: GCController) {
    dlog("controle: bind vendor=\(c.vendorName ?? "?") extended=\(c.extendedGamepad != nil)")
    guard let gp = c.extendedGamepad else {
      dlog("controle: SEM extendedGamepad (perfil nao suportado)")
      return
    }
    gp.valueChangedHandler = { [weak self] pad, _ in
      if self?.gotInput == false {
        self?.gotInput = true
        dlog("controle: primeiro input recebido")
      }
      var s = DmInputState()
      // D-pad + analogico esquerdo (como num console)
      let lx = pad.leftThumbstick.xAxis.value
      let ly = pad.leftThumbstick.yAxis.value
      s.up    = (pad.dpad.up.isPressed    || ly >  0.4) ? 1 : 0
      s.down  = (pad.dpad.down.isPressed  || ly < -0.4) ? 1 : 0
      s.left  = (pad.dpad.left.isPressed  || lx < -0.4) ? 1 : 0
      s.right = (pad.dpad.right.isPressed || lx >  0.4) ? 1 : 0
      s.a = pad.buttonA.isPressed ? 1 : 0
      s.b = pad.buttonB.isPressed ? 1 : 0
      s.x = pad.buttonX.isPressed ? 1 : 0
      s.y = pad.buttonY.isPressed ? 1 : 0
      s.l = pad.leftShoulder.isPressed ? 1 : 0
      s.r = pad.rightShoulder.isPressed ? 1 : 0
      s.start  = pad.buttonMenu.isPressed ? 1 : 0
      s.select = (pad.buttonOptions?.isPressed ?? false) ? 1 : 0
      gPad = s
      recomputeInput()
    }
  }
}
