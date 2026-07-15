# Mac PowerToys — Implementation Roadmap

## Milestone 1 (Current): v1.0.0

**Goal**: Full production-ready release with all 15 modules.

---

## Phases

### Phase 1: Foundation & Infrastructure
**Estimate**: 5 days
**Parallelizable**: No (all other phases depend on this)

**Tasks**:
1. Xcode workspace + project structure (App, MenuBar, LaunchAgent, XPC, FinderExtension targets)
2. Core SPM package (DI container, logging with `os_log`, settings protocols)
3. XPCProtocols SPM package (shared Codable types for all XPC communication)
4. PrivilegedHelper XPC target (SMAppService daemon registration, plist)
5. BackgroundHelper XPC target (sandboxed background operations)
6. LaunchAgent target (clipboard monitor + hotkey listener shell)
7. App Group entitlements + container setup (`group.com.macpowertoys.shared`)
8. SwiftData stack initialization (shared container, migration-safe setup)
9. Global hotkey infrastructure (Carbon + CGEventTap hybrid)
10. Module registry actor (enable/disable modules dynamically)
11. GitHub Actions CI (build + test on macOS 15, SwiftLint, codesign verification)
12. SwiftLint + .editorconfig + git hooks

**Deliverables**: Compiling workspace, passing CI, DI + XPC + hotkey infrastructure wired up.

---

### Phase 2: App Shell & Menu Bar
**Estimate**: 3 days
**Depends on**: Phase 1
**Parallelizable**: No

**Tasks**:
1. Menu bar icon (NSStatusItem, strong reference, popover with SwiftUI content)
2. Menu bar quick-action panel (module shortcuts, status indicators)
3. Settings window (SwiftUI, per-module toggles, shortcut configuration)
4. Onboarding flow (module selection wizard, guided permission requests)
5. LSUIElement = YES + activation policy toggle for settings window
6. Auto-launch toggle (SMAppService.agent)
7. Sparkle integration (updater controller, Ed25519 key pair, appcast URL)
8. App-wide color scheme + design tokens (accent color, typography, spacing)
9. Crash log writer (file-based, ~/Library/Logs/MacPowerToys/)
10. "About" panel

**Deliverables**: Full app shell, settings window, onboarding, menu bar — no modules yet but fully navigable.

---

### Phase 3a: Command Palette
**Estimate**: 4 days
**Depends on**: Phase 2

**Tasks**:
1. NSPanel-based floating overlay (nonactivatingPanel, always-on-top, centered)
2. Search field with instant response (< 50ms target)
3. App launcher (running apps, Spotlight-indexed installed apps)
4. Calculator engine (expression parser — arithmetic + % ^ functions)
5. NSMetadataQuery file search (filename + path search)
6. Recent files integration
7. System commands (sleep, lock, trash, restart, shutdown)
8. Result rendering (icon, primary text, secondary text, keyboard hint)
9. Keyboard-only navigation (↑↓↵⎋)
10. Fuzzy matching algorithm (score by recency × frequency)
11. Palette extensibility hook (modules register command providers)
12. Deep-link routing (modules advertise commands)
13. Unit tests for: calculator, fuzzy match, result ranking

**Deliverables**: Fully functional Command Palette, command provider protocol for modules.

---

### Phase 3b: Clipboard History (parallel with 3a)
**Estimate**: 4 days
**Depends on**: Phase 2

**Tasks**:
1. NSPasteboard polling (500ms, LaunchAgent, autoreleasepool)
2. Sensitive item detection (TransientType + Conceal check)
3. SwiftData models (ClipboardItem: id, type, textContent, imageRef, timestamp, pinned, encrypted)
4. Image storage (save to App Group cache, store UUID reference in SwiftData)
5. AES-256 encryption for sensitive items (key in Keychain)
6. Clipboard panel UI (SwiftUI, keyboard navigation, search)
7. Paste as plain text action
8. Pin/delete actions
9. "Smart Merge" consecutive entries logic
10. Integration with Command Palette (clipboard search results)
11. Performance: LazyVStack + pagination (100 items rendered, load more on scroll)
12. Unit tests for: dedup, encryption, sensitive detection, search

