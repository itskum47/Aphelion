// PowerRename/Views/PowerRenameView.swift
import SwiftUI
import UniformTypeIdentifiers

public struct PowerRenameView: View {
    @State private var rule = RenameRule()
    @State private var originalURLs: [URL] = []
    @State private var previewItems: [RenamedItem] = []
    @State private var isProcessing = false
    @State private var statusMessage: String?

    private let engine = PowerRenameEngine()

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            // Drop Zone
            ZStack {
                Color(nsColor: .controlBackgroundColor)
                if originalURLs.isEmpty {
                    VStack {
                        Image(systemName: "folder.badge.plus")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text("Drop files or folders here")
                            .foregroundColor(.secondary)
                    }
                } else {
                    Table(previewItems) {
                        TableColumn("Original Name") { item in
                            Text(item.originalURL.lastPathComponent)
                                .foregroundColor(.secondary)
                        }
                        TableColumn("New Name") { item in
                            Text(item.newName)
                                .foregroundColor(item.originalURL.lastPathComponent != item.newName ? .blue : .primary)
                        }
                    }
                }
            }
            .frame(minHeight: 200)
            .onDrop(of: [.fileURL], isTargeted: nil) { providers in
                handleDrop(providers)
                return true
            }

            Divider()

            // Rules Configuration
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    TextField("Find", text: $rule.findText)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: rule.findText) { updatePreview() }

                    TextField("Replace", text: $rule.replaceText)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: rule.replaceText) { updatePreview() }
                }

                HStack {
                    Toggle("Regex", isOn: $rule.useRegex)
                        .onChange(of: rule.useRegex) { updatePreview() }
                    Toggle("Match Case", isOn: $rule.matchCase)
                        .onChange(of: rule.matchCase) { updatePreview() }
                    Spacer()
                    Button("Clear Files") {
                        originalURLs.removeAll()
                        previewItems.removeAll()
                        statusMessage = nil
                    }
                    Button("Apply Rename") {
                        applyRename()
                    }
                    .keyboardShortcut(.return, modifiers: .command)
                    .buttonStyle(.borderedProminent)
                    .disabled(previewItems.isEmpty || rule.findText.isEmpty)
                }
            }
            .padding()
            .background(Color(nsColor: .windowBackgroundColor))

            if let msg = statusMessage {
                Text(msg)
                    .font(.caption)
                    .padding(.bottom, 5)
            }
        }
        .frame(minWidth: 600, minHeight: 450)
    }

    private func handleDrop(_ providers: [NSItemProvider]) {
        statusMessage = nil
        Task {
            var newURLs: [URL] = []
            for provider in providers {
                if let item = try? await provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil),
                   let data = item as? Data,
                   let url = URL(dataRepresentation: data, relativeTo: nil) {
                    newURLs.append(url)
                }
            }

            await MainActor.run {
                self.originalURLs.append(contentsOf: newURLs)
                // Deduplicate
                self.originalURLs = Array(Set(self.originalURLs)).sorted(by: { $0.lastPathComponent < $1.lastPathComponent })
                self.updatePreview()
            }
        }
    }

    private func updatePreview() {
        previewItems = engine.previewRenames(for: originalURLs, with: rule)
    }

    private func applyRename() {
        isProcessing = true
        statusMessage = nil

        let itemsToRename = previewItems
        Task {
            do {
                try await engine.executeRenames(itemsToRename)
                await MainActor.run {
                    self.originalURLs.removeAll()
                    self.previewItems.removeAll()
                    self.statusMessage = "Successfully renamed items."
                    self.isProcessing = false
                }
            } catch {
                await MainActor.run {
                    self.statusMessage = "Error: \(error.localizedDescription)"
                    self.isProcessing = false
                }
            }
        }
    }
}
