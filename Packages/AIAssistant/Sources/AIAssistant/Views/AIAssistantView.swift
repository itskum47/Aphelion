// AIAssistant/Views/AIAssistantView.swift
import SwiftUI

public struct AIAssistantView: View {
    @State private var messages: [ChatMessage] = []
    @State private var inputText = ""
    @State private var isThinking = false
    @State private var model = "llama3"

    private let engine = AIEngine()

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("AI Assistant")
                    .font(.headline)
                Spacer()
                TextField("Model", text: $model)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 150)
            }
            .padding()
            .background(Color(nsColor: .windowBackgroundColor))

            Divider()

            // Messages
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(messages) { msg in
                            MessageBubble(message: msg)
                                .id(msg.id)
                        }
                        if isThinking {
                            HStack {
                                ProgressView().controlSize(.small)
                                Text("Thinking...")
                                    .foregroundColor(.secondary)
                                Spacer()
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                }
                .onChange(of: messages.count) { _, _ in
                    if let last = messages.last {
                        withAnimation {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
            }

            Divider()

            // Input Box
            HStack {
                TextField("Ask anything...", text: $inputText)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit {
                        sendMessage()
                    }
                    .disabled(isThinking)

                Button(action: sendMessage) {
                    Image(systemName: "paperplane.fill")
                }
                .buttonStyle(.borderless)
                .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isThinking)
            }
            .padding()
            .background(Color(nsColor: .windowBackgroundColor))
        }
        .frame(minWidth: 400, minHeight: 500)
    }

    private func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        let userMsg = ChatMessage(role: "user", content: text)
        messages.append(userMsg)
        inputText = ""
        isThinking = true

        Task {
            do {
                let response = try await engine.sendMessage(messages, model: model)
                await MainActor.run {
                    self.messages.append(ChatMessage(role: "assistant", content: response))
                    self.isThinking = false
                }
            } catch {
                await MainActor.run {
                    self.messages.append(ChatMessage(role: "system", content: "Error: \(error.localizedDescription)"))
                    self.isThinking = false
                }
            }
        }
    }
}

struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if message.role == "user" {
                Spacer()
                Text(message.content)
                    .padding(10)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            } else {
                Text(message.content)
                    .padding(10)
                    .background(Color(nsColor: .controlBackgroundColor))
                    .foregroundColor(.primary)
                    .cornerRadius(12)
                Spacer()
            }
        }
        .padding(.horizontal)
    }
}
