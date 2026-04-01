import AppKit

// MARK: - SearchPanel

/// Borderless, floating NSPanel that hosts the SwiftUI search bar.
/// Non-activating so it doesn't steal focus from the frontmost app when dismissed.
final class SearchPanel: NSPanel {

    init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        level = .floating
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        isMovableByWindowBackground = false
        hidesOnDeactivate = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        // Frosted glass background
        let visualEffect = NSVisualEffectView(frame: contentRect)
        visualEffect.material = .popover
        visualEffect.state = .active
        visualEffect.wantsLayer = true
        visualEffect.layer?.cornerRadius = 16
        visualEffect.layer?.masksToBounds = true
        contentView = visualEffect
    }

    // Allow the panel to become key so the text field can receive input.
    override var canBecomeKey: Bool { true }

    // Dismiss on Escape.
    override func cancelOperation(_ sender: Any?) {
        dismiss()
    }

    func dismiss() {
        orderOut(nil)
    }

    func showCentered() {
        guard let screen = NSScreen.main else { return }
        let screenFrame = screen.visibleFrame
        let x = screenFrame.midX - frame.width / 2
        let y = screenFrame.midY + screenFrame.height * 0.15  // slightly above center
        setFrameOrigin(NSPoint(x: x, y: y))
        makeKeyAndOrderFront(nil)
    }
}
