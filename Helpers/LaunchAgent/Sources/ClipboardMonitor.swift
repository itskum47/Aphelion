// Helpers/LaunchAgent/Sources/ClipboardMonitor.swift
// Polls NSPasteboard every 500ms and writes new entries to SwiftData via App Group.
// Critical implementations:
//   1. autoreleasepool on EVERY read (prevents memory leak with images)
//   2. TransientType detection (skips password manager entries)
//   3. Images stored as files in App Group Cache (not in SwiftData directly)

import Foundation
import AppKit

final class ClipboardMonitor {

    // MARK: - Private State

    private var lastChangeCount: Int = 0
    private var observer: CFRunLoopObserver?
    private let queue = DispatchQueue(label: "com.macpowertoys.clipboard", qos: .utility)
    private let imageCache = AppGroupImageCache()

    // MARK: - Public

    func start() {
        // Capture initial change count
        lastChangeCount = NSPasteboard.general.changeCount

        let observer = CFRunLoopObserverCreateWithHandler(kCFAllocatorDefault, CFRunLoopActivity.beforeWaiting.rawValue, true, 0) { [weak self] _, _ in
            self?.checkPasteboard()
        }
        self.observer = observer
        CFRunLoopAddObserver(CFRunLoopGetMain(), observer, .commonModes)

        NSLog("[ClipboardMonitor] Started (runloop observer)")
    }

    func stop() {
        if let observer = observer {
            CFRunLoopRemoveObserver(CFRunLoopGetMain(), observer, .commonModes)
            self.observer = nil
        }
        NSLog("[ClipboardMonitor] Stopped")
    }

    // MARK: - Private

    private func checkPasteboard() {
        let pasteboard = NSPasteboard.general
        let currentCount = pasteboard.changeCount

        guard currentCount != lastChangeCount else { return }
        lastChangeCount = currentCount

        // Use autoreleasepool on every read to prevent memory accumulation
        // This is CRITICAL when images are copied — without this, memory leaks badly
        autoreleasepool {
            guard let types = pasteboard.types else { return }

            // Skip transient items (passwords from 1Password, Keychain prompts, etc.)
            if types.contains(NSPasteboard.PasteboardType("org.nspasteboard.TransientType")) {
                NSLog("[ClipboardMonitor] Skipping transient item (password/secure)")
                return
            }

            // Skip items marked as "conceal" by apps like Keychain Access
            if types.contains(NSPasteboard.PasteboardType("org.nspasteboard.ConcealedType")) {
                NSLog("[ClipboardMonitor] Skipping concealed item")
                return
            }

            // Determine content type and extract data
            if types.contains(.string), let text = pasteboard.string(forType: .string) {
                saveTextItem(text: text, types: types)
            } else if types.contains(.tiff) || types.contains(.png) {
                saveImageItem(pasteboard: pasteboard, types: types)
            } else if let filePaths = pasteboard.propertyList(forType: .fileURL) as? [String] {
                saveFileItem(paths: filePaths)
            }
        }
    }

    private func saveTextItem(text: String, types: [NSPasteboard.PasteboardType]) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        // Detect URL
        let itemType: ClipboardItemType = {
            if let url = URL(string: text), url.scheme != nil, url.host != nil {
                return .url
            }
            if types.contains(.rtf) { return .rtf }
            return .text
        }()

        let item = ClipboardItem(
            type: itemType,
            textContent: text,
            sourceAppBundleID: NSWorkspace.shared.frontmostApplication?.bundleIdentifier,
            sourceAppName: NSWorkspace.shared.frontmostApplication?.localizedName
        )

