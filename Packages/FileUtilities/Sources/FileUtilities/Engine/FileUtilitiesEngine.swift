// FileUtilities/Engine/FileUtilitiesEngine.swift
import Foundation
import CryptoKit

public struct FileInfo: Sendable, Identifiable {
    public let id = UUID()
    public let url: URL
    public let md5: String?
    public let sha256: String?
    public let isQuarantined: Bool

    public init(url: URL, md5: String?, sha256: String?, isQuarantined: Bool) {
        self.url = url
        self.md5 = md5
        self.sha256 = sha256
        self.isQuarantined = isQuarantined
    }
}

public final class FileUtilitiesEngine: Sendable {

    public init() {}

    public func analyzeFile(at url: URL) async throws -> FileInfo {
        let md5 = try await calculateMD5(for: url)
        let sha256 = try await calculateSHA256(for: url)
        let isQuarantined = try await checkQuarantine(for: url)

        return FileInfo(url: url, md5: md5, sha256: sha256, isQuarantined: isQuarantined)
    }

    public func removeQuarantine(from url: URL) async throws {
        return try await withCheckedThrowingContinuation { continuation in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/xattr")
            process.arguments = ["-d", "com.apple.quarantine", url.path]

            process.terminationHandler = { p in
                if p.terminationStatus != 0 {
                    continuation.resume(throwing: NSError(domain: "FileUtilities", code: Int(p.terminationStatus), userInfo: [NSLocalizedDescriptionKey: "Failed to remove quarantine flag"]))
                } else {
                    continuation.resume(returning: ())
                }
            }

            do {
                try process.run()
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }

    public func secureShred(url: URL) async throws {
        try await Task.detached {
            // Simple 3-pass wipe (0x00, 0xFF, random) then delete
            let fm = FileManager.default
            let attributes = try fm.attributesOfItem(atPath: url.path)
            guard let fileSize = attributes[.size] as? UInt64 else {
                throw NSError(domain: "FileUtilities", code: 1, userInfo: [NSLocalizedDescriptionKey: "Could not read file size"])
            }

            let fileHandle = try FileHandle(forWritingTo: url)
            defer { try? fileHandle.close() }

            let bufferSize = 1024 * 1024 // 1MB chunk

            for pass in 0..<3 {
                try fileHandle.seek(toOffset: 0)
                var written: UInt64 = 0
                while written < fileSize {
                    let bytesToWrite = min(UInt64(bufferSize), fileSize - written)
                    var data: Data
                    if pass == 0 {
                        data = Data(repeating: 0x00, count: Int(bytesToWrite))
                    } else if pass == 1 {
                        data = Data(repeating: 0xFF, count: Int(bytesToWrite))
                    } else {
                        var randomBytes = [UInt8](repeating: 0, count: Int(bytesToWrite))
                        _ = SecRandomCopyBytes(kSecRandomDefault, randomBytes.count, &randomBytes)
                        data = Data(randomBytes)
                    }
                    fileHandle.write(data)
                    written += bytesToWrite
                }
            }
            try fileHandle.synchronize()
            try fileHandle.close()

            // Final delete
            try fm.removeItem(at: url)
        }.value
    }

    private func calculateMD5(for url: URL) async throws -> String {
        return try await Task.detached {
            let fileHandle = try FileHandle(forReadingFrom: url)
            defer { try? fileHandle.close() }
            var hasher = Insecure.MD5()
            let bufferSize = 1024 * 1024
            while true {
                let data = fileHandle.readData(ofLength: bufferSize)
                if data.isEmpty { break }
                hasher.update(data: data)
            }
            let digest = hasher.finalize()
            return digest.map { String(format: "%02hhx", $0) }.joined()
        }.value
    }

    private func calculateSHA256(for url: URL) async throws -> String {
        return try await Task.detached {
            let fileHandle = try FileHandle(forReadingFrom: url)
            defer { try? fileHandle.close() }
            var hasher = SHA256()
            let bufferSize = 1024 * 1024
            while true {
                let data = fileHandle.readData(ofLength: bufferSize)
                if data.isEmpty { break }
                hasher.update(data: data)
            }
            let digest = hasher.finalize()
            return digest.map { String(format: "%02hhx", $0) }.joined()
        }.value
    }

    private func checkQuarantine(for url: URL) async throws -> Bool {
        return try await withCheckedThrowingContinuation { continuation in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/xattr")
            process.arguments = ["-p", "com.apple.quarantine", url.path]

            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = Pipe()

            process.terminationHandler = { p in
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let result = (p.terminationStatus == 0 && !data.isEmpty)
                continuation.resume(returning: result)
            }

            do {
                try process.run()
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}
