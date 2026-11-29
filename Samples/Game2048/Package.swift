// swift-tools-version: 6.3

import PackageDescription

let package = Package(
    name: "Game2048",
    platforms: [.macOS(.v15)],
    products: [
        .executable(name: "Game2048Linux", targets: ["Game2048Linux"]),
    ],
    dependencies: [
        .package(path: "../../../OpenObservation"),
        .package(path: "../../../OpenSwiftUI"),
        .package(path: "../../../UIKit-cross-platform"),
    ],
    targets: [
        .target(
            name: "Game2048",
            dependencies: [
                .product(name: "OpenObservation", package: "OpenObservation"),
                .product(name: "OpenSwiftUI", package: "OpenSwiftUI"),
            ],
            path: "Sources",
            swiftSettings: [.define("OpenSwiftUI")]
        ),
        .executableTarget(
            name: "Game2048Linux",
            dependencies: [
                "Game2048",
                .product(name: "OpenSwiftUIUIKitCrossPlatform", package: "OpenSwiftUI"),
                .product(name: "UIKit", package: "UIKit-cross-platform"),
            ],
            path: "Linux"
        ),
        .testTarget(name: "Game2048Tests", dependencies: ["Game2048"], path: "Tests"),
    ],
    cxxLanguageStandard: .cxx20
)
