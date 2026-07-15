// App/Sources/Orchestrator/AppOrchestrator.swift
// Wires together DI registration and module lifecycle.
// Called once at app startup.

import Foundation
import Core
import CommandPalette
import ClipboardHistory
import WindowManager
import ProcessExplorer
import PortManager
import HostsManager
import ImageTools
import PowerRename
import FileUtilities
import OCRTools
import ScreenshotTools
import DeveloperToolbox
import HomebrewManager
import AIAssistant
import PluginSystem

/// Orchestrates the startup sequence: registers DI services, then starts modules.
/// This is the single place where the entire app is wired together.
@MainActor
final class AppOrchestrator {

    private let log = MPTLogger(category: "AppOrchestrator")

    init() {
        registerServices()
    }

    // MARK: - DI Registration

    /// Register all services in the DI container.
    /// Must be called before any module attempts to resolve services.
    private func registerServices() {
        log.info("Core services registered")
    }

    // MARK: - Startup

    /// Starts all enabled modules. Safe to call multiple times — modules check `isRunning`.
    func start() async {
        log.info("Registering modules…")
        await ModuleRegistry.shared.register(CommandPaletteModule())
        await ModuleRegistry.shared.register(ClipboardHistoryModule())
        await ModuleRegistry.shared.register(WindowManagerModule())
        await ModuleRegistry.shared.register(ProcessExplorerModule())
        await ModuleRegistry.shared.register(PortManagerModule())
        await ModuleRegistry.shared.register(HostsManagerModule())
        await ModuleRegistry.shared.register(ImageToolsModule())
        await ModuleRegistry.shared.register(PowerRenameModule())
        await ModuleRegistry.shared.register(FileUtilitiesModule())
        await ModuleRegistry.shared.register(OCRToolsModule())
        await ModuleRegistry.shared.register(ScreenshotToolsModule())
        await ModuleRegistry.shared.register(DeveloperToolboxModule())
        await ModuleRegistry.shared.register(HomebrewManagerModule())
        await ModuleRegistry.shared.register(AIAssistantModule())
        await ModuleRegistry.shared.register(PluginSystemModule())

        log.info("Starting enabled modules…")
        await ModuleRegistry.shared.startEnabledModules()
        log.info("Module startup complete")
    }
}
