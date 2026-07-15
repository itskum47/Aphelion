// CommandPalette/Engine/CommandPaletteEngine.swift
// Orchestrates providers and ranks results.

import Foundation
import Core

public actor CommandPaletteEngine {

    // MARK: - Private State

    private var providers: [any CommandProvider] = []
    private var currentSearchTask: Task<[PaletteResult], Never>?

    // MARK: - Init

    public init() {
        // Register default providers
        providers.append(AppSearchProvider())
        providers.append(CalculatorProvider())
        providers.append(SystemCommandProvider())
    }

    // MARK: - Public API

    public func search(query: String) async -> [PaletteResult] {
        // Cancel any in-flight search task
        currentSearchTask?.cancel()

        let task = Task { [providers] () -> [PaletteResult] in
            // Early exit if cancelled
            if Task.isCancelled { return [] }

            // Query all providers concurrently
            var allResults: [PaletteResult] = []
            await withTaskGroup(of: [PaletteResult].self) { group in
                for provider in providers {
                    group.addTask {
                        // Check cancellation inside the task
                        if Task.isCancelled { return [] }
                        return await provider.fetchResults(for: query)
                    }
                }

                for await results in group {
                    allResults.append(contentsOf: results)
                }
            }

            // Re-check cancellation before heavy sorting
            if Task.isCancelled { return [] }

            // Sort results
            // 1. By Category Priority (highest first)
            // 2. By Relevance Score (highest first)
            // 3. Alphabetically by Title
            allResults.sort { lhs, rhs in
                let lhsPriority = lhs.category.priority
                let rhsPriority = rhs.category.priority

                if lhsPriority != rhsPriority {
                    return lhsPriority > rhsPriority
                }

                if lhs.relevanceScore != rhs.relevanceScore {
                    return lhs.relevanceScore > rhs.relevanceScore
                }

                return lhs.title < rhs.title
            }

            // Return top 50 results to keep UI snappy
            return Array(allResults.prefix(50))
        }

        currentSearchTask = task
        return await task.value
    }
}
