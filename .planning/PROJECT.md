# Mac PowerToys

## What This Is

Mac PowerToys is a production-grade, open-source macOS utility suite inspired by Microsoft PowerToys, Raycast, Rectangle, Maccy, and ImageOptim. It combines 15 independent, togglable feature modules — including a command palette, window manager, clipboard history, OCR, image tools, file utilities, process explorer, developer toolbox, and AI assistant — into one beautiful native macOS application built entirely in Swift 6 and SwiftUI. Designed for power users and developers who live on macOS, it feels like it was designed by Apple and performs like a system tool.

## Core Value

Give macOS power users a single, native, always-on utility suite that replaces a dozen third-party apps — fast enough to feel invisible, beautiful enough to feel native.

## Requirements

### Validated

(None yet — ship to validate)

### Active

#### Foundation & Architecture
- [ ] Native macOS 15+ application targeting Swift 6, SwiftUI, AppKit where required
- [ ] MVVM architecture with Dependency Injection and Swift Concurrency (Actors)
- [ ] Observation framework for reactive state management
- [ ] XPC services for privilege-separated background tasks
- [ ] LaunchAgent support for persistent background services
- [ ] Modular architecture: every feature is independently enable/disable-able
- [ ] Cold launch in < 300ms; idle memory < 100MB
- [ ] Full Dark Mode, Light Mode, Accent Color, Dynamic Type, Keyboard Navigation, VoiceOver
- [ ] Localization-ready (i18n/l10n strings infrastructure)
- [ ] Sandbox-compatible wherever possible; minimal entitlements

#### Module 1: Command Palette
- [ ] Global shortcut to activate palette from any app
- [ ] Instant search with fuzzy matching and natural language queries
- [ ] Application launcher (launch, switch, quit apps)
- [ ] Built-in calculator with expression evaluation
- [ ] File search with fast local index
- [ ] Terminal command runner
- [ ] Clipboard history search integration
- [ ] Bookmarks and recent files
- [ ] Developer commands (SSH, Docker, etc.)
- [ ] Plugin command hooks
- [ ] Background indexing engine that doesn't block UI

#### Module 2: Window Manager
- [ ] FancyZones-style snap zones with visual overlay
- [ ] Keyboard shortcut window snapping to predefined zones
- [ ] Grid editor for custom zone layouts
- [ ] Save and restore window layouts (named presets)
- [ ] Per-monitor layout support (different zones per display)
- [ ] Auto-arrange windows on layout activation
- [ ] Window history (undo last move/resize)
- [ ] Always-on-top toggle for any window
- [ ] Center window shortcut
- [ ] Throw window between displays

#### Module 3: Clipboard History
- [ ] Unlimited clipboard history (text, images, files, code)
- [ ] Syntax highlighting for code snippets
- [ ] Search across clipboard history
- [ ] Pin and favorite items
- [ ] Delete individual items
- [ ] Export/import clipboard history
- [ ] Encryption for sensitive clipboard data
- [ ] Cloud sync architecture (protocol defined, implementation optional)

#### Module 4: OCR
- [ ] Capture screen region for OCR
- [ ] Recognize text using Apple Vision framework
- [ ] Recognize tables and structured data
- [ ] Recognize code blocks
- [ ] Copy recognized text to clipboard
- [ ] Translate recognized text (Apple Translate integration)
- [ ] Summarize recognized text (AI integration)
- [ ] Live OCR mode (continuous capture)

#### Module 5: Image Tools
- [ ] Resize images (single and batch)
- [ ] Compress images (lossless and lossy)
- [ ] Convert between image formats (PNG, JPEG, WebP, HEIC, etc.)
- [ ] Crop and rotate images
- [ ] Background removal (Vision/ML-powered)
- [ ] Metadata viewer and editor (EXIF/IPTC)
- [ ] Batch processing with drag & drop
- [ ] Finder extension / Quick Action integration

