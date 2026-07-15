# ⚡ Mac PowerToys

<div align="center">

**A powerful, open-source macOS utility toolkit — inspired by Microsoft PowerToys, built for Mac.**

[![Build](https://github.com/macpowertoys/macpowertoys/actions/workflows/build.yml/badge.svg)](https://github.com/macpowertoys/macpowertoys/actions)
[![Swift](https://img.shields.io/badge/Swift-6.0-orange.svg)](https://swift.org)
[![macOS](https://img.shields.io/badge/macOS-15.0+-blue.svg)](https://www.apple.com/macos/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Stars](https://img.shields.io/github/stars/macpowertoys/macpowertoys?style=social)](https://github.com/macpowertoys/macpowertoys)

</div>

---

## What is Mac PowerToys?

Mac PowerToys is a free, open-source collection of 15 utility modules for macOS, combining the best features of:

| Tool | What we took from it |
|------|---------------------|
| **Microsoft PowerToys** | FancyZones, PowerRename, Color Picker, File utilities |
| **Raycast** | Command Palette, extensibility, speed |
| **Rectangle / Magnet** | Window snapping, keyboard shortcuts |
| **Maccy** | Clipboard history, encryption, search |
| **ImageOptim** | Lossless compression, format conversion |

All in **one native app**. No subscriptions. No cloud accounts. No Electron. Pure Swift.

---

## Modules

| # | Module | Description | Shortcut |
|---|--------|-------------|----------|
| 1 | ⚡ **Command Palette** | App launcher, calculator, file search | `⌥Space` |
| 2 | 📋 **Clipboard History** | Encrypted history with image support | `⌥⌘V` |
| 3 | 🪟 **Window Manager** | FancyZones-style keyboard snapping | `⌥⌘←/→/↑/↓` |
| 4 | 👁 **OCR Tools** | Capture text from anywhere on screen | `⌥⌘O` |
| 5 | 🖼 **Image Tools** | Compress, convert, remove backgrounds | Finder |
| 6 | ✏️ **Power Rename** | Batch rename with regex + preview | Finder |
| 7 | 📁 **File Utilities** | Secure delete, hashes, deduplication | Finder |
| 8 | 📊 **Process Explorer** | Real-time process monitor + kill | Command Palette |
| 9 | 🔌 **Port Manager** | View/kill processes by port | Command Palette |
| 10 | 🌐 **Hosts Manager** | GUI /etc/hosts editor, block lists | Settings |
| 11 | 📸 **Screenshot Tools** | Capture, annotate, record | `⌥⌘4` |
| 12 | 🔧 **Developer Toolbox** | JSON, UUID, hash, color picker, regex | Command Palette |
| 13 | 🍺 **Homebrew Manager** | Browse, install, update packages | Settings |
| 14 | 🤖 **AI Assistant** | Local LLM inference (privacy-first) | `⌥⌘A` |
| 15 | 🧩 **Plugin System** | Community-extensible architecture | Settings |

---

## Installation

### Homebrew (Recommended)

```bash
brew install --cask mac-powertoys
```

### Direct Download

Download the latest `.dmg` from [GitHub Releases](https://github.com/macpowertoys/macpowertoys/releases).

---

## Requirements

- macOS 15.0 Sequoia or later
- Apple Silicon (M1/M2/M3) recommended; Intel Mac supported
- Xcode 16+ for building from source

---

## Building from Source

```bash
# Clone
git clone https://github.com/macpowertoys/macpowertoys.git
cd macpowertoys

# Open workspace in Xcode
open MacPowerToys.xcworkspace

# Or build from command line
swift build --package-path Packages/Core
```

---

## Architecture

Mac PowerToys is built as a **modular Swift Package Manager workspace**:

```
MacPowerToys.xcworkspace
├── MacPowerToys.xcodeproj      (App + XPC Targets)
└── Packages/
    ├── Core/                   (DI, logging, settings — no external deps)
    ├── XPCProtocols/           (Shared XPC interfaces)
    └── [15 Module Packages]/   (Independent — only depend on Core)
```

### Design Principles

- **Swift 6 strict concurrency** — no data races by construction
- **Zero mandatory cloud** — AI runs locally (MLX Swift), no account required
- **Module isolation** — enable/disable at runtime, no restart needed
- **XPC for privilege** — root operations isolated in separate signed helper
- **App Group sharing** — all processes share SwiftData via App Group container

---

## Privacy

Mac PowerToys collects **no analytics and no telemetry** by default.

- All clipboard data stays on your device
- AI inference runs locally (no data sent to cloud unless you configure a cloud API)
- Hosts file modifications are audited and backed up locally

---

## Contributing

We welcome contributions! Each module is an independent Swift Package — you can own one.

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines and the [Plugin API](docs/plugin-api.md) for extending Mac PowerToys.

---

## License

MIT — see [LICENSE](LICENSE).
