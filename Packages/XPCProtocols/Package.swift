// swift-tools-version: 6.0
// XPCProtocols defines the Objective-C runtime interfaces for XPC communication.
// This package is linked by BOTH the main app AND the XPC helper targets.
// It has no external dependencies and only minimal AppKit use.

import PackageDescription

let package = Package(
    name: "XPCProtocols",
    platforms: [.macOS(.v15)],
    products: [
        .library(name: "XPCProtocols", targets: ["XPCProtocols"]),
    ],
    targets: [
        .target(
            name: "XPCProtocols",
            path: "Sources/XPCProtocols",
            swiftSettings: [
                .swiftLanguageMode(.v6),
            ]
        ),
        .testTarget(
            name: "XPCProtocolsTests",
            dependencies: ["XPCProtocols"],
            path: "Tests/XPCProtocolsTests",
            swiftSettings: [
                .swiftLanguageMode(.v6),
            ]
        ),
    ]
)
