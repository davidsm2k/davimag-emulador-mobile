import Foundation
import GameController

var gInput = DmInputState()

enum CoreSetup {
  static func documentsDir() -> String {
    return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].path
  }
  static func prepare() {
    let docs = documentsDir()
    if let src = Bundle.main.path(forResource: "zelda3", ofType: "ini") {
      let dst = (docs as NSString).appendingPathComponent("zelda3.ini")
      if !FileManager.default.fileExists(atPath: dst) {
        try? FileManager.default.copyItem(atPath: src, toPath: dst)
      }
    }
    let saves = (docs as NSString).appendingPathComponent("saves")
    try? FileManager.default.createDirectory(atPath: saves, withIntermediateDirectories: true)
    InputController.shared.start()
  }
}

final class InputController {
  static let shared = InputController()
  func start() {
    NotificationCenter.default.addObserver(self, selector: #selector(connected(_:)),
                                           name: .GCControllerDidConnect, object: nil)
    GCController.controllers().forEach { bind($0) }
  }
  @objc private func connected(_ n: Notification) {
    if let c = n.object as? GCController { bind(c) }
  }
  private func bind(_ c: GCController) {
    guard let gp = c.extendedGamepad else { return }
    gp.valueChangedHandler = { pad, _ in
      var s = DmInputState()
      s.up = pad.dpad.up.isPressed ? 1 : 0
      s.down = pad.dpad.down.isPressed ? 1 : 0
      s.left = pad.dpad.left.isPressed ? 1 : 0
      s.right = pad.dpad.right.isPressed ? 1 : 0
      s.a = pad.buttonA.isPressed ? 1 : 0
      s.b = pad.buttonB.isPressed ? 1 : 0
      s.x = pad.buttonX.isPressed ? 1 : 0
      s.y = pad.buttonY.isPressed ? 1 : 0
      s.l = pad.leftShoulder.isPressed ? 1 : 0
      s.r = pad.rightShoulder.isPressed ? 1 : 0
      s.start = pad.buttonMenu.isPressed ? 1 : 0
      s.select = (pad.buttonOptions?.isPressed ?? false) ? 1 : 0
      gInput = s
    }
  }
}
