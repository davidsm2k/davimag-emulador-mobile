import SwiftUI

@main
struct DaveGamesApp: App {
  @StateObject private var settings = AppSettings()
  @StateObject private var library = LibraryModel()

  init() { CoreSetup.prepare() }

  var body: some Scene {
    WindowGroup {
      RootView()
        .environmentObject(settings)
        .environmentObject(library)
    }
  }
}
