// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RootFeature",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(
            name: "RootFeature",
            targets: ["RootFeature"]
        ),
    ],
    dependencies: [
        .package(path: "../Models"),
        .package(path: "../Services"),
        .package(path: "../AuthFeature"),
        .package(path: "../TodoFeature"),
        .package(path: "../SettingsFeature"),
    ],
    targets: [
        .target(
            name: "RootFeature",
            dependencies: [
                "Models",
                "Services",
                "AuthFeature",
                "TodoFeature",
                "SettingsFeature",
            ]
        ),
    ]
)
