import SwiftUI

struct IdWrap: Identifiable { let id: String; init(_ i: String) { id = i } }

struct RootView: View {
  @EnvironmentObject var settings: AppSettings
  @EnvironmentObject var library: LibraryModel
  @ObservedObject private var nav = MenuNav.shared
  @State private var detailId: String? = nil
  @State private var playing: IdWrap? = nil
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
    .fullScreenCover(item: $playing, onDismiss: { library.reload() }) { wrap in
      GameHostView(coreId: wrap.id, dataDir: library.dataDir, exit: { playing = nil })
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
    playing = IdWrap(id)
  }
}
