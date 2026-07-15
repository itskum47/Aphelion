// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ImageTools",
    platforms: [.macOS(.v15)],
    products: [.library(name: "ImageTools", targets: ["ImageTools"])],
    dependencies: [.package(path: "../Core")],
    targets: [
        .target(
            name: "ImageTools",
            dependencies: ["Core"],
            path: "Sources/ImageTools",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "ImageToolsTests",
            dependencies: ["ImageTools"],
            path: "Tests/ImageToolsTests",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
