// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TodoFeature",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(
            name: "TodoFeature",
            targets: ["TodoFeature"]
        ),
    ],
    dependencies: [
        .package(path: "../Models"),
        .package(path: "../Services"),
    ],
    targets: [
        .target(
            name: "TodoFeature",
            dependencies: [
                "Models",
                "Services",
            ]
        ),
    ]
)
