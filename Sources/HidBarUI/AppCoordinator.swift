import AppKit
import Combine
import HidBarCore

@MainActor
public final class AppCoordinator {
    private enum OnboardingKey {
        static let hasShownInitialPreferences = "hasShownInitialPreferences"
        static let hasRequestedInitialScreenCapturePermission = "hasRequestedInitialScreenCapturePermission"
    }

    private let settingsStore: SettingsStore
    private let launchAtLoginManager: LaunchAtLoginManager
    private let globalHotKeyManager: GlobalHotKeyManager
    private let menuBarController: MenuBarController
    private var preferencesWindowController: PreferencesWindowController?
    private var cancellables: Set<AnyCancellable> = []
    private var autoHideTask: DispatchWorkItem?

    private var hiddenSectionCollapsed = true
    private var configurationModeEnabled = false
    private var hasScreenCapturePermission = ScreenCapturePermission.hasAccess()
    private var diagnostics = MenuBarDiagnostics(
        hasNotchScreen: false,
        canMeasurePrimaryControls: true,
        canMeasureRemovedDivider: true,
        backgroundSource: .nativeSpacing
    )

    public init(
        settingsStore: SettingsStore = SettingsStore(),
        launchAtLoginManager: LaunchAtLoginManager = LaunchAtLoginManager(),
        snapshotService: any MenuBarBackgroundCapturing = MenuBarSnapshotService()
    ) {
        self.settingsStore = settingsStore
        self.launchAtLoginManager = launchAtLoginManager
        globalHotKeyManager = GlobalHotKeyManager()
        menuBarController = MenuBarController(snapshotService: snapshotService)
    }

    public func start() {
        menuBarController.onPreferencesRequested = { [weak self] in
            self?.showPreferences()
        }

        menuBarController.onToggleRequested = { [weak self] in
            self?.toggleHiddenSection()
        }
        menuBarController.onDiagnosticsChanged = { [weak self] diagnostics in
            self?.updateDiagnostics(diagnostics)
        }
        globalHotKeyManager.onShortcutPressed = { [weak self] in
            self?.toggleHiddenSection()
        }

        menuBarController.install()
        observeSettings()
        synchronizeLaunchAtLoginState()
        refreshScreenCapturePermission()
        refreshPresentation()
        maybeShowInitialPreferences()
    }

    private func observeSettings() {
        settingsStore.$enableRemovedSection
            .sink { [weak self] _ in
                self?.refreshPresentation()
            }
            .store(in: &cancellables)

        settingsStore.$autoHideEnabled
            .sink { [weak self] isEnabled in
                guard let self else {
                    return
                }

                if isEnabled, !hiddenSectionCollapsed, !configurationModeEnabled {
                    scheduleAutoHide()
                } else {
                    cancelAutoHide()
                }
            }
            .store(in: &cancellables)

        settingsStore.$autoHideDelaySeconds
            .sink { [weak self] _ in
                guard let self else {
                    return
                }

                if !hiddenSectionCollapsed, settingsStore.autoHideEnabled, !configurationModeEnabled {
                    scheduleAutoHide()
                }
            }
            .store(in: &cancellables)

        settingsStore.$useScreenCaptureBackground
            .sink { [weak self] _ in
                self?.refreshScreenCapturePermission()
                self?.refreshPresentation()
            }
            .store(in: &cancellables)

        settingsStore.$launchAtLogin
            .dropFirst()
            .sink { [weak self] isEnabled in
                self?.updateLaunchAtLogin(enabled: isEnabled)
            }
            .store(in: &cancellables)

        settingsStore.$toggleShortcut
            .sink { [weak self] shortcut in
                guard let self else {
                    return
                }

                globalHotKeyManager.updateShortcut(shortcut)
                preferencesWindowController?.update(rootView: makePreferencesView())
            }
            .store(in: &cancellables)
    }

    private func synchronizeLaunchAtLoginState() {
        guard launchAtLoginManager.isSupported else {
            return
        }

        let actualState = launchAtLoginManager.isEnabled
        if settingsStore.launchAtLogin != actualState {
            settingsStore.launchAtLogin = actualState
        }
    }

    private func maybeShowInitialPreferences() {
        let defaults = settingsStore.defaults
        let hasShownPreferences = defaults.bool(forKey: OnboardingKey.hasShownInitialPreferences)
        guard !hasShownPreferences else {
            return
        }

        showPreferences()
        requestInitialScreenCapturePermissionIfNeeded()
        defaults.set(true, forKey: OnboardingKey.hasShownInitialPreferences)
    }

