import AppKit
import Carbon.HIToolbox
import HidBarCore
import SwiftUI

@MainActor
final class ShortcutRecorderButton: NSButton {
    var shortcut: GlobalShortcut? {
        didSet { updateTitle() }
    }

    var isRecording = false {
        didSet { updateTitle() }
    }

    var onShortcutChange: ((GlobalShortcut?) -> Void)?

    override var acceptsFirstResponder: Bool {
        true
    }

    override func keyDown(with event: NSEvent) {
        guard isRecording else {
            super.keyDown(with: event)
            return
        }

        switch Int(event.keyCode) {
        case kVK_Escape:
            isRecording = false
            window?.makeFirstResponder(nil)
        case kVK_Delete, kVK_ForwardDelete:
            shortcut = nil
            onShortcutChange?(nil)
            isRecording = false
            window?.makeFirstResponder(nil)
        default:
            guard let shortcut = GlobalShortcut.from(event: event) else {
                NSSound.beep()
                return
            }

            self.shortcut = shortcut
            onShortcutChange?(shortcut)
            isRecording = false
            window?.makeFirstResponder(nil)
        }
    }

    override func resignFirstResponder() -> Bool {
        isRecording = false
        return super.resignFirstResponder()
    }

    @objc
    func beginRecording() {
        isRecording = true
        window?.makeFirstResponder(self)
    }

    private func updateTitle() {
        if isRecording {
            title = "Type Shortcut"
        } else if let shortcut {
            title = shortcut.displayString()
        } else {
            title = "Record Shortcut"
        }
    }
}

struct ShortcutRecorderField: NSViewRepresentable {
    @Binding private var shortcut: GlobalShortcut?

    init(shortcut: Binding<GlobalShortcut?>) {
        _shortcut = shortcut
    }

    func makeNSView(context: Context) -> ShortcutRecorderButton {
        let button = ShortcutRecorderButton(title: "", target: nil, action: nil)
        button.bezelStyle = .rounded
        button.shortcut = shortcut
        button.target = context.coordinator
        button.action = #selector(Coordinator.beginRecording(_:))
        button.onShortcutChange = { newShortcut in
            context.coordinator.parent.shortcut = newShortcut
        }
        return button
    }

    func updateNSView(_ nsView: ShortcutRecorderButton, context: Context) {
        if !nsView.isRecording {
            nsView.shortcut = shortcut
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    @MainActor
    final class Coordinator: NSObject {
        fileprivate var parent: ShortcutRecorderField

        fileprivate init(parent: ShortcutRecorderField) {
            self.parent = parent
        }

        @objc
        fileprivate func beginRecording(_ sender: ShortcutRecorderButton) {
            sender.beginRecording()
        }
    }
}
