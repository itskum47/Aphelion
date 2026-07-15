// DeveloperToolbox/Views/DeveloperToolboxView.swift
import SwiftUI

public struct DeveloperToolboxView: View {
    @State private var selectedTool: DevTool = .jsonFormatter
    @State private var input: String = ""
    @State private var output: String = ""

    private let engine = DeveloperToolboxEngine()

    public init() {}

    public var body: some View {
        NavigationSplitView {
            List(DevTool.allCases, selection: $selectedTool) { tool in
                NavigationLink(tool.rawValue, value: tool)
            }
            .navigationTitle("Tools")
            .listStyle(.sidebar)
        } detail: {
            VStack {
                Text(selectedTool.rawValue)
                    .font(.title)
                    .padding(.top)

                HStack(spacing: 0) {
                    VStack(alignment: .leading) {
                        Text("Input")
                            .font(.headline)
                        TextEditor(text: $input)
                            .font(.system(.body, design: .monospaced))
                            .onChange(of: input) { _, _ in processInput() }
                    }
                    .padding()

                    Divider()

                    VStack(alignment: .leading) {
                        HStack {
                            Text("Output")
                                .font(.headline)
                            Spacer()
                            Button("Copy") {
                                NSPasteboard.general.clearContents()
                                NSPasteboard.general.setString(output, forType: .string)
                            }
                        }
                        TextEditor(text: .constant(output))
                            .font(.system(.body, design: .monospaced))
                    }
                    .padding()
                }

                if selectedTool == .base64 {
                    HStack {
                        Button("Encode") {
                            output = engine.base64Encode(input)
                        }
                        Button("Decode") {
                            output = engine.base64Decode(input)
                        }
                    }
                    .padding(.bottom)
                }
            }
        }
        .frame(minWidth: 800, minHeight: 500)
        .onChange(of: selectedTool) { _, _ in
            input = ""
            output = ""
        }
    }

    private func processInput() {
        guard !input.isEmpty else {
            output = ""
            return
        }

        switch selectedTool {
        case .jsonFormatter:
            output = engine.formatJSON(input)
        case .jwtDecoder:
            output = engine.decodeJWT(input)
        case .hasher:
            output = engine.generateHashes(input)
        case .base64:
            // Base64 requires explicit button click for encode vs decode
            break
        }
    }
}
