// CommandPalette/Providers/SystemCommandProvider.swift
// Provides system-level commands like Sleep, Lock Screen, Restart.

import Foundation
import AppKit

public struct SystemCommandProvider: CommandProvider {

    public let providerID = "com.macpowertoys.palette.system"

    // Static list of commands
    private let commands: [SystemCommand] = [
        SystemCommand(title: "Sleep", subtitle: "Put the Mac to sleep", icon: "moon.fill") {
            _ = await runAppleScript("tell application \"Finder\" to sleep")
        },
        SystemCommand(title: "Restart", subtitle: "Restart the Mac", icon: "arrow.triangle.2.circlepath") {
            _ = await runAppleScript("tell application \"Finder\" to restart")
        },
        SystemCommand(title: "Shut Down", subtitle: "Shut down the Mac", icon: "power") {
            _ = await runAppleScript("tell application \"Finder\" to shut down")
        },
        SystemCommand(title: "Log Out", subtitle: "Log out of current user account", icon: "person.crop.circle.badge.xmark") {
            _ = await runAppleScript("tell application \"System Events\" to log out")
        },
        SystemCommand(title: "Lock Screen", subtitle: "Lock the Mac", icon: "lock.fill") {
            // Lock screen requires a different approach or AppleScript via System Events
            _ = await runAppleScript("tell application \"System Events\" to keystroke \"q\" using {command down, control down}")
        },
        SystemCommand(title: "Empty Trash", subtitle: "Empty the Trash", icon: "trash.fill") {
            _ = await runAppleScript("tell application \"Finder\" to empty trash")
        },
        SystemCommand(title: "Toggle Dark Mode", subtitle: "Switch between light and dark appearance", icon: "circle.lefthalf.filled") {
            _ = await runAppleScript("tell application \"System Events\" to tell appearance preferences to set dark mode to not dark mode")
        }
    ]

    public init() {}

    public func fetchResults(for query: String) async -> [PaletteResult] {
        if query.isEmpty { return [] }

        let lowerQuery = query.lowercased()
        var results: [PaletteResult] = []

        for cmd in commands {
            let lowerTitle = cmd.title.lowercased()
            let lowerSubtitle = cmd.subtitle.lowercased()

            var score = 0.0
            if lowerTitle == lowerQuery {
                score = 1.0
            } else if lowerTitle.hasPrefix(lowerQuery) {
                score = 0.9
            } else if lowerTitle.contains(lowerQuery) {
                score = 0.6
            } else if lowerSubtitle.contains(lowerQuery) {
                score = 0.3
            }

            if score > 0 {
                results.append(PaletteResult(
                    category: .systemCommands,
                    title: cmd.title,
                    subtitle: cmd.subtitle,
                    icon: .sfSymbol(cmd.icon),
                    relevanceScore: score,
                    action: cmd.action
                ))
            }
        }

        return results
    }
}

// MARK: - Private Helper

private struct SystemCommand: Sendable {
    let title: String
    let subtitle: String
    let icon: String
    let action: @Sendable () async -> Void
}

private func runAppleScript(_ script: String) async -> Bool {
    return await withCheckedContinuation { continuation in
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", script]

        process.terminationHandler = { p in
            continuation.resume(returning: p.terminationStatus == 0)
        }

        do {
            try process.run()
        } catch {
            continuation.resume(returning: false)
        }
    }
}
