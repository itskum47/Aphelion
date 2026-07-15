// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "WindowManager",
    platforms: [.macOS(.v15)],
    products: [.library(name: "WindowManager", targets: ["WindowManager"])],
    dependencies: [.package(path: "../Core")],
    targets: [
        .target(
            name: "WindowManager",
            dependencies: ["Core"],
            path: "Sources/WindowManager",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "WindowManagerTests",
            dependencies: ["WindowManager"],
            path: "Tests/WindowManagerTests",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
