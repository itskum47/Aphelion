// CommandPalette/Providers/AppSearchProvider.swift
// Searches for applications installed on the system.

import Foundation
import AppKit

public struct AppSearchProvider: CommandProvider {

    public let providerID = "com.macpowertoys.palette.apps"

    // We cache apps on init to make searching < 1ms
    private let appCache: [AppInfo]

    public init() {
        // Build cache of applications
        var apps: [AppInfo] = []
        let searchURLs = [
            URL(fileURLWithPath: "/Applications"),
            URL(fileURLWithPath: "/System/Applications"),
            URL(fileURLWithPath: "/System/Applications/Utilities"),
            URL(fileURLWithPath: "/Users/\(NSUserName())/Applications")
        ]

        let fm = FileManager.default
        let keys: [URLResourceKey] = [.isApplicationKey, .nameKey, .localizedNameKey]

        for searchURL in searchURLs {
            guard let enumerator = fm.enumerator(
                at: searchURL,
                includingPropertiesForKeys: keys,
                options: [.skipsPackageDescendants, .skipsHiddenFiles],
                errorHandler: nil
            ) else { continue }

            for case let url as URL in enumerator {
                if let resourceValues = try? url.resourceValues(forKeys: Set(keys)),
                   resourceValues.isApplication == true {

                    let name = resourceValues.localizedName ?? resourceValues.name ?? url.lastPathComponent
                    let cleanName = (name as NSString).deletingPathExtension

                    apps.append(AppInfo(
                        name: cleanName,
                        path: url.path,
                        bundleID: Bundle(url: url)?.bundleIdentifier
                    ))
                }
            }
        }

        self.appCache = apps
    }

    public func fetchResults(for query: String) async -> [PaletteResult] {
        if query.isEmpty { return [] }

        let lowerQuery = query.lowercased()

        var results: [PaletteResult] = []
        for app in appCache {
            let lowerName = app.name.lowercased()

            var score = 0.0
            if lowerName == lowerQuery {
                score = 1.0
            } else if lowerName.hasPrefix(lowerQuery) {
                score = 0.9
            } else if lowerName.contains(lowerQuery) {
                score = 0.5
            }

            if score > 0 {
                let icon: ResultIcon
                if let bundleID = app.bundleID {
                    icon = .appIcon(bundleID: bundleID)
                } else {
                    icon = .fileIcon(path: app.path)
                }

                results.append(PaletteResult(
                    category: .applications,
                    title: app.name,
                    subtitle: app.path,
                    icon: icon,
                    relevanceScore: score,
                    action: { @MainActor in
                        NSWorkspace.shared.open(URL(fileURLWithPath: app.path))
                    }
                ))
            }
        }

        // Sort by relevance, then name
        results.sort {
            if $0.relevanceScore == $1.relevanceScore {
                return $0.title < $1.title
            }
            return $0.relevanceScore > $1.relevanceScore
        }

        return Array(results.prefix(10))
    }
}

// MARK: - AppInfo

private struct AppInfo: Sendable {
    let name: String
    let path: String
    let bundleID: String?
}
