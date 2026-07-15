// Core/Hotkeys/HotkeyManager.swift
// Global hotkey management using Carbon RegisterEventHotKey for activation shortcuts.
// CGEventTap is handled per-module (Window Manager) since it requires Accessibility.
//
// Carbon hotkeys work WITHOUT Accessibility permission — used only for activation shortcuts.
// CGEventTap (in WindowManager) requires Accessibility permission — used for window snapping.

import AppKit
import Carbon
import Foundation

// MARK: - HotkeyID

/// A globally unique identifier for a registered hotkey.
public struct HotkeyID: Hashable, Sendable, RawRepresentable {
    public let rawValue: UInt32

    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }

    public init(_ value: UInt32) {
        self.rawValue = value
    }
}

// MARK: - HotkeyDescriptor

/// Defines a global hotkey combination.
public struct HotkeyDescriptor: Sendable {
    public let keyCode: Int  // Virtual key code (kVK_*)
    public let modifiers: NSEvent.ModifierFlags

    public init(keyCode: Int, modifiers: NSEvent.ModifierFlags) {
        self.keyCode = keyCode
        self.modifiers = modifiers
    }
}

// MARK: - HotkeyManager

/// Manages global Carbon hotkeys for activation shortcuts.
/// All hotkeys registered here will fire even when the app is in background.
///
/// - Important: This class must be used from the main thread only.
/// - Note: Carbon hotkeys require no special permission. They preempt all other handlers.
@MainActor
public final class HotkeyManager {

    // MARK: - Shared Instance

    public static let shared = HotkeyManager()

    // MARK: - Private State

    private var registeredHotkeys: [HotkeyID: (EventHotKeyRef, () -> Void)] = [:]
    private var nextID: UInt32 = 1
    nonisolated(unsafe) private var eventHandlerRef: EventHandlerRef?
    private let log = MPTLogger(category: "HotkeyManager")

    // MARK: - Lifecycle

    private init() {
        installEventHandler()
    }

    deinit {
        if let ref = eventHandlerRef {
            RemoveEventHandler(ref)
        }
    }

    // MARK: - Public API

    /// Registers a global hotkey.
    /// - Parameters:
    ///   - descriptor: The key combination.
    ///   - handler: Called on the main thread when the hotkey fires.
    /// - Returns: The hotkey ID, use to unregister later.
    @discardableResult
    public func register(
        _ descriptor: HotkeyDescriptor,
        handler: @escaping @MainActor () -> Void
    ) -> HotkeyID {
        let id = HotkeyID(nextID)
        nextID += 1

        let carbonModifiers = carbonModifierFlags(from: descriptor.modifiers)
        var hotkeyRef: EventHotKeyRef?
        let hotkeyID = EventHotKeyID(signature: fourCharCode("MPTH"), id: id.rawValue)

        let status = RegisterEventHotKey(
            UInt32(descriptor.keyCode),
            carbonModifiers,
            hotkeyID,
            GetApplicationEventTarget(),
            0,
            &hotkeyRef
        )

        guard status == noErr, let ref = hotkeyRef else {
            log.error("Failed to register hotkey with keyCode \(descriptor.keyCode): OSStatus \(status)")
            return id
        }

        registeredHotkeys[id] = (ref, handler)
        log.debug("Registered hotkey ID \(id.rawValue) — keyCode \(descriptor.keyCode)")
        return id
    }

    /// Unregisters a previously registered hotkey.
    public func unregister(_ id: HotkeyID) {
        guard let (ref, _) = registeredHotkeys[id] else { return }
        UnregisterEventHotKey(ref)
        registeredHotkeys.removeValue(forKey: id)
        log.debug("Unregistered hotkey ID \(id.rawValue)")
    }

    /// Called by the Carbon event handler when a hotkey fires.
    fileprivate func handleHotkey(id: HotkeyID) {
        guard let (_, handler) = registeredHotkeys[id] else { return }
        handler()
    }

    // MARK: - Private Helpers

    private func installEventHandler() {
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))

        let selfPtr = Unmanaged.passRetained(self).toOpaque()
        // InstallApplicationEventHandler is a C macro — call InstallEventHandler directly
        let status = InstallEventHandler(
            GetApplicationEventTarget(),
            { _, eventRef, userData -> OSStatus in
                guard
                    let eventRef = eventRef,
                    let userData = userData
                else { return OSStatus(eventNotHandledErr) }

                var hotkeyID = EventHotKeyID()
                GetEventParameter(
                    eventRef,
                    EventParamName(kEventParamDirectObject),
                    EventParamType(typeEventHotKeyID),
                    nil,
                    MemoryLayout<EventHotKeyID>.size,
                    nil,
                    &hotkeyID
                )

                let manager = Unmanaged<HotkeyManager>.fromOpaque(userData).takeUnretainedValue()
                let id = HotkeyID(rawValue: hotkeyID.id)

                // Dispatch to main thread — handler always runs on main
                DispatchQueue.main.async {
                    manager.handleHotkey(id: id)
                }
                return noErr
            },
            1,
            &eventType,
            selfPtr,
            &eventHandlerRef
        )

        if status != noErr {
            log.error("Failed to install Carbon event handler: \(status)")
        }
    }

    private func carbonModifierFlags(from nsFlags: NSEvent.ModifierFlags) -> UInt32 {
        var carbon: UInt32 = 0
        if nsFlags.contains(.command) { carbon |= UInt32(cmdKey) }
        if nsFlags.contains(.option) { carbon |= UInt32(optionKey) }
        if nsFlags.contains(.shift) { carbon |= UInt32(shiftKey) }
        if nsFlags.contains(.control) { carbon |= UInt32(controlKey) }
        return carbon
    }

    private func fourCharCode(_ string: String) -> OSType {
        let bytes = Array(string.utf8)
        assert(bytes.count == 4, "FourCharCode must be exactly 4 characters")
        return OSType(
            (UInt32(bytes[0]) << 24) |
            (UInt32(bytes[1]) << 16) |
            (UInt32(bytes[2]) << 8)  |
            UInt32(bytes[3])
        )
    }
}
