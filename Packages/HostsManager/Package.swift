// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "HostsManager",
    platforms: [.macOS(.v15)],
    products: [.library(name: "HostsManager", targets: ["HostsManager"])],
    dependencies: [
        .package(path: "../Core"),
        .package(path: "../XPCProtocols"),
    ],
    targets: [
        .target(
            name: "HostsManager",
            dependencies: ["Core", "XPCProtocols"],
            path: "Sources/HostsManager",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "HostsManagerTests",
            dependencies: ["HostsManager"],
            path: "Tests/HostsManagerTests",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
