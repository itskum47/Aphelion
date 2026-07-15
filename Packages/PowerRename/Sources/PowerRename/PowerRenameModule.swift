// PowerRename/PowerRenameModule.swift
import AppKit
import SwiftUI
import Core

@MainActor
public final class PowerRenameModule: UtilityModule {

    nonisolated public static let moduleID = "powerRename"
    nonisolated public let displayName = "Power Rename"
    nonisolated public let moduleDescription = "Bulk rename files with regex and advanced rules."
    nonisolated public let iconSymbol = "text.cursor"
    nonisolated public let symbolName = "text.cursor"

    public private(set) var isRunning: Bool = false
    private var windowController: NSWindowController?
    private var hotkeyID: HotkeyID?
    nonisolated private let log = MPTLogger(category: "PowerRenameModule")

    public init() {}

    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true

        let modifiers: NSEvent.ModifierFlags = [.command, .option]
        let hotkey = HotkeyDescriptor(keyCode: 15, modifiers: modifiers) // Cmd+Option+R

        hotkeyID = HotkeyManager.shared.register(hotkey) { [weak self] in
            self?.toggleWindow()
        }
        log.info("Power Rename started")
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
        log.info("Power Rename stopped")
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
            window.title = "Power Rename"
            window.center()
            window.isReleasedWhenClosed = false
            window.level = .floating

            let view = PowerRenameView()
            window.contentView = NSHostingView(rootView: view)

            windowController = NSWindowController(window: window)
        }

        windowController?.showWindow(nil)
        windowController?.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
