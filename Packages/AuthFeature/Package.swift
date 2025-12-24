// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AuthFeature",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(
            name: "AuthFeature",
            targets: ["AuthFeature"]
        ),
    ],
    dependencies: [
        .package(path: "../Models"),
        .package(path: "../Services"),
    ],
    targets: [
        .target(
            name: "AuthFeature",
            dependencies: [
                "Models",
                "Services",
            ]
        ),
    ]
)
