// CommandPalette/Providers/CommandProvider.swift
// Protocol for providing results to the Command Palette.

import Foundation

/// A source of results for the Command Palette.
/// Providers are registered with the engine and queried on every keystroke.
public protocol CommandProvider: Sendable {

    /// The unique identifier for this provider.
    var providerID: String { get }

    /// Queries the provider for results matching the input string.
    /// - Parameter query: The user's input string. Empty string means "default state".
    /// - Returns: An array of results. Must return quickly (ideally < 10ms).
    func fetchResults(for query: String) async -> [PaletteResult]
}
