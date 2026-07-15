// Core/Modules/UtilityModule.swift
// The protocol all Aphelion modules must conform to.
// Enables the ModuleRegistry to manage module lifecycle uniformly.

import Foundation

// MARK: - UtilityModule Protocol

/// Base protocol for all Aphelion utility modules.
///
/// Each module is an independent feature (Command Palette, Clipboard History, etc.)
/// that can be enabled/disabled at runtime without restarting the app.
///
/// - Important: Implementations must be `actor` or otherwise thread-safe.
///   All lifecycle methods are called from the ModuleRegistry actor context.
public protocol UtilityModule: AnyObject, Sendable {

    /// A stable, lowercase identifier for this module.
    /// Used in settings, analytics, and deep-links.
    /// Example: `"commandPalette"`, `"clipboardHistory"`
    static var moduleID: String { get }

    /// Human-readable display name shown in Settings.
    var displayName: String { get }

    /// Short description shown under the module toggle in Settings.
    var moduleDescription: String { get }

    /// SF Symbol name for the module icon.
    var symbolName: String { get }

    /// Whether the module is currently running.
    var isRunning: Bool { get async }

    /// Start the module — register hotkeys, begin polling, show UI elements.
    /// - Throws: If the module cannot start (e.g., permission denied).
    func start() async throws

    /// Stop the module — unregister hotkeys, stop polling, hide UI elements.
    /// Stopping must not throw — handle errors internally.
    func stop() async

    /// Reset module state (clear history, cache, etc.).
    /// The module continues running after reset.
    func reset() async
}

// MARK: - ModuleStartError

/// Errors that modules may throw from `start()`.
public enum ModuleStartError: Error, LocalizedError, Sendable {
    case permissionDenied(permission: String)
    case dependencyMissing(dependency: String)
    case unsupportedPlatform(minimumVersion: String)
    case alreadyRunning
    case internalError(String)

    public var errorDescription: String? {
        switch self {
        case .permissionDenied(let p):
            return "Permission required: \(p). Please grant access in System Settings > Privacy."
        case .dependencyMissing(let d):
            return "Required dependency not found: \(d)."
        case .unsupportedPlatform(let v):
            return "This module requires macOS \(v) or later."
        case .alreadyRunning:
            return "Module is already running."
        case .internalError(let msg):
            return "Internal error: \(msg)"
        }
    }
}
