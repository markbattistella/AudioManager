// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "AudioManager",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
        .macCatalyst(.v15),
        .tvOS(.v15),
        .visionOS(.v1),
    ],
    products: [
        .library(
            name: "AudioManager",
            targets: ["AudioManager"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/markbattistella/DefaultsKit", from: "26.0.0"),
        .package(url: "https://github.com/markbattistella/TriggerKit", from: "26.0.0"),
    ],
    targets: [
        .target(
            name: "AudioManager",
            dependencies: ["DefaultsKit", "TriggerKit"],
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),
        .testTarget(
            name: "AudioManagerTests",
            dependencies: ["AudioManager"],
            resources: [.process("Resources")],
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)
