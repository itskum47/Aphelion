// Core/Settings/SettingsStore.swift
// Shared settings store backed by UserDefaults App Group suite.
// All processes (App, LaunchAgent, MenuBar) share the same UserDefaults.

import Foundation
import Combine

/// Keys for all Aphelion settings.
/// Using a typed enum prevents stringly-typed bugs.
public enum SettingsKey: String, CaseIterable, Sendable {
    // MARK: - Global
    case launchAtLogin = "global.launchAtLogin"
    case menuBarIconEnabled = "global.menuBarIconEnabled"
    case enabledModules = "global.enabledModules"
    case globalAccentColor = "global.accentColor"

    // MARK: - Command Palette
    case commandPaletteShortcut = "commandPalette.shortcut"
    case commandPaletteMaxResults = "commandPalette.maxResults"
    case commandPaletteWidth = "commandPalette.width"

    // MARK: - Clipboard History
    case clipboardMaxItems = "clipboard.maxItems"
    case clipboardEncryptEnabled = "clipboard.encryptEnabled"
    case clipboardShortcut = "clipboard.shortcut"
    case clipboardIgnoreTransient = "clipboard.ignoreTransient"
    case clipboardStoreImages = "clipboard.storeImages"

    // MARK: - Window Manager
    case windowManagerEnabled = "windowManager.enabled"
    case windowManagerEdgeSnap = "windowManager.edgeSnap"
    case windowManagerShowOverlay = "windowManager.showOverlay"

    // MARK: - OCR
    case ocrShortcut = "ocr.shortcut"
    case ocrLanguages = "ocr.languages"
    case ocrAutoCorrection = "ocr.autoCorrection"

    // MARK: - Screenshot
    case screenshotSaveFolder = "screenshot.saveFolder"
    case screenshotFormat = "screenshot.format"
    case screenshotShortcutRegion = "screenshot.shortcutRegion"
    case screenshotShortcutFullscreen = "screenshot.shortcutFullscreen"

    // MARK: - AI Assistant
    case aiModelPath = "ai.modelPath"
    case aiUseCloud = "ai.useCloud"
    case aiCloudProvider = "ai.cloudProvider"
    case aiShortcut = "ai.shortcut"
    case aiConversationMaxTurns = "ai.conversationMaxTurns"

    // MARK: - Developer Toolbox
    case devToolboxDefaultTool = "devToolbox.defaultTool"
}

/// Thread-safe settings store backed by App Group UserDefaults.
/// Publishes changes via Combine publishers for SwiftUI observation.
@MainActor
public final class SettingsStore: ObservableObject {

    // MARK: - Shared Instance

    public static let shared = SettingsStore()

    // MARK: - Constants

    public static let appGroupID = "group.com.macpowertoys.shared"

    // MARK: - Private

    private let defaults: UserDefaults
    private let log = MPTLogger(category: "SettingsStore")

    // MARK: - Defaults

    private static let defaultValues: [SettingsKey: Any] = [
        .launchAtLogin: true,
        .menuBarIconEnabled: true,
        .enabledModules: ["commandPalette", "clipboard", "windowManager", "developerToolbox", "ocr"],
        .commandPaletteShortcut: "⌥Space",
        .commandPaletteMaxResults: 20,
        .commandPaletteWidth: 680.0,
        .clipboardMaxItems: 1000,
        .clipboardEncryptEnabled: false,
        .clipboardShortcut: "⌥⌘V",
        .clipboardIgnoreTransient: true,
        .clipboardStoreImages: true,
        .windowManagerEnabled: true,
        .windowManagerEdgeSnap: true,
        .windowManagerShowOverlay: true,
        .ocrShortcut: "⌥⌘O",
        .ocrLanguages: ["en-US"],
        .ocrAutoCorrection: true,
        .screenshotSaveFolder: "~/Desktop/Screenshots",
        .screenshotFormat: "png",
        .aiUseCloud: false,
        .aiShortcut: "⌥⌘A",
        .aiConversationMaxTurns: 50,
        .devToolboxDefaultTool: "jsonFormatter",
    ]

    // MARK: - Lifecycle

    private init() {
        guard let suite = UserDefaults(suiteName: SettingsStore.appGroupID) else {
            fatalError("[SettingsStore] Failed to create App Group UserDefaults — check entitlements.")
        }
        self.defaults = suite

        // Register defaults so we never get nil from unset keys
        let rawDefaults = Dictionary(uniqueKeysWithValues:
            SettingsStore.defaultValues.map { ($0.key.rawValue, $0.value) }
        )
        defaults.register(defaults: rawDefaults)
        log.info("SettingsStore initialized with App Group: \(SettingsStore.appGroupID)")
    }

    // MARK: - Generic Access

    public func get<T>(_ key: SettingsKey) -> T? {
        defaults.object(forKey: key.rawValue) as? T
    }

    public func get<T>(_ key: SettingsKey, default defaultValue: T) -> T {
        (defaults.object(forKey: key.rawValue) as? T) ?? defaultValue
    }

    public func set<T>(_ value: T, for key: SettingsKey) {
        objectWillChange.send()
        defaults.set(value, forKey: key.rawValue)
    }

    public func remove(_ key: SettingsKey) {
        objectWillChange.send()
        defaults.removeObject(forKey: key.rawValue)
    }

    // MARK: - Typed Convenience

    public var enabledModuleIDs: Set<String> {
        get { Set(get(.enabledModules, default: [String]()) as [String]) }
        set { set(Array(newValue), for: .enabledModules) }
    }

    public func isModuleEnabled(_ id: String) -> Bool {
        enabledModuleIDs.contains(id)
    }

    public func setModuleEnabled(_ id: String, enabled: Bool) {
        var ids = enabledModuleIDs
        if enabled { ids.insert(id) } else { ids.remove(id) }
        enabledModuleIDs = ids
    }
}
