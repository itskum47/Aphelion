// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "HomebrewManager",
    platforms: [.macOS(.v15)],
    products: [.library(name: "HomebrewManager", targets: ["HomebrewManager"])],
    dependencies: [.package(path: "../Core")],
    targets: [
        .target(
            name: "HomebrewManager",
            dependencies: ["Core"],
            path: "Sources/HomebrewManager",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "HomebrewManagerTests",
            dependencies: ["HomebrewManager"],
            path: "Tests/HomebrewManagerTests",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
