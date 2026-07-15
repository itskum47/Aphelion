// CommandPalette/UI/CommandPaletteWindow.swift
// Custom NSPanel for the Command Palette (floating, transparent, borderless).

import AppKit
import SwiftUI
import Core

public final class CommandPaletteWindow: NSPanel {

    // MARK: - Init

    public init() {
        // Set up width based on Settings
        let width = SettingsStore.shared.get(.commandPaletteWidth, default: 680.0) as Double

        let contentRect = NSRect(x: 0, y: 0, width: width, height: 60)

        super.init(
            contentRect: contentRect,
            styleMask: [.borderless, .nonactivatingPanel, .hudWindow],
            backing: .buffered,
            defer: false
        )

        self.isFloatingPanel = true
        self.level = .floating
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        self.isOpaque = false
        self.backgroundColor = .clear
        self.hasShadow = true
        self.isMovableByWindowBackground = true

        // Hide window when it loses focus
        self.hidesOnDeactivate = true

        // Host the SwiftUI View
        let rootView = CommandPaletteView()
        let hostingView = NSHostingView(rootView: rootView)
        self.contentView = hostingView

        self.center()

        // Slight vertical offset (golden ratio-ish placement rather than dead center)
        if let screen = NSScreen.main {
            let screenFrame = screen.visibleFrame
            let x = screenFrame.midX - (width / 2.0)
            let y = screenFrame.midY + (screenFrame.height * 0.1)
            self.setFrameOrigin(NSPoint(x: x, y: y))
        }
    }

    // MARK: - Event Handling

    public override var canBecomeKey: Bool {
        return true
    }

    public override var canBecomeMain: Bool {
        return true
    }

    public override func resignKey() {
        super.resignKey()
        // Automatically hide when clicking outside
        self.close()
    }

    // Handle Escape key to close
    public override func cancelOperation(_ sender: Any?) {
        self.close()
    }
}
