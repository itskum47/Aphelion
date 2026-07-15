// ScreenshotTools/ScreenshotToolsModule.swift
import AppKit
import SwiftUI
import Core

public final class ScreenCapture: @unchecked Sendable {
    public static let shared = ScreenCapture()
    private init() {}

    public func capture(rect: CGRect, displayID: CGDirectDisplayID) async -> CGImage? {
        return await withCheckedContinuation { continuation in
            let tempPath = NSTemporaryDirectory() + UUID().uuidString + ".png"
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
            let rArgs = "\(Int(rect.minX)),\(Int(rect.minY)),\(Int(rect.width)),\(Int(rect.height))"
            process.arguments = ["-x", "-R\(rArgs)", tempPath]

            process.terminationHandler = { p in
                guard let data = try? Data(contentsOf: URL(fileURLWithPath: tempPath)),
                      let source = CGImageSourceCreateWithData(data as CFData, nil),
                      let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
                    continuation.resume(returning: nil)
                    return
                }
                try? FileManager.default.removeItem(atPath: tempPath)
                continuation.resume(returning: image)
            }

            do {
                try process.run()
            } catch {
                continuation.resume(returning: nil)
            }
        }
    }
}

@MainActor
public final class ScreenshotToolsModule: UtilityModule {

    nonisolated public static let moduleID = "screenshotTools"
    nonisolated public let displayName = "Screenshot Tools"
    nonisolated public let moduleDescription = "Beautify screenshots with background and shadow."
    nonisolated public let iconSymbol = "camera.viewfinder"
    nonisolated public let symbolName = "camera.viewfinder"

    public private(set) var isRunning: Bool = false
    private var overlayWindowController: NSWindowController?
    private var editorWindowController: NSWindowController?
    private var hotkeyID: HotkeyID?
    nonisolated private let log = MPTLogger(category: "ScreenshotToolsModule")

    public init() {}

    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true

        let modifiers: NSEvent.ModifierFlags = [.command, .shift]
        let hotkey = HotkeyDescriptor(keyCode: 20, modifiers: modifiers) // Cmd+Shift+3

        hotkeyID = HotkeyManager.shared.register(hotkey) { [weak self] in
            self?.startCapture()
        }
        log.info("Screenshot Tools started")
    }

    public func stop() async {
        guard isRunning else { return }
        isRunning = false

        if let id = hotkeyID {
            HotkeyManager.shared.unregister(id)
            hotkeyID = nil
        }

        closeOverlay()
        editorWindowController?.close()
        editorWindowController = nil
        log.info("Screenshot Tools stopped")
    }

    public func reset() async {
        closeOverlay()
        editorWindowController?.close()
        editorWindowController = nil
    }

    private func startCapture() {
        if overlayWindowController != nil { return } // already capturing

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

        overlayWindowController = NSWindowController(window: window)
        overlayWindowController?.showWindow(nil)
        overlayWindowController?.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        NSCursor.crosshair.set()
    }

    private func closeOverlay() {
        overlayWindowController?.close()
        overlayWindowController = nil
        NSCursor.arrow.set()
    }

    private func processSelection(rect: CGRect, screen: NSScreen) {
        let displayID = (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? CGMainDisplayID()

        let flippedY = screen.frame.height - rect.maxY
        let cgRect = CGRect(x: rect.minX, y: flippedY, width: rect.width, height: rect.height)

        Task {
            guard let image = await ScreenCapture.shared.capture(rect: cgRect, displayID: displayID) else {
                log.error("Failed to capture screen image")
                return
            }

            openEditor(with: image)
        }
    }

    private func openEditor(with image: CGImage) {
        if let wc = editorWindowController, wc.window?.isVisible == true {
            wc.close()
        }

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 800, height: 600),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Screenshot Editor"
        window.center()
        window.isReleasedWhenClosed = false
        window.level = .floating

        let view = ScreenshotEditorView(image: image)
        window.contentView = NSHostingView(rootView: view)

        editorWindowController = NSWindowController(window: window)
        editorWindowController?.showWindow(nil)
        editorWindowController?.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
