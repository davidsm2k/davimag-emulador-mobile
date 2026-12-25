import SwiftUI
import UIKit

// Overlay de controles de toque.
//
// CAUSA RAIZ do bug "so funciona com 2+ dedos": o SwiftUI DragGesture nao e
// confiavel para controles de jogo. Um toque unico parado nao "resolve" o
// gesture e o onChanged nao dispara ate chegar outro evento de toque (2o dedo).
//
// SOLUCAO DEFINITIVA: uma camada UIKit com multitouch real
// (isMultipleTouchEnabled + touchesBegan/Moved/Ended/Cancelled e hit-test por
// toque). Isso trata dedo unico imediatamente, varios botoes ao mesmo tempo
// (andar + atacar, diagonal com 2 dedos) e deslizar entre botoes. O hitTest
// deixa passar os toques fora dos botoes (ex.: botao Sair).
struct TouchControls: View {
  var body: some View {
    PadRepresentable()
  }
}

private struct PadRepresentable: UIViewRepresentable {
  func makeUIView(context: Context) -> PadUIView { PadUIView() }
  func updateUIView(_ uiView: PadUIView, context: Context) {}
}

final class PadUIView: UIView {
  enum Key: CaseIterable { case l, r, up, down, left, right, select, start, x, y, a, b }

  private final class KeyView: UIView {
    let key: Key
    let pill: Bool
    private let base: UIColor
    private let lbl = UILabel()
    var isDown = false { didSet { backgroundColor = base.withAlphaComponent(isDown ? 0.75 : 0.30) } }

    init(key: Key, label: String, tint: UIColor, pill: Bool) {
      self.key = key; self.base = tint; self.pill = pill
      super.init(frame: .zero)
      isUserInteractionEnabled = false   // o toque e tratado pelo pai (PadUIView)
      layer.borderColor = UIColor.white.withAlphaComponent(0.45).cgColor
      layer.borderWidth = 1.5
      backgroundColor = base.withAlphaComponent(0.30)
      lbl.text = label; lbl.textColor = .white; lbl.textAlignment = .center
      lbl.translatesAutoresizingMaskIntoConstraints = false
      addSubview(lbl)
      NSLayoutConstraint.activate([
        lbl.centerXAnchor.constraint(equalTo: centerXAnchor),
        lbl.centerYAnchor.constraint(equalTo: centerYAnchor),
      ])
    }
    required init?(coder: NSCoder) { fatalError() }
    override func layoutSubviews() {
      super.layoutSubviews()
      layer.cornerRadius = (pill ? bounds.height : bounds.width) / 2
      lbl.font = .systemFont(ofSize: pill ? 11 : bounds.width * 0.38, weight: pill ? .bold : .heavy)
    }
  }

  private var keys: [KeyView] = []
  private var current: Set<Key> = []

  override init(frame: CGRect) { super.init(frame: frame); setup() }
  required init?(coder: NSCoder) { super.init(coder: coder); setup() }

  private func setup() {
    backgroundColor = .clear
    isMultipleTouchEnabled = true
    let defs: [(Key, String, UIColor, Bool)] = [
      (.l, "L", .gray, false), (.r, "R", .gray, false),
      (.up, "▲", .white, false), (.down, "▼", .white, false),
      (.left, "◀", .white, false), (.right, "▶", .white, false),
      (.select, "SELECT", .white, true), (.start, "START", .white, true),
      (.x, "X", .systemBlue, false), (.y, "Y", .systemGreen, false),
      (.a, "A", .systemRed, false), (.b, "B", .systemYellow, false),
    ]
    for d in defs {
      let k = KeyView(key: d.0, label: d.1, tint: d.2, pill: d.3)
      addSubview(k); keys.append(k)
    }
  }

  private func view(_ k: Key) -> KeyView { keys.first { $0.key == k }! }

