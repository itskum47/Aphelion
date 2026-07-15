# macOS Utility Suite — Architecture Research

## System Architecture Overview

```
MacPowerToys.xcworkspace
├── MacPowerToys.xcodeproj
│   ├── App Target (Main SwiftUI app, Settings window, Onboarding)
│   ├── MenuBar Target (lightweight, LSUIElement=YES agent)  
│   ├── LaunchAgent Target (clipboard monitor, hotkey listener, indexer)
│   ├── PrivilegedHelper XPC Target (hosts file, secure delete — runs as root)
│   ├── BackgroundHelper XPC Target (sandboxed background ops)
│   └── FinderExtension Target (.appex — context menus, Quick Actions)
└── Packages/ (Local SPM packages — 17 packages total)
    ├── Core/            — DI, logging, settings, shared protocols
    ├── XPCProtocols/    — XPC interface types (shared between app and XPC targets)
    └── [15 Module Packages]
```

## Component Boundaries & Data Flow

```
┌─────────────────────────────────────────────────────┐
│                  USER INTERFACE LAYER                │
│  Settings Window │ Module Windows │ Onboarding      │
│  (SwiftUI)       │ (SwiftUI)      │ (SwiftUI)       │
└─────────────────────────┬───────────────────────────┘
                          │ @Observable models
┌─────────────────────────▼───────────────────────────┐
│                  MODULE LAYER (15 modules)            │
│  Each module: independent SPM package                │
│  Protocol: UtilityModule (start/stop/isEnabled)      │
│  All modules share only Core package                 │
└────────────┬──────────────────────┬─────────────────┘
             │ XPC calls            │ Shared container
┌────────────▼──────────┐  ┌───────▼─────────────────┐
│  XPC SERVICES LAYER   │  │  DATA LAYER              │
│  PrivilegedHelper     │  │  SwiftData (App Group)   │
│  BackgroundHelper     │  │  Keychain (secrets)      │
│  LaunchAgent          │  │  File cache (images)     │
└───────────────────────┘  └─────────────────────────┘
```

## Module Protocol Design

```swift
// In Core package
public protocol UtilityModule: AnyObject, Sendable {
    static var moduleID: String { get }
    var displayName: String { get }
    var isEnabled: Bool { get async }
    
    func start() async throws
    func stop() async
    func reset() async  // clear module state
}

// Module registry — managed by AppOrchestrator actor
public actor ModuleRegistry {
    private var modules: [String: any UtilityModule] = [:]
    
    public func register(_ module: any UtilityModule) {
        modules[type(of: module).moduleID] = module
    }
    
    public func enable(_ id: String) async throws {
        guard let module = modules[id] else { return }
        try await module.start()
    }
    
    public func disable(_ id: String) async {
        guard let module = modules[id] else { return }
        await module.stop()
    }
}
```

## Dependency Injection (No Third-Party Frameworks)

```swift
// Thread-safe service locator using NSLock
public final class ServiceContainer: @unchecked Sendable {
    public static let shared = ServiceContainer()
    private let lock = NSLock()
    private var factories: [ObjectIdentifier: @Sendable () -> Any] = [:]
    private var singletons: [ObjectIdentifier: Any] = [:]
    
    public func register<T>(_ type: T.Type, factory: @escaping @Sendable () -> T) {
        lock.withLock { factories[ObjectIdentifier(type)] = factory }
    }
    
    public func resolve<T>(_ type: T.Type) -> T {
        lock.withLock {
            let key = ObjectIdentifier(type)
            if let existing = singletons[key] as? T { return existing }
            guard let factory = factories[key] else { fatalError("Unregistered: \(T.self)") }
            let instance = factory()
            singletons[key] = instance
            return instance as! T
        }
    }
}
```

## Inter-Process Communication Map

| Source | Destination | Transport | Use Case |
|--------|-------------|-----------|----------|
| Main App | LaunchAgent | NSXPCConnection (Mach service) | Enable/disable clipboard monitoring |
| Main App | PrivilegedHelper | NSXPCConnection | Write /etc/hosts, secure delete |
| Main App | BackgroundHelper | NSXPCConnection | Background file ops |
| Main App | FinderExtension | NSDistributedNotificationCenter | Settings sync (lightweight) |
| MenuBar | LaunchAgent | NSXPCConnection | Status queries, quick actions |
| LaunchAgent | Main App | NSDistributedNotificationCenter | Hotkey fired events |

## Data Layer Decisions

- **SwiftData** for all structured data (clipboard items metadata, settings, rename history, etc.)
- **App Group ID**: `group.com.macpowertoys.shared` — shared between all processes
- **Large binary storage**: images and rich content stored as encrypted files in App Group Cache; SwiftData stores UUID reference only
- **Keychain**: API keys, encryption keys for sensitive clipboard items, AI model tokens
- **UserDefaults** (App Group suite): lightweight preferences that need to survive process restarts quickly

## Build Order (Critical Path)

Phase 1 (Foundation — everything depends on this):
- Core package (DI, logging, settings, XPC protocols)
- XPC infrastructure (PrivilegedHelper, BackgroundHelper targets)
- LaunchAgent target

Phase 2 (Module infrastructure — before any module):
- Module protocol in Core
- ModuleRegistry actor
- Settings persistence layer
- Menu bar minimal shell

Phase 3+ (Modules — can be built in parallel after Phase 2):
- Each module is independently buildable
- Priority order: Command Palette → Clipboard → Window Manager → OCR → Developer Toolbox → ...

## Global Hotkey Architecture

Activation shortcuts (Command Palette, etc.): **Carbon hotkeys** — no permissions required.
Window drag zones / event interception: **CGEventTap** — requires Accessibility permission.

CGEventTap rules:
- Run on dedicated `DispatchQueue(label: "hotkeys", qos: .userInteractive)`
- Callback returns immediately — defer processing to Task
- Monitor for `kCGEventTapDisabledByTimeout` and re-enable

## Coordinate Space Handling (Window Manager)

AX API uses top-left origin (Quartz coordinates):
```swift
// Convert NSScreen (Cocoa) bounds to AX position
func cocoaToAX(point: CGPoint, screen: NSScreen) -> CGPoint {
    let primaryHeight = NSScreen.screens[0].frame.height
    return CGPoint(x: point.x, y: primaryHeight - point.y - /* windowHeight */)
}
```

Multi-monitor: enumerate `NSScreen.screens`, match window to screen by containment.
