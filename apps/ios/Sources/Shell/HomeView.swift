import SwiftUI

struct HomeView: View {
  @Environment(\.colorScheme) var cs
  @EnvironmentObject var library: LibraryModel
  var open: (String) -> Void
  var play: (String) -> Void
  var openSettings: () -> Void

  var body: some View {
    let p = Palette.current(cs)
    ZStack {
      AmbientBackground()
      ScrollView {
        VStack(alignment: .leading, spacing: 0) {
          header(p)
          if let hero = library.games.first {
            HeroBanner(game: hero, play: { play(hero.id) }, details: { open(hero.id) })
              .padding(.horizontal, 16).padding(.top, 6)
          }
          sectionTitle("Continuar jogando", p)
          carousel(p)
          sectionTitle("Meus jogos", p)
          carousel(p)
          Spacer(minLength: 30)
        }
      }
    }
  }

  private func header(_ p: Palette) -> some View {
    HStack {
      HStack(spacing: 9) {
        RoundedRectangle(cornerRadius: 7)
          .fill(LinearGradient(colors: [p.accent, p.accent2], startPoint: .topLeading, endPoint: .bottomTrailing))
          .frame(width: 26, height: 26)
          .overlay(Image(systemName: "play.fill").font(.system(size: 11)).foregroundColor(.white))
        Text("DaveGames").font(.system(size: 17, weight: .black)).foregroundColor(p.txt)
      }
      Spacer()
      Button(action: openSettings) {
        Image(systemName: "gearshape.fill").font(.system(size: 16)).foregroundColor(p.txt2)
          .frame(width: 38, height: 38).background(p.glass).clipShape(Circle())
      }
    }.padding(.horizontal, 18).padding(.top, 14).padding(.bottom, 2)
  }

  private func sectionTitle(_ t: String, _ p: Palette) -> some View {
    Text(t).font(.system(size: 15, weight: .bold)).foregroundColor(p.txt)
      .padding(.horizontal, 18).padding(.top, 22).padding(.bottom, 8)
  }

  private func carousel(_ p: Palette) -> some View {
    ScrollView(.horizontal, showsIndicators: false) {
      LazyHStack(spacing: 13) {
        ForEach(Array(library.games.enumerated()), id: \.element.id) { idx, g in
          GameTile(game: g, focused: idx == 0, tap: { open(g.id) })
        }
      }.padding(.horizontal, 18).padding(.vertical, 6)
    }
  }
}
