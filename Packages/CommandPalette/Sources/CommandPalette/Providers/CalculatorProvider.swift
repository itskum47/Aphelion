// CommandPalette/Providers/CalculatorProvider.swift
// Provides calculator results.

import Foundation
import AppKit

public struct CalculatorProvider: CommandProvider {

    public let providerID = "com.macpowertoys.palette.calculator"

    public init() {}

    public func fetchResults(for query: String) async -> [PaletteResult] {
        guard !query.isEmpty else { return [] }

        // Fast-path: does this even look like a math expression?
        guard ExpressionCalculator.looksLikeMathExpression(query) else { return [] }

        // Evaluate
        if let calcResult = ExpressionCalculator.evaluate(query) {
            return [
                PaletteResult(
                    category: .calculator,
                    title: calcResult.formattedResult,
                    subtitle: calcResult.expression,
                    icon: .sfSymbol("equal.circle.fill"),
                    relevanceScore: 1.0, // Calculator is highest priority when active
                    action: { @MainActor in
                        let pb = NSPasteboard.general
                        pb.clearContents()
                        pb.setString(calcResult.formattedResult, forType: .string)
                    }
                )
            ]
        }

        return []
    }
}
