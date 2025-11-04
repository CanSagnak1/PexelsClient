// swift-tools-version:5.5
// Minimum 5.5, async/await için gereklidir.

import PackageDescription

let package = Package(
    name: "PexelsClient",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
        .tvOS(.v15),
        .watchOS(.v8)
    ],
    products: [
        .library(
            name: "PexelsClient",
            targets: ["PexelsClient"]
        ),
    ],
    dependencies: [
    ],
    targets: [
        .target(
            name: "PexelsClient",
            dependencies: []
        ),
        .testTarget(
            name: "PexelsClientTests",
            dependencies: ["PexelsClient"]
        ),
    ]
)
