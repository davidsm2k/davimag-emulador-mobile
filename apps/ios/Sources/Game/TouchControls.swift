import SwiftUI

// Overlay de controles de toque no estilo console. Escreve em gTouch e recalcula
// o input combinado. Coexiste com o controle fisico (gPad).
struct TouchControls: View {
  var body: some View {
    GeometryReader { geo in
      let big: CGFloat = min(68, geo.size.height * 0.16)
      ZStack {
        // Ombros L / R no topo
        HStack {
          PadButton(label: "L", diameter: big * 0.9, tint: .gray) { set(\.l, $0) }
          Spacer()
          PadButton(label: "R", diameter: big * 0.9, tint: .gray) { set(\.r, $0) }
        }
        .padding(.horizontal, 26)
        .frame(maxHeight: .infinity, alignment: .top)
        .padding(.top, 70)

        // D-pad (esquerda, embaixo) e botoes de acao (direita, embaixo)
        HStack(alignment: .bottom) {
          dpad(big)
          Spacer()
          faceButtons(big)
        }
        .padding(.horizontal, 24)
        .frame(maxHeight: .infinity, alignment: .bottom)
        .padding(.bottom, 24)

        // Start / Select no centro-baixo
        HStack(spacing: 22) {
          PillButton(label: "SELECT") { set(\.select, $0) }
          PillButton(label: "START") { set(\.start, $0) }
        }
        .frame(maxHeight: .infinity, alignment: .bottom)
        .padding(.bottom, 16)
      }
    }
    .allowsHitTesting(true)
  }

  private func set(_ key: WritableKeyPath<DmInputState, UInt8>, _ pressed: Bool) {
    gTouch[keyPath: key] = pressed ? 1 : 0
    recomputeInput()
  }

  private func dpad(_ d: CGFloat) -> some View {
    VStack(spacing: 3) {
      PadButton(label: "▲", diameter: d, tint: .white) { set(\.up, $0) }
      HStack(spacing: d * 0.6) {
        PadButton(label: "◀", diameter: d, tint: .white) { set(\.left, $0) }
        PadButton(label: "▶", diameter: d, tint: .white) { set(\.right, $0) }
      }
      PadButton(label: "▼", diameter: d, tint: .white) { set(\.down, $0) }
    }
  }

  // Diamante SNES: X em cima, Y esquerda, A direita, B embaixo
  private func faceButtons(_ d: CGFloat) -> some View {
    VStack(spacing: 3) {
      PadButton(label: "X", diameter: d, tint: .blue) { set(\.x, $0) }
      HStack(spacing: d * 0.6) {
        PadButton(label: "Y", diameter: d, tint: .green) { set(\.y, $0) }
        PadButton(label: "A", diameter: d, tint: .red) { set(\.a, $0) }
      }
      PadButton(label: "B", diameter: d, tint: .yellow) { set(\.b, $0) }
    }
  }
}

// Botao redondo com estado pressionado (press/release via DragGesture).
private struct PadButton: View {
  let label: String
  let diameter: CGFloat
  let tint: Color
  let onPress: (Bool) -> Void
  @State private var down = false

  var body: some View {
    Text(label)
      .font(.system(size: diameter * 0.38, weight: .heavy))
      .foregroundColor(.white)
      .frame(width: diameter, height: diameter)
      .background(Circle().fill(tint.opacity(down ? 0.75 : 0.30)))
      .overlay(Circle().stroke(Color.white.opacity(0.45), lineWidth: 1.5))
      .contentShape(Circle())
      .gesture(
        DragGesture(minimumDistance: 0)
          .onChanged { _ in if !down { down = true; onPress(true) } }
          .onEnded { _ in down = false; onPress(false) }
      )
  }
}

private struct PillButton: View {
  let label: String
  let onPress: (Bool) -> Void
  @State private var down = false

  var body: some View {
    Text(label)
      .font(.system(size: 11, weight: .bold))
      .foregroundColor(.white)
      .padding(.horizontal, 16).padding(.vertical, 9)
      .background(Capsule().fill(Color.white.opacity(down ? 0.5 : 0.22)))
      .overlay(Capsule().stroke(Color.white.opacity(0.4), lineWidth: 1))
      .contentShape(Capsule())
      .gesture(
        DragGesture(minimumDistance: 0)
          .onChanged { _ in if !down { down = true; onPress(true) } }
          .onEnded { _ in down = false; onPress(false) }
      )
  }
}