#### Module 6: Power Rename
- [ ] Rename files with regex patterns
- [ ] Find-and-replace in filenames
- [ ] Auto-numbering (prefix/suffix with sequence)
- [ ] Prefix and suffix addition
- [ ] Date-based renaming tokens
- [ ] Case conversion (upper, lower, title, camel, snake)
- [ ] Unicode normalization support
- [ ] Live preview of rename results before applying
- [ ] Undo rename operations

#### Module 7: File Utilities
- [ ] Duplicate file finder (hash-based)
- [ ] Hash generator (MD5, SHA-1, SHA-256, SHA-512) for files
- [ ] Folder comparison (diff two directories)
- [ ] Secure delete (DoD-compliant overwrite)
- [ ] Checksum verification
- [ ] Quick Look preview for any file
- [ ] Show/hide hidden files toggle
- [ ] File permissions viewer and editor

#### Module 8: Process Explorer
- [ ] CPU usage per process with live graph
- [ ] RAM usage per process
- [ ] GPU usage per process (where API available)
- [ ] Process tree view
- [ ] Open file handles per process
- [ ] Open network ports per process
- [ ] Thread count per process
- [ ] Kill and force-kill processes
- [ ] Memory usage graph (historical)
- [ ] Live updates with configurable refresh rate

#### Module 9: Port Manager
- [ ] Display all open/listening ports with PID
- [ ] Kill process by port number
- [ ] Show open network connections
- [ ] Connection history
- [ ] Developer-friendly copy/filter actions

#### Module 10: Homebrew Manager
- [ ] Search Homebrew formulae and casks
- [ ] Install formulae/casks via GUI
- [ ] Update package lists
- [ ] Upgrade installed packages (individual and bulk)
- [ ] Cleanup (remove old versions)
- [ ] Manage Homebrew services (start/stop/restart)
- [ ] Formula info panel (deps, conflicts, description)
- [ ] Full GUI (no terminal required for common tasks)

#### Module 11: Hosts Manager
- [ ] GUI editor for /etc/hosts
- [ ] Backup and restore hosts file snapshots
- [ ] Validation (duplicate entries, invalid IP formats)
- [ ] Enable/disable entries without deleting

#### Module 12: Screenshot Tools
- [ ] Capture with automatic OCR
- [ ] Annotate screenshots (arrows, text, boxes, blur)
- [ ] Region blur/redaction tool
- [ ] Crop captured screenshots
- [ ] Screenshot history panel
- [ ] Copy, save, and share actions

#### Module 13: Developer Toolbox
- [ ] JSON formatter/validator/minifier
- [ ] YAML formatter/validator
- [ ] XML formatter/validator
- [ ] Regex tester with match highlighting
- [ ] JWT decoder/encoder
- [ ] UUID generator (v1, v4, v7)
- [ ] Base64 encode/decode
- [ ] Hash calculator (text input)
- [ ] URL encode/decode
- [ ] Text diff tool
- [ ] Cron expression explainer and builder
- [ ] Unix timestamp converter
- [ ] Color picker with HEX/RGB/HSL/SwiftUI output
- [ ] SQL formatter
- [ ] Markdown previewer

#### Module 14: AI Assistant
- [ ] Local model inference via MLX (Apple Silicon)
- [ ] llama.cpp backend fallback
- [ ] Apple Foundation Models integration (macOS 26+)
- [ ] Prompt library (saved, categorized prompts)
- [ ] Clipboard AI (analyze/transform clipboard content)
- [ ] Screenshot AI (explain/describe captured images)
- [ ] Finder AI (contextual file analysis)
- [ ] Terminal AI (explain commands, suggest fixes)
- [ ] Code explanation (paste code, get explanation)
- [ ] Privacy-first: no mandatory cloud, no telemetry

#### Module 15: Plugin System
- [ ] Plugin SDK with documented API
- [ ] Hot reload during development
- [ ] Plugin permission model
- [ ] Example plugins bundled
- [ ] Plugin discovery/installation UI

#### Finder Integration
- [ ] Finder Sync extension for contextual overlays
- [ ] Right-click context menu Quick Actions
- [ ] macOS Services registration

