import AppKit

// MARK: - Menu Bar Status Item Manager

final class StatusItemManager {
    static let shared = StatusItemManager()
    private var statusItem: NSStatusItem?

    private init() {}

    func setupStatusItem() {
        guard statusItem == nil else { return }

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = item.button {
            button.title = "🐾"
            button.toolTip = "Dachsy Desktop Pet"
        }

        let menu = NSMenu()
        menu.autoenablesItems = false

        // Title / Status
        let titleItem = NSMenuItem(title: "Dachsy 🐾", action: nil, keyEquivalent: "")
        titleItem.isEnabled = false
        menu.addItem(titleItem)

        menu.addItem(NSMenuItem.separator())

        // Quick Actions
        let feedItem = NSMenuItem(title: "🍖 Feed Dachsy", action: #selector(feedAction), keyEquivalent: "f")
        feedItem.target = self
        menu.addItem(feedItem)

        let playItem = NSMenuItem(title: "🎾 Play with Dachsy", action: #selector(playAction), keyEquivalent: "p")
        playItem.target = self
        menu.addItem(playItem)

        let cleanItem = NSMenuItem(title: "🛁 Clean Dachsy", action: #selector(cleanAction), keyEquivalent: "c")
        cleanItem.target = self
        menu.addItem(cleanItem)

        let petItem = NSMenuItem(title: "❤️ Pet Dachsy", action: #selector(petAction), keyEquivalent: "t")
        petItem.target = self
        menu.addItem(petItem)

        menu.addItem(NSMenuItem.separator())

        // Window & Level
        let showWindowItem = NSMenuItem(title: "🪟 Show Dachsy Window", action: #selector(showWindowAction), keyEquivalent: "w")
        showWindowItem.target = self
        menu.addItem(showWindowItem)

        let alwaysOnTopItem = NSMenuItem(title: "📌 Always on Top", action: #selector(toggleAlwaysOnTopAction), keyEquivalent: "")
        alwaysOnTopItem.target = self
        alwaysOnTopItem.state = UserDefaults.standard.bool(forKey: "alwaysOnTop") ? .on : .off
        menu.addItem(alwaysOnTopItem)

        menu.addItem(NSMenuItem.separator())

        // Quit
        let quitItem = NSMenuItem(title: "Quit Dachsy", action: #selector(quitAction), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        item.menu = menu
        self.statusItem = item
    }

    // MARK: - Actions

    @objc private func feedAction() {
        Task { @MainActor in
            DogViewModel.shared.feed()
        }
    }

    @objc private func playAction() {
        Task { @MainActor in
            DogViewModel.shared.play()
        }
    }

    @objc private func cleanAction() {
        Task { @MainActor in
            DogViewModel.shared.clean()
        }
    }

    @objc private func petAction() {
        Task { @MainActor in
            DogViewModel.shared.pet()
        }
    }

    @objc private func showWindowAction() {
        WindowManager.shared.bringToFront()
    }

    @objc private func toggleAlwaysOnTopAction(_ sender: NSMenuItem) {
        let current = UserDefaults.standard.bool(forKey: "alwaysOnTop")
        let newValue = !current
        UserDefaults.standard.set(newValue, forKey: "alwaysOnTop")
        sender.state = newValue ? .on : .off
        Task { @MainActor in
            DogViewModel.shared.alwaysOnTop = newValue
            DogViewModel.shared.saveSettings()
        }
    }

    @objc private func quitAction() {
        NSApplication.shared.terminate(nil)
    }
}
