import AppKit
import CoreGraphics

public protocol MenuBarBackgroundCapturing {
    func captureImage(for rect: CGRect, excludingWindowID: CGWindowID?) -> CGImage?
}

public struct MenuBarSnapshotService: MenuBarBackgroundCapturing {
    public init() {}

    public func captureImage(for rect: CGRect, excludingWindowID: CGWindowID?) -> CGImage? {
        guard !rect.isEmpty else {
            return nil
        }

        if let displayImage = captureDisplayImage(for: rect) {
            return displayImage
        }

        return CGWindowListCreateImage(
            rect,
            .optionOnScreenOnly,
            kCGNullWindowID,
            [.boundsIgnoreFraming, .bestResolution]
        )
    }

    private func captureDisplayImage(for rect: CGRect) -> CGImage? {
        guard let screen = screenContaining(rect),
              let screenNumber = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber else {
            return nil
        }

        let displayID = CGDirectDisplayID(screenNumber.uint32Value)
        let scale = screen.backingScaleFactor
        let localRect = CGRect(
            x: (rect.minX - screen.frame.minX) * scale,
            y: (screen.frame.maxY - rect.maxY) * scale,
            width: rect.width * scale,
            height: rect.height * scale
        ).integral

        guard !localRect.isEmpty else {
            return nil
        }

        return CGDisplayCreateImage(displayID, rect: localRect)
    }

    private func screenContaining(_ rect: CGRect) -> NSScreen? {
        let probePoint = CGPoint(x: rect.midX, y: rect.midY)
        return NSScreen.screens.first(where: { $0.frame.contains(probePoint) })
    }
}
