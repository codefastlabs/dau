// swift-tools-version: 6.0
// DauShared: code shared by the host app and the input method. It depends on DauEngine so
// both map settings to `EngineOptions` the same way and the host app can drive the real
// engine; unlike DauEngine, it may use Foundation.

import PackageDescription

let package = Package(
    name: "DauShared",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "DauShared", targets: ["DauShared"]),
    ],
    dependencies: [
        .package(path: "../DauEngine"),
    ],
    targets: [
        .target(name: "DauShared", dependencies: ["DauEngine"]),
        .testTarget(name: "DauSharedTests", dependencies: ["DauShared", "DauEngine"]),
    ],
    swiftLanguageModes: [.v6]
)
