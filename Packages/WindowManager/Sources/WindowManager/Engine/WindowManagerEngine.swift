// WindowManager/Engine/WindowManagerEngine.swift
// Handles the actual window snapping logic using Accessibility APIs.

import Foundation
import AppKit

public enum SnapAction: Sendable {
    case leftHalf
    case rightHalf
    case topHalf
    case bottomHalf
    case maximize
    case center
}

public final class WindowManagerEngine {

    public init() {}

    /// Checks if the app has Accessibility permissions. Prompts the user if not.
    @MainActor
    public func checkAccessibilityPermissions() -> Bool {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    public func snapActiveWindow(to action: SnapAction) {
        guard let frontmost = NSWorkspace.shared.frontmostApplication,
              let appElem = AXUIElementCreateApplication(frontmost.processIdentifier) as AXUIElement? else {
            return
        }

        var focusedWindow: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(appElem, kAXFocusedWindowAttribute as CFString, &focusedWindow)

        guard result == .success,
              // swiftlint:disable:next force_cast
              let windowElem = focusedWindow as! AXUIElement? else {
            return
        }

        guard let screen = getScreenForWindow(windowElem) else { return }
        let screenFrame = screen.visibleFrame // Accounts for menu bar and dock

        var newFrame = screenFrame

        switch action {
        case .leftHalf:
            newFrame.size.width /= 2.0
        case .rightHalf:
            newFrame.size.width /= 2.0
            newFrame.origin.x += newFrame.size.width
        case .topHalf:
            newFrame.size.height /= 2.0
            newFrame.origin.y += newFrame.size.height
        case .bottomHalf:
            newFrame.size.height /= 2.0
        case .maximize:
            break // Uses full screenFrame
        case .center:
            // Center the window keeping its current size (or defaulting to something reasonable)
            if let currentSize = getWindowSize(windowElem) {
                newFrame.size = currentSize
            } else {
                newFrame.size.width = screenFrame.width * 0.7
                newFrame.size.height = screenFrame.height * 0.7
            }
            newFrame.origin.x = screenFrame.midX - (newFrame.width / 2.0)
            newFrame.origin.y = screenFrame.midY - (newFrame.height / 2.0)
        }

        setWindowFrame(windowElem, frame: newFrame)
    }

    // MARK: - AXUIElement Helpers

    private func getScreenForWindow(_ windowElem: AXUIElement) -> NSScreen? {
        var posValue: CFTypeRef?
        var sizeValue: CFTypeRef?

        guard AXUIElementCopyAttributeValue(windowElem, kAXPositionAttribute as CFString, &posValue) == .success,
              AXUIElementCopyAttributeValue(windowElem, kAXSizeAttribute as CFString, &sizeValue) == .success else {
            return NSScreen.main
        }

        var position: CGPoint = .zero
        var size: CGSize = .zero

        // swiftlint:disable force_cast
        guard AXValueGetValue(posValue as! AXValue, .cgPoint, &position),
              AXValueGetValue(sizeValue as! AXValue, .cgSize, &size) else {
            return NSScreen.main
        }
        // swiftlint:enable force_cast

        // Convert AX coordinates (top-left origin) to AppKit coordinates (bottom-left origin)
        if let primaryScreen = NSScreen.screens.first {
            let convertedY = primaryScreen.frame.height - position.y - size.height
            let windowRect = NSRect(x: position.x, y: convertedY, width: size.width, height: size.height)

            // Find screen with largest intersection area
            var bestScreen: NSScreen? = nil
            var maxIntersection: CGFloat = 0

            for screen in NSScreen.screens {
                let intersection = windowRect.intersection(screen.frame)
                let area = intersection.width * intersection.height
                if area > maxIntersection {
                    maxIntersection = area
                    bestScreen = screen
                }
            }

            return bestScreen ?? NSScreen.main
        }

        return NSScreen.main
    }

    private func getWindowSize(_ windowElem: AXUIElement) -> CGSize? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(windowElem, kAXSizeAttribute as CFString, &value) == .success else {
            return nil
        }
        var size: CGSize = .zero
        // swiftlint:disable:next force_cast
        guard AXValueGetValue(value as! AXValue, .cgSize, &size) else { return nil }
        return size
    }

    private func setWindowFrame(_ windowElem: AXUIElement, frame: CGRect) {
        var position = frame.origin
        // AX uses top-left origin, whereas NSScreen visibleFrame uses bottom-left origin.
        // We must convert NSScreen coordinate space (bottom-left) to CG coordinate space (top-left).
        if let screen = NSScreen.screens.first {
            position.y = screen.frame.height - (frame.origin.y + frame.size.height)
        }

        var size = frame.size

        // 1. Un-maximize if it's currently fullscreen/maximized
        // (Left as exercise for robust implementation)

        // 2. Set size (do this first to ensure it fits the screen constraints before moving,
        // or move first to ensure it fits the new screen. Usually best to set size, move, then set size again).

        if let sizeValue = AXValueCreate(.cgSize, &size) {
            AXUIElementSetAttributeValue(windowElem, kAXSizeAttribute as CFString, sizeValue)
        }

        if let posValue = AXValueCreate(.cgPoint, &position) {
            AXUIElementSetAttributeValue(windowElem, kAXPositionAttribute as CFString, posValue)
        }

        // Set size again in case position change affected it
        if let sizeValue = AXValueCreate(.cgSize, &size) {
            AXUIElementSetAttributeValue(windowElem, kAXSizeAttribute as CFString, sizeValue)
        }
    }
}
