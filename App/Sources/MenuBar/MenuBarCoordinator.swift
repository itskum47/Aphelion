// App/Sources/MenuBar/MenuBarCoordinator.swift
// Owns the NSStatusItem and menu bar popover.
// CRITICAL: This object must be stored as a STRONG reference.
// If it's a local variable or gets released, the menu bar icon disappears.

import AppKit
import SwiftUI
import Core

/// Manages the Aphelion menu bar icon and quick-action popover.
///
/// Design decisions:
/// - `NSStatusItem` stored as instance property (strong reference is mandatory).
/// - Popover hosted with `NSHostingController` for SwiftUI content.
/// - Popover size is explicitly set to prevent 0×0 render bug.
@MainActor
final class MenuBarCoordinator {

    // MARK: - Callbacks

    var onSettingsTapped: (() -> Void)?

    // MARK: - Private

    // STRONG REFERENCE: if this becomes nil, the icon disappears
    private let statusItem: NSStatusItem
    private var popover: NSPopover?
    private let log = MPTLogger(category: "MenuBarCoordinator")

    // MARK: - Lifecycle

    init() {
        // Create status item in the system menu bar
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        setupButton()
        setupPopover()

        log.info("Menu bar icon created")
    }

    // MARK: - Setup

    private func setupButton() {
        guard let button = statusItem.button else {
            log.error("Failed to get status item button — menu bar may be full")
            return
        }

        // Use template image so it renders correctly in both light and dark modes
        if let image = NSImage(
            systemSymbolName: "slider.horizontal.3",
            accessibilityDescription: "Aphelion"
        ) {
            image.isTemplate = true
            button.image = image
        } else {
            button.title = "⚙️"
        }

        button.toolTip = "Aphelion"
        button.action = #selector(togglePopover(_:))
        button.target = self
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
    }

    private func setupPopover() {
        let popoverView = MenuBarPopoverView(onSettingsTapped: { [weak self] in
            self?.closePopover()
            self?.onSettingsTapped?()
        })

        let hostingController = NSHostingController(rootView: popoverView)
        // Explicit frame prevents the 0×0 SwiftUI popover bug
        hostingController.view.frame = NSRect(x: 0, y: 0, width: 300, height: 360)

        let pop = NSPopover()
        pop.contentViewController = hostingController
        pop.contentSize = NSSize(width: 300, height: 360)
        pop.behavior = .transient  // Closes on click outside
        pop.animates = true
        self.popover = pop
    }

    // MARK: - Actions

    @objc private func togglePopover(_ sender: NSStatusBarButton) {
        guard let event = NSApp.currentEvent else { return }

        if event.type == .rightMouseUp {
            showContextMenu()
        } else {
            if popover?.isShown == true {
                closePopover()
            } else {
                openPopover()
            }
        }
    }

    private func openPopover() {
        guard let button = statusItem.button, let popover = popover else { return }
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    }

    private func closePopover() {
        popover?.performClose(nil)
    }

    private func showContextMenu() {
        let menu = NSMenu()

        menu.addItem(withTitle: "Open Command Palette", action: #selector(openCommandPalette), keyEquivalent: "")
        menu.addItem(withTitle: "Open Clipboard History", action: #selector(openClipboardHistory), keyEquivalent: "")
        menu.addItem(NSMenuItem.separator())
        menu.addItem(withTitle: "Settings…", action: #selector(openSettings), keyEquivalent: ",")
        menu.addItem(NSMenuItem.separator())
        menu.addItem(withTitle: "Quit Aphelion", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")

        // Set targets for selectors
        for item in menu.items {
            item.target = self
        }

        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil  // Remove menu after shown so left-click works again
    }

    @objc private func openCommandPalette() {
        NotificationCenter.default.post(
            name: .mptShowCommandPalette,
            object: nil
        )
    }

    @objc private func openClipboardHistory() {
        NotificationCenter.default.post(
            name: .mptShowClipboardHistory,
            object: nil
        )
    }

    @objc private func openSettings() {
        onSettingsTapped?()
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let mptShowCommandPalette = Notification.Name("com.macpowertoys.showCommandPalette")
    static let mptShowClipboardHistory = Notification.Name("com.macpowertoys.showClipboardHistory")
    static let mptShowAIAssistant = Notification.Name("com.macpowertoys.showAIAssistant")
}
