// PluginSystem/PluginSystemModule.swift
import AppKit
import SwiftUI
import Core

@MainActor
public final class PluginSystemModule: UtilityModule {

    nonisolated public static let moduleID = "pluginSystem"
    nonisolated public let displayName = "Plugin System"
    nonisolated public let moduleDescription = "Extend Aphelion with custom JavaScript plugins."
    nonisolated public let iconSymbol = "puzzlepiece.extension"
    nonisolated public let symbolName = "puzzlepiece.extension"

    public private(set) var isRunning: Bool = false
    private var windowController: NSWindowController?
    private var hotkeyID: HotkeyID?
    nonisolated private let log = MPTLogger(category: "PluginSystemModule")

    public init() {}

    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true

        do {
            let modifiers: NSEvent.ModifierFlags = [.command, .option]
            let hotkey = HotkeyDescriptor(keyCode: 35, modifiers: modifiers) // Cmd+Option+P

            hotkeyID = try HotkeyManager.shared.register(hotkey) { [weak self] in
                self?.toggleWindow()
            }
            log.info("Plugin System started")
        } catch {
            log.error("Failed to register Plugin System hotkey: \(error)")
        }
    }

    public func stop() async {
        guard isRunning else { return }
        isRunning = false

        if let id = hotkeyID {
            HotkeyManager.shared.unregister(id)
            hotkeyID = nil
        }

        windowController?.close()
        windowController = nil
        log.info("Plugin System stopped")
    }

    public func reset() async {
        windowController?.close()
        windowController = nil
    }

    private func toggleWindow() {
        if let wc = windowController, wc.window?.isVisible == true {
            wc.close()
            return
        }

        if windowController == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 700, height: 500),
                styleMask: [.titled, .closable, .resizable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            window.title = "Plugin System"
            window.center()
            window.isReleasedWhenClosed = false
            window.level = .floating

            let view = PluginSystemView()
            window.contentView = NSHostingView(rootView: view)

            windowController = NSWindowController(window: window)
        }

        windowController?.showWindow(nil)
        windowController?.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
