// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ClipboardHistory",
    platforms: [.macOS(.v15)],
    products: [.library(name: "ClipboardHistory", targets: ["ClipboardHistory"])],
    dependencies: [.package(path: "../Core")],
    targets: [
        .target(
            name: "ClipboardHistory",
            dependencies: ["Core"],
            path: "Sources/ClipboardHistory",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "ClipboardHistoryTests",
            dependencies: ["ClipboardHistory"],
            path: "Tests/ClipboardHistoryTests",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
