import SwiftUI

@main
struct DavimagApp: App {
  init() { CoreSetup.prepare() }
  var body: some Scene {
    WindowGroup {
      GameView()
        .ignoresSafeArea()
        .statusBarHidden()
    }
  }
}
