// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FileUtilities",
    platforms: [.macOS(.v15)],
    products: [.library(name: "FileUtilities", targets: ["FileUtilities"])],
    dependencies: [
        .package(path: "../Core"),
        .package(path: "../XPCProtocols"),
    ],
    targets: [
        .target(
            name: "FileUtilities",
            dependencies: ["Core", "XPCProtocols"],
            path: "Sources/FileUtilities",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "FileUtilitiesTests",
            dependencies: ["FileUtilities"],
            path: "Tests/FileUtilitiesTests",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
