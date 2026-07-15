<div align="center">
  <img src="Resources/AppIcon.icns" width="128" alt="Aphelion Logo">
  <h1>Aphelion</h1>
  <p><b>The Productivity Layer for macOS</b></p>

  [![Build Status](https://github.com/itskum47/Aphelion/actions/workflows/ci.yml/badge.svg)](https://github.com/itskum47/Aphelion/actions)
  [![Swift 6.0](https://img.shields.io/badge/Swift-6.0-F05138.svg?logo=swift)](https://swift.org)
  [![macOS 15.0+](https://img.shields.io/badge/macOS-15.0+-000000.svg?logo=apple)](https://www.apple.com/macos/)
  [![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
</div>

---

Aphelion is a collection of native macOS utilities designed to refine your workflow. Engineered purely in Swift, it offers a seamless, highly optimized alternative to fragmented productivity apps. No subscriptions. No electron. No cloud accounts.

## Why Aphelion?

Modern workflows require modern tools. Aphelion unifies the capabilities of disparate productivity apps into a single, cohesive, native macOS experience.

- **Native Performance**: Built entirely with Swift and SwiftUI. Zero Electron bloat.
- **Privacy First**: Local AI inference, local clipboard history. No telemetry.
- **Modular Design**: Enable only the tools you need.
- **System Integrated**: XPC services for privileged operations.

## Core Modules

Aphelion provides 15 highly specialized utility modules:

| Module | Description | Shortcut |
|--------|-------------|----------|
| ⚡ **Command Palette** | Spotlight on steroids. App launcher, calculator, and deep file search. | `⌥ Space` |
| 📋 **Clipboard History** | Encrypted history with support for rich text and images. | `⌥ ⌘ V` |
| 🪟 **Window Manager** | Keyboard-centric window snapping and tiling. | `⌥ ⌘ ←/→` |
| 👁 **OCR Tools** | Instantly capture text from anywhere on screen. | `⌥ ⌘ O` |
| 🖼 **Image Tools** | Finder extension for batch compression, format conversion, and background removal. | *Finder* |
| ✏️ **Power Rename** | Advanced batch file renaming with regex and live preview. | *Finder* |
| 📁 **File Utilities** | Secure deletion, checksum generation, and deduplication. | *Finder* |
| 📊 **Process Explorer** | Real-time process monitoring with forceful termination. | *Palette* |
| 🔌 **Port Manager** | Identify and terminate processes occupying specific networking ports. | *Palette* |
| 🌐 **Hosts Manager** | GUI-driven `/etc/hosts` editor with support for block lists. | *Settings* |
| 📸 **Screenshot Tools** | Advanced capture, precise annotation, and recording. | `⌥ ⌘ 4` |
| 🔧 **Developer Toolbox** | JSON formatting, UUID generation, hashing, and color picking. | *Palette* |
| 🍺 **Homebrew Manager** | GUI to browse, install, and update Homebrew packages. | *Settings* |
| 🤖 **AI Assistant** | Local LLM inference (MLX Swift) for privacy-preserving AI tasks. | `⌥ ⌘ A` |
| 🧩 **Plugin System** | Community-extensible architecture. | *Settings* |

## Installation

### Homebrew (Recommended)
```bash
brew install --cask aphelion
```

### Direct Download
Download the latest `.dmg` from [GitHub Releases](https://github.com/itskum47/Aphelion/releases).

## Requirements

- **macOS 15.0** (Sequoia) or later
- Apple Silicon (M1/M2/M3) recommended; Intel supported
- **Xcode 16+** (for building from source)

## Building from Source

```bash
# Clone the repository
git clone https://github.com/itskum47/Aphelion.git
cd Aphelion

# Open the workspace
open MacPowerToys.xcworkspace

# Or build via command line
swift build --package-path Packages/Core
```

## Architecture

Aphelion is architected as a modular Swift Package Manager workspace to enforce strict boundaries and parallel compilation.

```text
Aphelion/
├── App/                    (Main Application Target)
├── Packages/
│   ├── Core/               (DI, logging, settings — zero external dependencies)
│   ├── XPCProtocols/       (Shared XPC interfaces)
│   └── [15 Modules]/       (Independent feature packages)
├── Extensions/             (Finder Sync extensions)
└── Scripts/                (Build and packaging scripts)
```

**Design Principles:**
- **Strict Concurrency**: Compliant with Swift 6 concurrency models.
- **Privilege Separation**: Root operations isolated via signed XPC helpers.
- **Shared State**: Cross-process communication handled via App Groups and SwiftData.

## Contributing

We welcome contributions. Whether you're fixing a bug, adding a feature, or writing documentation, your help is appreciated. Please review our [Contributing Guidelines](CONTRIBUTING.md) and [Code of Conduct](CODE_OF_CONDUCT.md).

For developers looking to extend Aphelion, refer to the [Plugin Guide](Documentation/PluginGuide.md).

## License

Aphelion is released under the [MIT License](LICENSE).
