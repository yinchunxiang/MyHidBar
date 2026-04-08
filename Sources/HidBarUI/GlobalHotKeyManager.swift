import Carbon.HIToolbox
import Foundation
import HidBarCore

public final class GlobalHotKeyManager {
    private let signature: OSType = 0x4D48424B // MHBK
    private var registeredHotKey: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?
    private var currentShortcut: GlobalShortcut?

    public var onShortcutPressed: (@MainActor () -> Void)?

    public init() {
        installHandlerIfNeeded()
    }

    deinit {
        unregister()
    }

    public func updateShortcut(_ shortcut: GlobalShortcut?) {
        unregister()
        currentShortcut = shortcut

        guard let shortcut else {
            return
        }

        let hotKeyID = EventHotKeyID(signature: signature, id: 1)
        RegisterEventHotKey(
            shortcut.keyCode,
            shortcut.eventHotKeyModifiers,
            hotKeyID,
            GetEventDispatcherTarget(),
            0,
            &registeredHotKey
        )
    }

    private func installHandlerIfNeeded() {
        guard eventHandler == nil else {
            return
        }

        let callback: EventHandlerUPP = { _, event, userData in
            guard let userData, let event else {
                return noErr
            }

            let manager = Unmanaged<GlobalHotKeyManager>.fromOpaque(userData).takeUnretainedValue()
            manager.handleHotKeyEvent(event)
            return noErr
        }

        var eventSpec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(
            GetEventDispatcherTarget(),
            callback,
            1,
            &eventSpec,
            Unmanaged.passUnretained(self).toOpaque(),
            &eventHandler
        )
    }

    private func handleHotKeyEvent(_ event: EventRef) {
        var hotKeyID = EventHotKeyID()
        let status = GetEventParameter(
            event,
            EventParamName(kEventParamDirectObject),
            EventParamType(typeEventHotKeyID),
            nil,
            MemoryLayout<EventHotKeyID>.size,
            nil,
            &hotKeyID
        )

        guard status == noErr, hotKeyID.signature == signature else {
            return
        }

        let handler = onShortcutPressed
        MainActor.assumeIsolated {
            handler?()
        }
    }

    private func unregister() {
        if let registeredHotKey {
            UnregisterEventHotKey(registeredHotKey)
            self.registeredHotKey = nil
        }
    }
}
