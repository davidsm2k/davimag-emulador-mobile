import SwiftUI

@main
struct DavimagApp: App {
  init() { CoreSetup.prepare() }
  var body: some Scene {
    WindowGroup {
      GameView()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .ignoresSafeArea()
        .statusBarHidden()
    }
  }
}
