// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ScreenshotTools",
    platforms: [.macOS(.v15)],
    products: [.library(name: "ScreenshotTools", targets: ["ScreenshotTools"])],
    dependencies: [.package(path: "../Core")],
    targets: [
        .target(
            name: "ScreenshotTools",
            dependencies: ["Core"],
            path: "Sources/ScreenshotTools",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "ScreenshotToolsTests",
            dependencies: ["ScreenshotTools"],
            path: "Tests/ScreenshotToolsTests",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
