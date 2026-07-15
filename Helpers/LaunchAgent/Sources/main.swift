// Helpers/LaunchAgent/Sources/main.swift
// LaunchAgent — runs as the user's account (not root).
// Responsibilities:
//   1. Monitor NSPasteboard for clipboard history
//   2. Relay global hotkey events to main app via NSDistributedNotificationCenter
//   3. Stay running in background even when main app is not active

import Foundation
import AppKit

// MARK: - Agent Entry Point

NSLog("[LaunchAgent] Aphelion LaunchAgent starting")

// Start clipboard monitor
let clipboardMonitor = ClipboardMonitor()
clipboardMonitor.start()

// Start hotkey relay (Carbon hotkeys registered in main app; agent is notified via DNCenter)
// The agent listens for NSDistributedNotificationCenter events from the main app's hotkey handler

NSLog("[LaunchAgent] Running. Clipboard monitor active.")
RunLoop.main.run()
