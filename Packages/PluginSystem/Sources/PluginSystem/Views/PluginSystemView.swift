// PluginSystem/Views/PluginSystemView.swift
import SwiftUI

public struct PluginSystemView: View {
    @State private var plugins: [Plugin] = [
        Plugin(id: "hello-world", name: "Hello World", sourceCode: """
        function execute(input) {
            console.log("Executing hello world plugin");
            return "Hello, " + (input || "World") + "!";
        }
        """),
        Plugin(id: "upper-case", name: "Upper Case", sourceCode: """
        function execute(input) {
            return input.toUpperCase();
        }
        """)
    ]
    @State private var selectedPluginID: String?
    @State private var inputText: String = ""
    @State private var outputText: String = ""

    private let engine = PluginEngine()

    public init() {}

    public var body: some View {
        NavigationSplitView {
            List(selection: $selectedPluginID) {
                ForEach(plugins) { plugin in
                    Text(plugin.name).tag(plugin.id)
                }
            }
            .navigationTitle("Plugins")
            .listStyle(.sidebar)
        } detail: {
            if let id = selectedPluginID, let plugin = plugins.first(where: { $0.id == id }) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(plugin.name)
                        .font(.title)

                    Text("Source Code:")
                        .font(.headline)

                    ScrollView {
                        Text(plugin.sourceCode)
                            .font(.system(.body, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color(nsColor: .textBackgroundColor))
                    }
                    .frame(maxHeight: 200)

                    Divider()

                    Text("Input:")
                        .font(.headline)
                    TextField("Enter input for plugin", text: $inputText)
                        .textFieldStyle(.roundedBorder)

                    Button("Execute") {
                        executePlugin(plugin)
                    }
                    .buttonStyle(.borderedProminent)

                    Text("Output:")
                        .font(.headline)

                    TextEditor(text: .constant(outputText))
                        .font(.system(.body, design: .monospaced))
                        .frame(minHeight: 100)
                }
                .padding()
            } else {
                Text("Select a plugin from the sidebar.")
                    .foregroundColor(.secondary)
            }
        }
        .frame(minWidth: 700, minHeight: 500)
    }

    private func executePlugin(_ plugin: Plugin) {
        Task {
            do {
                let output = try await engine.execute(plugin: plugin, input: inputText)
                await MainActor.run {
                    self.outputText = output
                }
            } catch {
                await MainActor.run {
                    self.outputText = "Error: \(error.localizedDescription)"
                }
            }
        }
    }
}
