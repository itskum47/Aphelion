# Mac PowerToys — v1.0 Requirements

**Version**: 1.0.0
**Target**: macOS 15+ (Sequoia), Apple Silicon primary, Intel supported
**License**: MIT
**Distribution**: Homebrew Cask + GitHub Releases (DMG) + direct download

---

## Non-Functional Requirements

| ID | Requirement | Target |
|----|-------------|--------|
| NFR-01 | Cold launch (app start to menu bar icon visible) | < 300ms |
| NFR-02 | Command palette activation to results visible | < 50ms |
| NFR-03 | Idle memory usage (all modules enabled) | < 100MB |
| NFR-04 | Window snap animation time | < 100ms |
| NFR-05 | OCR region capture to clipboard ready | < 2s |
| NFR-06 | Image optimization batch (100 files) | Non-blocking; progress shown |
| NFR-07 | Clipboard history search (500 items) | < 30ms |
| NFR-08 | App crash rate | < 0.1% daily active users |
| NFR-09 | Code signing + notarization | Required for all releases |
| NFR-10 | Accessibility (VoiceOver compatibility) | Core settings + palette |

---

## Functional Requirements

### F-01: Application Shell

- F-01.1: Menu bar icon (primary access point) with no Dock icon by default (`LSUIElement = YES`)
- F-01.2: Settings window accessible from menu bar (activates .regular policy temporarily)
- F-01.3: Module enable/disable without app restart
- F-01.4: Global shortcut configuration (register/change/delete per-module shortcuts)
- F-01.5: App Group container for sharing data between processes
- F-01.6: Auto-launch at login (using `SMAppService`)
- F-01.7: Sparkle auto-update with Ed25519 signatures
- F-01.8: Onboarding flow: module selection + guided permission setup
- F-01.9: Dark/Light mode support (follows system)
- F-01.10: Crash reporter (non-cloud; logs to ~/Library/Logs/MacPowerToys/)

### F-02: Command Palette

- F-02.1: Global activation shortcut (default: `⌥Space`, configurable)
- F-02.2: Floating non-activating panel (NSPanel, `.nonactivatingPanel`) — doesn't steal focus
- F-02.3: Instant app launch (running apps first, then installed apps from Spotlight index)
- F-02.4: Real-time calculator (arithmetic + basic math expressions, e.g., "2^10 + 15%")
- F-02.5: File search (backed by NSMetadataQuery — no re-indexing needed)
- F-02.6: Clipboard history search (last 50 items inline, open full history on action)
- F-02.7: Recent files (from LSSharedFileList or Spotlight recents)
- F-02.8: System commands (sleep, lock screen, empty trash, restart, shutdown)
- F-02.9: Keyboard navigation only (↑↓ to navigate, ↵ to execute, ⎋ to dismiss)
- F-02.10: Result categories with icons and secondary text
- F-02.11: Deep-link into module UIs from palette (e.g., "JSON Formatter")
- F-02.12: Fuzzy search with ranked results (recency + frequency scoring)

### F-03: Window Manager

- F-03.1: Keyboard-driven window snapping:
  - Left/Right Half: `⌥⌘←/→`
  - Top/Bottom Half: `⌥⌘↑/↓`  
  - Fullscreen: `⌥⌘F`
  - Center (75%): `⌥⌘C`
  - Quarters (TL/TR/BL/BR): `⌥⌘U/I/J/K`
  - Two-thirds / One-third: `⌥⌘T/Y`
  - Previous/Next Display: `⌃⌥⌘←/→`
  - Maximize (restore or fullscreen): `⌥⌘↵`
- F-03.2: Mouse edge/corner snapping (drag window to screen edge)
- F-03.3: Visual overlay during drag showing target zone
- F-03.4: Multi-monitor support (per-display zones)
- F-03.5: Snap history (undo last snap with `⌥⌘Z`)
- F-03.6: Custom zone layouts (FancyZones equivalent — define grid zones)
- F-03.7: Per-application remembered layouts (window goes to saved position on open)
- F-03.8: Ignore list (exclude apps from snap behavior)

### F-04: Clipboard History

