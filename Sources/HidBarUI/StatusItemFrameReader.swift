import AppKit

@MainActor
enum StatusItemFrameReader {
    static func screenFrame(for item: NSStatusItem) -> CGRect? {
        guard let button = item.button, let window = button.window else {
            return nil
        }

        let frameInWindow = button.convert(button.bounds, to: nil)
        return window.convertToScreen(frameInWindow)
    }
}
