# macOS Utility Suite — Critical Pitfalls

## 1. Sandbox & Entitlements

### P1.1: AX + Clipboard break sandbox
**Warning**: Console shows `Sandbox: macpowertoys deny mach-lookup`
**Prevention**: Route through XPC service. Never fight the sandbox — architect around it.
**Phase**: Foundation (Phase 1)

### P1.2: Hardened Runtime + Notarization
**Warning**: Binary fails to launch after Gatekeeper check; error code SIGKILL
**Prevention**: All targets must use `--options runtime` in code signing. Nested bundles (XPC, helpers, FinderExtension) must ALL be signed with same Team ID.
**Phase**: CI/CD setup (Phase 2)

### P1.3: Over-privileged entitlements = App Store rejection
**Prevention**: Use NSOpenPanel instead of `com.apple.security.temporary-exception.files.absolute-path.read-write` wherever possible. Use App Groups for data sharing.
**Phase**: Design (Phase 1)

---

## 2. Accessibility API Pitfalls

### P2.1: AX calls block MainActor → UI freeze
**Warning**: App hangs during window manipulation; Xcode Main Thread Checker fires
**Prevention**: ALL AX API calls run on a dedicated serial background queue, never `@MainActor`.
```swift
let axQueue = DispatchQueue(label: "com.macpowertoys.accessibility", qos: .userInitiated)
// Set timeout to prevent indefinite blocking:
AXUIElementSetMessagingTimeout(element, 0.25)
```
**Phase**: Window Manager module

### P2.2: Some apps block AX access
**Prevention**: Graceful fallback. Browsers (incognito), password managers, system apps may return `kAXErrorCannotComplete`. Never crash — log and skip.
**Phase**: Window Manager module

### P2.3: Permission prompt timing = high denial rate  
**Prevention**: Show educational screen BEFORE calling `AXIsProcessTrustedWithOptions`. Explain what the feature does. Provide System Settings deep-link fallback:
```swift
let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
NSWorkspace.shared.open(url)
```
**Phase**: Onboarding / Settings

### P2.4: Stale permissions after app update
**Warning**: System Settings shows permission enabled but app still fails
**Prevention**: On launch, programmatically verify `AXIsProcessTrusted()` and guide user to remove/re-add if broken.
**Phase**: Settings module

---

## 3. Swift 6 Concurrency

### P3.1: MainActor isolation with AppKit delegates
**Warning**: Compiler error `sending 'self' risks causing data races`
**Prevention**: Mark entire controller/delegate classes with `@MainActor`. Use `@preconcurrency import AppKit` in mixed files.
**Phase**: Foundation (all modules)

### P3.2: Actor reentrancy → duplicate state
**Warning**: Clipboard history gets duplicates; indexer indexes same file twice
**Prevention**: Cache the `Task` reference, not the result. Check `cache[key]` BEFORE creating a Task, and store the Task immediately (not after await).
**Phase**: Clipboard History, Command Palette

### P3.3: NSImage/NSAttributedString not Sendable
**Warning**: Compiler error `Type 'NSImage' does not conform to 'Sendable'`
**Prevention**: Pass `Data` or `CGImage` across actor boundaries; create NSImage only on MainActor.
**Phase**: All modules handling images

### P3.4: @Observable mutations from background threads
**Warning**: Runtime warning `Publishing changes from background threads is not supported`
**Prevention**: Apply `@MainActor` to all `@Observable` model classes used by SwiftUI.
**Phase**: All ViewModels

---

## 4. XPC Service Pitfalls

### P4.1: Connection silently dies after sleep/memory pressure
**Warning**: XPC calls fail permanently after Mac wakes from sleep
**Prevention**: Set `invalidationHandler` to nil out the connection so next call recreates it.
```swift
connection.invalidationHandler = { [weak self] in
    self?.connection = nil
}
```
**Phase**: XPC infrastructure (Phase 1)

### P4.2: XPC helper crashes = silent failure
**Warning**: Main app shows no error; XPC just stops responding
**Prevention**: Use `os_log` extensively in helpers. Monitor via: `log stream --predicate 'subsystem == "com.macpowertoys.helper"'`
**Phase**: All XPC modules

