import SwiftUI

// O que é preciso para lançar um jogo: o núcleo e, p/ emuladores, a ROM.
struct PlaySpec: Identifiable { let id: String; let coreId: String; let contentPath: String? }

struct RootView: View {
  @EnvironmentObject var settings: AppSettings
  @EnvironmentObject var library: LibraryModel
  @ObservedObject private var nav = MenuNav.shared
  @State private var detailId: String? = nil
  @State private var playing: PlaySpec? = nil
  @State private var showSettings = false

  var body: some View {
    ZStack {
      HomeView(open: { detailId = $0 },
               play: { startPlay($0) },
               openSettings: { showSettings = true })

      if let id = detailId, let g = library.games.first(where: { $0.id == id }) {
        DetailView(game: g, play: { startPlay(id) }, close: { withAnimation { detailId = nil } })
          .transition(.move(edge: .trailing)).zIndex(1)
      }
    }
    .animation(.easeInOut(duration: 0.25), value: detailId)
    .fullScreenCover(item: $playing, onDismiss: { library.reload() }) { spec in
      GameHostView(coreId: spec.coreId, dataDir: library.dataDir,
                   contentPath: spec.contentPath, exit: { playing = nil })
        .environmentObject(settings)
    }
    .sheet(isPresented: $showSettings) {
      SettingsView(close: { showSettings = false }).environmentObject(settings)
    }
    .preferredColorScheme(settings.isDark ? .dark : .light)
    .onAppear {
      library.reload()
      gMenuMode = true
      OrientationGate.apply(mode: settings.orientationMode)
      InputController.shared.rescan("rootAppear")
    }
    .onChange(of: nav.backTick) { _ in
      if detailId != nil { detailId = nil }
      else if showSettings { showSettings = false }
    }
  }

  private func startPlay(_ id: String) {
    guard let g = library.games.first(where: { $0.id == id }), g.ready else { return }
    detailId = nil
    playing = PlaySpec(id: g.id, coreId: g.coreId, contentPath: g.contentPath)
  }
}
