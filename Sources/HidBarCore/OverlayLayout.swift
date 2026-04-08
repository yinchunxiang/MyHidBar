import CoreGraphics
import Foundation

public enum OverlayKind: String, Sendable {
    case removed
    case hidden
}

public struct MenuBarDividerFrames: Sendable {
    public var removedDivider: CGRect?
    public var hiddenDivider: CGRect
    public var toggle: CGRect

    public init(removedDivider: CGRect?, hiddenDivider: CGRect, toggle: CGRect) {
        self.removedDivider = removedDivider
        self.hiddenDivider = hiddenDivider
        self.toggle = toggle
    }
}

public struct OverlayDescriptor: Equatable, Sendable {
    public let kind: OverlayKind
    public let rect: CGRect
    public let isVisible: Bool

    public init(kind: OverlayKind, rect: CGRect, isVisible: Bool) {
        self.kind = kind
        self.rect = rect
        self.isVisible = isVisible
    }
}

public enum OverlayLayout {
    public static func makeDescriptors(
        frames: MenuBarDividerFrames,
        removedSectionEnabled: Bool,
        hiddenSectionCollapsed: Bool,
        configurationModeEnabled: Bool,
        verticalInset: CGFloat = 1
    ) -> [OverlayDescriptor] {
        var descriptors: [OverlayDescriptor] = []

        if removedSectionEnabled,
           let removedDivider = frames.removedDivider,
           let removedRect = region(between: removedDivider, and: frames.hiddenDivider, verticalInset: verticalInset) {
            descriptors.append(
                OverlayDescriptor(
                    kind: .removed,
                    rect: removedRect,
                    isVisible: !configurationModeEnabled
                )
            )
        }

        if let hiddenRect = region(between: frames.hiddenDivider, and: frames.toggle, verticalInset: verticalInset) {
            descriptors.append(
                OverlayDescriptor(
                    kind: .hidden,
                    rect: hiddenRect,
                    isVisible: hiddenSectionCollapsed && !configurationModeEnabled
                )
            )
        }

        return descriptors
    }

    private static func region(
        between left: CGRect,
        and right: CGRect,
        verticalInset: CGFloat
    ) -> CGRect? {
        let minX = left.maxX
        let maxX = right.minX
        let width = maxX - minX
        guard width > 2 else {
            return nil
        }

        let y = min(left.minY, right.minY) + verticalInset
        let height = max(min(left.height, right.height) - (verticalInset * 2), 1)
        return CGRect(x: minX, y: y, width: width, height: height).integral
    }
}
