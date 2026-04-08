import AppKit
import HidBarCore

private final class OverlayContentView: NSView {
    private let effectView = NSVisualEffectView()
    private let fallbackTintView = NSView()
    private let imageView = NSImageView()

    var onClick: (() -> Void)?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true

        effectView.material = .menu
        effectView.state = .active
        effectView.blendingMode = .behindWindow

        fallbackTintView.wantsLayer = true

        imageView.imageScaling = .scaleAxesIndependently
        imageView.isHidden = true

        addSubview(effectView)
        effectView.addSubview(fallbackTintView)
        addSubview(imageView)
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func layout() {
        super.layout()
        effectView.frame = bounds
        fallbackTintView.frame = effectView.bounds
        imageView.frame = bounds
    }

    override func mouseDown(with event: NSEvent) {
        onClick?()
    }

    func update(snapshot: CGImage?) {
        if let snapshot {
            imageView.image = NSImage(cgImage: snapshot, size: .zero)
            imageView.isHidden = false
            effectView.isHidden = true
        } else {
            imageView.image = nil
            imageView.isHidden = true
            effectView.isHidden = false
            fallbackTintView.layer?.backgroundColor = fallbackColor.cgColor
        }
    }

    private var fallbackColor: NSColor {
        let bestMatch = effectiveAppearance.bestMatch(from: [.darkAqua, .aqua])
        if bestMatch == .darkAqua {
            return NSColor(calibratedWhite: 0.09, alpha: 0.92)
        }
        return NSColor(calibratedWhite: 0.98, alpha: 0.92)
    }
}

@MainActor
final class OverlayWindowController: NSWindowController {
    let kind: OverlayKind
    private let overlayView = OverlayContentView(frame: .zero)
    var onClick: (() -> Void)? {
        didSet {
            overlayView.onClick = onClick
        }
    }

    init(kind: OverlayKind, onClick: @escaping () -> Void) {
        self.kind = kind

        let window = NSWindow(
            contentRect: .zero,
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.level = .screenSaver
        window.ignoresMouseEvents = false
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        window.isReleasedWhenClosed = false
        window.contentView = overlayView

        self.onClick = onClick

        super.init(window: window)
    }

    required init?(coder: NSCoder) {
        nil
    }

    func render(rect: CGRect, snapshot: CGImage?, visible: Bool) {
        guard visible, !rect.isEmpty, let window else {
            hide()
            return
        }

        overlayView.update(snapshot: snapshot)
        window.setFrame(rect, display: true)
        window.orderFrontRegardless()
    }

    func hide() {
        window?.orderOut(nil)
    }
}