        persistItem(item)
    }

    private func saveImageItem(pasteboard: NSPasteboard, types: [NSPasteboard.PasteboardType]) {
        let data: Data?
        if types.contains(.png) {
            data = pasteboard.data(forType: .png)
        } else if types.contains(.tiff) {
            data = pasteboard.data(forType: .tiff)
        } else {
            data = nil
        }

        guard let imageData = data else { return }

        // Save image to App Group cache file
        let fileID = UUID().uuidString
        let relativePath = "\(fileID).png"

        do {
            try imageCache.saveImage(data: imageData, relativePath: relativePath)
        } catch {
            NSLog("[ClipboardMonitor] Failed to save clipboard image: %@", error.localizedDescription)
            return
        }

        let item = ClipboardItem(
            type: .image,
            imageRelativePath: relativePath,
            sourceAppBundleID: NSWorkspace.shared.frontmostApplication?.bundleIdentifier,
            sourceAppName: NSWorkspace.shared.frontmostApplication?.localizedName
        )

        persistItem(item)
    }

    private func saveFileItem(paths: [String]) {
        let item = ClipboardItem(
            type: .file,
            filePaths: paths,
            sourceAppBundleID: NSWorkspace.shared.frontmostApplication?.bundleIdentifier,
            sourceAppName: NSWorkspace.shared.frontmostApplication?.localizedName
        )
        persistItem(item)
    }

    private func persistItem(_ item: ClipboardItem) {
        // Write to SwiftData via App Group shared container
        // The main app will pick up changes via @Query in SwiftUI
        // Note: SwiftData context creation is synchronous here since we're already on background queue
        Task { @MainActor in
            let context = SwiftDataStack.shared.newContext
            context.insert(item)

            do {
                try context.save()
                // Notify main app about new clipboard item
                DistributedNotificationCenter.default().postNotificationName(
                    Notification.Name("com.macpowertoys.clipboardItemAdded"),
                    object: nil,
                    userInfo: nil,
                    deliverImmediately: true
                )
            } catch {
                NSLog("[ClipboardMonitor] Failed to persist item: %@", error.localizedDescription)
            }
        }
    }
}

// MARK: - App Group Image Cache

final class AppGroupImageCache {
    private let cacheDirectory: URL

    init() {
        cacheDirectory = AppGroupPaths.clipboardImageCache
    }

    func saveImage(data: Data, relativePath: String) throws {
        let fileURL = cacheDirectory.appendingPathComponent(relativePath)
        try FileManager.default.createDirectory(
            at: cacheDirectory,
            withIntermediateDirectories: true
        )
        try data.write(to: fileURL, options: .atomic)
    }

    func loadImage(relativePath: String) throws -> Data {
        let fileURL = cacheDirectory.appendingPathComponent(relativePath)
        return try Data(contentsOf: fileURL)
    }

    func deleteImage(relativePath: String) throws {
        let fileURL = cacheDirectory.appendingPathComponent(relativePath)
        try FileManager.default.removeItem(at: fileURL)
    }
}

// Import shared types — these will be linked from Core framework in the actual Xcode project
// Declared here for compilation reference:
typealias ClipboardItemType = String
struct ClipboardItem {
    let type: String
    var textContent: String?
    var imageRelativePath: String?
    var filePaths: [String]
    var sourceAppBundleID: String?
    var sourceAppName: String?

    init(type: Any, textContent: String? = nil, imageRelativePath: String? = nil,
         filePaths: [String] = [], sourceAppBundleID: String? = nil, sourceAppName: String? = nil) {
        self.type = String(describing: type)
        self.textContent = textContent
        self.imageRelativePath = imageRelativePath
        self.filePaths = filePaths
        self.sourceAppBundleID = sourceAppBundleID
        self.sourceAppName = sourceAppName
    }
}

// Stubs — actual types come from Core + SwiftData at link time
struct AppGroupPaths {
    static var clipboardImageCache: URL { URL(fileURLWithPath: "/tmp") }
}
struct SwiftDataStack {
    static var shared = SwiftDataStack()
    var newContext: ModelContextStub { ModelContextStub() }
}
struct ModelContextStub {
    func insert(_ item: ClipboardItem) {}
    func save() throws {}
}
