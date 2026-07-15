// XPCProtocols/XPCConnectionFactory.swift
// Factory for creating XPC connections to Aphelion helpers.
// Handles reconnection after sleep/crash — the most common XPC pitfall.

import Foundation

// MARK: - XPCConnectionFactory

/// Creates and manages XPC connections to Aphelion helper processes.
///
/// Critical design: `invalidationHandler` sets the connection to `nil`
/// so the next call transparently recreates the connection.
/// This handles the common "connection dies after sleep" bug.
public actor XPCConnectionFactory {

    // MARK: - Shared Instance

    public static let shared = XPCConnectionFactory()

    // MARK: - Private State

    private var privilegedConnection: NSXPCConnection?
    private var backgroundConnection: NSXPCConnection?

    // MARK: - Lifecycle

    private init() {}

    // MARK: - Privileged Helper Connection

    /// Returns a proxy to the privileged helper, reconnecting if needed.
    public func privilegedHelper() throws -> any PrivilegedHelperProtocol {
        let connection = getOrCreatePrivilegedConnection()
        guard let proxy = connection.remoteObjectProxyWithErrorHandler({ error in
            Task { await XPCConnectionFactory.shared.invalidatePrivilegedConnection() }
        }) as? any PrivilegedHelperProtocol else {
            throw XPCError.proxyCreationFailed(service: MachServiceName.privilegedHelper)
        }
        return proxy
    }

    /// Returns a proxy to the background helper, reconnecting if needed.
    public func backgroundHelper() throws -> any BackgroundHelperProtocol {
        let connection = getOrCreateBackgroundConnection()
        guard let proxy = connection.remoteObjectProxyWithErrorHandler({ error in
            Task { await XPCConnectionFactory.shared.invalidateBackgroundConnection() }
        }) as? any BackgroundHelperProtocol else {
            throw XPCError.proxyCreationFailed(service: MachServiceName.backgroundHelper)
        }
        return proxy
    }

    // MARK: - Private Connection Management

    private func getOrCreatePrivilegedConnection() -> NSXPCConnection {
        if let existing = privilegedConnection { return existing }

        let connection = NSXPCConnection(machServiceName: MachServiceName.privilegedHelper)
        connection.remoteObjectInterface = NSXPCInterface(
            with: PrivilegedHelperProtocol.self
        )
        connection.invalidationHandler = { [weak self] in
            guard let self = self else { return }
            Task { await self.invalidatePrivilegedConnection() }
        }
        connection.interruptionHandler = { [weak self] in
            guard let self = self else { return }
            Task { await self.invalidatePrivilegedConnection() }
        }
        connection.resume()
        privilegedConnection = connection
        return connection
    }

    private func getOrCreateBackgroundConnection() -> NSXPCConnection {
        if let existing = backgroundConnection { return existing }

        let connection = NSXPCConnection(serviceName: XPCServiceID.backgroundHelper)
        connection.remoteObjectInterface = NSXPCInterface(
            with: BackgroundHelperProtocol.self
        )
        connection.invalidationHandler = { [weak self] in
            guard let self = self else { return }
            Task { await self.invalidateBackgroundConnection() }
        }
        connection.interruptionHandler = { [weak self] in
            guard let self = self else { return }
            Task { await self.invalidateBackgroundConnection() }
        }
        connection.resume()
        backgroundConnection = connection
        return connection
    }

    private func invalidatePrivilegedConnection() {
        privilegedConnection?.invalidate()
        privilegedConnection = nil
    }

    private func invalidateBackgroundConnection() {
        backgroundConnection?.invalidate()
        backgroundConnection = nil
    }
}

// MARK: - XPCError

public enum XPCError: Error, LocalizedError, Sendable {
    case proxyCreationFailed(service: String)
    case helperReturnedError(String)
    case connectionInvalidated

    public var errorDescription: String? {
        switch self {
        case .proxyCreationFailed(let s):
            return "Failed to create XPC proxy for \(s)"
        case .helperReturnedError(let msg):
            return "Helper error: \(msg)"
        case .connectionInvalidated:
            return "XPC connection was invalidated"
        }
    }
}
