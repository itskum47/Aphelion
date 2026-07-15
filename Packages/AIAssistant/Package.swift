// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AIAssistant",
    platforms: [.macOS(.v15)],
    products: [.library(name: "AIAssistant", targets: ["AIAssistant"])],
    dependencies: [.package(path: "../Core")],
    targets: [
        .target(
            name: "AIAssistant",
            dependencies: ["Core"],
            path: "Sources/AIAssistant",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "AIAssistantTests",
            dependencies: ["AIAssistant"],
            path: "Tests/AIAssistantTests",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
