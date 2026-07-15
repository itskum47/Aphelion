// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ProcessExplorer",
    platforms: [.macOS(.v15)],
    products: [.library(name: "ProcessExplorer", targets: ["ProcessExplorer"])],
    dependencies: [.package(path: "../Core")],
    targets: [
        .target(
            name: "ProcessExplorer",
            dependencies: ["Core"],
            path: "Sources/ProcessExplorer",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "ProcessExplorerTests",
            dependencies: ["ProcessExplorer"],
            path: "Tests/ProcessExplorerTests",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
