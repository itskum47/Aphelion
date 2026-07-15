// ImageTools/ImageToolsModule.swift
import AppKit
import SwiftUI
import Core

@MainActor
public final class ImageToolsModule: UtilityModule {

    nonisolated public static let moduleID = "imageTools"
    nonisolated public let displayName = "Image Tools"
    nonisolated public let moduleDescription = "Optimize and resize images easily."
    nonisolated public let iconSymbol = "photo.stack"
    nonisolated public let symbolName = "photo.stack"

    public private(set) var isRunning: Bool = false
    private var windowController: NSWindowController?
    private var hotkeyID: HotkeyID?
    nonisolated private let log = MPTLogger(category: "ImageToolsModule")

    public init() {}

    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true

        do {
            let modifiers: NSEvent.ModifierFlags = [.command, .option]
            let hotkey = HotkeyDescriptor(keyCode: 34, modifiers: modifiers) // Cmd+Option+I (I for Image)

            hotkeyID = try HotkeyManager.shared.register(hotkey) { [weak self] in
                self?.toggleWindow()
            }
            log.info("Image Tools started")
        } catch {
            log.error("Failed to register Image Tools hotkey: \(error)")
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
        log.info("Image Tools stopped")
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
                contentRect: NSRect(x: 0, y: 0, width: 500, height: 400),
                styleMask: [.titled, .closable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            window.title = "Image Tools"
            window.center()
            window.isReleasedWhenClosed = false
            window.level = .floating

            let view = ImageToolsView()
            window.contentView = NSHostingView(rootView: view)

            windowController = NSWindowController(window: window)
        }

        windowController?.showWindow(nil)
        windowController?.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
