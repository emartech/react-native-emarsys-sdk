#!/bin/bash
# Asserts the package version matches across all authoritative sources.
# Exits 1 with a clear message if they disagree; exits 0 when aligned.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

PKG="$PROJECT_ROOT/package.json"
GRADLE="$PROJECT_ROOT/android/build.gradle"
CHANGELOG="$PROJECT_ROOT/CHANGELOG.md"
PODSPEC="$PROJECT_ROOT/ios/RNEmarsysSDK.podspec"
EXPO_PLUGIN="$PROJECT_ROOT/src/expo/ios/withEmarsysXcodeProject.ts"
PACKAGE_SWIFT="$PROJECT_ROOT/ios/Package.swift"
EXAMPLE_COCOAPODS_PBXPROJ="$PROJECT_ROOT/example/react-native-cocoapods/ios/reactnativeemarsyssdkexample.xcodeproj/project.pbxproj"
EXAMPLE_SPM_PBXPROJ="$PROJECT_ROOT/example/react-native-spm/ios/reactnativeemarsyssdkexample.xcodeproj/project.pbxproj"

for f in "$PKG" "$GRADLE" "$CHANGELOG" "$PODSPEC" "$PACKAGE_SWIFT" "$EXPO_PLUGIN" "$EXAMPLE_COCOAPODS_PBXPROJ" "$EXAMPLE_SPM_PBXPROJ"; do
  if [ ! -f "$f" ]; then
    echo "ERROR: required file not found: $f" >&2
    exit 1
  fi
done

# package.json inherits into the podspec at build time (RNEmarsysSDK.podspec reads
# package['version']), so package.json is the single iOS source of truth.
VERSION_PKG=$(node -pe "require('$PKG').version")
VERSION_GRADLE=$(grep -oE 'versionName "[^"]*"' "$GRADLE" | sed 's/versionName "\(.*\)"/\1/')
# Project version in the Expo plugin block of build.gradle
VERSION_GRADLE_EXPO_PLUGIN=$(grep -E "^version = '" "$GRADLE" | head -1 | sed "s/^version = '\(.*\)'.*/\1/")
# Allow an optional -beta.N (or similar) prerelease suffix in the CHANGELOG header.
VERSION_CHANGELOG=$(grep -E "^# [0-9]+\.[0-9]+\.[0-9]+" "$CHANGELOG" | head -1 | grep -oE "[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?")

if [ -z "$VERSION_PKG" ]; then
  echo "ERROR: could not extract version from $PKG" >&2; exit 1
fi
if [ -z "$VERSION_GRADLE" ]; then
  echo "ERROR: could not extract versionName from $GRADLE" >&2; exit 1
fi
if [ -z "$VERSION_GRADLE_EXPO_PLUGIN" ]; then
  echo "ERROR: could not extract the Expo plugin version from $GRADLE" >&2; exit 1
fi
if [ -z "$VERSION_CHANGELOG" ]; then
  echo "ERROR: could not extract version from $CHANGELOG" >&2; exit 1
fi

echo "Version sources:"
echo "  package.json  : $VERSION_PKG"
echo "  build.gradle  : $VERSION_GRADLE"
echo "  build.gradle (Expo plugin block): $VERSION_GRADLE_EXPO_PLUGIN"
echo "  CHANGELOG.md  : $VERSION_CHANGELOG"

if [ "$VERSION_PKG" != "$VERSION_GRADLE" ] || [ "$VERSION_PKG" != "$VERSION_GRADLE_EXPO_PLUGIN" ] || [ "$VERSION_PKG" != "$VERSION_CHANGELOG" ]; then
  echo "" >&2
  echo "ERROR: version mismatch detected." >&2
  echo "All sources must agree before a release can be tagged." >&2
  echo "Run ./update to update them together, or fix the diverging file manually." >&2
  exit 1
fi

# The Emarsys SDK for Android is declared on two lines of build.gradle that must stay in sync.
ANDROID_SDK=$(grep -oE 'com\.emarsys:emarsys-sdk:[^"]*' "$GRADLE" | head -1 | sed 's/.*://')
ANDROID_SDK_FIREBASE=$(grep -oE 'com\.emarsys:emarsys-firebase:[^"]*' "$GRADLE" | head -1 | sed 's/.*://')

