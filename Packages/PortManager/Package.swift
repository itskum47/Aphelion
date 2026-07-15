// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PortManager",
    platforms: [.macOS(.v15)],
    products: [.library(name: "PortManager", targets: ["PortManager"])],
    dependencies: [.package(path: "../Core")],
    targets: [
        .target(
            name: "PortManager",
            dependencies: ["Core"],
            path: "Sources/PortManager",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "PortManagerTests",
            dependencies: ["PortManager"],
            path: "Tests/PortManagerTests",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
