// ProcessExplorer/ProcessExplorerModule.swift
import AppKit
import SwiftUI
import Core

@MainActor
public final class ProcessExplorerModule: UtilityModule {

    nonisolated public static let moduleID = "processExplorer"
    nonisolated public let displayName = "Process Explorer"
    nonisolated public let moduleDescription = "View and manage running processes."
    nonisolated public let iconSymbol = "cpu"
    nonisolated public let symbolName = "cpu"

    public private(set) var isRunning: Bool = false
    private var windowController: NSWindowController?
    private var hotkeyID: HotkeyID?
    nonisolated private let log = MPTLogger(category: "ProcessExplorerModule")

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
            log.info("Process Explorer started")
        } catch {
            log.error("Failed to register Process Explorer hotkey: \(error)")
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
        log.info("Process Explorer stopped")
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
            window.title = "Process Explorer"
            window.center()
            window.isReleasedWhenClosed = false
            window.level = .floating

            let view = ProcessExplorerView()
            window.contentView = NSHostingView(rootView: view)

            windowController = NSWindowController(window: window)
        }

        windowController?.showWindow(nil)
        windowController?.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
