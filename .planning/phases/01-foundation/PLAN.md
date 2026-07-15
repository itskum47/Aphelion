# Phase 1: Foundation & Infrastructure

## Goal
Establish the complete project skeleton: Xcode workspace, all SPM packages, XPC targets, entitlements, CI. Every subsequent phase builds on this — must be rock-solid.

## Tasks

### 1.1 Project Structure (files + folders)
- MacPowerToys.xcworkspace
- MacPowerToys.xcodeproj (App, MenuBar, LaunchAgent, PrivHelper, BGHelper, FinderExt)
- Packages/ (Core, XPCProtocols, 15 module packages)

### 1.2 Core Package
- ServiceContainer (DI)
- Logger (os_log wrapper)
- SettingsStore (UserDefaults + App Group)
- HotkeyManager (Carbon + CGEventTap)
- ModuleProtocol + ModuleRegistry actor
- SharedModels (ClipboardItem skeleton, SettingsKey enum)

### 1.3 XPCProtocols Package
- PrivilegedHelperProtocol (writeHostsFile, secureDelete, flushDNS)
- BackgroundHelperProtocol (fileHash, fileCompress)
- XPC connection factory

### 1.4 App Shell (minimal — Phase 2 fills UI)
- AppDelegate (@MainActor, NSApplication lifecycle)
- AppOrchestrator actor (wires DI, modules, XPC)
- Info.plist (LSUIElement=YES, entitlements)
- Assets.xcassets (AppIcon placeholder)

### 1.5 LaunchAgent Target
- Stub binary that starts polling clipboard + listening hotkeys
- Info.plist for SMAppService registration

### 1.6 XPC Helper Targets
- PrivilegedHelper (stub that registers SMAppService.daemon)
- BackgroundHelper (stub NSXPCListener)

### 1.7 Entitlements
- Main app: App Groups, hardened runtime base
- LaunchAgent: inherited
- PrivHelper: com.apple.security.temporary-exception for /etc/hosts

### 1.8 CI
- .github/workflows/build.yml (build + test + lint)
- SwiftLint config (.swiftlint.yml)
- .editorconfig

## Verification
- `xcodebuild build` succeeds (all targets)
- `swift test` passes (Core + XPCProtocols)
- SwiftLint clean
