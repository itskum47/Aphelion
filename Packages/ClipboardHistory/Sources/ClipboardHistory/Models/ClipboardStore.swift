import Foundation
import Observation

@Observable
public final class ClipboardStore: @unchecked Sendable {
    public static let shared = ClipboardStore()

    public var items: [ClipboardItem] = []

    public init() {}

    @MainActor
    public func addItem(_ item: ClipboardItem) {
        items.insert(item, at: 0)
    }

    @MainActor
    public func removeItem(id: UUID) {
        items.removeAll { $0.id == id }
    }
}
