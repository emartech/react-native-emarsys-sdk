//
//  Copyright © 2026. Emarsys. All rights reserved.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene else { return }

    let appDelegate = UIApplication.shared.delegate as! AppDelegate

    var launchOptions: [UIApplication.LaunchOptionsKey: Any] = [:]
    if let notificationResponse = connectionOptions.notificationResponse {
      launchOptions[.remoteNotification] = notificationResponse.notification.request.content.userInfo
    }
    if let url = connectionOptions.urlContexts.first?.url {
      launchOptions[.url] = url
    }

    let window = UIWindow(windowScene: windowScene)
    self.window = window

    appDelegate.reactNativeFactory?.startReactNative(
      withModuleName: "EmarsysApp",
      in: window,
      launchOptions: launchOptions.isEmpty ? nil : launchOptions
    )
  }
}