    private func requestInitialScreenCapturePermissionIfNeeded() {
        guard settingsStore.useScreenCaptureBackground, !hasScreenCapturePermission else {
            return
        }

        let defaults = settingsStore.defaults
        guard !defaults.bool(forKey: OnboardingKey.hasRequestedInitialScreenCapturePermission) else {
            return
        }

        defaults.set(true, forKey: OnboardingKey.hasRequestedInitialScreenCapturePermission)
        requestScreenCapturePermission()
    }

    private func toggleHiddenSection() {
        hiddenSectionCollapsed.toggle()
        refreshPresentation()

        if hiddenSectionCollapsed {
            cancelAutoHide()
        } else if settingsStore.autoHideEnabled && !configurationModeEnabled {
            scheduleAutoHide()
        }
    }

    private func scheduleAutoHide() {
        cancelAutoHide()

        let workItem = DispatchWorkItem { [weak self] in
            Task { @MainActor [weak self] in
                guard let self, !hiddenSectionCollapsed else {
                    return
                }

                hiddenSectionCollapsed = true
                refreshPresentation()
            }
        }

        autoHideTask = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + settingsStore.effectiveAutoHideDelay, execute: workItem)
    }

    private func cancelAutoHide() {
        autoHideTask?.cancel()
        autoHideTask = nil
    }

    private func showPreferences() {
        let controller: PreferencesWindowController
        if let preferencesWindowController {
            controller = preferencesWindowController
            controller.update(rootView: makePreferencesView())
        } else {
            controller = PreferencesWindowController(rootView: makePreferencesView())
            controller.onWindowVisibilityChanged = { [weak self] isVisible in
                self?.setConfigurationModeEnabled(isVisible)
            }
            preferencesWindowController = controller
        }

        controller.showWindowAndActivate()
        refreshPresentation()
    }

    private func makePreferencesView() -> PreferencesView {
        PreferencesView(
            settings: settingsStore,
            diagnostics: diagnostics,
            hasScreenCapturePermission: hasScreenCapturePermission,
            launchAtLoginSupported: launchAtLoginManager.isSupported,
            onRequestScreenCapturePermission: { [weak self] in
                self?.requestScreenCapturePermission()
            },
            onOpenScreenRecordingSettings: { [weak self] in
                self?.openScreenRecordingSettings()
            },
            onRefreshOverlay: { [weak self] in
                self?.refreshScreenCapturePermission()
                self?.refreshPresentation()
                self?.menuBarController.refreshLayout()
            },
            onClosePreferences: { [weak self] in
                self?.preferencesWindowController?.closePreferencesWindow()
            },
            onQuit: {
                NSApp.terminate(nil)
            }
        )
    }

    private func updateDiagnostics(_ diagnostics: MenuBarDiagnostics) {
        guard self.diagnostics != diagnostics else {
            return
        }

        self.diagnostics = diagnostics
        preferencesWindowController?.update(rootView: makePreferencesView())
    }

    private func setConfigurationModeEnabled(_ isEnabled: Bool) {
        configurationModeEnabled = isEnabled
        if isEnabled {
            cancelAutoHide()
        } else if !hiddenSectionCollapsed, settingsStore.autoHideEnabled {
            scheduleAutoHide()
        }

        refreshPresentation()
    }

    private func requestScreenCapturePermission() {
        _ = ScreenCapturePermission.requestAccess()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            Task { @MainActor [weak self] in
                self?.refreshScreenCapturePermission()
                self?.refreshPresentation()
            }
        }
    }

    private func openScreenRecordingSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") else {
            return
        }

        NSWorkspace.shared.open(url)
    }

    private func refreshScreenCapturePermission() {
        hasScreenCapturePermission = ScreenCapturePermission.hasAccess()
    }

    private func updateLaunchAtLogin(enabled: Bool) {
        guard launchAtLoginManager.isSupported else {
            return
        }

        guard launchAtLoginManager.isEnabled != enabled else {
            return
        }

        do {
            try launchAtLoginManager.setEnabled(enabled)
        } catch {
            settingsStore.launchAtLogin = launchAtLoginManager.isEnabled
            presentErrorAlert(message: error.localizedDescription)
        }
    }

    private func refreshPresentation() {
        menuBarController.apply(
            presentation: MenuBarPresentation(
                hiddenSectionCollapsed: hiddenSectionCollapsed,
                removedSectionEnabled: settingsStore.enableRemovedSection,
                configurationModeEnabled: configurationModeEnabled,
                useScreenCaptureBackground: settingsStore.useScreenCaptureBackground,
                hasScreenCapturePermission: hasScreenCapturePermission
            )
        )

        preferencesWindowController?.update(rootView: makePreferencesView())
    }

    private func presentErrorAlert(message: String) {
        let alert = NSAlert()
        alert.messageText = "MyHidBar"
        alert.informativeText = message
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
}
