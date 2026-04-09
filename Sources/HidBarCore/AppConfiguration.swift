import Foundation
import Carbon.HIToolbox

public enum AppConfiguration {
    public static let appName = "MyHidBar"
    public static let bundleIdentifier = "com.codex.MyHidBar"
    public static let refreshInterval: TimeInterval = 0.5
    public static let snapshotRefreshInterval: TimeInterval = 3
    public static let defaultAutoHideDelay: TimeInterval = 5
    public static let minimumAutoHideDelay: TimeInterval = 1
    public static let maximumAutoHideDelay: TimeInterval = 15
    public static let defaultToggleShortcut = GlobalShortcut(
        keyCode: UInt32(kVK_ANSI_H),
        carbonModifiers: UInt32(controlKey | optionKey | cmdKey)
    )
}
