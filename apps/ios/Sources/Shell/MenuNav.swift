import SwiftUI

// Navegacao espacial 2D da interface por controle (estilo Switch/Steam):
// - `rail`: coluna vertical a esquerda (Inicio/Jogos/girar/config).
// - `rows`: linhas de conteudo a direita (hero, carrosseis, grade).
// Direcoes andam pela geometria: Direita entra no conteudo, Esquerda volta ao
// rail, Cima/Baixo trocam de linha mantendo a coluna, Esq/Dir dentro da linha.
final class MenuNav: ObservableObject {
  static let shared = MenuNav()
  @Published var focus: String = ""
  @Published var activateTick: Int = 0
  @Published var backTick: Int = 0
  // Qual tela "possui" o foco do controle no momento ("home" ou "settings").
  // Evita que uma tela reaja a eventos destinados a outra.
  @Published var scope: String = "home"

  private var rail: [String] = []
  private var rows: [[String]] = []
  private var lastContent: String = ""   // lembra onde estava no conteudo

  func configure(rail: [String], rows: [[String]]) {
    self.rail = rail
    self.rows = rows
    let content = rows.flatMap { $0 }
    let all = rail + content
    if focus.isEmpty || !all.contains(focus) {
      focus = rail.first ?? content.first ?? ""
    }
    if content.contains(focus) { lastContent = focus }
    else if !content.contains(lastContent) { lastContent = content.first ?? "" }
  }

  func isFocused(_ k: String) -> Bool { focus == k }

  private func posInRows(_ k: String) -> (Int, Int)? {
    for (r, row) in rows.enumerated() { if let c = row.firstIndex(of: k) { return (r, c) } }
    return nil
  }

  private func move(up: Bool, down: Bool, left: Bool, right: Bool) {
    if let i = rail.firstIndex(of: focus) {
      // --- foco no rail (coluna esquerda) ---
      if up { if i > 0 { focus = rail[i - 1] } }
      else if down { if i < rail.count - 1 { focus = rail[i + 1] } }
      else if right {
        let content = rows.flatMap { $0 }
        focus = content.contains(lastContent) ? lastContent : (content.first ?? focus)
      }
      // esquerda no rail: permanece
    } else if let (r, c) = posInRows(focus) {
      // --- foco no conteudo (grade) ---
      if left {
        if c > 0 { focus = rows[r][c - 1] }
        else if !rail.isEmpty { focus = rail[min(r, rail.count - 1)] }   // sai pro rail
      } else if right {
        if c < rows[r].count - 1 { focus = rows[r][c + 1] }
      } else if up {
        if r > 0 { let nr = rows[r - 1]; focus = nr[min(c, nr.count - 1)] }
      } else if down {
        if r < rows.count - 1 { let nr = rows[r + 1]; focus = nr[min(c, nr.count - 1)] }
      }
      if posInRows(focus) != nil { lastContent = focus }
    } else {
      focus = rail.first ?? rows.first?.first ?? ""
    }
  }

  func handle(up: Bool, down: Bool, left: Bool, right: Bool, confirm: Bool, cancel: Bool) {
    if up || down || left || right { move(up: up, down: down, left: left, right: right) }
    if confirm { activateTick &+= 1 }
    if cancel { backTick &+= 1 }
  }
}
