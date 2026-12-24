import SwiftUI

// Navegacao da interface por controle fisico (fora do jogo). Mantem um "foco"
// sobre uma lista ordenada de chaves; o InputController envia eventos de borda
// (apertar). A View observa `focus` para destacar e reage a `activateTick`/
// `backTick` para executar a acao com acesso correto ao proprio estado.
final class MenuNav: ObservableObject {
  static let shared = MenuNav()
  @Published var focus: String = ""
  @Published var activateTick: Int = 0
  @Published var backTick: Int = 0
  private var order: [String] = []

  func setOrder(_ keys: [String]) {
    order = keys
    if focus.isEmpty || !keys.contains(focus) { focus = keys.first ?? "" }
  }
  func isFocused(_ key: String) -> Bool { focus == key }

  func move(_ delta: Int) {
    guard !order.isEmpty else { return }
    let i = order.firstIndex(of: focus) ?? 0
    focus = order[((i + delta) % order.count + order.count) % order.count]
  }

  func handle(up: Bool, down: Bool, left: Bool, right: Bool, confirm: Bool, cancel: Bool) {
    if up || left { move(-1) } else if down || right { move(1) }
    if confirm { activateTick &+= 1 }
    if cancel { backTick &+= 1 }
  }
}
