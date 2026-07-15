// DeveloperToolbox/Engine/DeveloperToolboxEngine.swift
import Foundation
import CryptoKit

public enum DevTool: String, CaseIterable, Identifiable {
    case jsonFormatter = "JSON Formatter"
    case jwtDecoder = "JWT Decoder"
    case base64 = "Base64 Encoder/Decoder"
    case hasher = "Hash Generator"

    public var id: String { rawValue }
}

public final class DeveloperToolboxEngine: Sendable {

    public init() {}

    // MARK: - JSON
    public func formatJSON(_ input: String) -> String {
        guard let data = input.data(using: .utf8) else { return "Invalid UTF-8" }
        do {
            let jsonObject = try JSONSerialization.jsonObject(with: data, options: [.allowFragments])
            let formattedData = try JSONSerialization.data(withJSONObject: jsonObject, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
            return String(data: formattedData, encoding: .utf8) ?? "Formatting failed"
        } catch {
            return "Invalid JSON: \(error.localizedDescription)"
        }
    }

    // MARK: - JWT
    public func decodeJWT(_ token: String) -> String {
        let parts = token.components(separatedBy: ".")
        guard parts.count == 3 else { return "Invalid JWT format (expected 3 parts)" }

        var output = ""
        output += "--- HEADER ---\n"
        output += decodeBase64URLJSON(parts[0])
        output += "\n\n--- PAYLOAD ---\n"
        output += decodeBase64URLJSON(parts[1])
        output += "\n\n--- SIGNATURE ---\n"
        output += parts[2]

        return output
    }

    private func decodeBase64URLJSON(_ base64URL: String) -> String {
        var base64 = base64URL.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        while base64.count % 4 != 0 {
            base64.append("=")
        }
        guard let data = Data(base64Encoded: base64) else { return "Invalid Base64" }
        if let jsonString = String(data: data, encoding: .utf8) {
            return formatJSON(jsonString)
        }
        return "Not UTF8"
    }

    // MARK: - Base64
    public func base64Encode(_ input: String) -> String {
        guard let data = input.data(using: .utf8) else { return "Invalid UTF-8" }
        return data.base64EncodedString()
    }

    public func base64Decode(_ input: String) -> String {
        guard let data = Data(base64Encoded: input) else { return "Invalid Base64" }
        return String(data: data, encoding: .utf8) ?? "Invalid UTF-8"
    }

    // MARK: - Hashing
    public func generateHashes(_ input: String) -> String {
        guard let data = input.data(using: .utf8) else { return "Invalid UTF-8" }

        let md5 = Insecure.MD5.hash(data: data).map { String(format: "%02hhx", $0) }.joined()
        let sha1 = Insecure.SHA1.hash(data: data).map { String(format: "%02hhx", $0) }.joined()
        let sha256 = SHA256.hash(data: data).map { String(format: "%02hhx", $0) }.joined()
        let sha512 = SHA512.hash(data: data).map { String(format: "%02hhx", $0) }.joined()

        return """
        MD5:
        \(md5)

        SHA1:
        \(sha1)

        SHA256:
        \(sha256)

        SHA512:
        \(sha512)
        """
    }
}
