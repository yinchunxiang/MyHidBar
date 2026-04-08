import AppKit

enum ScreenDetection {
    static func hasNotchScreen() -> Bool {
        NSScreen.screens.contains { screen in
            if #available(macOS 12.0, *) {
                let leftAreaIsVisible = !(screen.auxiliaryTopLeftArea?.isEmpty ?? true)
                let rightAreaIsVisible = !(screen.auxiliaryTopRightArea?.isEmpty ?? true)
                return leftAreaIsVisible || rightAreaIsVisible
            }
            return false
        }
    }
}
