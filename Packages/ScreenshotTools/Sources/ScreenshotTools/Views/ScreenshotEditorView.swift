// ScreenshotTools/Views/ScreenshotEditorView.swift
import SwiftUI
import AppKit

public struct ScreenshotEditorView: View {
    let originalImage: CGImage
    @State private var options = ScreenshotOptions()
    @State private var processedImage: CGImage?
    private let engine = ScreenshotEngine()

    public init(image: CGImage) {
        self.originalImage = image
    }

    public var body: some View {
        HStack(spacing: 0) {
            // Preview
            ZStack {
                Color(nsColor: .underPageBackgroundColor)

                if let img = processedImage {
                    Image(img, scale: 1.0, label: Text("Preview"))
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .padding()
                } else {
                    ProgressView()
                }
            }
            .frame(minWidth: 400)

            Divider()

            // Controls
            VStack(alignment: .leading, spacing: 20) {
                Text("Editor")
                    .font(.headline)

                VStack(alignment: .leading) {
                    Text("Padding: \(Int(options.padding))")
                    Slider(value: $options.padding, in: 0...100)
                }

                VStack(alignment: .leading) {
                    Text("Corner Radius: \(Int(options.cornerRadius))")
                    Slider(value: $options.cornerRadius, in: 0...40)
                }

                Toggle("Add Shadow", isOn: $options.hasShadow)

                ColorPicker("Background", selection: Binding(
                    get: { Color(nsColor: options.backgroundColor) },
                    set: { options.backgroundColor = NSColor($0) }
                ))

                Spacer()

                Button("Copy to Clipboard") {
                    copyToClipboard()
                }
                .keyboardShortcut("c", modifiers: .command)
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)

                Button("Save...") {
                    saveToFile()
                }
                .keyboardShortcut("s", modifiers: .command)
                .frame(maxWidth: .infinity)
            }
            .padding()
            .frame(width: 250)
            .background(Color(nsColor: .windowBackgroundColor))
        }
        .frame(minWidth: 700, minHeight: 500)
        .onAppear {
            updatePreview()
        }
        .onChange(of: options.padding) { updatePreview() }
        .onChange(of: options.cornerRadius) { updatePreview() }
        .onChange(of: options.hasShadow) { updatePreview() }
        .onChange(of: options.backgroundColor) { updatePreview() }
    }

    private func updatePreview() {
        let currentOptions = options
        Task.detached {
            let result = self.engine.applyBeautification(to: self.originalImage, options: currentOptions)
            await MainActor.run {
                self.processedImage = result
            }
        }
    }

    private func copyToClipboard() {
        guard let img = processedImage else { return }
        let nsImage = NSImage(cgImage: img, size: CGSize(width: img.width, height: img.height))

        NSPasteboard.general.clearContents()
        NSPasteboard.general.writeObjects([nsImage])
    }

    private func saveToFile() {
        guard let img = processedImage else { return }
        let nsImage = NSImage(cgImage: img, size: .zero)
        guard let data = nsImage.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: data),
              let pngData = bitmap.representation(using: .png, properties: [:]) else { return }

        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png]
        panel.nameFieldStringValue = "Screenshot.png"

        panel.begin { response in
            if response == .OK, let url = panel.url {
                try? pngData.write(to: url)
            }
        }
    }
}
