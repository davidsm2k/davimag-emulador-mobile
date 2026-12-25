import SwiftUI

extension View {
  // Destaque de foco do controle: a opcao "vem para frente" (escala) com um
  // brilho de fundo desfocado, em vez de uma borda dura. Minimalista/futurista.
  func focusGlow(_ on: Bool,
                 color: Color = Color(red: 0.42, green: 0.62, blue: 1.0),
                 radius: CGFloat = 16,
                 scale: CGFloat = 1.06) -> some View {
    self
      .scaleEffect(on ? scale : 1.0)
      .shadow(color: color.opacity(on ? 0.8 : 0), radius: on ? radius : 0)
      .shadow(color: color.opacity(on ? 0.45 : 0), radius: on ? radius * 2.2 : 0)
      .zIndex(on ? 1 : 0)
      .animation(.easeOut(duration: 0.16), value: on)
  }
}
