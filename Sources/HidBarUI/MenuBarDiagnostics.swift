public struct MenuBarDiagnostics: Equatable, Sendable {
    public var hasNotchScreen: Bool
    public var canMeasurePrimaryControls: Bool
    public var canMeasureRemovedDivider: Bool

    public init(
        hasNotchScreen: Bool,
        canMeasurePrimaryControls: Bool,
        canMeasureRemovedDivider: Bool
    ) {
        self.hasNotchScreen = hasNotchScreen
        self.canMeasurePrimaryControls = canMeasurePrimaryControls
        self.canMeasureRemovedDivider = canMeasureRemovedDivider
    }

    public var needsPlacementGuidance: Bool {
        hasNotchScreen || !canMeasurePrimaryControls || !canMeasureRemovedDivider
    }
}