#### Menu Bar
- [ ] Status bar icon with popover
- [ ] Quick access to clipboard history
- [ ] Global shortcuts overview
- [ ] Update checking
- [ ] Quick actions for most-used tools

#### Settings
- [ ] Native Settings window (SwiftUI Settings scene)
- [ ] Per-module enable/disable toggles
- [ ] Global shortcut configuration
- [ ] Theme / accent color preferences
- [ ] Performance tuning options
- [ ] Privacy controls per feature
- [ ] Update channel selection (stable, beta)
- [ ] Experimental features flag

#### Updater
- [ ] Sparkle framework integration
- [ ] Automatic update checks (configurable)
- [ ] Release channel selection
- [ ] Delta updates where possible

#### Security
- [ ] Code signing ready (Developer ID entitlements)
- [ ] Notarization pipeline in CI/CD
- [ ] Least-privilege entitlement model
- [ ] Encryption for sensitive stored data
- [ ] No telemetry collected by default
- [ ] Privacy permission prompts

#### Testing & Quality
- [ ] Unit test suite for all business logic
- [ ] UI tests for critical user flows
- [ ] Snapshot tests for SwiftUI views
- [ ] Performance benchmarks (launch time, memory, CPU)
- [ ] Accessibility tests (VoiceOver, keyboard nav)
- [ ] SwiftLint and SwiftFormat enforced in CI

#### CI/CD
- [ ] GitHub Actions workflow (lint + build + test + release)
- [ ] Automated DMG generation
- [ ] Notarization step in release pipeline
- [ ] Automated version bumping

#### Documentation
- [ ] README with feature overview and screenshots
- [ ] Architecture guide
- [ ] Contributing guide
- [ ] Plugin development guide
- [ ] API documentation
- [ ] Roadmap document

### Out of Scope

- Electron/Flutter/React Native/web views — Not native; expressly excluded by spec
- Windows/Linux builds — macOS-only by design
- Mandatory cloud subscription — Privacy-first; cloud is opt-in architecture only
- Built-in telemetry/analytics — No telemetry by default, ever
- iOS/iPadOS app — Desktop-first; may revisit post v1
- Third-party analytics SDKs — Privacy constraint

## Context

Project starts from scratch in `/Users/kumarmangalam/Desktop/Projects/Aphelion`. Developer is on macOS with Apple Silicon. Vision: a GitHub-star-worthy open source project that becomes the definitive macOS utility suite with Apple-quality software standards.

Key technical context:
- Swift 6 strict concurrency mandatory (no legacy workarounds)
- Apple Vision framework for OCR (VNRecognizeTextRequest)
- MLX Swift for local LLM inference on Apple Silicon
- Sparkle 2.x for updates
- XPC services required for: Hosts Manager (root writes), Secure Delete, Screen Recording
- Accessibility API required for Window Manager
- Finder Sync extension runs in separate process
- LaunchAgent for always-running background services (clipboard monitor, indexer)
- Xcode workspace with multiple targets (app, XPC services, extensions, tests)

## Constraints

- **Platform**: macOS 15+ only — leverages latest APIs
- **Language**: Swift 6 exclusively
- **Performance**: Cold launch < 300ms; idle memory < 100MB — non-negotiable
- **Security**: Sandboxed where possible; XPC for privileged operations
- **Design**: Apple HIG compliance — no custom chrome
- **Architecture**: Every module must be independently removable
- **Build**: Standard Xcode project with Swift Package Manager

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Swift 6 strict concurrency | Future-proof, eliminates data races, Apple direction | — Pending |
| Observation framework (not Combine) | Native to Swift, simpler than Combine | — Pending |
| SwiftUI-first, AppKit bridged | Maximum Apple HIG compliance | — Pending |
| XPC for privileged operations | Least-privilege principle | — Pending |
| MLX for local AI | Apple Silicon native, no cloud dependency | — Pending |
| Sparkle for updates | Industry standard for macOS | — Pending |
| SPM for dependencies | Native toolchain | — Pending |
| Fine-grained phase planning | 15 modules + infrastructure = many focused phases | — Pending |

---
*Last updated: 2026-07-13 after initialization from comprehensive spec*
