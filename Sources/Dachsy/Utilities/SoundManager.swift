import AppKit

// MARK: - Native Audio Feedback

final class SoundManager {
    static let shared = SoundManager()
    private init() {}

    private var isMuted: Bool {
        UserDefaults.standard.bool(forKey: "muteSounds")
    }

    func playPet() {
        playSound(named: "Pop")
    }

    func playFeed() {
        playSound(named: "Tink")
    }

    func playPlay() {
        playSound(named: "Bottle")
    }

    func playPomodoroFinish() {
        playSound(named: "Hero")
    }

    private func playSound(named name: String) {
        guard !isMuted else { return }
        NSSound(named: name)?.play()
    }
}
