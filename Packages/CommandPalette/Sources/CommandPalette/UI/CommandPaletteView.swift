// CommandPalette/UI/CommandPaletteView.swift
// The SwiftUI interface for the Command Palette.

import SwiftUI
import Core

public struct CommandPaletteView: View {

    // MARK: - State

    @State private var query: String = ""
    @State private var results: [PaletteResult] = []
    @State private var selectedResultID: UUID? = nil

    // The engine runs in its own actor to keep UI responsive
    private let engine = CommandPaletteEngine()

    public init() {}

    // MARK: - Body

    public var body: some View {
        VStack(spacing: 0) {
            // Search Input
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.secondary)

                TextField("Search apps, files, or calculate...", text: $query)
                    .font(.system(size: 24, weight: .regular))
                    .textFieldStyle(.plain)
                    .onChange(of: query) { _, newValue in
                        performSearch(newValue)
                    }
                    .onSubmit {
                        executeSelectedResult()
                    }
            }
            .padding(16)
            .background(Color(nsColor: .windowBackgroundColor))

            Divider()

            // Results List
            if !results.isEmpty {
                ScrollViewReader { proxy in
                    List(selection: $selectedResultID) {
                        ForEach(groupedResults, id: \.category) { category, items in
                            Section(header: Text(category.rawValue).font(.caption).fontWeight(.semibold)) {
                                ForEach(items) { result in
                                    ResultRow(result: result, isSelected: selectedResultID == result.id)
                                        .tag(result.id)
                                        .id(result.id)
                                        .onTapGesture {
                                            executeResult(result)
                                        }
                                }
                            }
                        }
                    }
                    .listStyle(.sidebar)
                    .frame(maxHeight: min(CGFloat(results.count * 44 + groupedResults.count * 20), 400))
                    // Handle arrow keys natively using the selection binding
                    .onChange(of: selectedResultID) { _, newID in
                        if let id = newID {
                            withAnimation(.easeInOut(duration: 0.1)) {
                                proxy.scrollTo(id, anchor: .center)
                            }
                        }
                    }
                }
            } else if !query.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text("No results found")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 120)
                .background(Color(nsColor: .windowBackgroundColor))
            }
        }
        .background(VisualEffectView(material: .hudWindow, blendingMode: .behindWindow))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        // Shadow will be provided by the window, but we can add a subtle border
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color(nsColor: .separatorColor).opacity(0.5), lineWidth: 1)
        )
        // Reset state when window becomes visible
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in
            // Wait a tick so we don't clear while it's dismissing
            DispatchQueue.main.async {
                self.query = ""
                self.results = []
                self.selectedResultID = nil
            }
        }
    }

    // MARK: - Computed

    private var groupedResults: [(category: ResultCategory, items: [PaletteResult])] {
        let grouped = Dictionary(grouping: results) { $0.category }
        return grouped
            .sorted { $0.key.priority > $1.key.priority }
            .map { (category: $0.key, items: $0.value) }
    }

    // MARK: - Actions

    private func performSearch(_ query: String) {
        Task {
            let newResults = await engine.search(query: query)
            await MainActor.run {
                self.results = newResults
                if let first = newResults.first {
                    // Only auto-select if our previous selection is no longer valid
                    if selectedResultID == nil || !newResults.contains(where: { $0.id == selectedResultID }) {
                        self.selectedResultID = first.id
                    }
                } else {
                    self.selectedResultID = nil
                }
            }
        }
    }

    private func executeSelectedResult() {
        if let id = selectedResultID, let result = results.first(where: { $0.id == id }) {
            executeResult(result)
        }
    }

    private func executeResult(_ result: PaletteResult) {
        // Hide window first to make the action feel instantaneous
        NSApp.keyWindow?.close()

        // Execute action
        Task {
            await result.action()
        }
    }
}

// MARK: - ResultRow

private struct ResultRow: View {
    let result: PaletteResult
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 12) {
            // Icon
            iconView(for: result)
                .foregroundStyle(isSelected ? .white : .primary)

            // Text
            VStack(alignment: .leading, spacing: 2) {
                Text(result.title)
                    .font(.body)
                    .foregroundStyle(isSelected ? .white : .primary)

                if !result.subtitle.isEmpty {
                    Text(result.subtitle)
                        .font(.caption)
                        .foregroundStyle(isSelected ? .white.opacity(0.8) : .secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }

            Spacer()
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(isSelected ? Color.accentColor : Color.clear)
        )
    }

    @ViewBuilder
    private func iconView(for result: PaletteResult) -> some View {
        switch result.icon {
        case .sfSymbol(let name):
            Image(systemName: name)
                .font(.title2)
                .frame(width: 24, height: 24)
        case .image, .appIcon, .fileIcon:
            Image(nsImage: result.icon.nsImage(size: 24))
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 24, height: 24)
        }
    }
}

// MARK: - VisualEffectView

private struct VisualEffectView: NSViewRepresentable {
    let material: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}
