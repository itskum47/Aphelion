// Core/DI/ServiceContainer.swift
// Thread-safe dependency injection container for Aphelion.
// Uses NSLock for thread safety — avoids actor overhead for synchronous resolution.

import Foundation

/// A lightweight, thread-safe service container for dependency injection.
/// All modules register their dependencies at startup and resolve them lazily.
///
/// Usage:
/// ```swift
/// // Registration (at app startup)
/// ServiceContainer.shared.register(MyProtocol.self) { MyConcreteImpl() }
///
/// // Resolution (at point of use)
/// let service: MyProtocol = ServiceContainer.shared.resolve()
/// ```
public final class ServiceContainer: @unchecked Sendable {

    // MARK: - Shared Instance

    public static let shared = ServiceContainer()

    // MARK: - Private State

    private let lock = NSLock()
    private var factories: [ObjectIdentifier: @Sendable () -> Any] = [:]
    private var singletons: [ObjectIdentifier: Any] = [:]
    private var scopes: [ObjectIdentifier: ServiceScope] = [:]

    // MARK: - Lifecycle

    private init() {}

    // MARK: - Public API

    /// Registers a factory for a given type.
    /// - Parameters:
    ///   - type: The protocol or class type to register.
    ///   - scope: `.singleton` (default) creates one instance; `.factory` creates a new one each call.
    ///   - factory: A closure that creates the service. Must be `@Sendable`.
    public func register<T>(
        _ type: T.Type,
        scope: ServiceScope = .singleton,
        factory: @escaping @Sendable () -> T
    ) {
        lock.withLock {
            let key = ObjectIdentifier(type)
            factories[key] = factory
            scopes[key] = scope
            // Invalidate cached singleton if re-registered
            singletons.removeValue(forKey: key)
        }
    }

    /// Resolves a service for the given type.
    /// - Returns: The registered service instance.
    /// - Throws: `fatalError` if the type is not registered (programming error).
    public func resolve<T>(_ type: T.Type = T.self) -> T {
        lock.withLock {
            let key = ObjectIdentifier(type)
            let scope = scopes[key] ?? .singleton

            if scope == .singleton, let existing = singletons[key] as? T {
                return existing
            }

            guard let factory = factories[key] else {
                fatalError(
                    "[ServiceContainer] No registration found for \(type). " +
                    "Register the type before resolving."
                )
            }

            guard let instance = factory() as? T else {
                fatalError(
                    "[ServiceContainer] Factory for \(type) returned wrong type."
                )
            }

            if scope == .singleton {
                singletons[key] = instance
            }

            return instance
        }
    }

    /// Removes all registrations and cached singletons.
    /// Call only from tests.
    public func reset() {
        lock.withLock {
            factories.removeAll()
            singletons.removeAll()
            scopes.removeAll()
        }
    }
}

// MARK: - ServiceScope

/// Controls how many instances a registered service produces.
public enum ServiceScope: Sendable {
    /// One instance shared across all callers.
    case singleton
    /// A new instance produced for every `resolve()` call.
    case factory
}
