import AppKit

// MARK: - Dachsy Entry Point
//
// A plain AppKit lifecycle: the pet window is owned by `WindowManager`, so closing it
// hides Dachsy to the menu bar instead of destroying the pet, and no SwiftUI scene
// windows (such as Settings) pop open unexpectedly at launch.

MainActor.assumeIsolated {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.regular)
    withExtendedLifetime(delegate) { app.run() }
}
