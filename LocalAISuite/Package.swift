// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "LocalAISuite",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "LocalAISuite",
            targets: ["LocalAISuite"]
        ),
    ],
    dependencies: [
        // Core ML and Metal dependencies are built-in to iOS
        // For production, you would add llama.cpp Swift bindings:
        // .package(url: "https://github.com/ggerganov/llama.cpp", branch: "master"),
    ],
    targets: [
        .target(
            name: "LocalAISuite",
            dependencies: []
        ),
        .testTarget(
            name: "LocalAISuiteTests",
            dependencies: ["LocalAISuite"]
        ),
    ]
)
