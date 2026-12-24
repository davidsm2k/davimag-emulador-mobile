import SwiftUI

// Tokens de cor do tema (claro/escuro), escolhidos pelo colorScheme efetivo.
struct Palette {
  let bg, bg2, glass, glass2, stroke, stroke2: Color
  let txt, txt2, txt3: Color
  let accent, accent2, ok, warn: Color

  static func current(_ scheme: ColorScheme) -> Palette {
    if scheme == .light {
      return Palette(
        bg: Color(red: 0.91, green: 0.925, blue: 0.95),
        bg2: Color(red: 0.957, green: 0.969, blue: 0.984),
        glass: Color.black.opacity(0.045),
        glass2: Color.black.opacity(0.08),
        stroke: Color.black.opacity(0.10),
        stroke2: Color.black.opacity(0.18),
        txt: Color(red: 0.075, green: 0.09, blue: 0.13),
        txt2: Color(red: 0.29, green: 0.31, blue: 0.40),
        txt3: Color(red: 0.54, green: 0.58, blue: 0.65),
        accent: Color(red: 0.11, green: 0.39, blue: 0.84),
        accent2: Color(red: 0.48, green: 0.36, blue: 1.0),
        ok: Color(red: 0.17, green: 0.63, blue: 0.30),
        warn: Color(red: 0.78, green: 0.58, blue: 0.0))
    }
    return Palette(
      bg: Color(red: 0.024, green: 0.027, blue: 0.043),
      bg2: Color(red: 0.039, green: 0.047, blue: 0.070),
      glass: Color.white.opacity(0.055),
      glass2: Color.white.opacity(0.10),
      stroke: Color.white.opacity(0.10),
      stroke2: Color.white.opacity(0.20),
      txt: Color(red: 0.93, green: 0.945, blue: 0.97),
      txt2: Color(red: 0.68, green: 0.71, blue: 0.78),
      txt3: Color(red: 0.44, green: 0.47, blue: 0.54),
      accent: Color(red: 0.24, green: 0.53, blue: 0.92),
      accent2: Color(red: 0.48, green: 0.36, blue: 1.0),
      ok: Color(red: 0.36, green: 0.76, blue: 0.30),
      warn: Color(red: 0.96, green: 0.76, blue: 0.16))
  }
}
