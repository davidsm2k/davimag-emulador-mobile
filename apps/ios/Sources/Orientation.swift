import UIKit

// Orientacao controlada manualmente (o auto-giro por sensor nao e confiavel no
// sideload). O menu usa a orientacao escolhida pelo usuario (botao de girar);
// a tela do jogo forca paisagem.
final class AppDelegate: NSObject, UIApplicationDelegate {
  static var orientationLock: UIInterfaceOrientationMask = .portrait
  func application(_ application: UIApplication,
                   supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
    AppDelegate.orientationLock
  }
}

enum OrientationGate {
  // Jogo: sempre paisagem.
  static func game() { set(.landscape, fallback: .landscapeRight) }
  // Menu: paisagem ou retrato, conforme a escolha do usuario.
  static func menu(landscape: Bool) {
    set(landscape ? .landscape : .portrait, fallback: landscape ? .landscapeRight : .portrait)
  }

  private static func set(_ mask: UIInterfaceOrientationMask, fallback: UIInterfaceOrientation) {
    AppDelegate.orientationLock = mask
    DispatchQueue.main.async {
      if #available(iOS 16.0, *) {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        scenes.forEach { $0.requestGeometryUpdate(.iOS(interfaceOrientations: mask)) }
        scenes.flatMap { $0.windows }.forEach { $0.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations() }
      } else {
        UIDevice.current.setValue(fallback.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
      }
    }
  }
}
