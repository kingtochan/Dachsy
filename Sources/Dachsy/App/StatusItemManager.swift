import AppKit
import Combine

// MARK: - Menu Bar Status Item

@MainActor
final class StatusItemManager: NSObject, NSMenuDelegate {
    static let shared = StatusItemManager()

    private var statusItem: NSStatusItem?
    private var cancellables = Set<AnyCancellable>()
    private let viewModel = DogViewModel.shared
    private let settings = AppSettings.shared

    private override init() { super.init() }

    func setup() {
        guard statusItem == nil else { return }

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = item.button {
            button.image = NSImage(systemSymbolName: "pawprint.fill", accessibilityDescription: "Dachsy")
            button.imagePosition = .imageLeading
            button.font = .monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
        }
        let menu = NSMenu()
        menu.autoenablesItems = false
        menu.delegate = self
        item.menu = menu
        statusItem = item

        // Show the focus countdown and a needs indicator right in the menu bar.
        viewModel.$focusRemaining
            .combineLatest(viewModel.$focus, viewModel.$scenario)
            .sink { [weak self] remaining, focus, scenario in
                MainActor.assumeIsolated {
                    self?.updateButton(remaining: remaining, focusing: focus != nil, scenario: scenario)
                }
            }
            .store(in: &cancellables)
    }

    private func updateButton(remaining: Int, focusing: Bool, scenario: DogScenario) {
        guard let button = statusItem?.button else { return }
        if focusing {
            button.title = " " + remaining.clockString
        } else if scenario.isNeed {
            button.title = " !"
        } else {
            button.title = ""
        }
        button.toolTip = "\(settings.displayName): \(scenario.title)"
    }

    // MARK: Menu (rebuilt every time it opens, so it always reflects the current state)

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let name = settings.displayName
        let stats = viewModel.stats

        menu.addItem(disabledItem("\(name): \(viewModel.scenario.title)"))
        menu.addItem(disabledItem(String(format: "Food %d · Joy %d · Energy %d · Clean %d",
                                         Int(stats.hunger), Int(stats.happiness), Int(stats.energy), Int(stats.cleanliness))))
        menu.addItem(.separator())

        for action in PetAction.allCases {
            let availability = viewModel.availability(of: action)
            let item = ClosureMenuItem(title: action.title(asleep: viewModel.isAsleep),
                                       key: String(action.shortcut)) { [weak self] in
                self?.viewModel.perform(action)
            }
            item.image = NSImage(systemSymbolName: action.symbol(asleep: viewModel.isAsleep), accessibilityDescription: nil)
            item.isEnabled = availability.isEnabled
            item.toolTip = availability.reason
            menu.addItem(item)
        }
        menu.addItem(.separator())

        if viewModel.focus != nil {
            let stop = ClosureMenuItem(title: "Stop Focus (\(viewModel.focusRemaining.clockString) left)") { [weak self] in
                self?.viewModel.stopFocus()
            }
            stop.image = NSImage(systemSymbolName: "stop.fill", accessibilityDescription: nil)
            menu.addItem(stop)
        } else {
            let minutes = settings.focusMinutes
            let start = ClosureMenuItem(title: "Start \(minutes)-Minute Focus") { [weak self] in
                self?.viewModel.startFocus(minutes: minutes)
            }
            start.image = NSImage(systemSymbolName: "timer", accessibilityDescription: nil)
            menu.addItem(start)
        }
        menu.addItem(.separator())

        let showTitle = WindowManager.shared.isWindowVisible ? "Bring \(name) to Front" : "Show \(name)"
        menu.addItem(ClosureMenuItem(title: showTitle, key: "w") { WindowManager.shared.showMainWindow() })

        let onTop = ClosureMenuItem(title: "Always on Top") { [weak self] in
            self?.settings.alwaysOnTop.toggle()
        }
        onTop.state = settings.alwaysOnTop ? .on : .off
        menu.addItem(onTop)

        let sound = ClosureMenuItem(title: "Sound Effects") { [weak self] in
            self?.settings.soundEnabled.toggle()
        }
        sound.state = settings.soundEnabled ? .on : .off
        menu.addItem(sound)

        menu.addItem(.separator())
        menu.addItem(ClosureMenuItem(title: "Quit \(name)", key: "q") { NSApp.terminate(nil) })
    }

    private func disabledItem(_ title: String) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        item.isEnabled = false
        return item
    }
}

// MARK: - Closure-based menu item

private final class ClosureMenuItem: NSMenuItem {
    private let handler: () -> Void

    init(title: String, key: String = "", handler: @escaping () -> Void) {
        self.handler = handler
        super.init(title: title, action: #selector(fire), keyEquivalent: key)
        target = self
    }

    @available(*, unavailable)
    required init(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func fire() { handler() }
}
