// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CommandPalette",
    platforms: [.macOS(.v15)],
    products: [.library(name: "CommandPalette", targets: ["CommandPalette"])],
    dependencies: [.package(path: "../Core")],
    targets: [
        .target(
            name: "CommandPalette",
            dependencies: ["Core"],
            path: "Sources/CommandPalette",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "CommandPaletteTests",
            dependencies: ["CommandPalette"],
            path: "Tests/CommandPaletteTests",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
