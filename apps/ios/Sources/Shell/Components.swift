import SwiftUI

func coverGradient(_ style: Int) -> LinearGradient {
  let pairs: [(Color, Color)] = [
    (Color(red:0.12,green:0.43,blue:0.92), Color(red:0.04,green:0.16,blue:0.37)),
    (Color(red:0.48,green:0.36,blue:1.0),  Color(red:0.16,green:0.10,blue:0.37)),
    (Color(red:0.09,green:0.63,blue:0.42), Color(red:0.02,green:0.21,blue:0.12)),
    (Color(red:0.88,green:0.48,blue:0.16), Color(red:0.37,green:0.18,blue:0.02)),
    (Color(red:0.76,green:0.23,blue:0.39), Color(red:0.24,green:0.04,blue:0.12)),
  ]
  let i = max(1, min(pairs.count, style)) - 1
  return LinearGradient(colors: [pairs[i].0, pairs[i].1], startPoint: .topLeading, endPoint: .bottomTrailing)
}

struct AmbientBackground: View {
  @Environment(\.colorScheme) var cs
  var body: some View {
    let p = Palette.current(cs)
    let strong = cs == .dark
    ZStack {
      p.bg.ignoresSafeArea()
      RadialGradient(colors: [p.accent2.opacity(strong ? 0.28 : 0.15), .clear],
                     center: .init(x: 0.15, y: 0.04), startRadius: 4, endRadius: 420).ignoresSafeArea()
      RadialGradient(colors: [p.accent.opacity(strong ? 0.22 : 0.13), .clear],
                     center: .init(x: 0.95, y: 0.16), startRadius: 4, endRadius: 420).ignoresSafeArea()
    }
  }
}

struct GameCover: View {
  let game: GameEntry
  var body: some View {
    ZStack {
      if let img = game.cover {
        // capa custom: preenche e corta, sem titulo por cima (a arte fala por si)
        Image(uiImage: img).resizable().scaledToFill()
      } else {
        coverGradient(game.coverStyle)
        LinearGradient(colors: [Color.white.opacity(0.22), .clear], startPoint: .topLeading, endPoint: .center)
        Text(game.title).font(.system(size: 17, weight: .heavy)).foregroundColor(.white)
          .multilineTextAlignment(.center).shadow(color: .black.opacity(0.5), radius: 6, y: 2).padding(6)
      }
    }
    .clipped()
    .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
  }
}

struct GameTile: View {
  @Environment(\.colorScheme) var cs
  let game: GameEntry
  var focused: Bool = false
  var tap: () -> Void
  var body: some View {
    let p = Palette.current(cs)
    Button(action: tap) {
      VStack(alignment: .leading, spacing: 8) {
        ZStack(alignment: .topLeading) {
          GameCover(game: game).frame(width: 118, height: 157)
          Text(game.ready ? "PRONTO" : "FALTAM DADOS")
            .font(.system(size: 9, weight: .heavy))
            .foregroundColor(game.ready ? Color(red:0.75,green:0.96,blue:0.71) : Color(red:1,green:0.9,blue:0.6))
            .padding(.horizontal, 6).padding(.vertical, 3)
            .background(Color.black.opacity(0.5)).clipShape(Capsule()).padding(7)
        }
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(p.stroke, lineWidth: 1))
        .shadow(color: .black.opacity(0.4), radius: 8, y: 6)
        .focusGlow(focused)
        VStack(alignment: .leading, spacing: 2) {
          Text(game.title).font(.system(size: 12.5, weight: .bold)).foregroundColor(p.txt).lineLimit(1)
          Text(game.ready ? "Nativo · \(game.sizeText)" : "Importar arquivos")
            .font(.system(size: 10.5)).foregroundColor(p.txt3).lineLimit(1)
        }.frame(width: 118, alignment: .leading)
      }
    }.buttonStyle(PlainButtonStyle())
  }
}

struct HeroBanner: View {
  @Environment(\.colorScheme) var cs
  let game: GameEntry
  var play: () -> Void
  var details: () -> Void
  var playFocused: Bool = false
  var detailsFocused: Bool = false
  var body: some View {
    let p = Palette.current(cs)
    ZStack(alignment: .bottomLeading) {
      Group {
        if let img = game.cover {
          Image(uiImage: img).resizable().scaledToFill()
        } else {
          coverGradient(game.coverStyle)
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .clipped()
      .overlay(LinearGradient(colors: [p.bg2, .clear], startPoint: .leading, endPoint: .trailing))
      .overlay(LinearGradient(colors: [p.bg2.opacity(0.92), .clear], startPoint: .bottom, endPoint: .center))
      VStack(alignment: .leading, spacing: 5) {
        Text("CONTINUAR JOGANDO").font(.system(size: 11, weight: .heavy)).foregroundColor(p.accent)
        Text(game.title).font(.system(size: 30, weight: .black)).foregroundColor(p.txt)
        Text(game.subtitle).font(.system(size: 13)).foregroundColor(p.txt2)
        HStack(spacing: 10) {
          Button(action: play) {
            Label("Jogar", systemImage: "play.fill").font(.system(size: 15, weight: .heavy))
              .padding(.horizontal, 20).padding(.vertical, 11)
              .background(Color.white).foregroundColor(.black).clipShape(RoundedRectangle(cornerRadius: 13))
          }.opacity(game.ready ? 1 : 0.45).disabled(!game.ready)
          .focusGlow(playFocused)
          Button(action: details) {
            Text("Detalhes").font(.system(size: 15, weight: .bold))
              .padding(.horizontal, 18).padding(.vertical, 11)
              .background(p.glass2).foregroundColor(p.txt)
              .overlay(RoundedRectangle(cornerRadius: 13).stroke(p.stroke2, lineWidth: 1))
              .clipShape(RoundedRectangle(cornerRadius: 13))
          }
          .focusGlow(detailsFocused)
        }.padding(.top, 10)
      }.padding(18)
    }
    .frame(height: 220)
    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    .overlay(RoundedRectangle(cornerRadius: 24).stroke(p.stroke2, lineWidth: 1))
  }
}
