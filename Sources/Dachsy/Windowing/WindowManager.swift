import AppKit

// MARK: - Window Manager

final class WindowManager {
    static let shared = WindowManager()
    private init() {}

    func configure(window: NSWindow) {
        // Dark gradient blend matching SwiftUI background
        window.backgroundColor = NSColor(calibratedRed: 0.13, green: 0.10, blue: 0.22, alpha: 1.0)
        window.titlebarAppearsTransparent = true
        window.title = "Dachsy"
        window.isMovableByWindowBackground = true

        // Standard traffic-light buttons
        window.standardWindowButton(.closeButton)?.isHidden = false
        window.standardWindowButton(.miniaturizeButton)?.isHidden = false
        window.standardWindowButton(.zoomButton)?.isHidden = false

        // Position top-right on first launch
        if let screen = NSScreen.main {
            let x = screen.visibleFrame.maxX - 300
            let y = screen.visibleFrame.maxY - 450
            window.setFrameOrigin(NSPoint(x: x, y: y))
        }

        applyWindowLevel(window: window)
    }

    func applyWindowLevel(window: NSWindow? = NSApplication.shared.windows.first) {
        guard let window = window else { return }
        let alwaysOnTop = UserDefaults.standard.bool(forKey: "alwaysOnTop")
        window.level = alwaysOnTop ? .floating : .normal
    }

    func bringToFront() {
        NSApplication.shared.activate(ignoringOtherApps: true)
        if let window = NSApplication.shared.windows.first {
            window.makeKeyAndOrderFront(nil)
        }
    }
}
