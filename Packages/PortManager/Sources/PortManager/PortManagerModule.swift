// PortManager/PortManagerModule.swift
import AppKit
import SwiftUI
import Core

@MainActor
public final class PortManagerModule: UtilityModule {

    nonisolated public static let moduleID = "portManager"
    nonisolated public let displayName = "Port Manager"
    nonisolated public let moduleDescription = "View and manage listening network ports."
    nonisolated public let iconSymbol = "network"
    nonisolated public let symbolName = "network"

    public private(set) var isRunning: Bool = false
    private var windowController: NSWindowController?
    private var hotkeyID: HotkeyID?
    nonisolated private let log = MPTLogger(category: "PortManagerModule")

    public init() {}

    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true

        do {
            let modifiers: NSEvent.ModifierFlags = [.command, .option]
            let hotkey = HotkeyDescriptor(keyCode: 31, modifiers: modifiers) // Cmd+Option+O (O for pOrts)

            hotkeyID = try HotkeyManager.shared.register(hotkey) { [weak self] in
                self?.toggleWindow()
            }
            log.info("Port Manager started")
        } catch {
            log.error("Failed to register Port Manager hotkey: \(error)")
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
        log.info("Port Manager stopped")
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
                contentRect: NSRect(x: 0, y: 0, width: 600, height: 400),
                styleMask: [.titled, .closable, .resizable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            window.title = "Port Manager"
            window.center()
            window.isReleasedWhenClosed = false
            window.level = .floating

            let view = PortManagerView()
            window.contentView = NSHostingView(rootView: view)

            windowController = NSWindowController(window: window)
        }

        windowController?.showWindow(nil)
        windowController?.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
