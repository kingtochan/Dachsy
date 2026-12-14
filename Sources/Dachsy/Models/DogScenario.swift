import AppKit

// MARK: - Dog Scenarios

enum DogScenario: String, CaseIterable {
    case `default`
    case dirty
    case excited
    case feeding
    case focus
    case happy
    case hungry
    case playing
    case sad
    case sleeping
    case studying
    case tired

    /// Short status shown on the pet's screen.
    var title: String {
        switch self {
        case .default: return "Chilling"
        case .dirty: return "Muddy"
        case .excited: return "Ecstatic"
        case .feeding: return "Eating"
        case .focus: return "Deep focus"
        case .happy: return "Happy"
        case .hungry: return "Hungry"
        case .playing: return "Playing"
        case .sad: return "Lonely"
        case .sleeping: return "Napping"
        case .studying: return "Studying"
        case .tired: return "Sleepy"
        }
    }

    /// Moods that mean Dachsy needs something, used to prompt the user once.
    var isNeed: Bool {
        switch self {
        case .hungry, .dirty, .sad, .tired: return true
        default: return false
        }
    }

    var responses: [String] {
        switch self {
        case .default:
            return ["*wags tail*", "Woof!", "I'm here! 🐾", "*looks around curiously*", "Bork?"]
        case .dirty:
            return ["I need a bath! 🛁", "*smells funny*", "Woof… I'm all muddy!", "Clean me please! 🥺"]
        case .excited:
            return ["WOOF WOOF! 🎉", "This is the BEST day ever!", "*zooms around the room*", "YAY YAY YAY! 🐾"]
        case .feeding:
            return ["NOM NOM NOM! 😋", "*chews happily*", "Delicious!! More?", "FOOD IS LIFE! 🍖"]
        case .focus:
            return ["*intense focus* 🔥", "Almost there…", "In the zone! 💪", "Don't disturb… focusing! 🎯"]
        case .happy:
            return ["*happy wiggle* 😊", "Life is sooo good!", "I love you! 🐾", "Woof woof! ❤️"]
        case .hungry:
            return ["My tummy is empty… 🥺", "*puppy eyes* Food?", "FOOD? Please?! 🍖", "Hungry… so hungry…"]
        case .playing:
            return ["This is SO fun! 🎾", "*chases tail excitedly*", "Let's play more!!", "FETCH FETCH FETCH! 🎾"]
        case .sad:
            return ["*whimpers softly* 😢", "Pay attention to me…", "I miss you so much…", "*droopy ears* 😔"]
        case .sleeping:
            return ["Zzz… 💤", "*snores softly*", "Not now… sleepy…", "Zzzzzzz 💤"]
        case .studying:
            return ["*hits the books* 📚", "Woof… studying hard!", "*concentrates intently* 🎯", "So much to learn… 📖"]
        case .tired:
            return ["*big yawn* 😴", "So… sleepy…", "Need a nap soon…", "*droopy eyes*"]
        }
    }

    var randomLine: String { responses.randomElement() ?? "Woof! 🐾" }
}

// MARK: - Scenario Image Loading

@MainActor
enum DogSprites {
    private static var cache: [DogScenario: NSImage] = [:]

    static func image(for scenario: DogScenario) -> NSImage {
        if let cached = cache[scenario] { return cached }
        let image = load(scenario) ?? NSImage(systemSymbolName: "pawprint.fill", accessibilityDescription: nil) ?? NSImage()
        cache[scenario] = image
        return image
    }

    /// Looks in the app bundle first, then in SwiftPM's resource bundle for `swift run`.
    /// `Bundle.module` is avoided on purpose: it calls `fatalError` when its bundle is
    /// missing, which is the case inside the hand-packaged `Dachsy.app`.
    private static func load(_ scenario: DogScenario) -> NSImage? {
        var bundles = [Bundle.main]
        let exeDir = Bundle.main.executableURL?.deletingLastPathComponent()
        for base in [Bundle.main.resourceURL, Bundle.main.bundleURL, exeDir].compactMap({ $0 }) {
            if let spm = Bundle(url: base.appendingPathComponent("Dachsy_Dachsy.bundle")) {
                bundles.append(spm)
            }
        }
        for bundle in bundles {
            for subdirectory in ["sausage_dog_scenarios", nil] as [String?] {
                if let url = bundle.url(forResource: scenario.rawValue, withExtension: "png", subdirectory: subdirectory),
                   let image = NSImage(contentsOf: url) {
                    return image
                }
            }
        }
        return nil
    }
}
