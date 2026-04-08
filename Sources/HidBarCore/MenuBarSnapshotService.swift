import CoreGraphics

public protocol MenuBarBackgroundCapturing {
    func captureImage(for rect: CGRect) -> CGImage?
}

public struct MenuBarSnapshotService: MenuBarBackgroundCapturing {
    public init() {}

    public func captureImage(for rect: CGRect) -> CGImage? {
        guard !rect.isEmpty else {
            return nil
        }

        return CGWindowListCreateImage(
            rect,
            .optionOnScreenOnly,
            kCGNullWindowID,
            [.boundsIgnoreFraming, .bestResolution]
        )
    }
}
