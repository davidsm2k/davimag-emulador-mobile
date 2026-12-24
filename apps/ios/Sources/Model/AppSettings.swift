import SwiftUI

// Preferencias do app (persistidas em UserDefaults). Padrao: tema escuro.
final class AppSettings: ObservableObject {
  @Published var isDark: Bool {
    didSet { UserDefaults.standard.set(isDark, forKey: Keys.isDark) }
  }
  @Published var touchControls: Bool {
    didSet { UserDefaults.standard.set(touchControls, forKey: Keys.touch) }
  }
  private enum Keys { static let isDark = "davegames.isDark"; static let touch = "davegames.touch" }

  init() {
    let d = UserDefaults.standard
    isDark = d.object(forKey: Keys.isDark) == nil ? true : d.bool(forKey: Keys.isDark)
    touchControls = d.object(forKey: Keys.touch) == nil ? true : d.bool(forKey: Keys.touch)
  }
}
