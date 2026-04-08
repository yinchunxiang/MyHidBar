import Foundation
import ServiceManagement

public enum LaunchAtLoginError: LocalizedError {
    case unsupportedPlatform
    case serviceUnavailable
    case underlying(Error)

    public var errorDescription: String? {
        switch self {
        case .unsupportedPlatform:
            return "Launch at login requires macOS 13 or newer."
        case .serviceUnavailable:
            return "Launch at login is only available after the app is bundled and launched from an app bundle."
        case .underlying(let error):
            return error.localizedDescription
        }
    }
}

@MainActor
public final class LaunchAtLoginManager {
    public init() {}

    public var isSupported: Bool {
        if #available(macOS 13, *) {
            return true
        }
        return false
    }

    public var isEnabled: Bool {
        guard #available(macOS 13, *) else {
            return false
        }

        return SMAppService.mainApp.status == .enabled
    }

    public func setEnabled(_ enabled: Bool) throws {
        guard #available(macOS 13, *) else {
            throw LaunchAtLoginError.unsupportedPlatform
        }

        guard Bundle.main.bundleIdentifier != nil else {
            throw LaunchAtLoginError.serviceUnavailable
        }

        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            throw LaunchAtLoginError.underlying(error)
        }
    }
}
