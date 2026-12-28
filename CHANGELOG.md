# 2.1.0

## What's new

- iOS: apps that use Swift Package Manager (React Native's SPM autolinking) are supported, the package now ships a `Package.swift`. CocoaPods apps are unchanged

# 2.0.0

## What's new

- Update Emarsys SDK (Android 3.12.+, iOS 3.11.+)
- iOS: the Emarsys SDK is now integrated via Swift Package Manager instead of CocoaPods (the `EmarsysSDK` and `EmarsysNotificationService` pods are no longer used)
- iOS: the minimum deployment target is now 17.0
- Expo plugin: the `NotificationService` extension target is linked to the Emarsys SDK for iOS Swift package (`EmarsysNotificationExtensionLibrary`) instead of a `Podfile` entry. **A clean prebuild is required when upgrading an existing Expo project**
> **Note:** The 1.x line (`react-native-emarsys-wrapper`) moved to the [`v1`](https://github.com/emartech/react-native-emarsys-sdk/tree/v1) branch. `main` now contains the New Architecture and Expo wrapper (`@emartech/react-native-emarsys-sdk`, 2.x).

# 2.0.0-beta.3

## What's new

- New `setSilentMessageEventHandler()` — see [Set Silent Message Event Handler](https://github.com/emartech/react-native-emarsys-sdk/wiki#4-set-silent-message-event-handler)

# 2.0.0-beta.2

## What's new

- Expo plugin: support `androidGoogleServicesJsonPath` config option
- Expo plugin: support `androidSmallNotificationIconPath` config option
- Expo plugin: automatically inject `-Xskip-metadata-version-check` for Android Kotlin compatibility — see [Android Kotlin compatibility](https://github.com/emartech/react-native-emarsys-sdk/wiki#android-kotlin-compatibility)
- Expo plugin: support iOS Silent Push

## What's fixed

- Expo plugin: set `CFBundleDisplayName` for the iOS `NotificationService` extension

## Breaking changes

- Expo: CocoaPods `use_frameworks!` is required — see [Expo installation](https://github.com/emartech/react-native-emarsys-sdk/wiki#expo)
- Bare React Native: Kotlin 2.4.x required — see [Kotlin compatibility](https://github.com/emartech/react-native-emarsys-sdk/wiki#kotlin-compatibility)

# 2.0.0-beta.1

## What's new

- Update Emarsys SDK (Android 3.11.+ , iOS 3.10.+)

# 2.0.0-beta.0

* Support Expo.
* Support React Native New Architecture.
