// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FocusNotch",
    defaultLocalization: "en",
    platforms: [
        .macOS(.v14)
    ],
    dependencies: [
        .package(url: "https://github.com/sparkle-project/Sparkle", from: "2.0.0"),
    ],
    targets: [
        // Core business logic — pure Foundation, no UI, fully testable
        .target(
            name: "FocusNotchCore",
            path: "Sources/FocusNotchCore"
        ),
        // Main app executable — UI + AppKit glue
        .executableTarget(
            name: "FocusNotch",
            dependencies: [
                "FocusNotchCore",
                .product(name: "Sparkle", package: "Sparkle"),
            ],
            path: "Sources/FocusNotch"
        ),
        // Unit tests for core business logic
        .testTarget(
            name: "FocusNotchTests",
            dependencies: ["FocusNotchCore"],
            path: "Tests/FocusNotchTests"
        )
    ]
)
