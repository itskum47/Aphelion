// FileUtilities/Views/FileUtilitiesView.swift
import SwiftUI
import UniformTypeIdentifiers

public struct FileUtilitiesView: View {
    @State private var files: [FileInfo] = []
    @State private var isProcessing = false
    @State private var statusMessage: String?

    private let engine = FileUtilitiesEngine()

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Color(nsColor: .controlBackgroundColor)
                if files.isEmpty {
                    VStack {
                        Image(systemName: "doc.badge.gearshape")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text("Drop files here to analyze")
                            .foregroundColor(.secondary)
                    }
                } else {
                    List {
                        ForEach(files) { file in
                            VStack(alignment: .leading) {
                                Text(file.url.lastPathComponent)
                                    .font(.headline)

                                if let md5 = file.md5 {
                                    Text("MD5: \(md5)")
                                        .font(.caption.monospaced())
                                        .textSelection(.enabled)
                                }
                                if let sha = file.sha256 {
                                    Text("SHA256: \(sha)")
                                        .font(.caption.monospaced())
                                        .textSelection(.enabled)
                                }

                                HStack {
                                    if file.isQuarantined {
                                        Text("⚠️ Quarantined")
                                            .foregroundColor(.orange)
                                            .font(.caption)

                                        Button("Remove Quarantine") {
                                            removeQuarantine(for: file)
                                        }
                                        .buttonStyle(.borderless)
                                    }

                                    Spacer()

                                    Button("Secure Shred") {
                                        shred(file: file)
                                    }
                                    .buttonStyle(.borderless)
                                    .foregroundColor(.red)
                                }
                                .padding(.top, 4)
                            }
                            .padding(.vertical, 8)
                            Divider()
                        }
                    }
                }
            }
            .frame(minHeight: 250)
            .onDrop(of: [.fileURL], isTargeted: nil) { providers in
                handleDrop(providers)
                return true
            }

            Divider()

            HStack {
                if isProcessing {
                    ProgressView().controlSize(.small)
                }
                if let msg = statusMessage {
                    Text(msg).font(.caption)
                }
                Spacer()
                Button("Clear") {
                    files.removeAll()
                    statusMessage = nil
                }
            }
            .padding()
            .background(Color(nsColor: .windowBackgroundColor))
        }
        .frame(minWidth: 500, minHeight: 400)
    }

    private func handleDrop(_ providers: [NSItemProvider]) {
        isProcessing = true
        statusMessage = "Analyzing files..."

        Task {
            var newFiles: [FileInfo] = []
            for provider in providers {
                if let item = try? await provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil),
                   let data = item as? Data,
                   let url = URL(dataRepresentation: data, relativeTo: nil) {

                    if let info = try? await engine.analyzeFile(at: url) {
                        newFiles.append(info)
                    }
                }
            }

            await MainActor.run {
                self.files.append(contentsOf: newFiles)
                self.isProcessing = false
                self.statusMessage = "Analysis complete."
            }
        }
    }

    private func removeQuarantine(for file: FileInfo) {
        Task {
            do {
                try await engine.removeQuarantine(from: file.url)

                await MainActor.run {
                    statusMessage = "Removed quarantine flag for \(file.url.lastPathComponent)"
                }

                // Re-analyze
                if let newInfo = try? await engine.analyzeFile(at: file.url) {
                    await MainActor.run {
                        if let idx = files.firstIndex(where: { $0.id == file.id }) {
                            files[idx] = newInfo
                        }
                    }
                }
            } catch {
                await MainActor.run {
                    statusMessage = "Error: \(error.localizedDescription)"
                }
            }
        }
    }

    private func shred(file: FileInfo) {
        statusMessage = "Shredding \(file.url.lastPathComponent)..."
        isProcessing = true

        Task {
            do {
                try await engine.secureShred(url: file.url)
                await MainActor.run {
                    self.files.removeAll(where: { $0.id == file.id })
                    self.statusMessage = "Securely shredded \(file.url.lastPathComponent)"
                    self.isProcessing = false
                }
            } catch {
                await MainActor.run {
                    self.statusMessage = "Error shredding: \(error.localizedDescription)"
                    self.isProcessing = false
                }
            }
        }
    }
}
