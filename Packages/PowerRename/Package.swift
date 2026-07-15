// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PowerRename",
    platforms: [.macOS(.v15)],
    products: [.library(name: "PowerRename", targets: ["PowerRename"])],
    dependencies: [.package(path: "../Core")],
    targets: [
        .target(
            name: "PowerRename",
            dependencies: ["Core"],
            path: "Sources/PowerRename",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "PowerRenameTests",
            dependencies: ["PowerRename"],
            path: "Tests/PowerRenameTests",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
