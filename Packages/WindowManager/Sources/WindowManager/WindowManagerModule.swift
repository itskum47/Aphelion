// WindowManager/WindowManagerModule.swift
// Implements UtilityModule for Window Management (Rectangle/Magnet equivalent).

import Foundation
import AppKit
import Core

@MainActor
public final class WindowManagerModule: UtilityModule {

    // MARK: - UtilityModule

    nonisolated public static let moduleID = "windowManager"
    nonisolated public let displayName = "Window Manager"
    nonisolated public let moduleDescription = "Snap and resize windows using keyboard shortcuts."
    nonisolated public let iconSymbol = "uiwindow.split.2x1"
    nonisolated public let symbolName = "uiwindow.split.2x1"

    public private(set) var isRunning: Bool = false

    // MARK: - Private State

    private var hotkeyIDs: [HotkeyID] = []
    nonisolated private let log = MPTLogger(category: "WindowManagerModule")
    private let engine = WindowManagerEngine()

    // MARK: - Init

    public init() {}

    // MARK: - Lifecycle

    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true

        // Ensure Accessibility permissions
        guard engine.checkAccessibilityPermissions() else {
            log.warning("Accessibility permissions missing for WindowManager")
            // Throwing here will show an error in Settings UI
            throw ModuleStartError.permissionDenied(permission: "Accessibility")
        }

        // Register default hotkeys
        // Left Half: Ctrl+Option+Left (123)
        // Right Half: Ctrl+Option+Right (124)
        // Maximize: Ctrl+Option+Up (126)
        // Center: Ctrl+Option+C (8)

        let modifiers: NSEvent.ModifierFlags = [.control, .option]

        let leftHalf = HotkeyManager.shared.register(HotkeyDescriptor(keyCode: 123, modifiers: modifiers)) { [weak self] in
            self?.engine.snapActiveWindow(to: .leftHalf)
        }
        let rightHalf = HotkeyManager.shared.register(HotkeyDescriptor(keyCode: 124, modifiers: modifiers)) { [weak self] in
            self?.engine.snapActiveWindow(to: .rightHalf)
        }
        let maximize = HotkeyManager.shared.register(HotkeyDescriptor(keyCode: 126, modifiers: modifiers)) { [weak self] in
            self?.engine.snapActiveWindow(to: .maximize)
        }
        let center = HotkeyManager.shared.register(HotkeyDescriptor(keyCode: 8, modifiers: modifiers)) { [weak self] in
            self?.engine.snapActiveWindow(to: .center)
        }

        hotkeyIDs = [leftHalf, rightHalf, maximize, center]
        log.info("Window Manager started and hotkeys registered")
    }

    public func stop() async {
        guard isRunning else { return }
        isRunning = false

        for id in hotkeyIDs {
            HotkeyManager.shared.unregister(id)
        }
        hotkeyIDs.removeAll()

        log.info("Window Manager stopped")
    }

    public func reset() async {
        // Nothing to reset
    }
}
