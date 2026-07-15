// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "DeveloperToolbox",
    platforms: [.macOS(.v15)],
    products: [.library(name: "DeveloperToolbox", targets: ["DeveloperToolbox"])],
    dependencies: [.package(path: "../Core")],
    targets: [
        .target(
            name: "DeveloperToolbox",
            dependencies: ["Core"],
            path: "Sources/DeveloperToolbox",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "DeveloperToolboxTests",
            dependencies: ["DeveloperToolbox"],
            path: "Tests/DeveloperToolboxTests",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
