// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "HomeProjectCalculators",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
        .tvOS(.v16),
        .watchOS(.v9),
    ],
    products: [
        .library(
            name: "HomeProjectCalculators",
            targets: ["HomeProjectCalculators"]
        ),
    ],
    targets: [
        .target(
            name: "HomeProjectCalculators"
        ),
        .testTarget(
            name: "HomeProjectCalculatorsTests",
            dependencies: ["HomeProjectCalculators"]
        ),
    ]
)
