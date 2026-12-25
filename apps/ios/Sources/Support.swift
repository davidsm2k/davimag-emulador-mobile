import Foundation
import UIKit
import GameController

// Input combinado lido pelo Renderer durante o jogo (controle + toque).
var gInput = DmInputState()
var gPad = DmInputState()
var gTouch = DmInputState()
// true = estamos no menu (controle navega a interface); false = dentro do jogo.
var gMenuMode = true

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
  private var prev = DmInputState()
  private var bound = Set<ObjectIdentifier>()

  // Zera a deteccao de borda ao voltar do jogo para o menu.
  func resetEdges() { prev = DmInputState() }

  func start() {
    let nc = NotificationCenter.default
    nc.addObserver(self, selector: #selector(connected(_:)),
                   name: .GCControllerDidConnect, object: nil)
    nc.addObserver(self, selector: #selector(disconnected(_:)),
                   name: .GCControllerDidDisconnect, object: nil)
    // Re-escaneia quando o app fica ativo (pega controle ja conectado no launch).
    nc.addObserver(self, selector: #selector(appActive),
                   name: UIApplication.didBecomeActiveNotification, object: nil)
    GCController.startWirelessControllerDiscovery(completionHandler: {})
    rescan("start")
    // A enumeracao do GameController pode ser assincrona: re-escaneia com atrasos
    // para nao perder um controle que ja estava conectado antes do app abrir.
    for d in [0.4, 1.2, 3.0] {
      DispatchQueue.main.asyncAfter(deadline: .now() + d) { [weak self] in self?.rescan("delay\(d)") }
    }
  }

  @objc private func appActive() { rescan("active") }

  // Vincula qualquer controle conectado que ainda nao foi vinculado.
  func rescan(_ tag: String = "") {
    let list = GCController.controllers()
    dlog("controle: rescan(\(tag)) -> \(list.count) conectado(s)")
    list.forEach { bind($0) }
  }

  @objc private func connected(_ n: Notification) {
    dlog("controle: evento DidConnect")
    if let c = n.object as? GCController { bind(c) } else { rescan("connect") }
  }

  @objc private func disconnected(_ n: Notification) {
    dlog("controle: evento DidDisconnect")
    if let c = n.object as? GCController { bound.remove(ObjectIdentifier(c)) }
    gPad = DmInputState()
    recomputeInput()
  }

  private func bind(_ c: GCController) {
    let key = ObjectIdentifier(c)
    if bound.contains(key) { return }
    dlog("controle: bind vendor=\(c.vendorName ?? "?") extended=\(c.extendedGamepad != nil)")
    guard let gp = c.extendedGamepad else {
      dlog("controle: SEM extendedGamepad ainda (tentara de novo)")
      return   // nao marca como vinculado: um rescan futuro tenta de novo
    }
    bound.insert(key)
    gp.valueChangedHandler = { [weak self] pad, _ in
      guard let self = self else { return }
      if !self.gotInput { self.gotInput = true; dlog("controle: primeiro input recebido (menu=\(gMenuMode))") }

      var s = DmInputState()
      let lx = pad.leftThumbstick.xAxis.value
      let ly = pad.leftThumbstick.yAxis.value
      s.up    = (pad.dpad.up.isPressed    || ly >  0.5) ? 1 : 0
      s.down  = (pad.dpad.down.isPressed  || ly < -0.5) ? 1 : 0
      s.left  = (pad.dpad.left.isPressed  || lx < -0.5) ? 1 : 0
      s.right = (pad.dpad.right.isPressed || lx >  0.5) ? 1 : 0
      s.a = pad.buttonA.isPressed ? 1 : 0
      s.b = pad.buttonB.isPressed ? 1 : 0
      s.x = pad.buttonX.isPressed ? 1 : 0
      s.y = pad.buttonY.isPressed ? 1 : 0
      s.l = pad.leftShoulder.isPressed ? 1 : 0
      s.r = pad.rightShoulder.isPressed ? 1 : 0
      s.start  = pad.buttonMenu.isPressed ? 1 : 0
      s.select = (pad.buttonOptions?.isPressed ?? false) ? 1 : 0

      if gMenuMode {
        let p = self.prev
        let up = s.up == 1 && p.up == 0
        let down = s.down == 1 && p.down == 0
        let left = s.left == 1 && p.left == 0
        let right = s.right == 1 && p.right == 0
        let confirm = (s.a == 1 && p.a == 0) || (s.start == 1 && p.start == 0)
        let cancel = s.b == 1 && p.b == 0
        self.prev = s
        if up || down || left || right || confirm || cancel {
          dlog("controle(menu): u=\(up) d=\(down) l=\(left) r=\(right) ok=\(confirm) back=\(cancel)")
          DispatchQueue.main.async {
            MenuNav.shared.handle(up: up, down: down, left: left, right: right,
                                  confirm: confirm, cancel: cancel)
          }
        }
      } else {
        self.prev = s
        gPad = s
        recomputeInput()
      }
    }
  }
}
