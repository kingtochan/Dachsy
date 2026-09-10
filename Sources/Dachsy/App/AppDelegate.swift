import AppKit

extension Notification.Name {
    static let alwaysOnTopChanged = Notification.Name("alwaysOnTopChanged")
}

// MARK: - App Delegate

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if let window = NSApplication.shared.windows.first {
                WindowManager.shared.configure(window: window)
            }
            StatusItemManager.shared.setupStatusItem()
        }

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applyWindowLevel),
            name: .alwaysOnTopChanged,
            object: nil
        )
    }

    @objc private func applyWindowLevel() {
        WindowManager.shared.applyWindowLevel()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}
