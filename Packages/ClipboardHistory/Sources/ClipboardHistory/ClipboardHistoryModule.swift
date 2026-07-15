// ClipboardHistory/ClipboardHistoryModule.swift
// Implements UtilityModule for the Clipboard History feature.

import Foundation
import SwiftData
import AppKit
import Core

@MainActor
public final class ClipboardHistoryModule: UtilityModule {

    // MARK: - UtilityModule

    nonisolated public static let moduleID = "clipboardHistory"
    nonisolated public let displayName = "Clipboard History"
    nonisolated public let moduleDescription = "Saves your copied text and images, allowing you to access them later."
    nonisolated public let iconSymbol = "doc.on.clipboard"
    nonisolated public let symbolName = "doc.on.clipboard"

    public private(set) var isRunning: Bool = false

    // MARK: - Private State

    private var window: ClipboardHistoryWindow?
    private var monitor: ClipboardMonitor?
    private var hotkeyID: HotkeyID?
    nonisolated private let log = MPTLogger(category: "ClipboardHistoryModule")

    // MARK: - Init

    public init() {}

    // MARK: - Lifecycle

    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true

        monitor = ClipboardMonitor()
        monitor?.start()

        // Pre-warm window
        self.window = ClipboardHistoryWindow()

        // Register hotkey (Opt+Cmd+V) -> kVK_ANSI_V = 9
        let descriptor = HotkeyDescriptor(keyCode: 9, modifiers: [.command, .option])

        self.hotkeyID = HotkeyManager.shared.register(descriptor) { [weak self] in
            // Handle show UI
            self?.toggleVisibility()
        }

        log.info("Clipboard History started")
    }

    public func stop() async {
        guard isRunning else { return }
        isRunning = false

        if let id = hotkeyID {
            HotkeyManager.shared.unregister(id)
            hotkeyID = nil
        }

        monitor?.stop()
        monitor = nil

        window?.close()
        window = nil

        log.info("Clipboard History stopped")
    }

    public func reset() async {
        await MainActor.run {
            ClipboardStore.shared.items.removeAll()
        }
        log.info("Cleared all clipboard history items")
    }

    // MARK: - Action

    private func toggleVisibility() {
        guard let window = window else { return }

        if window.isVisible && window.isKeyWindow {
            window.close()
        } else {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}
