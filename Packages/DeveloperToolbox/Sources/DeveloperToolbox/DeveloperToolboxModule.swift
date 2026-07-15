// DeveloperToolbox/DeveloperToolboxModule.swift
import AppKit
import SwiftUI
import Core

@MainActor
public final class DeveloperToolboxModule: UtilityModule {

    nonisolated public static let moduleID = "devToolbox"
    nonisolated public let displayName = "Developer Toolbox"
    nonisolated public let moduleDescription = "JSON formatting, JWT decoding, and other dev tools."
    nonisolated public let iconSymbol = "hammer"
    nonisolated public let symbolName = "hammer"

    public private(set) var isRunning: Bool = false
    private var windowController: NSWindowController?
    private var hotkeyID: HotkeyID?
    nonisolated private let log = MPTLogger(category: "DeveloperToolboxModule")

    public init() {}

    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true

        let modifiers: NSEvent.ModifierFlags = [.command, .option]
        let hotkey = HotkeyDescriptor(keyCode: 2, modifiers: modifiers) // Cmd+Option+D

        hotkeyID = HotkeyManager.shared.register(hotkey) { [weak self] in
            self?.toggleWindow()
        }
        log.info("Developer Toolbox started")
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
        log.info("Developer Toolbox stopped")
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
                contentRect: NSRect(x: 0, y: 0, width: 800, height: 600),
                styleMask: [.titled, .closable, .resizable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            window.title = "Developer Toolbox"
            window.center()
            window.isReleasedWhenClosed = false
            window.level = .floating

            let view = DeveloperToolboxView()
            window.contentView = NSHostingView(rootView: view)

            windowController = NSWindowController(window: window)
        }

        windowController?.showWindow(nil)
        windowController?.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