if [ -z "$ANDROID_SDK" ] || [ -z "$ANDROID_SDK_FIREBASE" ]; then
  echo "ERROR: could not extract the Emarsys SDK for Android version from $GRADLE" >&2; exit 1
fi

echo ""
echo "Emarsys SDK for Android version sources:"
echo "  emarsys-sdk                     : $ANDROID_SDK"
echo "  emarsys-firebase                : $ANDROID_SDK_FIREBASE"

if [ "$ANDROID_SDK" != "$ANDROID_SDK_FIREBASE" ]; then
  echo "" >&2
  echo "ERROR: Emarsys SDK for Android version mismatch detected." >&2
  echo "Run ./update to update them together, or fix the diverging file manually." >&2
  exit 1
fi

# The Emarsys SDK for iOS version is declared in several places that must stay in sync.
IOS_SDK_PODSPEC=$(grep -oE "minimumVersion: '[^']*'" "$PODSPEC" | head -1 | sed "s/minimumVersion: '\(.*\)'/\1/")
IOS_SDK_PACKAGE_SWIFT=$(grep -oE '\.upToNextMinor\(from: "[^"]*"\)' "$PACKAGE_SWIFT" | head -1 | sed 's/.*from: "\(.*\)".*/\1/')
IOS_SDK_EXPO_PLUGIN=$(grep -oE "EMARSYS_SDK_MINIMUM_VERSION = '[^']*'" "$EXPO_PLUGIN" | head -1 | sed "s/.*= '\(.*\)'/\1/")
IOS_SDK_EXAMPLE_COCOAPODS=$(grep -oE "minimumVersion = [0-9.]+;" "$EXAMPLE_COCOAPODS_PBXPROJ" | head -1 | sed 's/minimumVersion = \(.*\);/\1/')
IOS_SDK_EXAMPLE_SPM=$(grep -oE "minimumVersion = [0-9.]+;" "$EXAMPLE_SPM_PBXPROJ" | head -1 | sed 's/minimumVersion = \(.*\);/\1/')

for pair in "podspec:$IOS_SDK_PODSPEC" "Package.swift:$IOS_SDK_PACKAGE_SWIFT" "Expo plugin:$IOS_SDK_EXPO_PLUGIN" "RN CocoaPods example Xcode project:$IOS_SDK_EXAMPLE_COCOAPODS" "RN SPM example Xcode project:$IOS_SDK_EXAMPLE_SPM"; do
  if [ -z "${pair#*:}" ]; then
    echo "ERROR: could not extract the Emarsys SDK for iOS version from the ${pair%%:*}" >&2; exit 1
  fi
done

echo ""
echo "Emarsys SDK for iOS version sources:"
echo "  RNEmarsysSDK.podspec            : $IOS_SDK_PODSPEC"
echo "  Package.swift                   : $IOS_SDK_PACKAGE_SWIFT"
echo "  withEmarsysXcodeProject.ts      : $IOS_SDK_EXPO_PLUGIN"
echo "  RN CocoaPods example pbxproj    : $IOS_SDK_EXAMPLE_COCOAPODS"
echo "  RN SPM example pbxproj          : $IOS_SDK_EXAMPLE_SPM"

if [ "$IOS_SDK_PODSPEC" != "$IOS_SDK_PACKAGE_SWIFT" ] || [ "$IOS_SDK_PODSPEC" != "$IOS_SDK_EXPO_PLUGIN" ] || [ "$IOS_SDK_PODSPEC" != "$IOS_SDK_EXAMPLE_COCOAPODS" ] || [ "$IOS_SDK_PODSPEC" != "$IOS_SDK_EXAMPLE_SPM" ]; then
  echo "" >&2
  echo "ERROR: Emarsys SDK for iOS version mismatch detected." >&2
  echo "Run ./update to update them together, or fix the diverging file manually." >&2
  exit 1
fi

echo ""
echo "OK: all sources agree on version $VERSION_PKG (Emarsys SDK for Android $ANDROID_SDK, iOS $IOS_SDK_PODSPEC)"