### P4.3: Team ID mismatch = connection refused
**Warning**: XPC connection never establishes; no error shown to user
**Prevention**: All binaries — app, XPC services, LaunchAgent, extensions — MUST share same Team ID. Verify in CI: `codesign -dv target 2>&1 | grep TeamIdentifier`
**Phase**: Foundation / CI

### P4.4: NSSecureCoding required for XPC
**Prevention**: All models crossing XPC must implement `NSSecureCoding`. Enable `requiresSecureCoding = true` on NSXPCInterface.
**Phase**: XPC infrastructure (Phase 1)

---

## 5. Performance Pitfalls

### P5.1: SwiftUI List with 1000+ clipboard items → lag
**Warning**: Scroll lag in clipboard history panel
**Prevention**: Display maximum 100 items, load more on scroll. Use `LazyVStack`. Ensure `Identifiable` uses stable UUID, not content hash.
**Phase**: Clipboard History module

### P5.2: NSPasteboard reads leak memory with images
**Warning**: App memory grows unbounded when copying large images
**Prevention**: Wrap ALL pasteboard reads in `autoreleasepool {}`. Check `types` array first before reading large data.
**Phase**: Clipboard monitor (Foundation/LaunchAgent)

### P5.3: CGEventTap timeout → system disables it
**Warning**: Global shortcuts stop working; Console shows `kCGEventTapDisabledByTimeout`
**Prevention**: Event callback must return in microseconds. Immediately copy key code, return event, process async.
**Phase**: Hotkey system / Window Manager

### P5.4: Background indexer causes thermal throttling
**Warning**: Fan noise; Instruments shows high CPU on background queue
**Prevention**: `.background` QoS on indexing queue. Watch `ProcessInfo.thermalState` and pause if `.serious` or `.critical`.
**Phase**: Command Palette (indexer)

---

## 6. Menu Bar Pitfalls

### P6.1: NSStatusItem disappears (ARC release)
**Warning**: Menu bar icon shows then immediately vanishes
**Prevention**: Store `NSStatusItem` as strong property on a long-lived object (AppDelegate or dedicated coordinator).
**Phase**: Menu Bar target

### P6.2: SwiftUI popover wrong size
**Warning**: Popover clips content or shows as 0×0 on first open
**Prevention**: Explicit `.frame(width:height:)` on root SwiftUI view inside popover. Set `NSHostingController` view's frame explicitly.
**Phase**: Menu Bar target

### P6.3: LSUIElement = YES + Settings window input broken
**Warning**: Text fields in Settings window don't receive keyboard input
**Prevention**: Toggle activation policy when showing settings window:
```swift
NSApp.setActivationPolicy(.regular)
NSApp.activate(ignoringOtherApps: true)
// On close:
NSApp.setActivationPolicy(.accessory)
previousApp?.activate(options: .activateIgnoringOtherApps)
```
**Phase**: Settings window

---

## 7. Distribution Pitfalls

### P7.1: Sparkle + Sandboxed app = silent update failure
**Prevention**: Bundle Sparkle's `Autoupdate.app` helper in `Contents/Helpers/`. Sign with `com.apple.security.inherited` entitlement. Use Ed25519 (not deprecated DSA).
**Phase**: Release pipeline

### P7.2: Notarization fails on nested binaries
**Prevention**: `codesign --deep --force` ALL nested bundles before notarizing. XPC services, LaunchAgents, extensions all need their own signing step. Verify with: `codesign --verify --deep --verbose=2 MacPowerToys.app`
**Phase**: CI/CD

### P7.3: Gatekeeper quarantine on download
**Prevention**: Always notarize before distribution. Provide Homebrew Cask as primary install path (automatically handles quarantine clearing).
**Phase**: Release pipeline

---

## 8. Testing Pitfalls

### P8.1: Accessibility permission in CI = UI test failure
**Prevention**: Modify TCC database on CI runner (requires admin/SIP-disabled VM). Alternatively, mock AX calls behind a protocol.
**Phase**: CI/CD setup

### P8.2: Snapshot tests fail across Intel / Apple Silicon
**Prevention**: Use precision threshold (≥ 0.98). Pin snapshot tests to specific OS version in CI. Store separate reference images per architecture if needed.
**Phase**: Testing setup

### P8.3: XPC testing in unit tests
**Prevention**: Mock XPC behind protocols. Don't test actual XPC connections in unit tests — test in integration/UI tests with full app launch.
**Phase**: Testing setup

