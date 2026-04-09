public struct MenuBarDiagnostics: Equatable, Sendable {
    public enum BackgroundSource: String, Equatable, Sendable {
        case nativeSpacing
        case snapshot
        case fallbackMaterial
    }

    public var hasNotchScreen: Bool
    public var canMeasurePrimaryControls: Bool
    public var canMeasureRemovedDivider: Bool
    public var backgroundSource: BackgroundSource

    public init(
        hasNotchScreen: Bool,
        canMeasurePrimaryControls: Bool,
        canMeasureRemovedDivider: Bool,
        backgroundSource: BackgroundSource
    ) {
        self.hasNotchScreen = hasNotchScreen
        self.canMeasurePrimaryControls = canMeasurePrimaryControls
        self.canMeasureRemovedDivider = canMeasureRemovedDivider
        self.backgroundSource = backgroundSource
    }

    public var needsPlacementGuidance: Bool {
        hasNotchScreen || !canMeasurePrimaryControls || !canMeasureRemovedDivider
    }
}
