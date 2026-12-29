import UIKit

// Emarsys - imports
import EmarsysSDK
import RNEmarsysSDK

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
  func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
  ) -> Bool {
    // Emarsys - SDK setup
    let config: EMSConfig = EMSConfig.make { build in
      build.setMobileEngageApplicationCode("EMS25-20071")
      build.setMerchantId("1DF86BF95CBE8F19")
      build.enableConsoleLogLevels([EMSLogLevel.trace, EMSLogLevel.debug, EMSLogLevel.info, EMSLogLevel.warn, EMSLogLevel.error, EMSLogLevel.basic])
      build.setSharedKeychainAccessGroup("4J5FXBB97U.com.ems.EmarsysShared")
    }
    Emarsys.setup(config: config)
    UNUserNotificationCenter.current().delegate = Emarsys.push
    RNEmarsys.setup()

    return true
  }

  func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
    // Emarsys - push token
    Emarsys.push.setPushToken(deviceToken)
  }

  func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
    Emarsys.push.handleMessage(userInfo: userInfo)
    completionHandler(.newData)
  }
}
