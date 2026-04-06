import AppKit
import SwiftUI

final class OverlayWindow: NSWindow {

    init(screen: NSScreen, isPrimary: Bool, content: some View) {
        super.init(
            contentRect: screen.frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )

        self.setFrame(screen.frame, display: true)
        self.level = NSWindow.Level(rawValue: Int(CGShieldingWindowLevel()) + 1)
        self.isOpaque = false
        self.backgroundColor = .clear
        self.hasShadow = false
        self.ignoresMouseEvents = !isPrimary
        self.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        self.isReleasedWhenClosed = false

        if isPrimary {
            self.contentView = NSHostingView(rootView: content)
            self.makeKeyAndOrderFront(nil)
        } else {
            self.contentView = NSHostingView(rootView: content)
            self.orderFront(nil)
        }
    }

    override func cancelOperation(_ sender: Any?) {
        // Intentionally empty — prevent Escape from closing
    }

    override func performClose(_ sender: Any?) {
        // Intentionally empty — prevent Cmd+W from closing
    }
}
