// FileUtilities/FileUtilitiesModule.swift
import AppKit
import SwiftUI
import Core

@MainActor
public final class FileUtilitiesModule: UtilityModule {

    nonisolated public static let moduleID = "fileUtilities"
    nonisolated public let displayName = "File Utilities"
    nonisolated public let moduleDescription = "Analyze files, calculate checksums, and securely shred."
    nonisolated public let iconSymbol = "doc.zipper"
    nonisolated public let symbolName = "doc.zipper"

    public private(set) var isRunning: Bool = false
    private var windowController: NSWindowController?
    private var hotkeyID: HotkeyID?
    nonisolated private let log = MPTLogger(category: "FileUtilitiesModule")

    public init() {}

    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true

        let modifiers: NSEvent.ModifierFlags = [.command, .option]
        let hotkey = HotkeyDescriptor(keyCode: 3, modifiers: modifiers) // Cmd+Option+F

        hotkeyID = HotkeyManager.shared.register(hotkey) { [weak self] in
            self?.toggleWindow()
        }
        log.info("File Utilities started")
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
        log.info("File Utilities stopped")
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
                contentRect: NSRect(x: 0, y: 0, width: 600, height: 450),
                styleMask: [.titled, .closable, .resizable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            window.title = "File Utilities"
            window.center()
            window.isReleasedWhenClosed = false
            window.level = .floating

            let view = FileUtilitiesView()
            window.contentView = NSHostingView(rootView: view)

            windowController = NSWindowController(window: window)
        }

        windowController?.showWindow(nil)
        windowController?.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