**Deliverables**: Fully functional Clipboard History with encryption and Command Palette integration.

---

### Phase 4a: Window Manager (parallel with 4b, 4c)
**Estimate**: 5 days
**Depends on**: Phase 2

**Tasks**:
1. AX permission check + educational prompt flow
2. Serial background queue for all AX calls (never MainActor)
3. Window snap engine (calculate target frame for all snap positions)
4. Coordinate conversion (AX top-left ↔ Cocoa bottom-left, multi-monitor)
5. All keyboard shortcuts (halves, quarters, thirds, fullscreen, center, display move)
6. AXUIElement read (position, size, title, pid) + write (position, size)
7. Mouse edge detection (CGEventTap — drag near screen edge → show overlay)
8. Visual zone overlay (NSPanel, semi-transparent, appears during drag)
9. Snap history (last 10 positions per window) + undo (⌥⌘Z)
10. Custom zone editor UI (FancyZones equivalent)
11. Per-app remembered positions
12. Ignore list management
13. Unit tests for: coordinate conversion, frame calculation, snap history

**Deliverables**: Full window snapping system with keyboard + mouse, overlays, undo, custom zones.

---

### Phase 4b: Developer Toolbox (parallel with 4a, 4c)
**Estimate**: 3 days
**Depends on**: Phase 2

**Tasks**:
1. JSON formatter (parser, syntax-highlighted tree view, error display, format button)
2. UUID generator (v4, v7, batch, copy all)
3. Base64 encode/decode
4. Hash calculator (MD5, SHA-1, SHA-256, SHA-512 — CommonCrypto)
5. Color picker (CGEventTap pixel capture, color space conversion, all format outputs)
6. Regex tester (NSRegularExpression, match highlighting, group display)
7. UNIX timestamp converter
8. JWT decoder (base64url decode, JSON display, signature note)
9. URL encoder/decoder
10. Number base converter (2/8/10/16)
11. HTTP status codes reference
12. Diff viewer (longest-common-subsequence algorithm)
13. Command Palette integration (all tools accessible from palette)
14. Unit tests for all converters and parsers

**Deliverables**: 12-tool developer toolbox, all palette-accessible.

---

### Phase 4c: OCR Tools (parallel with 4a, 4b)
**Estimate**: 2 days
**Depends on**: Phase 2

**Tasks**:
1. Screen permission check + prompt flow
2. Region selection overlay (crosshair cursor, rubber-band selection)
3. ScreenCaptureKit capture (selected region → CGImage)
4. VNRecognizeTextRequest actor (isolated, async, accurate mode)
5. Preview window with recognized text (editable before copy)
6. Three output modes: clipboard, insert at cursor, save to file
7. Drag-file input (drop image → OCR)
8. Clipboard image input
9. Language priority list in settings
10. Unit tests for: text recognition pipeline mock

**Deliverables**: OCR with region selection, preview, three output modes.

---

### Phase 5a: Image Tools (parallel with 5b, 5c)
**Estimate**: 3 days
**Depends on**: Phase 2

**Tasks**:
1. Drag & drop receiver (multiple files, folders)
2. Image pipeline actor (non-blocking processing queue)
3. Compression (PNG: vImageDeflate / libpng; JPEG: ImageIO quality parameter)
4. Format conversion (ImageIO for all conversions — PNG/JPEG/HEIC/WebP/TIFF)
5. EXIF/metadata strip (ImageIO properties dictionary)
6. Background removal (VNGenerateForegroundInstanceMaskRequest — macOS 15+)
7. Resize / scale (Accelerate vImage for performance)
8. Progress window (per-file status, overall progress, cancel)
9. Statistics display (before/after size, savings %)
10. Finder Quick Action extension integration (wrapper action)
11. Unit tests for: pipeline, stats calculation

---

### Phase 5b: Power Rename (parallel with 5a, 5c)
**Estimate**: 3 days
**Depends on**: Phase 2

**Tasks**:
1. File drop receiver
2. Rename engine: Find & Replace, Regex, Numbering, Case, Date/Time tokens
3. Regex syntax highlighting (NSTextStorage + NSLayoutManager)
4. Live preview (compare current ↔ new side-by-side)
5. Undo system (store original → new mapping, 24hr TTL)
6. Extension filter UI
7. Finder extension (right-click → Power Rename)
8. Unit tests for: all rename modes, regex engine, undo

