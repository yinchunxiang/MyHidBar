import HidBarCore
import SwiftUI

public struct PreferencesView: View {
    @ObservedObject private var settings: SettingsStore

    private let diagnostics: MenuBarDiagnostics
    private let hasScreenCapturePermission: Bool
    private let launchAtLoginSupported: Bool
    private let onRequestScreenCapturePermission: () -> Void
    private let onOpenScreenRecordingSettings: () -> Void
    private let onRefreshOverlay: () -> Void
    private let onClosePreferences: () -> Void
    private let onQuit: () -> Void

    public init(
        settings: SettingsStore,
        diagnostics: MenuBarDiagnostics,
        hasScreenCapturePermission: Bool,
        launchAtLoginSupported: Bool,
        onRequestScreenCapturePermission: @escaping () -> Void,
        onOpenScreenRecordingSettings: @escaping () -> Void,
        onRefreshOverlay: @escaping () -> Void,
        onClosePreferences: @escaping () -> Void,
        onQuit: @escaping () -> Void
    ) {
        self.settings = settings
        self.diagnostics = diagnostics
        self.hasScreenCapturePermission = hasScreenCapturePermission
        self.launchAtLoginSupported = launchAtLoginSupported
        self.onRequestScreenCapturePermission = onRequestScreenCapturePermission
        self.onOpenScreenRecordingSettings = onOpenScreenRecordingSettings
        self.onRefreshOverlay = onRefreshOverlay
        self.onClosePreferences = onClosePreferences
        self.onQuit = onQuit
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("MyHidBar")
                        .font(.system(size: 24, weight: .semibold))

                    Text("Keep this window open while you Command-drag menu bar icons between the control dots. The hidden zones are temporarily revealed while preferences stay open.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Hiding is paused while this window is open.")
                            .font(.headline)
                        Text("After you finish dragging icons into the hidden region, close this window or click the apply button below. Only then will MyHidBar cover those menu bar icons.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.blue.opacity(0.10))
                    )

                    if settings.useScreenCaptureBackground && !hasScreenCapturePermission {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Screen Recording makes hidden regions look like Vanilla.")
                                .font(.headline)
                            Text("Without permission, MyHidBar falls back to a visible material overlay so the icons are still hidden, but the result will look more obvious than Vanilla's seamless blend.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                            Button("Open Screen Recording Settings", action: onOpenScreenRecordingSettings)
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.orange.opacity(0.12))
                        )
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Section layout")
                            .font(.headline)
                        Text(sectionLayoutText)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.gray.opacity(0.08))
                    )

                    if diagnostics.needsPlacementGuidance {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(diagnostics.hasNotchScreen ? "Notch-aware setup" : "Menu bar placement help")
                                .font(.headline)
                            Text(placementGuidanceText)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.orange.opacity(0.12))
                        )
                    }

                    Form {
                        Section("Keyboard Shortcut") {
                            HStack {
                                ShortcutRecorderField(shortcut: $settings.toggleShortcut)
                                    .frame(width: 180, height: 28)
                                Button("Use Default") {
                                    settings.toggleShortcut = AppConfiguration.defaultToggleShortcut
                                }
                                Button("Disable") {
                                    settings.toggleShortcut = nil
                                }
                            }

                            Text(shortcutHelpText)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }

                        Section("Sections") {
                            Toggle("Enable completely hidden section", isOn: $settings.enableRemovedSection)
                            Toggle("Auto-hide after reveal", isOn: $settings.autoHideEnabled)

                            if settings.autoHideEnabled {
                                HStack {
                                    Slider(
                                        value: $settings.autoHideDelaySeconds,
                                        in: AppConfiguration.minimumAutoHideDelay...AppConfiguration.maximumAutoHideDelay,
                                        step: 1
                                    )
                                    Text("\(Int(settings.autoHideDelaySeconds))s")
                                        .monospacedDigit()
                                        .frame(width: 40, alignment: .trailing)
                                }
                            }
                        }

                        Section("Appearance") {
                            Toggle("Blend hidden sections with a menu bar snapshot", isOn: $settings.useScreenCaptureBackground)

                            HStack {
                                Text("Screen capture permission")
                                Spacer()
                                Text(hasScreenCapturePermission ? "Enabled" : "Required")
                                    .foregroundColor(hasScreenCapturePermission ? Color.secondary : Color.orange)
                            }

                    HStack {
                        Text("Hidden background source")
                        Spacer()
                        Text(backgroundSourceText)
                            .foregroundColor(diagnostics.backgroundSource == .nativeSpacing || diagnostics.backgroundSource == .snapshot ? Color.secondary : Color.orange)
                    }

                            Button("Request Screen Recording Permission", action: onRequestScreenCapturePermission)
                            Button("Open Screen Recording Settings", action: onOpenScreenRecordingSettings)
                            Button("Refresh Hidden Regions", action: onRefreshOverlay)
                        }

                        Section("Startup") {
                            Toggle("Launch at login", isOn: $settings.launchAtLogin)
                                .disabled(!launchAtLoginSupported)

                            if !launchAtLoginSupported {
                                Text("Launch at login is available once the app is built as a bundled .app.")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .formStyle(.grouped)
                }
                .padding(20)
            }

            Divider()

            HStack {
                Text("Tip: click the left dot to reopen this window and click the arrow to toggle hidden icons.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Close and Apply Hiding", action: onClosePreferences)
                Button("Quit", action: onQuit)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
        }
        .frame(minWidth: 540, minHeight: 620)
    }

    private var shortcutHelpText: String {
        if let shortcut = settings.toggleShortcut {
            return "Global toggle shortcut: \(shortcut.displayString()). Click the recorder and press Delete to clear it."
        }

        return "No global toggle shortcut is active. Click the recorder to set one."
    }

    private var placementGuidanceText: String {
        var steps: [String] = []

        if diagnostics.hasNotchScreen {
            steps.append("This Mac appears to have a display notch, so macOS may hide overflowing menu bar items before MyHidBar can place its control dots.")
        }

        if !diagnostics.canMeasurePrimaryControls || !diagnostics.canMeasureRemovedDivider {
            steps.append("Some MyHidBar controls are not currently visible to the system. Temporarily quit or hide other menu bar apps so the dots and arrow can appear.")
        }

        steps.append("With this window open, Command-drag MyHidBar's dot controls all the way to the right edge of the available menu bar space, then move your other icons to the left of them.")
        return steps.joined(separator: " ")
    }

    private var sectionLayoutText: String {
        if settings.enableRemovedSection {
            return "With the completely hidden section enabled, icons between the two dots are only shown while this window is open. Icons between the right-most dot and the arrow are controlled by the arrow."
        }

        return "By default, only one dot is shown. Icons between that dot and the arrow are controlled by the arrow, which matches Vanilla's main setup path."
    }

    private var backgroundSourceText: String {
        switch diagnostics.backgroundSource {
        case .nativeSpacing:
            return "Native menu bar spacing"
        case .snapshot:
            return "Live menu bar snapshot"
        case .fallbackMaterial:
            return "Fallback material"
        }
    }
}
