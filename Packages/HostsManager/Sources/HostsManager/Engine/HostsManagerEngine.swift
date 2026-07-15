// HostsManager/Engine/HostsManagerEngine.swift
import Foundation
import XPCProtocols

public final class HostsManagerEngine: Sendable {

    public init() {}

    public func fetchHostsContent() async throws -> String {
        let proxy = try await XPCConnectionFactory.shared.privilegedHelper()
        return try await withCheckedThrowingContinuation { continuation in
            proxy.readHostsFile { content, error in
                if let error = error {
                    continuation.resume(throwing: XPCError.helperReturnedError(error))
                } else if let content = content {
                    continuation.resume(returning: content)
                } else {
                    continuation.resume(throwing: XPCError.helperReturnedError("Unknown error reading hosts file"))
                }
            }
        }
    }

    public func saveHostsContent(_ newContent: String) async throws {
        let proxy = try await XPCConnectionFactory.shared.privilegedHelper()
        return try await withCheckedThrowingContinuation { continuation in
            proxy.writeHostsFile(content: newContent) { error in
                if let error = error {
                    continuation.resume(throwing: XPCError.helperReturnedError(error))
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }

    public func flushDNS() async throws {
        let proxy = try await XPCConnectionFactory.shared.privilegedHelper()
        return try await withCheckedThrowingContinuation { continuation in
            proxy.flushDNSCache { error in
                if let error = error {
                    continuation.resume(throwing: XPCError.helperReturnedError(error))
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }
}
