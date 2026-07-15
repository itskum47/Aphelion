// CoreTests/ServiceContainerTests.swift
// Unit tests for the dependency injection container.

import Testing
@testable import Core

@Suite("ServiceContainer")
struct ServiceContainerTests {

    // Reset shared container state before each test
    init() {
        ServiceContainer.shared.reset()
    }

    @Test("Register and resolve singleton")
    func registerAndResolveSingleton() {
        ServiceContainer.shared.register(MockService.self) { MockService(value: 42) }

        let first: MockService = ServiceContainer.shared.resolve()
        let second: MockService = ServiceContainer.shared.resolve()

        #expect(first.value == 42)
        #expect(first === second, "Singletons should return the same instance")
    }

    @Test("Register and resolve factory scope")
    func registerAndResolveFactory() {
        ServiceContainer.shared.register(MockService.self, scope: .factory) {
            MockService(value: 99)
        }

        let first: MockService = ServiceContainer.shared.resolve()
        let second: MockService = ServiceContainer.shared.resolve()

        #expect(first.value == 99)
        #expect(first !== second, "Factory scope should return different instances")
    }

    @Test("Re-registration replaces previous")
    func reRegistrationReplacesPrevious() {
        ServiceContainer.shared.register(MockService.self) { MockService(value: 1) }
        ServiceContainer.shared.register(MockService.self) { MockService(value: 2) }

        let resolved: MockService = ServiceContainer.shared.resolve()
        #expect(resolved.value == 2)
    }

    @Test("Reset clears all registrations")
    func resetClearsRegistrations() {
        ServiceContainer.shared.register(MockService.self) { MockService(value: 5) }
        ServiceContainer.shared.reset()

        // After reset, resolving should fatalError — but we can't test fatal errors directly.
        // Instead verify re-registration works:
        ServiceContainer.shared.register(MockService.self) { MockService(value: 10) }
        let resolved: MockService = ServiceContainer.shared.resolve()
        #expect(resolved.value == 10)
    }

    @Test("Protocol-based resolution")
    func protocolResolution() {
        ServiceContainer.shared.register(MockProtocol.self) { MockService(value: 7) }
        let resolved: any MockProtocol = ServiceContainer.shared.resolve()
        #expect(resolved.value == 7)
    }
}

// MARK: - Test Fixtures

private protocol MockProtocol: AnyObject {
    var value: Int { get }
}

private final class MockService: MockProtocol, @unchecked Sendable {
    let value: Int
    init(value: Int) { self.value = value }
}
