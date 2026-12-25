import SwiftUI

struct HomeView: View {
  @Environment(\.colorScheme) var cs
  @EnvironmentObject var library: LibraryModel
  @EnvironmentObject var settings: AppSettings
  @ObservedObject private var nav = MenuNav.shared
  var open: (String) -> Void
  var play: (String) -> Void
  var openSettings: () -> Void

  @State private var tab: Int = 0          // 0 = Inicio, 1 = Jogos
  @State private var isLand: Bool = false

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
              tabBar(p)
              content(p)
            }
          }
        }
      }
      .onAppear { isLand = landscape; configureNav() }
      .onChange(of: landscape) { v in isLand = v; configureNav() }
      .onChange(of: tab) { _ in configureNav() }
      .onChange(of: library.games.count) { _ in configureNav() }
      .onChange(of: nav.activateTick) { _ in activateFocus() }
      .onChange(of: nav.scope) { s in if s == "home" { configureNav() } }
    }
  }

  // MARK: navegacao por controle (layout espacial)

  private func configureNav() {
    var railKeys: [String] = []
    var rows: [[String]] = []
    let tiles0 = library.games.map { "c0.\($0.id)" }
    let tiles1 = library.games.map { "c1.\($0.id)" }
    let grid = library.games.map { "g.\($0.id)" }

    if isLand {
      railKeys = ["r.inicio", "r.jogos", "r.rotate", "r.settings"]
      if tab == 0 {
        if library.games.first != nil { rows.append(["h.play", "h.details"]) }
        if !tiles0.isEmpty { rows.append(tiles0) }
        if !tiles1.isEmpty { rows.append(tiles1) }
      } else {
        rows = chunk(grid, 4)
      }
    } else {
      rows.append(["r.rotate", "r.settings"])
      rows.append(["r.inicio", "r.jogos"])
      if tab == 0 {
        if library.games.first != nil { rows.append(["h.play", "h.details"]) }
        if !tiles0.isEmpty { rows.append(tiles0) }
        if !tiles1.isEmpty { rows.append(tiles1) }
      } else {
        rows += chunk(grid, 3)
      }
    }
    nav.configure(rail: railKeys, rows: rows)
  }

  private func chunk(_ a: [String], _ n: Int) -> [[String]] {
    guard n > 0, !a.isEmpty else { return [] }
    var out: [[String]] = []
    var i = 0
    while i < a.count { out.append(Array(a[i..<min(i + n, a.count)])); i += n }
    return out
  }

  private func activateFocus() {
    guard nav.scope == "home" else { return }
    let f = nav.focus
    switch f {
    case "r.inicio": tab = 0
    case "r.jogos": tab = 1
    case "r.rotate": cycleOrientation()
    case "r.settings": openSettings()
    case "h.play": if let g = library.games.first, g.ready { play(g.id) }
    case "h.details": if let g = library.games.first { open(g.id) }
    default:
      for pfx in ["c0.", "c1.", "g."] {
        if f.hasPrefix(pfx), let g = library.games.first(where: { "\(pfx)\($0.id)" == f }) {
          open(g.id); return
        }
      }
    }
  }

  private func cycleOrientation() {
    settings.orientationMode = (settings.orientationMode + 1) % 3
    OrientationGate.apply(mode: settings.orientationMode)
  }
  private var orientationIcon: String {
    settings.orientationMode == 0 ? "rectangle.landscape.rotate" : "rectangle.portrait.rotate"
  }

  // MARK: conteudo

  private func content(_ p: Palette) -> some View {
    Group {
      if tab == 0 { homeContent(p) } else { gamesGrid(p) }
    }
  }

  private func homeContent(_ p: Palette) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      if let hero = library.games.first {
        HeroBanner(game: hero, play: { play(hero.id) }, details: { open(hero.id) },
                   playFocused: nav.isFocused("h.play"), detailsFocused: nav.isFocused("h.details"))
          .padding(.horizontal, 16).padding(.top, 6)
      }
      sectionTitle("Continuar jogando", p)
      carousel(p, "c0.")
      sectionTitle("Meus jogos", p)
      carousel(p, "c1.")
      Spacer(minLength: 30)
    }
  }

  private func gamesGrid(_ p: Palette) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      sectionTitle("Jogos", p)
      LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: 14)], alignment: .leading, spacing: 16) {
        ForEach(library.games) { g in
          GameTile(game: g, focused: nav.isFocused("g.\(g.id)"), tap: { open(g.id) })
        }
      }.padding(.horizontal, 18)
      Spacer(minLength: 30)
    }
  }

  private func carousel(_ p: Palette, _ prefix: String) -> some View {
    ScrollView(.horizontal, showsIndicators: false) {
      LazyHStack(spacing: 13) {
        ForEach(library.games) { g in
          GameTile(game: g, focused: nav.isFocused("\(prefix)\(g.id)"), tap: { open(g.id) })
        }
      }.padding(.horizontal, 18).padding(.vertical, 6)
    }
  }

  // MARK: barras

  private func topBar(_ p: Palette) -> some View {
    HStack(spacing: 10) {
      brand(p, compact: false)
      Spacer()
      rotateButton(p)
      gearButton(p)
    }.padding(.horizontal, 18).padding(.top, 14).padding(.bottom, 2)
  }

  private func tabBar(_ p: Palette) -> some View {
    HStack(spacing: 10) {
      tabChip("Início", active: tab == 0, focused: nav.isFocused("r.inicio"), p) { tab = 0 }
      tabChip("Jogos", active: tab == 1, focused: nav.isFocused("r.jogos"), p) { tab = 1 }
      Spacer()
    }.padding(.horizontal, 18).padding(.top, 8)
  }
  private func tabChip(_ label: String, active: Bool, focused: Bool, _ p: Palette, _ act: @escaping () -> Void) -> some View {
    Button(action: act) {
      Text(label).font(.system(size: 13, weight: .bold))
        .foregroundColor(active ? .white : p.txt2)
        .padding(.horizontal, 16).padding(.vertical, 8)
        .background(active ? AnyView(LinearGradient(colors: [p.accent, p.accent2], startPoint: .leading, endPoint: .trailing)) : AnyView(p.glass))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(focused ? 1 : 0), lineWidth: 2))
    }.buttonStyle(PlainButtonStyle())
  }

  private func rail(_ p: Palette) -> some View {
    VStack(spacing: 16) {
      brand(p, compact: true)
      Button(action: { tab = 0 }) { railItem("house.fill", "Início", active: tab == 0, focused: nav.isFocused("r.inicio"), p) }.buttonStyle(PlainButtonStyle())
      Button(action: { tab = 1 }) { railItem("square.grid.2x2.fill", "Jogos", active: tab == 1, focused: nav.isFocused("r.jogos"), p) }.buttonStyle(PlainButtonStyle())
      Spacer()
      Button(action: cycleOrientation) { railIcon(orientationIcon, active: false, focused: nav.isFocused("r.rotate"), p) }.buttonStyle(PlainButtonStyle())
      Button(action: openSettings) { railIcon("gearshape.fill", active: false, focused: nav.isFocused("r.settings"), p) }.buttonStyle(PlainButtonStyle())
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

  private func railItem(_ icon: String, _ label: String, active: Bool, focused: Bool, _ p: Palette) -> some View {
    VStack(spacing: 3) {
      railIcon(icon, active: active, focused: focused, p)
      Text(label).font(.system(size: 8.5, weight: .bold)).foregroundColor(active ? p.txt : p.txt3)
    }
  }
  private func railIcon(_ icon: String, active: Bool, focused: Bool, _ p: Palette) -> some View {
    Image(systemName: icon).font(.system(size: 18))
      .foregroundColor(active ? .white : p.txt3)
      .frame(width: 48, height: 40)
      .background(active ? AnyView(LinearGradient(colors: [p.accent, p.accent2], startPoint: .topLeading, endPoint: .bottomTrailing)) : AnyView(Color.clear))
      .clipShape(RoundedRectangle(cornerRadius: 12))
      .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(focused ? 1 : 0), lineWidth: 2.5))
  }

  private func gearButton(_ p: Palette) -> some View {
    Button(action: openSettings) {
      Image(systemName: "gearshape.fill").font(.system(size: 16)).foregroundColor(p.txt2)
        .frame(width: 38, height: 38).background(p.glass).clipShape(Circle())
        .overlay(Circle().stroke(Color.white.opacity(nav.isFocused("r.settings") ? 1 : 0), lineWidth: 2))
    }.buttonStyle(PlainButtonStyle())
  }
  private func rotateButton(_ p: Palette) -> some View {
    Button(action: cycleOrientation) {
      Image(systemName: orientationIcon).font(.system(size: 15)).foregroundColor(p.txt2)
        .frame(width: 38, height: 38).background(p.glass).clipShape(Circle())
        .overlay(Circle().stroke(Color.white.opacity(nav.isFocused("r.rotate") ? 1 : 0), lineWidth: 2))
    }.buttonStyle(PlainButtonStyle())
  }

  private func sectionTitle(_ t: String, _ p: Palette) -> some View {
    Text(t).font(.system(size: 15, weight: .bold)).foregroundColor(p.txt)
      .padding(.horizontal, 18).padding(.top, 22).padding(.bottom, 8)
  }
}
