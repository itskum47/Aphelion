# macOS Utility Suite — Feature Research (2025-2026)

## Competitive Landscape Analysis

### Microsoft PowerToys (Windows) — Port Candidates
Most requested on Mac: FancyZones, PowerRename, Color Picker, File Locksmith, Peek, Keyboard Manager.
Mac users want: native-feeling equivalents, not Windows ports.

### Raycast — Command Palette Lessons
- **Table stakes**: <50ms activation, instant app launch, calculator, file search
- **Differentiators**: plugin store, extensible commands, AI integration
- **Anti-features**: Raycast's paid AI tier has caused community backlash — local AI is differentiator
- UX pattern: one-tap keyboard shortcut → spotlight-like full-screen-width palette → instant results

### Rectangle/Magnet — Window Manager Lessons
- **Table stakes**: edge snapping, halves/quarters, center, maximize
- **Differentiators**: custom zones (FancyZones equivalent), layouts, per-monitor
- **Anti-features**: require Accessibility prompt up front without explanation = high churn
- UX pattern: invisible until needed, keyboard-first, visual feedback overlays during drag

### Maccy — Clipboard History Lessons
- **Table stakes**: text history, search, keyboard-only access, pin items
- **Differentiators**: image support, code snippets, encryption
- **Anti-features**: paid paywalls on core features in competing apps = open-source differentiator
- UX pattern: menu bar access, Cmd+Shift+V shortcut, immediate paste on selection

### ImageOptim — Image Tools Lessons
- **Table stakes**: lossless compression, drag & drop, batch, format conversion
- **Differentiators**: background removal, metadata strip, HEIC support, Finder integration
- Anti-features: progress bars without cancel buttons, no undo

### Alfred — Search Indexing Lessons
- MDQuery + Spotlight metadata = fast, low-power search without re-indexing
- Workflow system: action chains on results
- File actions (reveal, open with, copy path) are critical

---

## Feature Categories

### Table Stakes (Users leave without these)

#### Command Palette
- Global activation shortcut (default: Cmd+Space if not conflicting, or configurable)
- App launch with Spotlight-like speed
- Calculator (expression-level, not just arithmetic)
- File search backed by Spotlight metadata
- Clipboard history search
- Recent files

#### Window Manager
- Keyboard shortcut snapping (halves, quarters, thirds)
- Edge/corner snapping via mouse drag
- Visual overlay showing zones during drag
- Multi-display support
- At minimum: left/right halves, top/bottom halves, fullscreen, center, quarters

#### Clipboard History
- Retain at minimum 500 items by default
- Text search
- Keyboard navigation (no mouse required)
- Image support
- Paste without formatting (plain text)

#### Developer Toolbox
- JSON formatter (every developer has one, but having it in the palette is key)
- UUID generator
- Base64 encode/decode
- Hash calculator
- Color picker

#### OCR
- Region capture → copy text: the killer feature power users need
- Results immediately in clipboard

---

### Differentiators (Make the product stand out)

- **AI that runs locally**: Privacy-first is the key differentiator vs cloud-only tools
- **Open source + free**: vs Raycast, Alfred, Magnet (paid)
- **Module toggles**: users customize the tool to be exactly what they need
- **Deep Finder integration**: right-click Quick Actions feel native
- **Plugin SDK**: community extensibility → GitHub stars → organic growth
- **Syntax-highlighted clipboard**: code snippets retain their context
- **Secure clipboard**: encryption option for sensitive items
- **Hosts Manager**: most developers lack a good GUI hosts editor
- **Process Explorer + Port Manager**: native Activity Monitor is lacking for dev workflows
- **Homebrew GUI**: removing terminal for common Homebrew tasks is loved by semi-technical users
- **Power Rename**: the #1 feature macOS lacks vs Windows Explorer

---

### Anti-Features (DO NOT build)

- **Mandatory cloud sign-in**: immediate trust killer for power users
- **Opaque telemetry**: document exactly what is collected (initially: nothing)
- **Nagging update prompts**: Sparkle + silent background update with release notes link
- **Cluttered UI**: each module must feel focused, not feature-dumped
- **Requiring restart on module enable/disable**: must be instant
- **Paid tier for core features**: open source; all features free
- **Windows-style UX**: must feel Apple-native, not ported

---

## Modular Utility Suite Design Lessons

### What Suites Do Right
- Single install for many tools reduces decision fatigue
- Settings in one place vs hunting across 12 separate apps
- Shared data (e.g., clipboard available in command palette)
- Shared shortcut system (no conflicts between modules)

### What Suites Do Wrong
- Too much complexity at first launch → onboarding is critical
- Modules that feel unfinished vs focused apps
- Slow launch due to all modules loading at once → lazy loading is non-negotiable
- No way to disable unwanted features → clutters the experience

### Onboarding Strategy
- "What do you want to use Mac PowerToys for?" → enables only selected modules
- Guided permission requests (with explanation before each prompt)
- Quick-start tips per module (one-time, dismissable)
- Default to sane keyboard shortcuts, allow reconfiguration immediately

---

## Open Source / GitHub Stars Strategy

Key factors for 10,000+ GitHub stars:
1. **README with GIF demos** of every feature (animated, 60fps, screen recordings)
2. **One-click install** via Homebrew Cask (`brew install --cask mac-powertoys`)
3. **Well-documented Plugin SDK** — developers love contributing
4. **Active CHANGELOG** — users trust maintained projects
5. **HackerNews / Reddit /r/MacApps launch** with a compelling "vs competitors" comparison
6. **Integration with popular tools** (Raycast plugin? Homebrew formula?)
7. **Accessibility first** — inclusive design signals quality

