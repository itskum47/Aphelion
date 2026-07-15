// ImageTools/Views/ImageToolsView.swift
import SwiftUI
import UniformTypeIdentifiers

public struct ImageToolsView: View {
    @State private var targetFormat: ImageFormat = .jpeg
    @State private var quality: Double = 0.8
    @State private var scale: Double = 1.0
    @State private var isProcessing = false
    @State private var statusMessage: String?

    private let engine = ImageEngine()

    public init() {}

    public var body: some View {
        VStack(spacing: 20) {
            Text("Image Tools")
                .font(.title)
                .padding(.top)

            Form {
                Picker("Format", selection: $targetFormat) {
                    ForEach(ImageFormat.allCases) { format in
                        Text(format.rawValue.uppercased()).tag(format)
                    }
                }

                if targetFormat == .jpeg || targetFormat == .heic {
                    VStack {
                        Slider(value: $quality, in: 0.1...1.0, step: 0.1)
                        Text("Quality: \(Int(quality * 100))%")
                            .font(.caption)
                    }
                }

                VStack {
                    Slider(value: $scale, in: 0.1...2.0, step: 0.1)
                    Text("Scale: \(Int(scale * 100))%")
                        .font(.caption)
                }
            }
            .padding()
            .frame(maxWidth: 400)

            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(style: StrokeStyle(lineWidth: 2, dash: [8]))
                    .foregroundColor(.secondary)

                VStack {
                    Image(systemName: "photo.badge.arrow.down")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("Drop images here to process")
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 300, height: 150)
            .onDrop(of: [.image], isTargeted: nil) { providers in
                processDroppedItems(providers)
                return true
            }

            if isProcessing {
                ProgressView("Processing...")
            } else if let msg = statusMessage {
                Text(msg).font(.caption)
            }

            Spacer()
        }
        .frame(minWidth: 500, minHeight: 400)
    }

    private func processDroppedItems(_ providers: [NSItemProvider]) {
        isProcessing = true
        statusMessage = nil

        let options = ImageConversionOptions(format: targetFormat, compressionQuality: quality, scale: scale)
        let total = providers.count
        var processed = 0
        var errors = 0

        Task {
            for provider in providers {
                if let item = try? await provider.loadItem(forTypeIdentifier: UTType.image.identifier, options: nil),
                   let url = item as? URL {
                    let dir = url.deletingLastPathComponent()
                    let ext = targetFormat.rawValue
                    let newName = url.deletingPathExtension().lastPathComponent + "_optimized." + ext
                    let destURL = dir.appendingPathComponent(newName)

                    do {
                        try await engine.convertImage(at: url, to: destURL, options: options)
                        processed += 1
                    } catch {
                        errors += 1
                    }
                } else {
                    errors += 1
                }
            }

            await MainActor.run {
                self.isProcessing = false
                self.statusMessage = "Processed \(processed) images. \(errors > 0 ? "(\(errors) errors)" : "")"
            }
        }
    }
}
