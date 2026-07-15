# Plugin Guide

Aphelion is built to be extensible. We provide a strictly typed `AphelionPlugin` protocol that allows you to integrate custom functionality seamlessly into the Command Palette and Settings views.

## 1. Implement the Protocol

Create a new module in `Packages/` and import `PluginSystem`.

```swift
import PluginSystem
import SwiftUI

public struct MyAwesomePlugin: AphelionPlugin {
    public let id = UUID()
    public let name = "My Awesome Plugin"
    public let description = "Does something amazing."
    public let icon = "star.fill"

    public init() {}

    public func execute() {
        // Run background task or open a window
    }

    public var settingsView: AnyView {
        AnyView(Text("Settings for My Awesome Plugin"))
    }
}
```

## 2. Register the Plugin

Open `App/Sources/AphelionApp.swift` (or the internal Registry file) and append your plugin to the registry.

```swift
PluginRegistry.shared.register(MyAwesomePlugin())
```

Your plugin will immediately appear in the Command Palette and the Settings panel.
