# Contributing to Aphelion

Thank you for your interest in contributing to Aphelion! Aphelion is built on the philosophy of modularity, performance, and native Swift design.

## Architecture & Code Boundaries

Aphelion is a Swift Package Manager (SPM) workspace. We strictly enforce isolated feature packages.

- **App/**: The main target. It handles the UI skeleton and coordinates module injection.
- **Packages/Core/**: The foundational layer. Contains settings, logging, and dependency injection.
- **Packages/[Module]**: Each feature (e.g., `ClipboardHistory`, `WindowManager`) is an independent package. Modules must *only* depend on `Core`, never on each other.

## Development Environment

1. macOS 15.0+ and Xcode 16.0+ are required.
2. Clone the repository and open `MacPowerToys.xcworkspace`.
3. Select the `MacPowerToysApp` scheme and hit Run (`Cmd+R`).

## Submitting Pull Requests

1. **Keep it focused**: PRs should do one thing and do it well.
2. **Follow Swift 6 Concurrency**: We compile with strict concurrency checking. No data races.
3. **Format**: Ensure your code is properly formatted before submitting.
4. **Commits**: Use Conventional Commits (`feat:`, `fix:`, `refactor:`, `docs:`, `style:`, `ci:`).

## Creating a New Module

If you are adding a new feature, build it as a new package under `Packages/`. Register it with the central plugin registry in the `App` target. See `Documentation/PluginGuide.md` for more details.
