// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MyHidBar",
    platforms: [
        .macOS(.v13),
    ],
    products: [
        .executable(name: "MyHidBar", targets: ["MyHidBar"]),
        .library(name: "HidBarCore", targets: ["HidBarCore"]),
        .library(name: "HidBarUI", targets: ["HidBarUI"]),
    ],
    targets: [
        .target(name: "HidBarCore"),
        .target(
            name: "HidBarUI",
            dependencies: ["HidBarCore"]
        ),
        .executableTarget(
            name: "MyHidBar",
            dependencies: ["HidBarCore", "HidBarUI"]
        ),
    ]
)
