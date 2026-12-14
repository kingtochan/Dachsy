import AppKit

// MARK: - Native Audio Feedback

@MainActor
final class SoundManager {
    static let shared = SoundManager()
    private init() {}

    private var cache: [String: NSSound] = [:]

    func playFeed() { play("Tink") }
    func playPlay() { play("Bottle") }
    func playClean() { play("Glass") }
    func playPet() { play("Pop") }
    func playNap() { play("Blow") }
    func playFocusDone() { play("Hero") }

    private func play(_ name: String) {
        guard AppSettings.shared.soundEnabled else { return }
        if cache[name] == nil { cache[name] = NSSound(named: name) }
        // `NSSound(named:)` returns a shared instance that refuses to play while it is
        // already playing, so quick repeated clicks used to be silent. Play a copy instead.
        (cache[name]?.copy() as? NSSound)?.play()
    }
}
