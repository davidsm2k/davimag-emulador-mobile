import SwiftUI

// Preferencias do app (UserDefaults). Padrao: tema escuro, retrato.
final class AppSettings: ObservableObject {
  @Published var isDark: Bool {
    didSet { UserDefaults.standard.set(isDark, forKey: Keys.isDark) }
  }
  @Published var touchControls: Bool {
    didSet { UserDefaults.standard.set(touchControls, forKey: Keys.touch) }
  }
  // 0=retrato, 1=paisagem direita, 2=paisagem esquerda
  @Published var orientationMode: Int {
    didSet { UserDefaults.standard.set(orientationMode, forKey: Keys.orient) }
  }
  private enum Keys {
    static let isDark = "davegames.isDark"
    static let touch = "davegames.touch"
    static let orient = "davegames.orientationMode"
  }

  init() {
    let d = UserDefaults.standard
    isDark = d.object(forKey: Keys.isDark) == nil ? true : d.bool(forKey: Keys.isDark)
    touchControls = d.object(forKey: Keys.touch) == nil ? true : d.bool(forKey: Keys.touch)
    orientationMode = d.integer(forKey: Keys.orient)   // padrao 0 = retrato
  }
}