- F-04.1: Persistent clipboard history — 1000 items by default (configurable 100–10000)
- F-04.2: Text, images, files/URLs all captured
- F-04.3: Sensitive item detection (passwords — detect and skip `org.nspasteboard.TransientType`)
- F-04.4: Global access shortcut (default: `⌥⌘V`, configurable)
- F-04.5: Fast search across history (< 30ms for 1000 items)
- F-04.6: Keyboard navigation only (↑↓, ↵ to paste)
- F-04.7: Pin items (persist even when history limit exceeded)
- F-04.8: Delete individual items / clear all
- F-04.9: Paste as plain text option (strips formatting)
- F-04.10: "Smart Merge" — merge consecutive clipboard entries into one
- F-04.11: Encryption for sensitive items (AES-256 with key in Keychain)
- F-04.12: Image preview in panel
- F-04.13: SwiftData persistence in App Group container

### F-05: OCR Tools

- F-05.1: Screen region capture → recognized text copied to clipboard
- F-05.2: Activation shortcut (default: `⌥⌘O`, configurable)
- F-05.3: Crosshair selection tool (overlay similar to screenshot tool)
- F-05.4: Language auto-detection (VNRecognizeTextRequest handles this)
- F-05.5: Show recognized text in preview window before copying (with correction option)
- F-05.6: OCR from file (drag image file → extract text)
- F-05.7: OCR from clipboard image
- F-05.8: Multiple recognition languages (configurable priority list)
- F-05.9: Progress indicator during recognition
- F-05.10: Copy to clipboard, insert at cursor, or save to file — three output modes

### F-06: Image Tools

- F-06.1: Drag & drop image compression (lossless for PNG, quality-configurable for JPEG)
- F-06.2: Format conversion (PNG ↔ JPEG ↔ HEIC ↔ WebP ↔ GIF ↔ TIFF)
- F-06.3: Metadata strip (EXIF, GPS, color profile removal)
- F-06.4: Batch processing (folder drop — process all images recursively)
- F-06.5: Non-destructive — output to separate folder or with suffix by default
- F-06.6: Background removal (using Vision `VNGenerateForegroundInstanceMaskRequest` — macOS 15+)
- F-06.7: Resize / scale (pixel or percentage)
- F-06.8: Finder Quick Action integration (right-click → Compress / Convert)
- F-06.9: Progress window with per-file status and cancel button
- F-06.10: Compression statistics (before/after size, savings %)

### F-07: Power Rename

- F-07.1: Multi-file rename interface (add files via drag & drop or Finder integration)
- F-07.2: Rename modes: Find & Replace, Regex, Numbering, Case Transform, Date/Time tokens
- F-07.3: Live preview (see new names before applying)
- F-07.4: Regex syntax highlighting in search field
- F-07.5: Undo rename (store original names for 24 hours)
- F-07.6: Filter files by extension before renaming
- F-07.7: Finder extension (right-click → Power Rename)

### F-08: File Utilities

- F-08.1: Quick file info (path, size, permissions, dates, hash — MD5/SHA1/SHA256) in palette
- F-08.2: Secure delete (DoD-grade overwrite via privileged XPC helper)
- F-08.3: Batch hash calculator (drag files → see hashes)
- F-08.4: Show hidden files toggle (menu bar quick toggle)
- F-08.5: Duplicate finder (hash-based deduplication in selected folder)
- F-08.6: Archive (ZIP) + extract without Finder's broken ZIP

### F-09: Process Explorer

- F-09.1: Running processes list (PID, CPU, Memory, User) — sorted by CPU by default
- F-09.2: Real-time refresh (2s interval, configurable)
- F-09.3: Kill process (SIGTERM first, SIGKILL option)
- F-09.4: Search/filter by name or PID
- F-09.5: Open files / connections (lsof-like view) for selected process
- F-09.6: Parent/child process tree view
- F-09.7: Copy process info (PID, path, arguments)

### F-10: Port Manager

- F-10.1: List all listening ports (TCP/UDP) with owning process and PID
- F-10.2: Kill process on selected port (with confirmation dialog)
- F-10.3: Auto-refresh (5s interval)
- F-10.4: Filter by protocol / port range
- F-10.5: Quick action: open localhost URL for web server ports
- F-10.6: "What's on port X?" instant search from command palette

