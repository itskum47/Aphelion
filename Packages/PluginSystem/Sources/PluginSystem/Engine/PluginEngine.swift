// PluginSystem/Engine/PluginEngine.swift
import Foundation
import JavaScriptCore
import Core

public struct Plugin: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let sourceCode: String

    public init(id: String, name: String, sourceCode: String) {
        self.id = id
        self.name = name
        self.sourceCode = sourceCode
    }
}

public final class PluginEngine: Sendable {

    public init() {}

    public func execute(plugin: Plugin, input: String) async throws -> String {
        let tempDir = URL(fileURLWithPath: NSTemporaryDirectory())
        let scriptURL = tempDir.appendingPathComponent(UUID().uuidString).appendingPathExtension("js")

        // Encode input safely to base64 to avoid JS injection issues in the wrapper
        guard let inputData = input.data(using: .utf8) else {
            throw NSError(domain: "PluginEngine", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid input string"])
        }
        let base64Input = inputData.base64EncodedString()

        let wrapperScript = """
        \(plugin.sourceCode)

        function base64Decode(str) {
            return decodeURIComponent(escape(atob(str)));
        }

        if (typeof execute === 'function') {
            try {
                // We pass base64Input directly as a JS string to avoid escaping issues
                var decodedInput = base64Decode('\(base64Input)');
                print(execute(decodedInput));
            } catch (e) {
                print("ERROR: " + e.toString());
            }
        } else {
            print("ERROR: Plugin must define a global 'execute(input)' function");
        }
        """

        try wrapperScript.write(to: scriptURL, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: scriptURL) }

        return try await withCheckedThrowingContinuation { continuation in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/System/Library/Frameworks/JavaScriptCore.framework/Versions/A/Helpers/jsc")
            process.arguments = [scriptURL.path]

            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = Pipe()

            let timeoutTask = Task {
                try? await Task.sleep(nanoseconds: 5_000_000_000)
                if !Task.isCancelled && process.isRunning {
                    process.terminate()
                }
            }

            process.terminationHandler = { [timeoutTask] p in
                timeoutTask.cancel()
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                guard let output = String(data: data, encoding: .utf8) else {
                    continuation.resume(throwing: NSError(domain: "PluginEngine", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to read output"]))
                    return
                }

                let trimmed = output.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmed.starts(with: "ERROR:") {
                    continuation.resume(throwing: NSError(domain: "PluginEngine", code: 2, userInfo: [NSLocalizedDescriptionKey: trimmed]))
                } else {
                    continuation.resume(returning: trimmed)
                }
            }

            do {
                try process.run()
            } catch {
                timeoutTask.cancel()
                continuation.resume(throwing: error)
            }
        }
    }
}
