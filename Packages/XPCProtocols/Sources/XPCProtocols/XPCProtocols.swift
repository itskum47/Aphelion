// XPCProtocols/PrivilegedHelperProtocol.swift
// Defines the interface the main app uses to communicate with the privileged helper.
// The privileged helper runs as root and is the ONLY process that writes /etc/hosts,
// performs secure deletes, and flushes DNS cache.
//
// SECURITY NOTE: Every method must validate its inputs — the helper must never trust
// caller input blindly since the caller is the (sandboxed) main app.

import Foundation

// MARK: - PrivilegedHelperProtocol

/// XPC interface for the privileged helper daemon.
/// Implemented by PrivilegedHelper target, called by the main app.
///
/// All methods are async over XPC. The helper validates all paths before acting.
@objc public protocol PrivilegedHelperProtocol: NSObjectProtocol, Sendable {

    /// Returns the helper version string (for version validation on connection).
    func getVersion(withReply reply: @escaping @Sendable (String) -> Void)

    /// Writes a hosts file content string to /etc/hosts atomically.
    /// - Parameters:
    ///   - content: The complete new content for /etc/hosts.
    ///   - reply: Called with `nil` on success, or an error description on failure.
    func writeHostsFile(content: String, withReply reply: @escaping @Sendable (String?) -> Void)

    /// Flushes the DNS cache using `dscacheutil -flushcache` and restarts mDNSResponder.
    func flushDNSCache(withReply reply: @escaping @Sendable (String?) -> Void)

    /// Securely deletes a file by overwriting with random data, then deleting.
    /// - Parameters:
    ///   - path: Absolute POSIX path to the file. Must not be a system file.
    ///   - reply: Called with `nil` on success, or an error description on failure.
    func secureDelete(atPath path: String, withReply reply: @escaping @Sendable (String?) -> Void)

    /// Returns the current /etc/hosts content.
    func readHostsFile(withReply reply: @escaping @Sendable (String?, String?) -> Void)
}

// MARK: - BackgroundHelperProtocol

/// XPC interface for the sandboxed background helper.
/// Used for CPU/IO intensive tasks to keep the main app responsive.
@objc public protocol BackgroundHelperProtocol: NSObjectProtocol, Sendable {

    /// Computes the file hash for the given path.
    /// - Parameters:
    ///   - path: Absolute POSIX path.
    ///   - algorithm: "md5", "sha1", "sha256", or "sha512"
    ///   - reply: The hex hash string, or nil + error on failure.
    func computeHash(
        atPath path: String,
        algorithm: String,
        withReply reply: @escaping (String?, String?) -> Void
    )

    /// Compresses a file or folder to a ZIP archive.
    /// - Parameters:
    ///   - sourcePath: Absolute POSIX path to source.
    ///   - destinationPath: Absolute POSIX path for the output .zip.
    ///   - reply: Called with nil on success, or error description.
    func compress(
        sourcePath: String,
        destinationPath: String,
        withReply reply: @escaping (String?) -> Void
    )

    /// Extracts a ZIP archive.
    func extract(
        zipPath: String,
        destinationPath: String,
        withReply reply: @escaping (String?) -> Void
    )
}

// MARK: - XPC Service Bundle IDs

/// Bundle IDs for all XPC services.
public enum XPCServiceID {
    public static let privilegedHelper = "com.macpowertoys.PrivilegedHelper"
    public static let backgroundHelper = "com.macpowertoys.BackgroundHelper"
}

// MARK: - Mach Service Names

/// Mach service names for XPC connections.
public enum MachServiceName {
    public static let privilegedHelper = "com.macpowertoys.PrivilegedHelper"
    public static let backgroundHelper = "com.macpowertoys.BackgroundHelper"
}
