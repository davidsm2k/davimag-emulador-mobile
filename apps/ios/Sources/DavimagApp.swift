import SwiftUI

@main
struct DaveGamesApp: App {
  @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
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
