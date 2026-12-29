import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  // RCTAppDelegate creates its window before any scene exists (React Native 0.74+); the SDK requires
  // the UIScene life cycle, so the window is moved to the scene here.
  func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
    guard let windowScene = scene as? UIWindowScene,
          let window = (UIApplication.shared.delegate as? AppDelegate)?.window
    else { return }

    window.windowScene = windowScene
    window.makeKeyAndVisible()
    self.window = window
  }
}
