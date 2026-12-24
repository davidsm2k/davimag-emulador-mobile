import UIKit

// Orientacao controlada manualmente. mode: 0=retrato, 1=paisagem direita,
// 2=paisagem esquerda. O jogo sempre fica em paisagem (segue o lado escolhido).
final class AppDelegate: NSObject, UIApplicationDelegate {
  static var orientationLock: UIInterfaceOrientationMask = .portrait
  func application(_ application: UIApplication,
                   supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
    AppDelegate.orientationLock
  }
}

enum OrientationGate {
  static func apply(mode: Int) {
    switch mode {
    case 1: set(.landscapeRight, .landscapeRight)
    case 2: set(.landscapeLeft, .landscapeLeft)
    default: set(.portrait, .portrait)
    }
  }
  // Jogo: paisagem, do mesmo lado escolhido no menu (direita por padrao).
  static func game(menuMode: Int) {
    if menuMode == 2 { set(.landscapeLeft, .landscapeLeft) }
    else { set(.landscapeRight, .landscapeRight) }
  }

  private static func set(_ mask: UIInterfaceOrientationMask, _ orientation: UIInterfaceOrientation) {
    AppDelegate.orientationLock = mask
    DispatchQueue.main.async {
      if #available(iOS 16.0, *) {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        scenes.forEach { $0.requestGeometryUpdate(.iOS(interfaceOrientations: mask)) }
        scenes.flatMap { $0.windows }.forEach { $0.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations() }
      } else {
        UIDevice.current.setValue(orientation.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
      }
    }
  }
}
