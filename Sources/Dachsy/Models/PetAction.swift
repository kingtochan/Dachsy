import Foundation

// MARK: - Pet Actions

enum PetAction: CaseIterable, Identifiable {
    case feed, play, clean, pet, nap

    var id: Self { self }

    func title(asleep: Bool) -> String {
        switch self {
        case .feed: return "Feed"
        case .play: return "Play"
        case .clean: return "Bath"
        case .pet: return "Pet"
        case .nap: return asleep ? "Wake" : "Nap"
        }
    }

    func symbol(asleep: Bool) -> String {
        switch self {
        case .feed: return "fork.knife"
        case .play: return "tennisball.fill"
        case .clean: return "bubbles.and.sparkles.fill"
        case .pet: return "heart.fill"
        case .nap: return asleep ? "sun.max.fill" : "moon.zzz.fill"
        }
    }

    /// ⌘-number shortcut, shared by the window buttons and the menu-bar menu.
    var shortcut: Character {
        switch self {
        case .feed: return "1"
        case .play: return "2"
        case .clean: return "3"
        case .pet: return "4"
        case .nap: return "5"
        }
    }
}

struct ActionAvailability {
    let isEnabled: Bool
    let reason: String?

    static let enabled = ActionAvailability(isEnabled: true, reason: nil)
    static func disabled(_ reason: String) -> ActionAvailability { .init(isEnabled: false, reason: reason) }
}

// MARK: - Focus Session

struct FocusSession: Equatable {
    let start: Date
    let duration: TimeInterval

    var end: Date { start.addingTimeInterval(duration) }

    func remainingSeconds(at now: Date = Date()) -> Int {
        max(0, Int(end.timeIntervalSince(now).rounded(.up)))
    }

    func progress(at now: Date = Date()) -> Double {
        guard duration > 0 else { return 1 }
        return min(1, max(0, now.timeIntervalSince(start) / duration))
    }
}

extension Int {
    /// Formats seconds as m:ss, or h:mm:ss for long sessions.
    var clockString: String {
        let h = self / 3600, m = (self % 3600) / 60, s = self % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%02d:%02d", m, s)
    }
}
