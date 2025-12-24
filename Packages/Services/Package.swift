// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Services",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(
            name: "Services",
            targets: ["Services"]
        ),
    ],
    dependencies: [
        .package(path: "../Models"),
        .package(path: "../KeychainStore"),
    ],
    targets: [
        .target(
            name: "Services",
            dependencies: ["Models", "KeychainStore"]
        ),
    ]
)
