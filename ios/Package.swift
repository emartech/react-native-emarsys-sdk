// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "RNEmarsysSDK",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "RNEmarsysSDK", targets: ["RNEmarsysSDK"]),
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
        .package(url: "https://github.com/emartech/ios-emarsys-sdk.git", .upToNextMinor(from: "3.11.0")),
    ],
    targets: [
        .target(
            name: "RNEmarsysSDK",
            dependencies: [
                .product(name: "ReactHeaders", package: "ReactNative"),
                .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
                .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
                .product(name: "EmarsysSDKLibrary", package: "ios-emarsys-sdk"),
            ],
            path: ".",
            sources: [
                "public/RNEmarsys.m",
                "utils",
                "wrapper",
            ],
            publicHeadersPath: "public",
            cSettings: [
                .headerSearchPath("utils"),
                .headerSearchPath("utils/mappers"),
            ],
            cxxSettings: [
                .headerSearchPath("utils"),
                .headerSearchPath("wrapper/bridge"),
                .define("DEBUG", .when(configuration: .debug)),
                .define("NDEBUG", .when(configuration: .release)),
            ]
        ),
    ],
    cxxLanguageStandard: .cxx20
)
