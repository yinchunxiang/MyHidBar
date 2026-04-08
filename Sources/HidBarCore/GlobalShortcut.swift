import AppKit
import Carbon.HIToolbox
import Foundation

public struct GlobalShortcut: Equatable, Sendable {
    public let keyCode: UInt32
    public let carbonModifiers: UInt32

    public init(keyCode: UInt32, carbonModifiers: UInt32) {
        self.keyCode = keyCode
        self.carbonModifiers = carbonModifiers
    }

    public var hasModifiers: Bool {
        carbonModifiers != 0
    }

    public var eventHotKeyModifiers: UInt32 {
        carbonModifiers
    }

    public func displayString() -> String {
        let modifiers = Self.displayModifiers(for: carbonModifiers)
        let key = Self.displayKey(for: keyCode)
        return modifiers + key
    }

    public static func from(event: NSEvent) -> GlobalShortcut? {
        let deviceIndependentFlags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        let carbonModifiers = Self.carbonModifiers(for: deviceIndependentFlags)
        guard carbonModifiers != 0 else {
            return nil
        }

        return GlobalShortcut(keyCode: UInt32(event.keyCode), carbonModifiers: carbonModifiers)
    }

    public static func carbonModifiers(for flags: NSEvent.ModifierFlags) -> UInt32 {
        var result: UInt32 = 0

        if flags.contains(.command) {
            result |= UInt32(cmdKey)
        }
        if flags.contains(.option) {
            result |= UInt32(optionKey)
        }
        if flags.contains(.control) {
            result |= UInt32(controlKey)
        }
        if flags.contains(.shift) {
            result |= UInt32(shiftKey)
        }

        return result
    }

    private static func displayModifiers(for modifiers: UInt32) -> String {
        var parts = ""

        if modifiers & UInt32(controlKey) != 0 {
            parts += "⌃"
        }
        if modifiers & UInt32(optionKey) != 0 {
            parts += "⌥"
        }
        if modifiers & UInt32(shiftKey) != 0 {
            parts += "⇧"
        }
        if modifiers & UInt32(cmdKey) != 0 {
            parts += "⌘"
        }

        return parts
    }

    private static func displayKey(for keyCode: UInt32) -> String {
        let specialKeys: [UInt32: String] = [
            UInt32(kVK_Return): "↩",
            UInt32(kVK_Space): "Space",
            UInt32(kVK_Delete): "⌫",
            UInt32(kVK_ForwardDelete): "⌦",
            UInt32(kVK_Escape): "⎋",
            UInt32(kVK_LeftArrow): "←",
            UInt32(kVK_RightArrow): "→",
            UInt32(kVK_UpArrow): "↑",
            UInt32(kVK_DownArrow): "↓",
            UInt32(kVK_Tab): "⇥",
        ]

        if let specialKey = specialKeys[keyCode] {
            return specialKey
        }

        if let source = TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue(),
           let rawData = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData) {
            let layoutData = unsafeBitCast(rawData, to: CFData.self)
            guard let keyboardLayoutData = CFDataGetBytePtr(layoutData) else {
                return fallbackDisplayKey(for: keyCode)
            }
            let keyboardLayout = UnsafeRawPointer(keyboardLayoutData)
                .assumingMemoryBound(to: UCKeyboardLayout.self)

            var deadKeyState: UInt32 = 0
            var length = 0
            var chars: [UniChar] = [0, 0, 0, 0]
            let result = UCKeyTranslate(
                keyboardLayout,
                UInt16(keyCode),
                UInt16(kUCKeyActionDisplay),
                0,
                UInt32(LMGetKbdType()),
                OptionBits(kUCKeyTranslateNoDeadKeysBit),
                &deadKeyState,
                chars.count,
                &length,
                &chars
            )

            if result == noErr, length > 0 {
                return String(utf16CodeUnits: chars, count: length).uppercased()
            }
        }

        return fallbackDisplayKey(for: keyCode)
    }

    private static func fallbackDisplayKey(for keyCode: UInt32) -> String {
        switch keyCode {
        case UInt32(kVK_F1)...UInt32(kVK_F20):
            return "F\(Int(keyCode - UInt32(kVK_F1) + 1))"
        default:
            return "Key \(keyCode)"
        }
    }
}
