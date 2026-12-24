import SwiftUI

// Preferencias do app (persistidas em UserDefaults). Padrao: tema escuro,
// menu em retrato (o usuario alterna com o botao de girar).
final class AppSettings: ObservableObject {
  @Published var isDark: Bool {
    didSet { UserDefaults.standard.set(isDark, forKey: Keys.isDark) }
  }
  @Published var touchControls: Bool {
    didSet { UserDefaults.standard.set(touchControls, forKey: Keys.touch) }
  }
  @Published var menuLandscape: Bool {
    didSet { UserDefaults.standard.set(menuLandscape, forKey: Keys.landscape) }
  }
  private enum Keys {
    static let isDark = "davegames.isDark"
    static let touch = "davegames.touch"
    static let landscape = "davegames.menuLandscape"
  }

  init() {
    let d = UserDefaults.standard
    isDark = d.object(forKey: Keys.isDark) == nil ? true : d.bool(forKey: Keys.isDark)
    touchControls = d.object(forKey: Keys.touch) == nil ? true : d.bool(forKey: Keys.touch)
    menuLandscape = d.bool(forKey: Keys.landscape)   // padrao: retrato
  }
}
