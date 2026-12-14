import AppKit
import Combine
import SwiftUI

// MARK: - Window Manager

@MainActor
final class WindowManager: NSObject, NSWindowDelegate {
    static let shared = WindowManager()

    private var window: NSWindow?
    private var settingsWindow: NSWindow?
    private var cancellables = Set<AnyCancellable>()
    private static let autosaveName = "DachsyMainWindow"

    private override init() {
        super.init()
        let settings = AppSettings.shared
        settings.$alwaysOnTop.combineLatest(settings.$showOnAllSpaces)
            .sink { [weak self] onTop, allSpaces in
                MainActor.assumeIsolated { self?.applyBehavior(onTop: onTop, allSpaces: allSpaces) }
            }
            .store(in: &cancellables)
    }

    var isWindowVisible: Bool { window?.isVisible ?? false }

    func showMainWindow() {
        let window = self.window ?? makeWindow()
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    func toggleMainWindow() {
        if let window, window.isVisible, NSApp.isActive {
            window.orderOut(nil)
        } else {
            showMainWindow()
        }
    }

    func showSettingsWindow() {
        let window = settingsWindow ?? {
            let window = NSWindow(contentViewController: NSHostingController(rootView: SettingsView()))
            window.title = "Dachsy Settings"
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            window.center()
            settingsWindow = window
            return window
        }()
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    private func makeWindow() -> NSWindow {
        let size = ContentView.size
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "Dachsy"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        window.isReleasedWhenClosed = false
        window.backgroundColor = Theme.shellNS
        window.appearance = NSAppearance(named: .darkAqua)
        window.standardWindowButton(.zoomButton)?.isHidden = true
        window.delegate = self

        let hosting = NSHostingView(rootView: ContentView())
        hosting.sizingOptions = []
        hosting.frame = NSRect(origin: .zero, size: size)
        window.contentView = hosting
        window.setContentSize(size)

        // Restore the last position; on first launch, start in the top-right corner.
        if !window.setFrameUsingName(Self.autosaveName), let screen = NSScreen.main {
            let frame = screen.visibleFrame
            window.setFrameTopLeftPoint(NSPoint(x: frame.maxX - size.width - 24, y: frame.maxY - 24))
        }
        window.setFrameAutosaveName(Self.autosaveName)

        self.window = window
        applyBehavior(onTop: AppSettings.shared.alwaysOnTop, allSpaces: AppSettings.shared.showOnAllSpaces)
        return window
    }

    private func applyBehavior(onTop: Bool, allSpaces: Bool) {
        guard let window else { return }
        window.level = onTop ? .floating : .normal
        window.collectionBehavior = allSpaces ? [.canJoinAllSpaces, .fullScreenAuxiliary] : [.managed]
    }

    // Closing hides the window; the pet keeps living in the menu bar.
    func windowShouldClose(_ sender: NSWindow) -> Bool {
        sender.orderOut(nil)
        return false
    }
}
