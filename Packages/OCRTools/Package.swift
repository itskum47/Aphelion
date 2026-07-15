// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "OCRTools",
    platforms: [.macOS(.v15)],
    products: [.library(name: "OCRTools", targets: ["OCRTools"])],
    dependencies: [.package(path: "../Core")],
    targets: [
        .target(
            name: "OCRTools",
            dependencies: ["Core"],
            path: "Sources/OCRTools",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "OCRToolsTests",
            dependencies: ["OCRTools"],
            path: "Tests/OCRToolsTests",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