---

### Phase 5c: Screenshot Tools (parallel with 5a, 5b)
**Estimate**: 3 days
**Depends on**: Phase 2

**Tasks**:
1. Screen recording permission check + prompt
2. All capture modes (region, window, full screen, timed) via ScreenCaptureKit
3. Annotation tool (NSBezierPath drawing layer — arrows, text, rects, highlights)
4. Floating preview window (thumbnail, open, copy, dismiss)
5. Save to configurable folder
6. Format selection (PNG/JPEG/HEIC)
7. Screen recording (CMSampleBuffer capture → AVAssetWriter → MP4)
8. Delay timer
9. Clipboard crop tool (take clipboard image → open in annotator with crop handles)

---

### Phase 6a: Process Explorer (parallel with 6b, 6c)
**Estimate**: 2 days
**Depends on**: Phase 2

**Tasks**:
1. Process list reader (sysctl + proc_info — no root needed for most fields)
2. Real-time update actor (2s refresh cycle)
3. SwiftUI table (PID, Name, CPU%, Memory, User, Status)
4. Kill process (SIGTERM/SIGKILL with confirmation)
5. Open files/connections view (posix_spawn lsof or /proc equiv via sysctl)
6. Process tree view (parent/child relationships)
7. Search/filter
8. Command Palette integration: "kill <name>" command

---

### Phase 6b: Port Manager (parallel with 6a, 6c)
**Estimate**: 2 days
**Depends on**: Phase 2

