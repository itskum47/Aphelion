// ClipboardHistory/Monitor/ClipboardMonitor.swift
// Monitors NSPasteboard for changes and saves them to SwiftData.

import AppKit
import Core

@MainActor
public final class ClipboardMonitor {

    private var observer: CFRunLoopObserver?
    private var lastChangeCount: Int = 0
    private let pasteboard = NSPasteboard.general
    private let log = MPTLogger(category: "ClipboardMonitor")

    public init() {
        self.lastChangeCount = pasteboard.changeCount
    }

    public func start() {
        guard observer == nil else { return }
        lastChangeCount = pasteboard.changeCount

        let observer = CFRunLoopObserverCreateWithHandler(kCFAllocatorDefault, CFRunLoopActivity.beforeWaiting.rawValue, true, 0) { [weak self] _, _ in
            Task { @MainActor in
                self?.checkForChanges()
            }
        }
        self.observer = observer
        CFRunLoopAddObserver(CFRunLoopGetMain(), observer, .commonModes)

        log.info("Clipboard monitor started (runloop observer)")
    }

    public func stop() {
        if let observer = observer {
            CFRunLoopRemoveObserver(CFRunLoopGetMain(), observer, .commonModes)
            self.observer = nil
        }
        log.info("Clipboard monitor stopped")
    }

    private func checkForChanges() {
        let currentCount = pasteboard.changeCount
        guard currentCount != lastChangeCount else { return }
        lastChangeCount = currentCount

        processPasteboard()
    }

    private func processPasteboard() {
        guard let items = pasteboard.pasteboardItems, let item = items.first else { return }

        var textContent: String?
        var imageData: Data?

        // Try getting text
        if let string = item.string(forType: .string) {
            textContent = string
        }

        // Try getting image if no text, or we can save both.
        // For simplicity, let's prioritize text, then images.
        if textContent == nil {
            if let tiffData = pasteboard.data(forType: .tiff) {
                if let bitmap = NSBitmapImageRep(data: tiffData),
                   let pngData = bitmap.representation(using: .png, properties: [:]) {
                    imageData = pngData
                }
            } else if let pngData = pasteboard.data(forType: .png) {
                imageData = pngData
            }
        }

        if textContent != nil || imageData != nil {
            saveItem(text: textContent, imageData: imageData)
        }
    }

    private func saveItem(text: String?, imageData: Data?) {
        // Find frontmost app to associate
        let frontmostApp = NSWorkspace.shared.frontmostApplication
        let bundleID = frontmostApp?.bundleIdentifier
        let appName = frontmostApp?.localizedName

        // Avoid saving duplicate if it's the exact same as the last item
        let latest = ClipboardStore.shared.items.first
        if let latest = latest {
            if let text = text, let latestText = latest.textContent, text == latestText {
                return // Duplicate text
            }
            if let data = imageData, let latestData = latest.imageData, data == latestData {
                return // Duplicate image
            }
        }

        let newItem = ClipboardItem(
            textContent: text,
            imageData: imageData,
            sourceAppBundleID: bundleID,
            sourceAppName: appName
        )

        ClipboardStore.shared.addItem(newItem)
        log.debug("Saved new clipboard item")
    }
}
