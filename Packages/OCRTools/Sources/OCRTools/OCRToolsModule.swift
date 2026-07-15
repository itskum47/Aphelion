// OCRTools/OCRToolsModule.swift
import AppKit
import SwiftUI
import Core

@MainActor
public final class OCRToolsModule: UtilityModule {

    nonisolated public static let moduleID = "ocrTools"
    nonisolated public let displayName = "OCR Tools"
    nonisolated public let moduleDescription = "Screen region selection to instantly copy text."
    nonisolated public let iconSymbol = "text.viewfinder"
    nonisolated public let symbolName = "text.viewfinder"

    public private(set) var isRunning: Bool = false
    private var windowController: NSWindowController?
    private var hotkeyID: HotkeyID?
    nonisolated private let log = MPTLogger(category: "OCRToolsModule")

    private let engine = OCREngine()

    public init() {}

    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true

        let modifiers: NSEvent.ModifierFlags = [.command, .shift]
        let hotkey = HotkeyDescriptor(keyCode: 23, modifiers: modifiers) // Cmd+Shift+5

        hotkeyID = HotkeyManager.shared.register(hotkey) { [weak self] in
            self?.startCapture()
        }
        log.info("OCR Tools started")
    }

    public func stop() async {
        guard isRunning else { return }
        isRunning = false

        if let id = hotkeyID {
            HotkeyManager.shared.unregister(id)
            hotkeyID = nil
        }

        closeOverlay()
        log.info("OCR Tools stopped")
    }

    public func reset() async {
        closeOverlay()
    }

    private func startCapture() {
        if windowController != nil { return } // already capturing

        guard let screen = NSScreen.main else { return }

        let window = NSWindow(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.backgroundColor = .clear
        window.isOpaque = false
        window.hasShadow = false
        window.level = .screenSaver
        window.ignoresMouseEvents = false

        let view = SelectionOverlayView(
            onSelection: { [weak self] rect in
                self?.closeOverlay()
                self?.processSelection(rect: rect, screen: screen)
            },
            onCancel: { [weak self] in
                self?.closeOverlay()
            }
        )
        window.contentView = NSHostingView(rootView: view)

        windowController = NSWindowController(window: window)
        windowController?.showWindow(nil)
        windowController?.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        // Hide cursor to use custom crosshair
        NSCursor.crosshair.set()
    }

    private func closeOverlay() {
        windowController?.close()
        windowController = nil
        NSCursor.arrow.set()
    }

    private func processSelection(rect: CGRect, screen: NSScreen) {
        // CoreGraphics display coordinates are flipped (origin at top-left)
        // SwiftUI/AppKit has origin at bottom-left
        let displayID = (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? CGMainDisplayID()

        // Flip Y for CoreGraphics
        let flippedY = screen.frame.height - rect.maxY
        let cgRect = CGRect(x: rect.minX, y: flippedY, width: rect.width, height: rect.height)

        Task {
            guard let image = await ScreenCapture.shared.capture(rect: cgRect, displayID: displayID) else {
                log.error("Failed to capture screen image")
                return
            }

            do {
                let text = try await engine.extractText(from: image)
                await MainActor.run {
                    if !text.isEmpty {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(text, forType: .string)
                        log.info("Copied OCR text to clipboard")
                        // Optional: play sound or show notification
                        NSSound(named: "Purr")?.play()
                    } else {
                        log.info("No text found in selection")
                        NSSound(named: "Basso")?.play()
                    }
                }
            } catch {
                log.error("OCR Failed: \(error)")
            }
        }
    }
}
