import Combine
import Foundation

public final class SettingsStore: ObservableObject {
    private enum Key: String {
        case launchAtLogin
        case enableRemovedSection
        case autoHideEnabled
        case autoHideDelaySeconds
        case useScreenCaptureBackground
        case toggleShortcutKeyCode
        case toggleShortcutModifiers
    }

    public let defaults: UserDefaults

    @Published public var launchAtLogin: Bool {
        didSet { defaults.set(launchAtLogin, forKey: Key.launchAtLogin.rawValue) }
    }

    @Published public var enableRemovedSection: Bool {
        didSet { defaults.set(enableRemovedSection, forKey: Key.enableRemovedSection.rawValue) }
    }

    @Published public var autoHideEnabled: Bool {
        didSet { defaults.set(autoHideEnabled, forKey: Key.autoHideEnabled.rawValue) }
    }

    @Published public var autoHideDelaySeconds: Double {
        didSet {
            autoHideDelaySeconds = Self.clampedDelay(autoHideDelaySeconds)
            defaults.set(autoHideDelaySeconds, forKey: Key.autoHideDelaySeconds.rawValue)
        }
    }

    @Published public var useScreenCaptureBackground: Bool {
        didSet { defaults.set(useScreenCaptureBackground, forKey: Key.useScreenCaptureBackground.rawValue) }
    }

    @Published public var toggleShortcut: GlobalShortcut? {
        didSet { persistToggleShortcut(toggleShortcut) }
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        launchAtLogin = defaults.object(forKey: Key.launchAtLogin.rawValue) as? Bool ?? false
        enableRemovedSection = defaults.object(forKey: Key.enableRemovedSection.rawValue) as? Bool ?? false
        autoHideEnabled = defaults.object(forKey: Key.autoHideEnabled.rawValue) as? Bool ?? true

        let storedDelay = defaults.object(forKey: Key.autoHideDelaySeconds.rawValue) as? Double
            ?? AppConfiguration.defaultAutoHideDelay
        autoHideDelaySeconds = Self.clampedDelay(storedDelay)

        useScreenCaptureBackground = defaults.object(forKey: Key.useScreenCaptureBackground.rawValue) as? Bool ?? true
        toggleShortcut = Self.loadToggleShortcut(from: defaults) ?? AppConfiguration.defaultToggleShortcut
    }

    public var effectiveAutoHideDelay: TimeInterval {
        Self.clampedDelay(autoHideDelaySeconds)
    }

    public static func clampedDelay(_ delay: Double) -> Double {
        min(max(delay, AppConfiguration.minimumAutoHideDelay), AppConfiguration.maximumAutoHideDelay)
    }

    private func persistToggleShortcut(_ shortcut: GlobalShortcut?) {
        if let shortcut {
            defaults.set(Int(shortcut.keyCode), forKey: Key.toggleShortcutKeyCode.rawValue)
            defaults.set(Int(shortcut.carbonModifiers), forKey: Key.toggleShortcutModifiers.rawValue)
        } else {
            defaults.removeObject(forKey: Key.toggleShortcutKeyCode.rawValue)
            defaults.removeObject(forKey: Key.toggleShortcutModifiers.rawValue)
        }
    }

    private static func loadToggleShortcut(from defaults: UserDefaults) -> GlobalShortcut? {
        guard defaults.object(forKey: Key.toggleShortcutKeyCode.rawValue) != nil,
              defaults.object(forKey: Key.toggleShortcutModifiers.rawValue) != nil else {
            return nil
        }

        return GlobalShortcut(
            keyCode: UInt32(defaults.integer(forKey: Key.toggleShortcutKeyCode.rawValue)),
            carbonModifiers: UInt32(defaults.integer(forKey: Key.toggleShortcutModifiers.rawValue))
        )
    }
}
