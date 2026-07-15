# Research Summary — Mac PowerToys

## Stack

**Language**: Swift 6 (strict concurrency mandatory from day 1)
**UI**: SwiftUI + AppKit bridges (NSPanel, NSStatusItem, NSWindow for system-level UI)
**Architecture**: SPM local packages for 15 modules + Core + XPCProtocols
**IPC**: NSXPCConnection with SMAppService (macOS 13+) — replaces deprecated SMJobBless
**Persistence**: SwiftData in shared App Group container (`group.com.macpowertoys.shared`)
**AI**: MLX Swift (Apple Silicon) + llama.cpp fallback; no mandatory cloud
**Updates**: Sparkle 2.x (Ed25519 signed, delta updates)
**Hotkeys**: Carbon RegisterEventHotKey for activation (no permissions), CGEventTap for interception (needs Accessibility)
**Screen**: ScreenCaptureKit (macOS 12.3+) for captures/OCR input
**OCR**: Apple Vision VNRecognizeTextRequest (actor-isolated, async)
**File Watch**: FSEvents + NSMetadataQuery (Spotlight-backed search)
**Clipboard**: NSPasteboard polling (500ms) in LaunchAgent, autoreleasepool on reads

## Table Stakes (Must Ship in v1)
1. Command Palette with app launch + calculator + file search
2. Window Manager with keyboard snapping (halves/quarters/fullscreen/center)
3. Clipboard History (text + images, search, keyboard navigation)
4. OCR region capture → clipboard
5. Developer Toolbox (JSON, UUID, Base64, Hash, Color Picker minimum)
6. Global hotkey configuration
7. Menu bar icon + quick access
8. Native Settings window with per-module toggles
9. Sparkle auto-updates
10. Onboarding with guided permission setup

## Watch Out For (Top Pitfalls)

1. **AX calls on MainActor** → immediate UI freeze. Always use serial background queue.
2. **NSStatusItem ARC release** → icon disappears. Store as strong property.
3. **XPC connection not recreated after sleep/crash** → silent failure. Set `invalidationHandler`.
4. **Team ID mismatch across nested binaries** → XPC connection refused. All must share Team ID.
5. **NSPasteboard image reads without autoreleasepool** → memory leak over time.
6. **CGEventTap timeout** → system disables hotkeys. Callback must return in microseconds.
7. **@Observable mutations off MainActor** → runtime warning + potential UI desync.
8. **Hardened Runtime + nested binaries** → notarization failure. All targets need `--options runtime`.
9. **Accessibility prompt without explanation** → high denial rate. Educate first, then prompt.
10. **SwiftUI List with 1000+ items** → scroll lag. Use LazyVStack + pagination.

## Build Order

```
Phase 1: Foundation
  → Core package (DI, logging, settings protocols)
  → XPC infrastructure (protocols, connections, helper targets)
  → LaunchAgent target
  → App shell (lifecycle, module registry, menu bar skeleton)
  → Git, CI/CD, SwiftLint, GitHub Actions

Phase 2: Core Features (parallel after Phase 1)
  → Clipboard History (most foundational — used by other modules)
  → Command Palette (entry point to everything)
  → Window Manager (most visible feature)

Phase 3: Developer Tools (parallel)
  → Developer Toolbox (no permissions needed, quick win)
  → OCR Tools
  → Screenshot Tools

Phase 4: System Utilities (require elevated permissions)
  → Hosts Manager (privileged XPC)
  → Port Manager
  → Process Explorer

Phase 5: Power Tools
  → Image Tools + Power Rename + File Utilities

Phase 6: Advanced
  → Homebrew Manager
  → AI Assistant (MLX integration)
  → Plugin System

Phase 7: Polish & Distribution
  → Finder Integration (FinderSync extension)
  → Sparkle notarization pipeline
  → Full test suite
  → Documentation & README
```

## Key Architecture Decision

**Do not build a monolith.** Each module is an independent SPM package with its own:
- Tests
- Models
- ViewModels
- Views

The main app is a thin shell that hosts modules. This is the key to:
- Fast compile times (parallel SPM builds)
- Module enable/disable without app restart
- Plugin system that mirrors internal module API
- GitHub contributions (contributors own a module, not the whole codebase)
