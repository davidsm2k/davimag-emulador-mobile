import UIKit

// Permite travar a orientacao por tela: a interface fica livre (retrato+paisagem)
// e a tela do jogo forca paisagem.
final class AppDelegate: NSObject, UIApplicationDelegate {
  static var orientationLock: UIInterfaceOrientationMask = .allButUpsideDown
  func application(_ application: UIApplication,
                   supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
    AppDelegate.orientationLock
  }
}

enum OrientationGate {
  static func lockLandscape() { set(.landscape, fallback: .landscapeRight) }
  static func unlock()        { set(.allButUpsideDown, fallback: .portrait) }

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
