// CommandPalette/Models/PaletteResult.swift
// Data models for Command Palette results.

import Foundation
import AppKit

// MARK: - PaletteResult

/// A single result displayed in the Command Palette.
/// Results are produced by CommandProviders and ranked by the palette engine.
public struct PaletteResult: Identifiable, Sendable {

    // MARK: - Properties

    public let id: UUID
    public let category: ResultCategory
    public let title: String
    public let subtitle: String
    public let icon: ResultIcon
    public let relevanceScore: Double  // Higher = more relevant (0.0–1.0)
    public let action: @Sendable () async -> Void

    // MARK: - Init

    public init(
        id: UUID = UUID(),
        category: ResultCategory,
        title: String,
        subtitle: String = "",
        icon: ResultIcon,
        relevanceScore: Double = 0.5,
        action: @escaping @Sendable () async -> Void
    ) {
        self.id = id
        self.category = category
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.relevanceScore = relevanceScore
        self.action = action
    }
}

// MARK: - ResultCategory

/// Categories of Command Palette results, shown as section headers.
public enum ResultCategory: String, CaseIterable, Sendable {
    case applications = "Applications"
    case calculator = "Calculator"
    case files = "Files"
    case clipboard = "Clipboard"
    case recentFiles = "Recent"
    case systemCommands = "System"
    case moduleCommands = "Tools"
    case webSearch = "Web"
    case plugins = "Plugins"

    var priority: Int {
        switch self {
        case .calculator: return 100
        case .applications: return 90
        case .clipboard: return 80
        case .recentFiles: return 70
        case .moduleCommands: return 60
        case .files: return 50
        case .systemCommands: return 40
        case .webSearch: return 30
        case .plugins: return 20
        }
    }
}

// MARK: - ResultIcon

/// Icon to display alongside a result.
public enum ResultIcon: Sendable {
    case sfSymbol(String)
    case appIcon(bundleID: String)
    case fileIcon(path: String)
    case image(NSImage)

    @MainActor
    public func nsImage(size: CGFloat = 32) -> NSImage {
        switch self {
        case .sfSymbol(let name):
            let config = NSImage.SymbolConfiguration(pointSize: size * 0.6, weight: .regular)
            return NSImage(systemSymbolName: name, accessibilityDescription: nil)?
                .withSymbolConfiguration(config) ?? NSImage()

        case .appIcon(let bundleID):
            if let bundle = Bundle(identifier: bundleID),
               let path = bundle.bundlePath as String? {
                let icon = NSWorkspace.shared.icon(forFile: path)
                icon.size = NSSize(width: size, height: size)
                return icon
            }
            return NSWorkspace.shared.icon(for: .application)

        case .fileIcon(let path):
            let icon = NSWorkspace.shared.icon(forFile: path)
            icon.size = NSSize(width: size, height: size)
            return icon

        case .image(let img):
            return img
        }
    }
}
