// AIAssistant/Engine/AIEngine.swift
import Foundation

public struct ChatMessage: Identifiable, Sendable {
    public let id = UUID()
    public let role: String
    public let content: String

    public init(role: String, content: String) {
        self.role = role
        self.content = content
    }
}

public final class AIEngine: Sendable {

    // Defaulting to Ollama local instance for privacy
    private let endpoint = "http://localhost:11434/api/chat"

    public init() {}

    public func sendMessage(_ messages: [ChatMessage], model: String = "llama3") async throws -> String {
        guard let url = URL(string: endpoint) else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let apiMessages = messages.map { ["role": $0.role, "content": $0.content] }
        let payload: [String: Any] = [
            "model": model,
            "messages": apiMessages,
            "stream": false
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: payload, options: [])

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(domain: "AIEngine", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to communicate with local LLM. Make sure Ollama is running."])
        }

        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let message = json["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw NSError(domain: "AIEngine", code: 2, userInfo: [NSLocalizedDescriptionKey: "Invalid response format"])
        }

        return content
    }
}
