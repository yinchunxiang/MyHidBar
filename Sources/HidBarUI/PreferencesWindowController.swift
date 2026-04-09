import AppKit
import HidBarCore
import SwiftUI

@MainActor
public final class PreferencesWindowController: NSWindowController, NSWindowDelegate {
    public var onWindowVisibilityChanged: ((Bool) -> Void)?

    public init(rootView: PreferencesView) {
        let hostingController = NSHostingController(rootView: rootView)
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 540, height: 700),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "\(AppConfiguration.appName) Preferences"
        window.contentViewController = hostingController
        window.isReleasedWhenClosed = false
        window.minSize = NSSize(width: 540, height: 620)
        window.center()

        super.init(window: window)
        window.delegate = self
    }

    required init?(coder: NSCoder) {
        nil
    }

    public func update(rootView: PreferencesView) {
        if let hostingController = window?.contentViewController as? NSHostingController<PreferencesView> {
            hostingController.rootView = rootView
        }
    }

    public func closePreferencesWindow() {
        window?.performClose(nil)
    }

    public func showWindowAndActivate() {
        guard let window else {
            return
        }

        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        onWindowVisibilityChanged?(true)
    }

    public func windowDidBecomeKey(_ notification: Notification) {
        onWindowVisibilityChanged?(true)
    }

    public func windowWillClose(_ notification: Notification) {
        onWindowVisibilityChanged?(false)
    }
}
