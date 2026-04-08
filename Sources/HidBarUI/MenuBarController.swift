import AppKit
import HidBarCore

@MainActor
public final class MenuBarController: NSObject {
    public var onToggleRequested: (() -> Void)?
    public var onPreferencesRequested: (() -> Void)?
    public var onDiagnosticsChanged: ((MenuBarDiagnostics) -> Void)?

    private let snapshotService: any MenuBarBackgroundCapturing
    private let removedDividerItem = NSStatusBar.system.statusItem(withLength: 18)
    private let hiddenDividerItem = NSStatusBar.system.statusItem(withLength: 18)
    private let toggleItem = NSStatusBar.system.statusItem(withLength: 24)

    private let removedOverlayController: OverlayWindowController
    private let hiddenOverlayController: OverlayWindowController

    private var refreshTimer: Timer?
    private var presentation = MenuBarPresentation(
        hiddenSectionCollapsed: true,
        removedSectionEnabled: true,
        configurationModeEnabled: false,
        useScreenCaptureBackground: true,
        hasScreenCapturePermission: false
    )

    public init(snapshotService: any MenuBarBackgroundCapturing) {
        self.snapshotService = snapshotService
        removedOverlayController = OverlayWindowController(kind: .removed) { }
        hiddenOverlayController = OverlayWindowController(kind: .hidden) { }
        super.init()
        removedOverlayController.onClick = { [weak self] in
            self?.onPreferencesRequested?()
        }
        hiddenOverlayController.onClick = { [weak self] in
            self?.onToggleRequested?()
        }
    }

    public func install() {
        configureStatusItems()

        startRefreshTimer()
        refreshLayout()
    }

    public func apply(presentation: MenuBarPresentation) {
        self.presentation = presentation
        updateStatusItemAppearance()
        refreshLayout()
    }

    public func refreshLayout() {
        let diagnostics = MenuBarDiagnostics(
            hasNotchScreen: ScreenDetection.hasNotchScreen(),
            canMeasurePrimaryControls: StatusItemFrameReader.screenFrame(for: hiddenDividerItem) != nil
                && StatusItemFrameReader.screenFrame(for: toggleItem) != nil,
            canMeasureRemovedDivider: !presentation.removedSectionEnabled
                || StatusItemFrameReader.screenFrame(for: removedDividerItem) != nil
        )
        onDiagnosticsChanged?(diagnostics)

        guard let hiddenDividerFrame = StatusItemFrameReader.screenFrame(for: hiddenDividerItem),
              let toggleFrame = StatusItemFrameReader.screenFrame(for: toggleItem) else {
            hideOverlays()
            return
        }

        let frames = MenuBarDividerFrames(
            removedDivider: presentation.removedSectionEnabled ? StatusItemFrameReader.screenFrame(for: removedDividerItem) : nil,
            hiddenDivider: hiddenDividerFrame,
            toggle: toggleFrame
        )

        let descriptors = OverlayLayout.makeDescriptors(
            frames: frames,
            removedSectionEnabled: presentation.removedSectionEnabled,
            hiddenSectionCollapsed: presentation.hiddenSectionCollapsed,
            configurationModeEnabled: presentation.configurationModeEnabled
        )

        renderOverlay(for: .removed, with: descriptors.first(where: { $0.kind == .removed }))
        renderOverlay(for: .hidden, with: descriptors.first(where: { $0.kind == .hidden }))
    }

    private func configureStatusItems() {
        configure(item: removedDividerItem, action: #selector(openPreferences))
        configure(item: hiddenDividerItem, action: #selector(openPreferences))
        configure(item: toggleItem, action: #selector(toggleHiddenSection))
        updateStatusItemAppearance()
    }

    private func configure(item: NSStatusItem, action: Selector) {
        guard let button = item.button else {
            return
        }

        button.target = self
        button.action = action
        button.sendAction(on: [.leftMouseUp])
    }

    private func updateStatusItemAppearance() {
        removedDividerItem.isVisible = presentation.removedSectionEnabled

        applyTitle("•", to: removedDividerItem)
        applyTitle(presentation.removedSectionEnabled ? "•" : "••", to: hiddenDividerItem)
        applyTitle(presentation.hiddenSectionCollapsed && !presentation.configurationModeEnabled ? "▸" : "◂", to: toggleItem)
    }

    private func applyTitle(_ title: String, to item: NSStatusItem) {
        guard let button = item.button else {
            return
        }

        button.attributedTitle = NSAttributedString(
            string: title,
            attributes: [
                .font: NSFont.systemFont(ofSize: 13, weight: .semibold),
                .foregroundColor: NSColor.labelColor,
            ]
        )
    }

    private func renderOverlay(for kind: OverlayKind, with descriptor: OverlayDescriptor?) {
        let controller = kind == .removed ? removedOverlayController : hiddenOverlayController
        guard let descriptor else {
            controller.hide()
            return
        }

        let snapshot: CGImage?
        if descriptor.isVisible,
           presentation.useScreenCaptureBackground,
           presentation.hasScreenCapturePermission {
            snapshot = snapshotService.captureImage(for: descriptor.rect)
        } else {
            snapshot = nil
        }

        controller.render(rect: descriptor.rect, snapshot: snapshot, visible: descriptor.isVisible)
    }

    private func hideOverlays() {
        removedOverlayController.hide()
        hiddenOverlayController.hide()
    }

    private func startRefreshTimer() {
        refreshTimer?.invalidate()
        refreshTimer = Timer.scheduledTimer(withTimeInterval: AppConfiguration.refreshInterval, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.refreshLayout()
            }
        }
    }

    @objc
    private func openPreferences() {
        onPreferencesRequested?()
    }

    @objc
    private func toggleHiddenSection() {
        onToggleRequested?()
    }
}
