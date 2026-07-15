// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PluginSystem",
    platforms: [.macOS(.v15)],
    products: [.library(name: "PluginSystem", targets: ["PluginSystem"])],
    dependencies: [.package(path: "../Core")],
    targets: [
        .target(
            name: "PluginSystem",
            dependencies: ["Core"],
            path: "Sources/PluginSystem",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "PluginSystemTests",
            dependencies: ["PluginSystem"],
            path: "Tests/PluginSystemTests",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
