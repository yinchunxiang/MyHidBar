import CoreGraphics
import Foundation

struct ValidationFailure: Error, LocalizedError {
    let message: String

    var errorDescription: String? {
        message
    }
}

func validateOverlayLayout() throws {
    let simpleFrames = MenuBarDividerFrames(
        removedDivider: nil,
        hiddenDivider: CGRect(x: 100, y: 1000, width: 18, height: 24),
        toggle: CGRect(x: 180, y: 1000, width: 18, height: 24)
    )

    let simpleDescriptors = OverlayLayout.makeDescriptors(
        frames: simpleFrames,
        removedSectionEnabled: false,
        hiddenSectionCollapsed: true,
        configurationModeEnabled: false
    )

    guard simpleDescriptors.count == 1 else {
        throw ValidationFailure(message: "Expected one hidden descriptor when removed section is disabled.")
    }

    guard simpleDescriptors[0].kind == .hidden, simpleDescriptors[0].isVisible else {
        throw ValidationFailure(message: "Expected hidden region to be visible in collapsed mode.")
    }

    let advancedFrames = MenuBarDividerFrames(
        removedDivider: CGRect(x: 50, y: 1000, width: 18, height: 24),
        hiddenDivider: CGRect(x: 110, y: 1000, width: 18, height: 24),
        toggle: CGRect(x: 180, y: 1000, width: 18, height: 24)
    )

    let advancedDescriptors = OverlayLayout.makeDescriptors(
        frames: advancedFrames,
        removedSectionEnabled: true,
        hiddenSectionCollapsed: true,
        configurationModeEnabled: true
    )

    guard advancedDescriptors.count == 2 else {
        throw ValidationFailure(message: "Expected two descriptors when both regions are enabled.")
    }

    guard advancedDescriptors.allSatisfy({ !$0.isVisible }) else {
        throw ValidationFailure(message: "Expected configuration mode to reveal both hidden regions.")
    }
}

@main
struct ValidationMain {
    static func main() {
        do {
            try validateOverlayLayout()
            print("Validation passed: overlay layout calculations are working.")
        } catch {
            fputs("Validation failed: \(error.localizedDescription)\n", stderr)
            exit(1)
        }
    }
}
