import React
import React_RCTAppDelegate
import UIKit

@main
class AppDelegate: RCTAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
  ) -> Bool {
    moduleName = "SwiftTurboModuleTest"
    initialProps = [:]
    // Creates `window` with the React Native root view; SceneDelegate attaches it to the scene.
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // Always load the JS bundle embedded at build time, so Metro is not needed.
  override func bundleURL() -> URL? {
    Bundle.main.url(forResource: "main", withExtension: "jsbundle")
  }
}
