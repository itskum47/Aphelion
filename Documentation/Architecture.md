# Aphelion Architecture

Aphelion is architected as a modular Swift Package Manager (SPM) workspace. This structure ensures isolation, fast incremental builds, and strict separation of concerns.

## Directory Structure

```text
Aphelion/
├── App/                    # The macOS application target (.xcodeproj lives here)
├── Packages/
│   ├── Core/               # Shared logic: settings, DI, constants, logging
│   ├── XPCProtocols/       # Protocols for XPC service communication
│   ├── PluginSystem/       # Dynamic protocol architecture for external plugins
│   └── [15 Module Packages] # Isolated feature packages
├── Extensions/             # Finder Sync and other system extensions
└── Scripts/                # CI/CD and release automation scripts
```

## Dependency Rules

To prevent spaghetti dependencies, we strictly enforce:

1. **Modules depend ONLY on Core**: A module (e.g., `ClipboardHistory`) can import `Core`, but it cannot import `WindowManager`.
2. **Core depends on nothing**: `Core` is the foundational layer. It has zero external dependencies.
3. **App coordinates everything**: The main `App` target imports all modules and registers them with the UI and system hooks.

## State Management

Aphelion uses a combination of `@Observable` (Swift 15.0+) for reactive UI state and `SwiftData` for persistent local storage. Shared state between the main app and extensions is managed via App Groups (`group.com.yourdomain.Aphelion`).

## Privilege & XPC

Any operation requiring root or elevated privileges (e.g., terminating arbitrary processes, modifying `/etc/hosts`) is offloaded to a signed XPC Helper service. The main App process remains unprivileged.
