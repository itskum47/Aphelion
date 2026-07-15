// App/Sources/App/AppDelegate.swift
// NSApplicationDelegate that owns the menu bar icon and orchestrates startup.
// @MainActor ensures all delegate methods run on the main thread.

import AppKit
import SwiftUI
import Core

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {

    // MARK: - Private State

    // Menu bar coordinator — owns the NSStatusItem. Strong reference is CRITICAL.
    // If this is stored in a local var or becomes nil, the icon disappears instantly.
    private var menuBarCoordinator: MenuBarCoordinator?

    // Settings window controller — opened on demand with activation policy toggle
    private var settingsWindowController: NSWindowController?

    // Onboarding window controller
    private var onboardingWindowController: NSWindowController?

    private let orchestrator = AppOrchestrator()
    private let log = MPTLogger(category: "AppDelegate")

    // MARK: - NSApplicationDelegate

    func applicationDidFinishLaunching(_ notification: Notification) {
        log.info("Aphelion launching…")

        // Configure app group directories
        do {
            try AppGroupPaths.ensureDirectoriesExist()
        } catch {
            log.error("Failed to create app group directories: \(error)")
        }

        // Initialize settings (triggers App Group UserDefaults)
        _ = SettingsStore.shared

        // Show menu bar icon immediately (before modules start — < 300ms target)
        menuBarCoordinator = MenuBarCoordinator()
        menuBarCoordinator?.onSettingsTapped = { [weak self] in
            self?.openSettings()
        }

        // Start all enabled modules asynchronously
        Task {
            await orchestrator.start()
            log.info("All modules started")
        }

        // Show onboarding on first launch
        if !UserDefaults.standard.bool(forKey: "hasCompletedOnboarding") {
            openOnboarding()
        }

        log.info("Aphelion launch complete")
    }

    func applicationWillTerminate(_ notification: Notification) {
        log.info("Aphelion terminating — stopping all modules")
        Task {
            await ModuleRegistry.shared.stopAllModules()
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        // Re-opening the app (e.g., clicking Dock icon if it appears) → open settings
        if !flag {
            openSettings()
        }
        return false
    }

    // MARK: - Window Management

    /// Opens the Settings window, temporarily switching activation policy to .regular
    /// so that text fields receive keyboard input (critical bug: LSUIElement apps
    /// can't receive input if they stay as .accessory when showing normal windows).
    func openSettings() {
        if settingsWindowController?.window?.isVisible == true {
            settingsWindowController?.window?.makeKeyAndOrderFront(nil)
            return
        }

        // Temporarily become a regular app so settings window gets input
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)

        let settingsView = SettingsView()
            .environmentObject(SettingsStore.shared)
            .frame(minWidth: 720, minHeight: 500)

        let hostingController = NSHostingController(rootView: settingsView)
        let window = NSWindow(contentViewController: hostingController)
        window.title = "Aphelion Settings"
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
        window.setContentSize(NSSize(width: 720, height: 540))
        window.center()

        let controller = NSWindowController(window: window)
        settingsWindowController = controller
        controller.showWindow(nil)

        // When settings closes, return to accessory mode and restore prior app focus
        window.delegate = self
    }

    func openOnboarding() {
        let onboardingView = OnboardingView()
        let hostingController = NSHostingController(rootView: onboardingView)
        let window = NSWindow(contentViewController: hostingController)
        window.title = "Welcome to Aphelion"
        window.styleMask = [.titled, .closable]
        window.setContentSize(NSSize(width: 640, height: 480))
        window.center()

        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)

        window.delegate = self

        let controller = NSWindowController(window: window)
        onboardingWindowController = controller
        controller.showWindow(nil)
    }
}

// MARK: - NSWindowDelegate

extension AppDelegate: NSWindowDelegate {
    func windowWillClose(_ notification: Notification) {
        // Return to menu-bar-only mode when the last window closes
        DispatchQueue.main.async {
            let hasVisibleWindows = NSApp.windows.contains { $0.isVisible && $0.className != "NSStatusBarWindow" }
            if !hasVisibleWindows {
                NSApp.setActivationPolicy(.accessory)
                self.log.debug("All windows closed — returned to accessory mode")
            }
        }
    }
}
