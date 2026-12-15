// swift-tools-version:5.9
// Package for the star map math, star data, and drawing shared by the app and the widget.
import PackageDescription

let package = Package(
    name: "SkyCore",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "SkyCore", targets: ["SkyCore"])
    ],
    targets: [
        .target(
            name: "SkyCore",
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "SkyCoreTests",
            dependencies: ["SkyCore"]
        )
    ]
)
