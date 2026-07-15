// ClipboardHistory/Models/ClipboardItem.swift
// SwiftData model for a clipboard entry.

import Foundation
import AppKit

public final class ClipboardItem: Identifiable, Codable, @unchecked Sendable {

    public let id: UUID
    public var timestamp: Date
    public var textContent: String?

    // For images, we can store PNG data. For a robust app, we'd store these on disk
    // and keep the URL here, but for simplicity we store data if it's small.
    public var imageData: Data?

    public var sourceAppBundleID: String?
    public var sourceAppName: String?

    public init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        textContent: String? = nil,
        imageData: Data? = nil,
        sourceAppBundleID: String? = nil,
        sourceAppName: String? = nil
    ) {
        self.id = id
        self.timestamp = timestamp
        self.textContent = textContent
        self.imageData = imageData
        self.sourceAppBundleID = sourceAppBundleID
        self.sourceAppName = sourceAppName
    }
}
