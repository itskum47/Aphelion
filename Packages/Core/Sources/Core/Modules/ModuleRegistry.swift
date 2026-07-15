// Core/Modules/ModuleRegistry.swift
// Actor-based module lifecycle manager.
// Manages start/stop of all registered modules and persists enabled state.

import Foundation

/// Manages all registered utility modules.
///
/// Responsibilities:
/// - Maintain a registry of all available modules
/// - Start/stop modules based on settings
/// - React to settings changes (enable/disable module at runtime)
/// - Report running state to UI
///
/// All module lifecycle methods run inside this actor's isolation context.
public actor ModuleRegistry {

    // MARK: - Shared Instance

    public static let shared = ModuleRegistry()

    // MARK: - Private State

    private var modules: [String: any UtilityModule] = [:]
    private let log = MPTLogger(category: "ModuleRegistry")

    // MARK: - Lifecycle

    private init() {}

    // MARK: - Registration

    /// Registers a module. Call once at app startup.
    /// - Note: If a module with the same ID is already registered, the new one replaces it.
    public func register(_ module: any UtilityModule) {
        let id = type(of: module).moduleID
        modules[id] = module
        log.debug("Registered module: \(id)")
    }

    /// Returns all registered modules sorted by display name.
    public var allModules: [any UtilityModule] {
        modules.values.sorted { $0.displayName < $1.displayName }
    }

    // MARK: - Lifecycle Management

    /// Starts all modules that are currently enabled in settings.
    /// Call once at app launch after all modules are registered.
    public func startEnabledModules() async {
        // Must hop to MainActor to read SettingsStore (which is @MainActor)
        let enabledIDs = await MainActor.run { SettingsStore.shared.enabledModuleIDs }
        await withTaskGroup(of: Void.self) { group in
            for id in enabledIDs {
                group.addTask {
                    await self.startModule(id: id)
                }
            }
        }
        log.info("Finished starting \(enabledIDs.count) enabled modules")
    }

    /// Enables a module: persists setting and starts it.
    public func enableModule(id: String) async {
        await MainActor.run { SettingsStore.shared.setModuleEnabled(id, enabled: true) }
        await startModule(id: id)
    }

    /// Disables a module: persists setting and stops it.
    public func disableModule(id: String) async {
        await MainActor.run { SettingsStore.shared.setModuleEnabled(id, enabled: false) }
        await stopModule(id: id)
    }

    /// Starts a module by ID. Logs errors but does not propagate.
    public func startModule(id: String) async {
        guard let module = modules[id] else {
            log.warning("startModule: '\(id)' not registered")
            return
        }

        guard await !module.isRunning else {
            log.debug("Module '\(id)' already running — skip start")
            return
        }

        do {
            try await module.start()
            log.info("Module '\(id)' started successfully")
        } catch let error as ModuleStartError {
            log.error("Module '\(id)' failed to start: \(error.localizedDescription)")
        } catch {
            log.error("Module '\(id)' unexpected start error: \(error)")
        }
    }

    /// Stops a module by ID.
    public func stopModule(id: String) async {
        guard let module = modules[id] else {
            log.warning("stopModule: '\(id)' not registered")
            return
        }

        guard await module.isRunning else {
            log.debug("Module '\(id)' not running — skip stop")
            return
        }

        await module.stop()
        log.info("Module '\(id)' stopped")
    }

    /// Stops all running modules. Call before app termination.
    public func stopAllModules() async {
        await withTaskGroup(of: Void.self) { group in
            for id in modules.keys {
                group.addTask {
                    await self.stopModule(id: id)
                }
            }
        }
        log.info("All modules stopped")
    }

    // MARK: - State Queries

    /// Returns whether a given module is currently running.
    public func isRunning(id: String) async -> Bool {
        guard let module = modules[id] else { return false }
        return await module.isRunning
    }

    /// Returns the running status of all registered modules.
    public func runningStatus() async -> [String: Bool] {
        var result: [String: Bool] = [:]
        for (id, module) in modules {
            result[id] = await module.isRunning
        }
        return result
    }
}