**Tasks**:
1. Port reader (getifaddrs + sysctl KERN_PROC — lists listening sockets)
2. Table: Port, Protocol, Process, PID, State
3. Auto-refresh (5s cycle)
4. Kill-by-port action (with confirmation + SIGTERM → SIGKILL flow)
5. Open localhost URL action (http://localhost:<port>)
6. Protocol/range filter
7. Command Palette: "port <number>" → shows result inline

---

### Phase 6c: Hosts Manager (parallel with 6a, 6b)
**Estimate**: 2 days
**Depends on**: Phase 2

**Tasks**:
1. Hosts file parser (handle comments, inline comments, IPv4/IPv6, localhost)
2. Syntax-highlighted display (NSTextView with color attributes)
3. Add/edit/delete entries (GUI form — no raw editing needed, though raw mode option)
4. Enable/disable individual entries (comment/uncomment)
5. Block list import (download common lists, parse, merge)
6. Privileged XPC write flow (request authorization → helper writes /etc/hosts)
7. DNS flush after write (dscacheutil -flushcache via privileged helper)
8. Backup before write (~/Library/Application Support/MacPowerToys/HostsBackups/)
9. Conflict detection
10. Unit tests for: parser, conflict detection

---

### Phase 7: File Utilities
**Estimate**: 2 days
**Depends on**: Phase 2

**Tasks**:
1. Quick file info (NSFileManager attributes, hash computation, permissions display)
2. Secure delete (DOE/DoD overwrite pattern via privileged XPC)
3. Batch hash calculator (drop files → MD5/SHA table)
4. Hidden files toggle (NSMetadataQuery `com.apple.finder.ShowAllFiles` + Finder relaunch)
5. Duplicate finder (xxHash-based deduplication in folder, SwiftUI results)
6. Archive: ZIP compress (ZipFoundation) + extract (ZipFoundation)

---

### Phase 8: Homebrew Manager
**Estimate**: 3 days
**Depends on**: Phase 2

**Tasks**:
1. Homebrew detection (check /usr/local/bin/brew and /opt/homebrew/bin/brew)
2. Installed packages list (brew list --json=v2 parsed)
3. Outdated packages list (brew outdated --json=v2)
4. Install / update / uninstall with real-time terminal-style output (Process)
5. Search packages (brew search via API or local formula cache)
6. Cask support (apps — separate tab)
7. Service manager (brew services list — start/stop/restart)
8. Update/upgrade all button (with confirmation)
9. Progress tracking (Process output streaming to SwiftUI view)

---

### Phase 9: AI Assistant
**Estimate**: 5 days
**Depends on**: Phase 2

**Tasks**:
1. MLX Swift integration (via SPM)
2. Model manager UI (download models with progress, select active, delete, disk usage)
3. Model loader actor (lazy load, unload after 5min idle to free memory)
4. Inference actor (streaming token generation, cancellation support)
5. Thermal guard (pause generation on `.serious`/`.critical` thermalState)
6. Chat UI (streaming output, conversation history, clear)
7. OpenAI-compatible API fallback (URLSession, user-provided key, Keychain storage)
8. Context modes: General, Code, Transform (rewrite/summarize/translate)
9. Clipboard context integration
10. Global activation shortcut (⌥⌘A)
11. Privacy disclosure (clearly shown when using local vs cloud)

---

### Phase 10: Plugin System
**Estimate**: 4 days
**Depends on**: Phase 3a (Command Palette hooks), Phase 2

**Tasks**:
1. MacPowerToysPlugin protocol definition (in PluginSystem package)
2. Plugin manifest schema (JSON: id, name, version, author, permissions)
3. Plugin loader (scan ~/Library/Application Support/MacPowerToys/Plugins/)
4. Capability sandbox (plugins get restricted API surface, no raw filesystem access)
5. Command Palette integration (plugin commands appear in results)
6. Settings integration (plugin settings section auto-generated from manifest)
7. Plugin Manager UI (install from URL/local, enable/disable, uninstall)
8. Example plugin (Hello World + clipboard reader demo)
9. Plugin development documentation (in repo /docs/plugin-api.md)

---

### Phase 11: Finder Integration & Polish
**Estimate**: 3 days
**Depends on**: All feature phases

**Tasks**:
1. FinderSync extension target (context menu items)
2. Quick Actions: Compress Image, Power Rename, Secure Delete, OCR, Copy Path
3. Full VoiceOver audit (Settings window + Command Palette)
4. Dynamic Type / text size adaptation
5. Reduce Motion support (skip animations when accessibility pref enabled)
6. Performance profiling (Instruments — Time Profiler + Allocations + Leaks)
7. Memory audit (verify < 100MB idle)
8. Cold launch profiling (verify < 300ms)

---

### Phase 12: Release Engineering
**Estimate**: 2 days
**Depends on**: Phase 11

**Tasks**:
1. Notarization pipeline (GitHub Actions: sign → notarize → staple)
2. DMG creation (create-dmg with custom background + icon layout)
3. Homebrew Cask formula (cask tap PR)
4. Sparkle appcast.xml generation script
5. GitHub Release automation (tag → build → sign → notarize → upload DMG + appcast)
6. README.md (GIF demos, feature list, install instructions, comparison table)
7. CONTRIBUTING.md (module contribution guide, plugin SDK intro)
8. LICENSE (MIT)
9. Code of Conduct
10. docs/ folder (plugin API, architecture overview, module guide)

---

## Dependency Graph

```
Phase 1 (Foundation)
  └── Phase 2 (App Shell)
        ├── Phase 3a (Command Palette) ─────────────────────────┐
        ├── Phase 3b (Clipboard History) ────────────────────────┤
        ├── Phase 4a (Window Manager) ┐                          │
        ├── Phase 4b (Developer Toolbox) ┤ (parallel group)      │
        ├── Phase 4c (OCR Tools) ┘                              │
        ├── Phase 5a (Image Tools) ┐                             │
        ├── Phase 5b (Power Rename) ┤ (parallel group)           │
        ├── Phase 5c (Screenshot Tools) ┘                        │
        ├── Phase 6a (Process Explorer) ┐                        │
        ├── Phase 6b (Port Manager) ┤ (parallel group)           │
        ├── Phase 6c (Hosts Manager) ┘                           │
        ├── Phase 7 (File Utilities)                             │
        ├── Phase 8 (Homebrew Manager)                           │
        ├── Phase 9 (AI Assistant)                               │
        ├── Phase 10 (Plugin System) ◄────────────────────────────┘
        └── Phase 11 (Finder Integration & Polish)
              └── Phase 12 (Release Engineering)
```
