import AppKit
import HidBarCore

private final class DividerDecorationView: NSView {
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor.labelColor.cgColor
        layer?.cornerRadius = 2
    }

    required init?(coder: NSCoder) {
        nil
    }
}

@MainActor
public final class MenuBarController: NSObject {
    private enum Metrics {
        static let visibleToggleLength: CGFloat = 24
        static let visibleDividerLength: CGFloat = 18
        static let minimumCollapsedLength: CGFloat = 500
        static let maximumCollapsedLength: CGFloat = 4000
        static let collapsedPadding: CGFloat = 200
        static let dividerDotWidth: CGFloat = 4
        static let dividerDotHeight: CGFloat = 4
        static let dividerTrailingInset: CGFloat = 7
    }

    public var onToggleRequested: (() -> Void)?
    public var onPreferencesRequested: (() -> Void)?
    public var onDiagnosticsChanged: ((MenuBarDiagnostics) -> Void)?

    private let toggleItem = NSStatusBar.system.statusItem(withLength: 24)
    private let hiddenDividerItem = NSStatusBar.system.statusItem(withLength: 18)
    private let removedDividerItem = NSStatusBar.system.statusItem(withLength: 18)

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
        guard let hiddenDividerFrame = StatusItemFrameReader.screenFrame(for: hiddenDividerItem),
              let toggleFrame = StatusItemFrameReader.screenFrame(for: toggleItem) else {
            restoreVisibleLengths()
            publishDiagnostics(
                canMeasurePrimaryControls: false,
                canMeasureRemovedDivider: !presentation.removedSectionEnabled
                    || StatusItemFrameReader.screenFrame(for: removedDividerItem) != nil
            )
            hideOverlays()
            return
        }

        let removedDividerFrame = presentation.removedSectionEnabled
            ? StatusItemFrameReader.screenFrame(for: removedDividerItem)
            : nil

        let orderingIsValid = isOrderingValid(
            removedDividerFrame: removedDividerFrame,
            hiddenDividerFrame: hiddenDividerFrame,
            toggleFrame: toggleFrame
        )

        if orderingIsValid {
            updateStatusItemLengths()
        } else {
            restoreVisibleLengths()
        }

        removedOverlayController.hide()
        hiddenOverlayController.hide()
        publishDiagnostics(
            canMeasurePrimaryControls: orderingIsValid,
            canMeasureRemovedDivider: !presentation.removedSectionEnabled || (removedDividerFrame != nil && orderingIsValid)
        )
    }

    private func configureStatusItems() {
        configureDividerItem(removedDividerItem, action: #selector(openPreferences))
        configureDividerItem(hiddenDividerItem, action: #selector(openPreferences))
        configure(item: toggleItem, action: #selector(toggleHiddenSection))
        updateStatusItemAppearance()
    }

    private func configureDividerItem(_ item: NSStatusItem, action: Selector) {
        configure(item: item, action: action)
        installDividerDecoration(on: item)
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
        toggleItem.length = Metrics.visibleToggleLength

        updateDividerDecoration(on: removedDividerItem)
        updateDividerDecoration(on: hiddenDividerItem)
        applyTitle(presentation.hiddenSectionCollapsed && !presentation.configurationModeEnabled ? "◂" : "▸", to: toggleItem)
    }

    private func updateStatusItemLengths() {
        hiddenDividerItem.length = hiddenDividerLength
        removedDividerItem.length = removedDividerLength
        updateDividerDecoration(on: removedDividerItem)
        updateDividerDecoration(on: hiddenDividerItem)
    }

    private func restoreVisibleLengths() {
        hiddenDividerItem.length = Metrics.visibleDividerLength
        removedDividerItem.length = Metrics.visibleDividerLength
        updateDividerDecoration(on: removedDividerItem)
        updateDividerDecoration(on: hiddenDividerItem)
    }

    private var hiddenDividerLength: CGFloat {
        if presentation.configurationModeEnabled || !presentation.hiddenSectionCollapsed {
            return Metrics.visibleDividerLength
        }

        return collapsedSectionLength
    }

    private var removedDividerLength: CGFloat {
        guard presentation.removedSectionEnabled else {
            return Metrics.visibleDividerLength
        }

        if presentation.configurationModeEnabled {
            return Metrics.visibleDividerLength
        }

        return collapsedSectionLength
    }

    private var collapsedSectionLength: CGFloat {
        let baseWidth = NSScreen.main?.visibleFrame.width ?? 1728
        return min(
            max(baseWidth + Metrics.collapsedPadding, Metrics.minimumCollapsedLength),
            Metrics.maximumCollapsedLength
        )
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

    private func installDividerDecoration(on item: NSStatusItem) {
        guard let button = item.button else {
            return
        }

        button.title = ""
        button.attributedTitle = NSAttributedString(string: "")

        let dotView = DividerDecorationView(
            frame: CGRect(
                x: max(button.bounds.width - Metrics.dividerTrailingInset - Metrics.dividerDotWidth, 0),
                y: floor((button.bounds.height - Metrics.dividerDotHeight) / 2),
                width: Metrics.dividerDotWidth,
                height: Metrics.dividerDotHeight
            )
        )
        dotView.identifier = NSUserInterfaceItemIdentifier("MyHidBarDividerDot")
        dotView.autoresizingMask = [.minXMargin, .minYMargin, .maxYMargin]
        button.addSubview(dotView)
    }

    private func updateDividerDecoration(on item: NSStatusItem) {
        guard let button = item.button,
              let dotView = button.subviews.first(where: { $0.identifier?.rawValue == "MyHidBarDividerDot" }) else {
            return
        }

        dotView.frame = CGRect(
            x: max(button.bounds.width - Metrics.dividerTrailingInset - Metrics.dividerDotWidth, 0),
            y: floor((button.bounds.height - Metrics.dividerDotHeight) / 2),
            width: Metrics.dividerDotWidth,
            height: Metrics.dividerDotHeight
        )
        dotView.layer?.backgroundColor = NSColor.labelColor.cgColor
    }

    private func publishDiagnostics(canMeasurePrimaryControls: Bool, canMeasureRemovedDivider: Bool) {
        let diagnostics = MenuBarDiagnostics(
            hasNotchScreen: ScreenDetection.hasNotchScreen(),
            canMeasurePrimaryControls: canMeasurePrimaryControls,
            canMeasureRemovedDivider: canMeasureRemovedDivider,
            backgroundSource: .nativeSpacing
        )
        onDiagnosticsChanged?(diagnostics)
    }

    private func isOrderingValid(
        removedDividerFrame: CGRect?,
        hiddenDividerFrame: CGRect,
        toggleFrame: CGRect
    ) -> Bool {
        let hiddenBeforeToggle = hiddenDividerFrame.midX < toggleFrame.midX
        guard hiddenBeforeToggle else {
            return false
        }

        if presentation.removedSectionEnabled, let removedDividerFrame {
            return removedDividerFrame.midX < hiddenDividerFrame.midX
        }

        return true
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
