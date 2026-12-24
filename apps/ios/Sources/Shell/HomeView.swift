import SwiftUI

struct HomeView: View {
  @Environment(\.colorScheme) var cs
  @EnvironmentObject var library: LibraryModel
  @EnvironmentObject var settings: AppSettings
  var open: (String) -> Void
  var play: (String) -> Void
  var openSettings: () -> Void

  var body: some View {
    let p = Palette.current(cs)
    GeometryReader { geo in
      let landscape = geo.size.width > geo.size.height
      ZStack {
        AmbientBackground()
        if landscape {
          HStack(spacing: 0) {
            rail(p)
            ScrollView { content(p).padding(.top, 10) }
          }
        } else {
          ScrollView {
            VStack(alignment: .leading, spacing: 0) {
              topBar(p)
              content(p)
            }
          }
        }
      }
    }
  }

  // Conteudo compartilhado (hero + carrosseis)
  private func content(_ p: Palette) -> some View {
    VStack(alignment: .leading, spacing: 0) {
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

  // Barra superior (retrato)
  private func topBar(_ p: Palette) -> some View {
    HStack(spacing: 10) {
      brand(p, compact: false)
      Spacer()
      rotateButton(p)
      gearButton(p)
    }.padding(.horizontal, 18).padding(.top, 14).padding(.bottom, 2)
  }

  // Rail lateral (paisagem)
  private func rail(_ p: Palette) -> some View {
    VStack(spacing: 16) {
      brand(p, compact: true)
      railItem("house.fill", "Início", active: true, p)
      railItem("square.grid.2x2.fill", "Jogos", active: false, p)
      Spacer()
      Button(action: toggleOrientation) { railIcon(orientationIcon, active: false, p) }
      Button(action: openSettings) { railIcon("gearshape.fill", active: false, p) }
    }
    .frame(width: 84)
    .padding(.vertical, 18)
    .background(LinearGradient(colors: [p.glass, .clear], startPoint: .top, endPoint: .bottom))
    .overlay(Rectangle().fill(p.stroke).frame(width: 1), alignment: .trailing)
  }

  private func brand(_ p: Palette, compact: Bool) -> some View {
    let logo = RoundedRectangle(cornerRadius: 8)
      .fill(LinearGradient(colors: [p.accent, p.accent2], startPoint: .topLeading, endPoint: .bottomTrailing))
      .frame(width: 26, height: 26)
      .overlay(Image(systemName: "play.fill").font(.system(size: 11)).foregroundColor(.white))
    return Group {
      if compact {
        VStack(spacing: 5) { logo; Text("DaveGames").font(.system(size: 8, weight: .heavy)).foregroundColor(p.txt2) }
      } else {
        HStack(spacing: 9) { logo; Text("DaveGames").font(.system(size: 17, weight: .black)).foregroundColor(p.txt) }
      }
    }
  }

  private func railItem(_ icon: String, _ label: String, active: Bool, _ p: Palette) -> some View {
    VStack(spacing: 3) {
      railIcon(icon, active: active, p)
      Text(label).font(.system(size: 8.5, weight: .bold)).foregroundColor(active ? p.txt : p.txt3)
    }
  }
  private func railIcon(_ icon: String, active: Bool, _ p: Palette) -> some View {
    Image(systemName: icon).font(.system(size: 18))
      .foregroundColor(active ? .white : p.txt3)
      .frame(width: 48, height: 40)
      .background(active ? AnyView(LinearGradient(colors: [p.accent, p.accent2], startPoint: .topLeading, endPoint: .bottomTrailing)) : AnyView(Color.clear))
      .clipShape(RoundedRectangle(cornerRadius: 12))
  }

  private func gearButton(_ p: Palette) -> some View {
    Button(action: openSettings) {
      Image(systemName: "gearshape.fill").font(.system(size: 16)).foregroundColor(p.txt2)
        .frame(width: 38, height: 38).background(p.glass).clipShape(Circle())
    }
  }

  // Botao de girar a interface (retrato <-> paisagem), manual.
  private var orientationIcon: String {
    settings.menuLandscape ? "rectangle.portrait.rotate" : "rectangle.landscape.rotate"
  }
  private func toggleOrientation() {
    settings.menuLandscape.toggle()
    OrientationGate.menu(landscape: settings.menuLandscape)
  }
  private func rotateButton(_ p: Palette) -> some View {
    Button(action: toggleOrientation) {
      Image(systemName: orientationIcon).font(.system(size: 15)).foregroundColor(p.txt2)
        .frame(width: 38, height: 38).background(p.glass).clipShape(Circle())
    }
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
