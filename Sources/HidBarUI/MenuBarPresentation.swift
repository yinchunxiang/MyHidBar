import HidBarCore

public struct MenuBarPresentation {
    public var hiddenSectionCollapsed: Bool
    public var removedSectionEnabled: Bool
    public var configurationModeEnabled: Bool
    public var useScreenCaptureBackground: Bool
    public var hasScreenCapturePermission: Bool

    public init(
        hiddenSectionCollapsed: Bool,
        removedSectionEnabled: Bool,
        configurationModeEnabled: Bool,
        useScreenCaptureBackground: Bool,
        hasScreenCapturePermission: Bool
    ) {
        self.hiddenSectionCollapsed = hiddenSectionCollapsed
        self.removedSectionEnabled = removedSectionEnabled
        self.configurationModeEnabled = configurationModeEnabled
        self.useScreenCaptureBackground = useScreenCaptureBackground
        self.hasScreenCapturePermission = hasScreenCapturePermission
    }
}
