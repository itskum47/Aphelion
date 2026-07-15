// Core/Logging/Logger.swift
// Unified logging facade for Aphelion using Apple's os_log framework.
// All subsystems use this — it writes to Console.app and crash logs.

import Foundation
import OSLog

/// A structured logger for a specific Aphelion subsystem.
/// Wraps `os.Logger` with Aphelion-specific categories and formatting.
///
/// Usage:
/// ```swift
/// let log = MPTLogger(category: "ClipboardMonitor")
/// log.info("Started monitoring clipboard")
/// log.error("Failed to read pasteboard: \(error)")
/// ```
public struct MPTLogger: Sendable {

    // MARK: - Constants

    public static let subsystem = "com.macpowertoys.app"

    // MARK: - Private

    private let logger: os.Logger

    // MARK: - Lifecycle

    public init(category: String) {
        self.logger = os.Logger(subsystem: MPTLogger.subsystem, category: category)
    }

    // MARK: - Public Logging API

    /// Log verbose debug information. Only visible in DEBUG builds and Console.app streaming.
    public func debug(_ message: String) {
        #if DEBUG
        logger.debug("\(message, privacy: .public)")
        #endif
    }

    /// Log informational events (module start/stop, major state transitions).
    public func info(_ message: String) {
        logger.info("\(message, privacy: .public)")
    }

    /// Log recoverable issues that should be investigated.
    public func warning(_ message: String) {
        logger.warning("\(message, privacy: .public)")
    }

    /// Log errors — will appear in Console.app crash reports.
    public func error(_ message: String) {
        logger.error("\(message, privacy: .public)")
    }

    /// Log unrecoverable situations. Use sparingly — prefer `error`.
    public func critical(_ message: String) {
        logger.critical("\(message, privacy: .public)")
    }

    // MARK: - Structured Logging

    /// Log a measurement for performance tracking.
    public func perf(_ label: String, milliseconds: Double) {
        logger.info("PERF [\(label, privacy: .public)]: \(milliseconds, format: .fixed(precision: 2), privacy: .public)ms")
    }
}

// MARK: - Global Logger Access

/// Returns a logger for the given module category.
public func mptLog(_ category: String) -> MPTLogger {
    MPTLogger(category: category)
}
