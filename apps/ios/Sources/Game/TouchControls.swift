import SwiftUI

// Overlay de controles de toque. Escreve em gTouch e recalcula o input combinado.
// Layout em um unico VStack (ombros em cima; d-pad / start-select / acoes embaixo)
// para evitar camadas de frame infinito sobrepostas, que atrapalhavam o toque
// em tudo que nao fosse o d-pad.
struct TouchControls: View {
  var body: some View {
    GeometryReader { geo in
      let big = min(66, geo.size.height * 0.17)
      VStack(spacing: 0) {
        HStack {
          PadButton(label: "L", diameter: big * 0.85, tint: .gray) { set(\.l, "L", $0) }
          Spacer()
          PadButton(label: "R", diameter: big * 0.85, tint: .gray) { set(\.r, "R", $0) }
        }
        Spacer()
        HStack(alignment: .bottom) {
          dpad(big)
          Spacer()
          HStack(spacing: 16) {
            PillButton(label: "SELECT") { set(\.select, "Select", $0) }
            PillButton(label: "START") { set(\.start, "Start", $0) }
          }
          Spacer()
          faceButtons(big)
        }
      }
      .padding(.horizontal, 30)
      .padding(.top, 48)
      .padding(.bottom, 28)
    }
    .allowsHitTesting(true)
  }

  private func set(_ key: WritableKeyPath<DmInputState, UInt8>, _ name: String, _ pressed: Bool) {
    gTouch[keyPath: key] = pressed ? 1 : 0
    recomputeInput()
    if pressed { dlog("toque: \(name)") }
  }

  private func dpad(_ d: CGFloat) -> some View {
    VStack(spacing: 3) {
      PadButton(label: "▲", diameter: d, tint: .white) { set(\.up, "Cima", $0) }
      HStack(spacing: d * 0.6) {
        PadButton(label: "◀", diameter: d, tint: .white) { set(\.left, "Esq", $0) }
        PadButton(label: "▶", diameter: d, tint: .white) { set(\.right, "Dir", $0) }
      }
      PadButton(label: "▼", diameter: d, tint: .white) { set(\.down, "Baixo", $0) }
    }
  }

  // Diamante SNES: X em cima, Y esquerda, A direita, B embaixo.
  private func faceButtons(_ d: CGFloat) -> some View {
    VStack(spacing: 3) {
      PadButton(label: "X", diameter: d, tint: .blue) { set(\.x, "X", $0) }
      HStack(spacing: d * 0.6) {
        PadButton(label: "Y", diameter: d, tint: .green) { set(\.y, "Y", $0) }
        PadButton(label: "A", diameter: d, tint: .red) { set(\.a, "A", $0) }
      }
      PadButton(label: "B", diameter: d, tint: .yellow) { set(\.b, "B", $0) }
    }
  }
}

private struct PadButton: View {
  let label: String
  let diameter: CGFloat
  let tint: Color
  let onPress: (Bool) -> Void
  @State private var down = false
  var body: some View {
    Text(label)
      .font(.system(size: diameter * 0.38, weight: .heavy)).foregroundColor(.white)
      .frame(width: diameter, height: diameter)
      .background(Circle().fill(tint.opacity(down ? 0.75 : 0.30)))
      .overlay(Circle().stroke(Color.white.opacity(0.45), lineWidth: 1.5))
      .contentShape(Circle())
      .gesture(DragGesture(minimumDistance: 0)
        .onChanged { _ in if !down { down = true; onPress(true) } }
        .onEnded { _ in down = false; onPress(false) })
  }
}

private struct PillButton: View {
  let label: String
  let onPress: (Bool) -> Void
  @State private var down = false
  var body: some View {
    Text(label)
      .font(.system(size: 11, weight: .bold)).foregroundColor(.white)
      .padding(.horizontal, 16).padding(.vertical, 9)
      .background(Capsule().fill(Color.white.opacity(down ? 0.5 : 0.22)))
      .overlay(Capsule().stroke(Color.white.opacity(0.4), lineWidth: 1))
      .contentShape(Capsule())
      .gesture(DragGesture(minimumDistance: 0)
        .onChanged { _ in if !down { down = true; onPress(true) } }
        .onEnded { _ in down = false; onPress(false) })
  }
}
