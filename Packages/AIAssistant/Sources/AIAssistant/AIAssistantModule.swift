// AIAssistant/AIAssistantModule.swift
import AppKit
import SwiftUI
import Core

@MainActor
public final class AIAssistantModule: UtilityModule {

    nonisolated public static let moduleID = "aiAssistant"
    nonisolated public let displayName = "AI Assistant"
    nonisolated public let moduleDescription = "Floating chat window for Local LLMs (Ollama)."
    nonisolated public let iconSymbol = "brain"
    nonisolated public let symbolName = "brain"

    public private(set) var isRunning: Bool = false
    private var windowController: NSWindowController?
    private var hotkeyID: HotkeyID?
    nonisolated private let log = MPTLogger(category: "AIAssistantModule")

    public init() {}

    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true

        let modifiers: NSEvent.ModifierFlags = [.command, .option]
        let hotkey = HotkeyDescriptor(keyCode: 0, modifiers: modifiers) // Cmd+Option+A

        hotkeyID = HotkeyManager.shared.register(hotkey) { [weak self] in
            self?.toggleWindow()
        }
        log.info("AI Assistant started")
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
        log.info("AI Assistant stopped")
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
                contentRect: NSRect(x: 0, y: 0, width: 400, height: 600),
                styleMask: [.titled, .closable, .resizable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            window.title = "AI Assistant"
            window.center()
            window.isReleasedWhenClosed = false
            window.level = .floating

            let view = AIAssistantView()
            window.contentView = NSHostingView(rootView: view)

            windowController = NSWindowController(window: window)
        }

        windowController?.showWindow(nil)
        windowController?.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
