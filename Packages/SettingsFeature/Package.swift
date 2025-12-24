// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SettingsFeature",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(
            name: "SettingsFeature",
            targets: ["SettingsFeature"]
        ),
    ],
    dependencies: [
        .package(path: "../Models"),
        .package(path: "../Services"),
    ],
    targets: [
        .target(
            name: "SettingsFeature",
            dependencies: ["Models", "Services"]
        ),
    ]
)
