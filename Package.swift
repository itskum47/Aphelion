// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MacPowerToys",
    platforms: [.macOS(.v15)],
    products: [
        .executable(name: "MacPowerToysApp", targets: ["MacPowerToysApp"])
    ],
    dependencies: [
        .package(path: "Packages/AIAssistant"),
        .package(path: "Packages/ClipboardHistory"),
        .package(path: "Packages/CommandPalette"),
        .package(path: "Packages/Core"),
        .package(path: "Packages/DeveloperToolbox"),
        .package(path: "Packages/FileUtilities"),
        .package(path: "Packages/HomebrewManager"),
        .package(path: "Packages/HostsManager"),
        .package(path: "Packages/ImageTools"),
        .package(path: "Packages/OCRTools"),
        .package(path: "Packages/PluginSystem"),
        .package(path: "Packages/PortManager"),
        .package(path: "Packages/PowerRename"),
        .package(path: "Packages/ProcessExplorer"),
        .package(path: "Packages/ScreenshotTools"),
        .package(path: "Packages/WindowManager"),
        .package(path: "Packages/XPCProtocols")
    ],
    targets: [
        .executableTarget(
            name: "MacPowerToysApp",
            dependencies: [
                "AIAssistant", "ClipboardHistory", "CommandPalette", "Core", "DeveloperToolbox", "FileUtilities", "HomebrewManager", "HostsManager", "ImageTools", "OCRTools", "PluginSystem", "PortManager", "PowerRename", "ProcessExplorer", "ScreenshotTools", "WindowManager", "XPCProtocols"
            ],
            path: "App/Sources",
            resources: [
                .process("Resources")
            ]
        ),
        .executableTarget(
            name: "MacPowerToysAppTests",
            dependencies: [
                "AIAssistant", "ClipboardHistory", "CommandPalette", "Core", "DeveloperToolbox", "FileUtilities", "HomebrewManager", "HostsManager", "ImageTools", "OCRTools", "PluginSystem", "PortManager", "PowerRename", "ProcessExplorer", "ScreenshotTools", "WindowManager", "XPCProtocols"
            ],
            path: "Tests/MacPowerToysAppTests"
        )
    ]
)
