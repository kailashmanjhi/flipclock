// swift-tools-version: 5.8
import PackageDescription

let package = Package(
    name: "FlipClock",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "FlipClock", targets: ["FlipClock"])
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "FlipClock",
            dependencies: [],
            path: ".",
            exclude: ["Info.plist", "build.sh", "generate_icon.swift", "Credits.rtf"]
        )
    ]
)
