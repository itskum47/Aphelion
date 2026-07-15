// HostsManager/Views/HostsManagerView.swift
import SwiftUI

public struct HostsManagerView: View {
    @State private var hostsContent = ""
    @State private var isLoading = true
    @State private var saveError: String?
    @State private var isSaving = false
    private let engine = HostsManagerEngine()

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Hosts Manager")
                    .font(.headline)
                Spacer()
                if isSaving {
                    ProgressView().controlSize(.small)
                }
                if let error = saveError {
                    Text(error).foregroundColor(.red).font(.caption)
                }
                Button("Flush DNS") {
                    flushDNS()
                }
                Button("Save") {
                    saveContent()
                }
                .keyboardShortcut("s", modifiers: .command)
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .background(Color(nsColor: .windowBackgroundColor))

            Divider()

            if isLoading {
                Spacer()
                ProgressView()
                Spacer()
            } else {
                TextEditor(text: $hostsContent)
                    .font(.system(.body, design: .monospaced))
                    .padding()
                    .background(Color(nsColor: .textBackgroundColor))
            }
        }
        .onAppear {
            loadContent()
        }
        .frame(minWidth: 500, minHeight: 400)
    }

    private func loadContent() {
        isLoading = true
        Task {
            do {
                let content = try await engine.fetchHostsContent()
                await MainActor.run {
                    self.hostsContent = content
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.saveError = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }

    private func saveContent() {
        isSaving = true
        saveError = nil
        Task {
            do {
                try await engine.saveHostsContent(hostsContent)
                // Optionally flush DNS on save
                try await engine.flushDNS()
                await MainActor.run {
                    self.isSaving = false
                }
            } catch {
                await MainActor.run {
                    self.saveError = error.localizedDescription
                    self.isSaving = false
                }
            }
        }
    }

    private func flushDNS() {
        Task {
            do {
                try await engine.flushDNS()
            } catch {
                await MainActor.run {
                    self.saveError = error.localizedDescription
                }
            }
        }
    }
}
