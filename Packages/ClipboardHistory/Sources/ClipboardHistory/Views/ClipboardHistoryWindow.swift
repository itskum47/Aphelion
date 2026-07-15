// ClipboardHistory/Views/ClipboardHistoryWindow.swift
// Window for displaying Clipboard History.

import AppKit
import SwiftUI
import Core

public final class ClipboardHistoryWindow: NSPanel {

    public init() {
        let contentRect = NSRect(x: 0, y: 0, width: 450, height: 500)

        super.init(
            contentRect: contentRect,
            styleMask: [.borderless, .nonactivatingPanel, .hudWindow, .resizable],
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
        self.hidesOnDeactivate = true

        // Host the SwiftUI View
        let rootView = ClipboardHistoryView()
        let hostingView = NSHostingView(rootView: rootView)
        self.contentView = hostingView

        self.center()
    }

    public override var canBecomeKey: Bool {
        return true
    }

    public override var canBecomeMain: Bool {
        return true
    }

    public override func resignKey() {
        super.resignKey()
        self.close()
    }

    public override func cancelOperation(_ sender: Any?) {
        self.close()
    }
}