  override func layoutSubviews() {
    super.layoutSubviews()
    let W = bounds.width, H = bounds.height
    if W < 1 || H < 1 { return }
    let padH: CGFloat = 30, padTop: CGFloat = 48, padBot: CGFloat = 28
    let d = min(66, H * 0.17)
    func put(_ k: Key, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
      view(k).frame = CGRect(x: x, y: y, width: w, height: h)
    }
    // ombros no topo
    let sh = d * 0.85
    put(.l, padH, padTop, sh, sh)
    put(.r, W - padH - sh, padTop, sh, sh)
    // d-pad (cruz) na base esquerda
    let downY = H - padBot - d
    let rowY = downY - d - 3
    let upY = rowY - d - 3
    let x0 = padH
    put(.left, x0, rowY, d, d)
    put(.right, x0 + d + d * 0.6, rowY, d, d)
    let crossX = x0 + 0.8 * d
    put(.up, crossX, upY, d, d)
    put(.down, crossX, downY, d, d)
    // botoes de acao (diamante SNES) na base direita, espelhando o d-pad
    let aX = W - padH - d
    let yX = aX - d - d * 0.6
    put(.a, aX, rowY, d, d)
    put(.y, yX, rowY, d, d)
    let faceCrossX = yX + 0.8 * d
    put(.x, faceCrossX, upY, d, d)
    put(.b, faceCrossX, downY, d, d)
    // start/select no centro inferior
    let pw: CGFloat = 86, ph: CGFloat = 34, gap: CGFloat = 16
    let sx = (W - (pw * 2 + gap)) / 2
    let py = H - padBot - ph
    put(.select, sx, py, pw, ph)
    put(.start, sx + pw + gap, py, pw, ph)
  }

  // Qual botao esta sob o ponto (com leve folga para facilitar o toque).
  private func keyAt(_ p: CGPoint) -> Key? {
    for k in keys where k.frame.insetBy(dx: -4, dy: -4).contains(p) { return k.key }
    return nil
  }

  // So captura o toque se estiver sobre um botao; o resto passa direto
  // (deixa o botao Sair e outros elementos funcionarem).
  override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
    keyAt(point) != nil ? self : nil
  }

  // Recalcula o conjunto pressionado a partir de TODOS os toques ativos.
  private func apply(_ event: UIEvent?) {
    var now = Set<Key>()
    for t in event?.allTouches ?? [] {
      if t.phase == .ended || t.phase == .cancelled { continue }
      if let k = keyAt(t.location(in: self)) { now.insert(k) }
    }
    guard now != current else { return }
    for k in now.subtracting(current) { dlog("toque: \(name(k))") }
    current = now
    for k in keys { k.isDown = now.contains(k.key) }
    write(now)
  }

  private func write(_ s: Set<Key>) {
    gTouch.l = s.contains(.l) ? 1 : 0
    gTouch.r = s.contains(.r) ? 1 : 0
    gTouch.up = s.contains(.up) ? 1 : 0
    gTouch.down = s.contains(.down) ? 1 : 0
    gTouch.left = s.contains(.left) ? 1 : 0
    gTouch.right = s.contains(.right) ? 1 : 0
    gTouch.select = s.contains(.select) ? 1 : 0
    gTouch.start = s.contains(.start) ? 1 : 0
    gTouch.x = s.contains(.x) ? 1 : 0
    gTouch.y = s.contains(.y) ? 1 : 0
    gTouch.a = s.contains(.a) ? 1 : 0
    gTouch.b = s.contains(.b) ? 1 : 0
    recomputeInput()
  }

  private func name(_ k: Key) -> String {
    switch k {
    case .l: return "L"; case .r: return "R"
    case .up: return "Cima"; case .down: return "Baixo"
    case .left: return "Esq"; case .right: return "Dir"
    case .select: return "Select"; case .start: return "Start"
    case .x: return "X"; case .y: return "Y"; case .a: return "A"; case .b: return "B"
    }
  }

  override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { apply(event) }
  override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { apply(event) }
  override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { apply(event) }
  override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { apply(event) }
}
