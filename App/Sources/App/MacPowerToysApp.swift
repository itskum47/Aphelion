// App/Sources/App/MacPowerToysApp.swift
// Main application entry point.
// LSUIElement = YES means no Dock icon — this is a menu bar utility.

import SwiftUI

@main
struct MacPowerToysApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // The main UI is driven by NSStatusItem + NSPanel (via AppDelegate).
        // Settings is opened programmatically to allow proper activation policy toggling.
        Settings {
            EmptyView()
        }
    }
}
