# macOS Utility Suite Tech Stack (2025-2026)

## Confidence: High | Domain: macOS Native Application Development

---

## 1. Swift 6 Strict Concurrency

**Mandatory.** Swift 6 enforces data-race safety at compile time.

- `@MainActor` on all ViewModels and AppDelegate
- `actor` for shared mutable state (settings store, clipboard cache)
- `Sendable` conformance on all data crossing actor boundaries
- Use `@preconcurrency import AppKit` for legacy AppKit delegates
- `nonisolated` for pure-data async functions

```swift
public actor UtilitySettingsStore {
    private var settings: [String: String] = [:]
    func setSetting(_ value: String, forKey key: String) { settings[key] = value }
    func getSetting(forKey key: String) -> String? { settings[key] }
}
```

**Version**: Xcode 16+ / Swift 6 toolchain required.

---

## 2. SwiftUI vs AppKit

SwiftUI for: Settings window, onboarding, module dashboards, popovers
AppKit required for: Menu bar (NSStatusItem), floating panels (NSPanel), global hotkeys, window-level manipulation

Key: `NSPanel` with `.nonactivatingPanel` styleMask for command palette overlay.
Key: `MenuBarExtra` in SwiftUI is limited — prefer `NSStatusItem` for full control.

---

## 3. XPC Services Architecture

**Use `SMAppService` (macOS 13+)** — replaces deprecated `SMJobBless`.

Three-tier IPC:
1. Main App (sandboxed UI)
2. XPC Service (sandboxed background helper — per-module)
3. Privileged Daemon (`SMAppService.daemon`) — for hosts file, secure delete

```swift
let service = SMAppService.daemon(plistName: "com.macpowertoys.helper.plist")
try service.register()
```

Both must share same Team ID for XPC connection to succeed.

---

## 4. LaunchAgent Registration

```swift
let agentService = SMAppService.agent(plistName: "com.macpowertoys.agent.plist")
try agentService.register()
```

Plist must be in `Contents/Library/LaunchAgents/` in the app bundle.
Status monitoring: `agentService.status` → `.enabled`, `.requiresApproval`, `.notFound`

---

## 5. Sparkle 2.x Updates

- Add via SPM: `https://github.com/sparkle-project/Sparkle` (version 2.x)
- Ed25519 key pair via `bin/generate_keys`
- `SUPublicEDKey` in Info.plist
- `SPUUpdaterController` initialized in AppDelegate
- Sandboxed builds require Sparkle's auto-update helper bundle

---

## 6. Swift Package Manager Project Structure

```
MacPowerToys.xcworkspace
├── MacPowerToys.xcodeproj      (App, XPC, LaunchAgent, Extensions targets)
└── Packages/
    ├── Core/                    (DI container, logging, settings, shared models)
    ├── XPCProtocols/            (Codable XPC interfaces shared by main + helpers)
    ├── CommandPalette/          (Module 1)
    ├── WindowManager/           (Module 2)
    ├── ClipboardHistory/        (Module 3)
    ├── OCRTools/                (Module 4)
    ├── ImageTools/              (Module 5)
    ├── PowerRename/             (Module 6)
    ├── FileUtilities/           (Module 7)
    ├── ProcessExplorer/         (Module 8)
    ├── PortManager/             (Module 9)
    ├── HomebrewManager/         (Module 10)
    ├── HostsManager/            (Module 11)
    ├── ScreenshotTools/         (Module 12)
    ├── DeveloperToolbox/        (Module 13)
    ├── AIAssistant/             (Module 14)
    └── PluginSystem/            (Module 15)
```

Each Package is a local SPM package linked statically. No mutual dependencies between modules — all share only Core.

---

## 7. Accessibility API (Window Manager)

```swift
// AX calls MUST NOT run on @MainActor — use serial background queue
let appElement = AXUIElementCreateApplication(pid)
var windowList: AnyObject?
AXUIElementCopyAttributeValue(appElement, kAXWindowsAttribute as CFString, &windowList)
```

Set messaging timeout: `AXUIElementSetMessagingTimeout(element, 0.25)`
Coordinate conversion required: AX uses top-left origin; Cocoa uses bottom-left.

---

## 8. Vision Framework (OCR)

```swift
public actor TextRecognizer {
    public func recognizeText(in cgImage: CGImage) async throws -> [String] {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        try await handler.perform([request])
        return request.results?.compactMap { $0.topCandidates(1).first?.string } ?? []
    }
}
```

Must NOT run on MainActor. Use actor isolation.

---

## 9. MLX Swift (AI Module)

- Add via SPM: `https://github.com/ml-explore/mlx-swift`
- Apple Silicon only (falls back to slow CPU on Intel)
- Lazy evaluation: always call `eval()` before reading values
- Load quantized models (4-bit GGUF via llama.cpp or MLX format)
- `mlx-swift-examples` repo has LLM runner patterns

---

## 10. File Search / Indexing

- **FSEvents** for file system change monitoring
- **NSMetadataQuery** for Spotlight-backed search (zero disk I/O overhead)
- **MDQuery** for attribute-based queries
- All indexing on `.background` QoS queue
- Cooperative cancellation: check `Task.isCancelled` in loops

---

## 11. Clipboard Monitoring (NSPasteboard)

No push API — must poll. Poll at 500ms interval.

```swift
// Exclude sensitive items
guard !(pb.types?.contains(NSPasteboard.PasteboardType("org.nspasteboard.TransientType")) ?? false) else { return }
```

Wrap reads in `autoreleasepool` to prevent memory growth with images.

---

## 12. ScreenCaptureKit (Screen Recording)

```swift
let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
let filter = SCContentFilter(display: display, excludingApplications: [], exceptingWindows: [])
return try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: config)
```

Requires `com.apple.security.device.screen-recording` entitlement + user permission.

---

## 13. SwiftData (Persistence)

Prefer SwiftData over Core Data in 2025. Store in App Group container for sharing between app, menu bar, and LaunchAgent.

```swift
let appGroupURL = FileManager.default
    .containerURL(forSecurityApplicationGroupIdentifier: "group.com.macpowertoys.shared")!
    .appendingPathComponent("Library/Application Support/database.store")
let config = ModelConfiguration(url: appGroupURL)
let container = try ModelContainer(for: ClipboardItem.self, configurations: config)
```

Large clipboard payloads (images): store as encrypted files in App Group Cache, keep reference UUID in SwiftData.

---

## 14. Carbon Hotkeys vs CGEventTap

| | Carbon (`RegisterEventHotKey`) | CGEventTap |
|---|---|---|
| Permissions | None | Accessibility required |
| Performance | Excellent (OS-managed) | Medium |
| Risk | Low | High (blocks input if slow) |
| Scope | Activation shortcuts only | Full event manipulation |

**Architecture**: Use Carbon for activation shortcuts (no permission needed). Use CGEventTap only for modules requiring event interception (window snapping drag zones). Run CGEventTap on dedicated high-QoS queue.

