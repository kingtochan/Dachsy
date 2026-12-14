import Foundation

// MARK: - User Preferences

@MainActor
final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    private enum Key {
        static let petName = "petName"
        static let alwaysOnTop = "alwaysOnTop"
        static let soundEnabled = "soundEnabled"
        static let allSpaces = "showOnAllSpaces"
        static let focusMinutes = "focusMinutes"
        static let legacyMute = "muteSounds"
        static let legacyAIKeys = ["aiEnabled", "aiProvider", "claudeApiKey", "ollamaModel"]
    }

    private let defaults = UserDefaults.standard

    @Published var petName: String { didSet { defaults.set(petName, forKey: Key.petName) } }
    @Published var alwaysOnTop: Bool { didSet { defaults.set(alwaysOnTop, forKey: Key.alwaysOnTop) } }
    @Published var soundEnabled: Bool { didSet { defaults.set(soundEnabled, forKey: Key.soundEnabled) } }
    @Published var showOnAllSpaces: Bool { didSet { defaults.set(showOnAllSpaces, forKey: Key.allSpaces) } }
    @Published var focusMinutes: Int { didSet { defaults.set(focusMinutes, forKey: Key.focusMinutes) } }

    /// The name to display, falling back to "Dachsy" when the field is blank.
    var displayName: String {
        let trimmed = petName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Dachsy" : String(trimmed.prefix(16))
    }

    private init() {
        // Migrate the old "mute" flag, and purge settings from the removed AI feature
        // (including an API key that used to be stored in plain text).
        let defaults = UserDefaults.standard
        if defaults.object(forKey: Key.soundEnabled) == nil, defaults.object(forKey: Key.legacyMute) != nil {
            defaults.set(!defaults.bool(forKey: Key.legacyMute), forKey: Key.soundEnabled)
        }
        defaults.removeObject(forKey: Key.legacyMute)
        Key.legacyAIKeys.forEach { defaults.removeObject(forKey: $0) }

        petName = defaults.string(forKey: Key.petName) ?? "Dachsy"
        alwaysOnTop = defaults.bool(forKey: Key.alwaysOnTop)
        soundEnabled = defaults.object(forKey: Key.soundEnabled) as? Bool ?? true
        showOnAllSpaces = defaults.bool(forKey: Key.allSpaces)
        let minutes = defaults.integer(forKey: Key.focusMinutes)
        focusMinutes = (1...120).contains(minutes) ? minutes : 25
    }
}