### F-11: Hosts Manager

- F-11.1: View current /etc/hosts with syntax highlighting (comments, directives, entries)
- F-11.2: Add/edit/delete entries via GUI (no terminal required)
- F-11.3: Enable/disable individual entries without deleting (comment/uncomment)
- F-11.4: Block lists (one-click import common ad-block / tracking block hosts)
- F-11.5: Backup before changes (timestamped in ~/Library/Application Support/MacPowerToys/)
- F-11.6: Writes via privileged XPC helper (root permissions, user prompted)
- F-11.7: Flush DNS cache after hosts file change
- F-11.8: Conflict detection (duplicate entries, IP conflicts)

### F-12: Screenshot Tools

- F-12.1: All standard capture modes: region, window, full screen, timed
- F-12.2: Annotations (arrows, text, rectangles, highlights) — post-capture
- F-12.3: Copy to clipboard or save to configurable folder
- F-12.4: Output format: PNG, JPEG, HEIC (configurable)
- F-12.5: Floating preview after capture (like macOS thumbnail, but extensible)
- F-12.6: Screen recording (via ScreenCaptureKit, MP4 output)
- F-12.7: Crop screenshot from clipboard image
- F-12.8: Delay timer (1–10 seconds)

### F-13: Developer Toolbox

- F-13.1: JSON formatter / validator (with error highlighting, collapsible tree view)
- F-13.2: UUID generator (v4, v7; batch generation configurable count)
- F-13.3: Base64 encode / decode
- F-13.4: Hash calculator (MD5, SHA-1, SHA-256, SHA-512)
- F-13.5: Color picker (click anywhere on screen → captures pixel; shows HEX, RGB, HSL, OKLCH)
- F-13.6: Regex tester (pattern + test string → highlights matches + groups)
- F-13.7: UNIX timestamp converter (now, custom → human date and vice versa)
- F-13.8: JWT decoder (paste token → see header, payload, signature status)
- F-13.9: HTTP status code reference
- F-13.10: URL encoder / decoder
- F-13.11: Diff viewer (paste two text blocks → side-by-side diff)
- F-13.12: Number base converter (binary, octal, decimal, hex)

### F-14: AI Assistant

- F-14.1: Local LLM inference (MLX Swift, quantized models — Llama 3 / Mistral / Phi-4)
- F-14.2: Model download / management UI (download, delete, set active)
- F-14.3: Model storage in ~/Library/Application Support/MacPowerToys/Models/ (outside sandbox)
- F-14.4: Optional cloud fallback: OpenAI-compatible API (user provides key, stored in Keychain)
- F-14.5: Privacy-first: no data leaves device in local mode
- F-14.6: Context modes: General chat, Code assistant, Text transform (rewrite/summarize/translate)
- F-14.7: Global activation shortcut (default: `⌥⌘A`)
- F-14.8: System clipboard integration (AI sees current clipboard content as context)
- F-14.9: Streaming output (tokens appear as generated)
- F-14.10: Conversation history (last 50 turns by default, configurable)
- F-14.11: Model size warnings (< 8GB VRAM/unified memory recommended per model)
- F-14.12: Thermal guard — pauses inference if `ProcessInfo.thermalState == .critical`

### F-15: Plugin System

- F-15.1: Swift Package-based plugin API (implement `MacPowerToysPlugin` protocol)
- F-15.2: Plugin manifest (JSON: name, version, author, permissions requested)
- F-15.3: Plugin commands available in Command Palette
- F-15.4: Plugin settings registered in Settings window
- F-15.5: Plugin Manager UI (browse, install from URL/local, enable/disable, uninstall)
- F-15.6: Plugin sandboxing (limited set of capabilities via protocol restrictions)
- F-15.7: Plugin API: read clipboard, write clipboard, open URL, show notification, store preferences
- F-15.8: Plugin development documentation + example plugin in repo

---

## Out of Scope for v1.0

- iPad / iOS companion app
- iCloud sync of settings
- Apple Watch integration
- Windows / Linux ports
- App Store distribution (too many permission limitations for v1)
