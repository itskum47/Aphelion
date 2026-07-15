// Helpers/PrivilegedHelper/Sources/PrivilegedHelperService.swift
// Implementation of the PrivilegedHelperProtocol running as root.
// Every method MUST validate its inputs — never trust the caller (even if it's our own app).

import Foundation

final class PrivilegedHelperService: NSObject, PrivilegedHelperProtocol {

    private static let hostsPath = "/etc/hosts"
    private static let version = "1.0.0"

    // MARK: - Version

    func getVersion(withReply reply: @escaping (String) -> Void) {
        reply(PrivilegedHelperService.version)
    }

    // MARK: - Hosts File

    func readHostsFile(withReply reply: @escaping (String?, String?) -> Void) {
        do {
            let content = try String(contentsOfFile: PrivilegedHelperService.hostsPath, encoding: .utf8)
            reply(content, nil)
        } catch {
            reply(nil, "Failed to read \(PrivilegedHelperService.hostsPath): \(error.localizedDescription)")
        }
    }

    func writeHostsFile(content: String, withReply reply: @escaping (String?) -> Void) {
        // Validate: content must contain at minimum the localhost line
        guard content.contains("127.0.0.1") && content.contains("localhost") else {
            reply("Invalid hosts file content: missing required localhost entry")
            return
        }

        do {
            guard let data = content.data(using: .utf8) else {
                reply("Failed to encode hosts content")
                return
            }

            // Atomic write directly to target, handled safely by Foundation
            let hostsURL = URL(fileURLWithPath: PrivilegedHelperService.hostsPath)
            try data.write(to: hostsURL, options: .atomic)

            // Set correct permissions (644)
            try FileManager.default.setAttributes(
                [.posixPermissions: 0o644],
                ofItemAtPath: PrivilegedHelperService.hostsPath
            )

            reply(nil)
        } catch {
            reply("Failed to write hosts file: \(error.localizedDescription)")
        }
    }

    // MARK: - DNS Cache

    func flushDNSCache(withReply reply: @escaping (String?) -> Void) {
        let result = runCommand("/usr/bin/dscacheutil", args: ["-flushcache"])
        if result.exitCode != 0 {
            reply("dscacheutil failed: \(result.stderr)")
            return
        }

        // Restart mDNSResponder to complete the flush
        let killResult = runCommand("/bin/launchctl", args: ["kickstart", "-k", "system/com.apple.mDNSResponder"])
        if killResult.exitCode != 0 {
            // Non-fatal — just log
            NSLog("[PrivilegedHelper] mDNSResponder restart failed: %@", killResult.stderr)
        }

        reply(nil)
    }

    // MARK: - Secure Delete

    func secureDelete(atPath path: String, withReply reply: @escaping (String?) -> Void) {
        let standardizedPath = URL(fileURLWithPath: path).standardized.path

        // Strict allowlist: only allow deletions within /Users/ to prevent system tampering
        guard standardizedPath.hasPrefix("/Users/") else {
            reply("Cannot securely delete files outside of user directories: \(standardizedPath)")
            return
        }

        guard FileManager.default.fileExists(atPath: standardizedPath) else {
            reply("File not found: \(standardizedPath)")
            return
        }

        do {
            // DoD 5220.22-M 3-pass overwrite
            let fileSize = try fileByteCount(path: path)
            let fileURL = URL(fileURLWithPath: path)

            let fileHandle = try FileHandle(forWritingTo: fileURL)
            defer { fileHandle.closeFile() }

            let passes: [UInt8] = [0x00, 0xFF, 0x00]  // 3-pass: zeros, ones, zeros
            let bufferSize = 1024 * 1024 // 1MB buffer

            for byte in passes {
                fileHandle.seek(toFileOffset: 0)
                var written: UInt64 = 0
                while written < fileSize {
                    let bytesToWrite = min(UInt64(bufferSize), fileSize - written)
                    let data = Data(repeating: byte, count: Int(bytesToWrite))
                    fileHandle.write(data)
                    written += bytesToWrite
                }
                fileHandle.synchronizeFile()
            }

            // Final pass: random data
            fileHandle.seek(toFileOffset: 0)
            var written: UInt64 = 0
            while written < fileSize {
                let bytesToWrite = min(UInt64(bufferSize), fileSize - written)
                var randomData = Data(count: Int(bytesToWrite))
                _ = randomData.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, $0.count, $0.baseAddress!) }
                fileHandle.write(randomData)
                written += bytesToWrite
            }
            fileHandle.synchronizeFile()

            // Delete the file
            try FileManager.default.removeItem(at: fileURL)
            reply(nil)

        } catch {
            reply("Secure delete failed: \(error.localizedDescription)")
        }
    }

    // MARK: - Private Helpers

    private func fileByteCount(path: String) throws -> UInt64 {
        let attrs = try FileManager.default.attributesOfItem(atPath: path)
        return (attrs[.size] as? UInt64) ?? 0
    }

    private struct CommandResult {
        let exitCode: Int32
        let stdout: String
        let stderr: String
    }

    private func runCommand(_ path: String, args: [String]) -> CommandResult {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: path)
        task.arguments = args

        let stdoutPipe = Pipe()
        let stderrPipe = Pipe()
        task.standardOutput = stdoutPipe
        task.standardError = stderrPipe

        do {
            try task.run()
            task.waitUntilExit()
        } catch {
            return CommandResult(exitCode: -1, stdout: "", stderr: error.localizedDescription)
        }

        let stdout = String(data: stdoutPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        let stderr = String(data: stderrPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        return CommandResult(exitCode: task.terminationStatus, stdout: stdout, stderr: stderr)
    }
}

// Import protocol — in the actual Xcode project, XPCProtocols is a linked framework
// For now, redeclare locally (will be resolved when xcodeproj is generated)
@objc protocol PrivilegedHelperProtocol: NSObjectProtocol {
    func getVersion(withReply reply: @escaping (String) -> Void)
    func writeHostsFile(content: String, withReply reply: @escaping (String?) -> Void)
    func flushDNSCache(withReply reply: @escaping (String?) -> Void)
    func secureDelete(atPath path: String, withReply reply: @escaping (String?) -> Void)
    func readHostsFile(withReply reply: @escaping (String?, String?) -> Void)
}
