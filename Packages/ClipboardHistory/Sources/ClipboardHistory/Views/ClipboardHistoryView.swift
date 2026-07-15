// ClipboardHistory/Views/ClipboardHistoryView.swift
// The main UI for the Clipboard History module.

import SwiftUI

public struct ClipboardHistoryView: View {
    @State private var store = ClipboardStore.shared

    @State private var searchText = ""
    @State private var selectedItemID: UUID?

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Search clipboard...", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.title3)
            }
            .padding()
            .background(VisualEffectView(material: .sidebar, blendingMode: .behindWindow).ignoresSafeArea())

            Divider()

            // List
            List(selection: $selectedItemID) {
                ForEach(filteredItems) { item in
                    ClipboardItemRow(item: item)
                        .tag(item.id)
                }
            }
            .listStyle(.sidebar)
            .background(VisualEffectView(material: .underWindowBackground, blendingMode: .behindWindow))
        }
        .frame(minWidth: 400, idealWidth: 450, minHeight: 400, idealHeight: 500)
    }

    private var filteredItems: [ClipboardItem] {
        if searchText.isEmpty {
            return store.items
        } else {
            return store.items.filter { item in
                (item.textContent?.localizedCaseInsensitiveContains(searchText) ?? false) ||
                (item.sourceAppName?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
    }
}

private struct ClipboardItemRow: View {
    let item: ClipboardItem

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Icon
            Group {
                if let data = item.imageData, let nsImage = NSImage(data: data) {
                    Image(nsImage: nsImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 40, height: 40)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.secondary.opacity(0.2))
                            .frame(width: 40, height: 40)
                        Image(systemName: "text.quote")
                            .foregroundColor(.secondary)
                    }
                }
            }

            // Text
            VStack(alignment: .leading, spacing: 4) {
                if let text = item.textContent {
                    Text(text)
                        .lineLimit(2)
                        .font(.body)
                }

                HStack {
                    if let appName = item.sourceAppName {
                        Text(appName)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Text(item.timestamp, style: .time)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - VisualEffectView Helper
// Ideally extracted to Core/UI, duplicated here for simplicity

private struct VisualEffectView: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode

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
