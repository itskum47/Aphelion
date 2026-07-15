// Core/Models/SharedModels.swift
// Data models shared across multiple modules.
// NOTE: SwiftData @Model types live in their respective module packages (require Xcode build).
// This file contains only pure-Foundation value types safe to build from CLI.

import Foundation

// MARK: - ClipboardItemType

/// The type of content stored in a clipboard item.
public enum ClipboardItemType: String, Codable, Sendable, CaseIterable {
    case text
    case image
    case file
    case url
    case rtf
    case unknown
}

// MARK: - AppGroupPaths

/// Computed paths within the App Group shared container.
public enum AppGroupPaths: Sendable {
    public static let appGroupID = "group.com.macpowertoys.shared"

    /// Root URL of the App Group container.
    public static var containerURL: URL {
        guard let url = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupID
        ) else {
            // Fall back to Application Support during development / CLI builds
            let devURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
                .appendingPathComponent("MacPowerToys-Dev", isDirectory: true)
            return devURL
        }
        return url
    }

    /// URL for clipboard image cache files.
    public static var clipboardImageCache: URL {
        containerURL.appendingPathComponent("Library/Caches/ClipboardImages", isDirectory: true)
    }

    /// URL for the SwiftData database file.
    public static var databaseURL: URL {
        containerURL.appendingPathComponent("Library/Application Support/MacPowerToys.store")
    }

    /// URL for hosts file backups.
    public static var hostsBackups: URL {
        containerURL.appendingPathComponent("Library/Application Support/HostsBackups", isDirectory: true)
    }

    /// URL for AI model storage.
    public static var aiModels: URL {
        containerURL.appendingPathComponent("Library/Application Support/Models", isDirectory: true)
    }

    /// URL for plugin bundles.
    public static var plugins: URL {
        containerURL.appendingPathComponent("Library/Application Support/Plugins", isDirectory: true)
    }

    /// Creates all required directories if they don't exist.
    public static func ensureDirectoriesExist() throws {
        let directories = [clipboardImageCache, hostsBackups, aiModels, plugins]
        let fm = FileManager.default
        for dir in directories {
            try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        }
    }
}

// MARK: - PermissionStatus

/// Represents the status of a system permission Aphelion may request.
public enum PermissionStatus: String, Sendable {
    case granted
    case denied
    case notDetermined
    case restricted
}

// MARK: - ModuleInfo

/// Metadata about a registered module, for use in Settings UI.
public struct ModuleInfo: Sendable, Identifiable {
    public var id: String { moduleID }
    public let moduleID: String
    public let displayName: String
    public let moduleDescription: String
    public let symbolName: String
    public var isEnabled: Bool

    public init(
        moduleID: String,
        displayName: String,
        moduleDescription: String,
        symbolName: String,
        isEnabled: Bool
    ) {
        self.moduleID = moduleID
        self.displayName = displayName
        self.moduleDescription = moduleDescription
        self.symbolName = symbolName
        self.isEnabled = isEnabled
    }
}
