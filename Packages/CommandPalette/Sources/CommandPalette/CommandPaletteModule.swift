// CommandPalette/CommandPaletteModule.swift
// Implements UtilityModule from Core to integrate with Aphelion.

import Foundation
import AppKit
import Core

@MainActor
public final class CommandPaletteModule: UtilityModule {

    // MARK: - UtilityModule

    nonisolated public static let moduleID = "commandPalette"
    nonisolated public let displayName = "Command Palette"
    nonisolated public let moduleDescription = "A fast, extensible app launcher and command palette."
    nonisolated public let iconSymbol = "magnifyingglass"
    nonisolated public let symbolName = "magnifyingglass"

    public private(set) var isRunning: Bool = false

    // MARK: - Private State

    private var window: CommandPaletteWindow?
    private var hotkeyID: HotkeyID?
    nonisolated private let log = MPTLogger(category: "CommandPaletteModule")

    // MARK: - Init

    public init() {}

    // MARK: - Lifecycle

    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true

        // Pre-warm the window
        self.window = CommandPaletteWindow()

        // Register hotkey (⌥Space)
        // kVK_Space = 49
        let descriptor = HotkeyDescriptor(keyCode: 49, modifiers: .option)

        self.hotkeyID = HotkeyManager.shared.register(descriptor) { [weak self] in
            // hotkey callback is run on main thread by Carbon
            self?.toggleVisibility()
        }
        log.info("Registered hotkey ⌥Space")

        log.info("Command Palette started")
    }

    public func stop() async {
        guard isRunning else { return }
        isRunning = false

        // Unregister hotkey
        if let id = hotkeyID {
            HotkeyManager.shared.unregister(id)
            hotkeyID = nil
        }

        // Close and discard window
        window?.close()
        window = nil

        log.info("Command Palette stopped")
    }

    public func reset() async {
        window?.close()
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
