// HomebrewManager/HomebrewManagerModule.swift
import AppKit
import SwiftUI
import Core

@MainActor
public final class HomebrewManagerModule: UtilityModule {

    nonisolated public static let moduleID = "homebrewManager"
    nonisolated public let displayName = "Homebrew Manager"
    nonisolated public let moduleDescription = "GUI to manage Homebrew packages and updates."
    nonisolated public let iconSymbol = "mug"
    nonisolated public let symbolName = "mug"

    public private(set) var isRunning: Bool = false
    private var windowController: NSWindowController?
    private var hotkeyID: HotkeyID?
    nonisolated private let log = MPTLogger(category: "HomebrewManagerModule")

    public init() {}

    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true

        let modifiers: NSEvent.ModifierFlags = [.command, .option]

        // Re-assign hotkey to B (keyCode 11)
        let brewHotkey = HotkeyDescriptor(keyCode: 11, modifiers: modifiers)

        hotkeyID = HotkeyManager.shared.register(brewHotkey) { [weak self] in
            self?.toggleWindow()
        }
        log.info("Homebrew Manager started")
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
        log.info("Homebrew Manager stopped")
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
            window.title = "Homebrew Manager"
            window.center()
            window.isReleasedWhenClosed = false
            window.level = .floating

            let view = HomebrewManagerView()
            window.contentView = NSHostingView(rootView: view)

            windowController = NSWindowController(window: window)
        }

        windowController?.showWindow(nil)
        windowController?.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
