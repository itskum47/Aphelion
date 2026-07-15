// PowerRename/Engine/PowerRenameEngine.swift
import Foundation

public struct RenameRule: Sendable {
    public var findText: String
    public var replaceText: String
    public var useRegex: Bool
    public var matchCase: Bool

    public init(findText: String = "", replaceText: String = "", useRegex: Bool = false, matchCase: Bool = false) {
        self.findText = findText
        self.replaceText = replaceText
        self.useRegex = useRegex
        self.matchCase = matchCase
    }
}

public struct RenamedItem: Identifiable, Sendable {
    public let id: UUID
    public let originalURL: URL
    public let newName: String

    public init(id: UUID = UUID(), originalURL: URL, newName: String) {
        self.id = id
        self.originalURL = originalURL
        self.newName = newName
    }
}

public final class PowerRenameEngine: Sendable {

    public init() {}

    public func previewRenames(for urls: [URL], with rule: RenameRule) -> [RenamedItem] {
        return urls.map { url in
            let originalName = url.lastPathComponent
            let newName = applyRule(rule, to: originalName)
            return RenamedItem(originalURL: url, newName: newName)
        }
    }

    public func executeRenames(_ items: [RenamedItem]) async throws {
        try await Task.detached(priority: .userInitiated) {
            let fm = FileManager.default
            var completedRenames: [(original: URL, new: URL)] = []

            for item in items {
                let originalName = item.originalURL.lastPathComponent
                if originalName != item.newName {
                    let destURL = item.originalURL.deletingLastPathComponent().appendingPathComponent(item.newName)
                    do {
                        try fm.moveItem(at: item.originalURL, to: destURL)
                        completedRenames.append((original: item.originalURL, new: destURL))
                    } catch {
                        // Rollback on failure
                        for completed in completedRenames.reversed() {
                            try? fm.moveItem(at: completed.new, to: completed.original)
                        }
                        throw error
                    }
                }
            }
        }.value
    }

    private func applyRule(_ rule: RenameRule, to name: String) -> String {
        guard !rule.findText.isEmpty else { return name }

        if rule.useRegex {
            var options: NSRegularExpression.Options = []
            if !rule.matchCase {
                options.insert(.caseInsensitive)
            }
            if let regex = try? NSRegularExpression(pattern: rule.findText, options: options) {
                let range = NSRange(name.startIndex..., in: name)
                return regex.stringByReplacingMatches(in: name, options: [], range: range, withTemplate: rule.replaceText)
            }
        } else {
            let options: String.CompareOptions = rule.matchCase ? [] : [.caseInsensitive]
            return name.replacingOccurrences(of: rule.findText, with: rule.replaceText, options: options)
        }

        return name
    }
}
