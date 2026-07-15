// HostsManager/HostsManagerModule.swift
import AppKit
import SwiftUI
import Core

@MainActor
public final class HostsManagerModule: UtilityModule {

    nonisolated public static let moduleID = "hostsManager"
    nonisolated public let displayName = "Hosts Manager"
    nonisolated public let moduleDescription = "Edit /etc/hosts with admin privileges."
    nonisolated public let iconSymbol = "server.rack"
    nonisolated public let symbolName = "server.rack"

    public private(set) var isRunning: Bool = false
    private var windowController: NSWindowController?
    private var hotkeyID: HotkeyID?
    nonisolated private let log = MPTLogger(category: "HostsManagerModule")

    public init() {}

    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true

        do {
            let modifiers: NSEvent.ModifierFlags = [.command, .option]
            let hotkey = HotkeyDescriptor(keyCode: 4, modifiers: modifiers) // Cmd+Option+H

            hotkeyID = try HotkeyManager.shared.register(hotkey) { [weak self] in
                self?.toggleWindow()
            }
            log.info("Hosts Manager started")
        } catch {
            log.error("Failed to register Hosts Manager hotkey: \(error)")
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
        log.info("Hosts Manager stopped")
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
            window.title = "Hosts Manager"
            window.center()
            window.isReleasedWhenClosed = false
            window.level = .floating

            let view = HostsManagerView()
            window.contentView = NSHostingView(rootView: view)

            windowController = NSWindowController(window: window)
        }

        windowController?.showWindow(nil)
        windowController?.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
