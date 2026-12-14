import Foundation

// MARK: - Built-in Chat (offline, keyword based)

enum ChatIntent: Equatable {
    case feed, play, clean, nap, wake
    case reply(text: String, happinessDelta: Double)
}

enum ChatResponder {
    private static let feedWords: Set<String> = ["feed", "eat", "food", "hungry", "treat", "treats", "snack", "bone", "meal", "dinner", "breakfast", "lunch"]
    private static let playWords: Set<String> = ["play", "fetch", "ball", "walk", "walkies", "game", "zoomies"]
    private static let cleanWords: Set<String> = ["bath", "wash", "clean", "shower", "groom"]
    private static let napWords: Set<String> = ["sleep", "nap", "bed", "bedtime", "goodnight"]
    private static let wakeWords: Set<String> = ["wake", "awake", "morning", "rise"]
    private static let negations: Set<String> = ["dont", "don't", "not", "no", "never", "stop", "cant", "can't", "won't", "wont"]

    private static let praise = ["good boy", "good girl", "good dog", "good pup", "best boy", "best girl", "love you", "love u", "cute", "sweet", "clever", "smart", "adorable", "pretty"]
    private static let scolding = ["bad dog", "bad boy", "bad girl", "shut up", "hate you", "go away", "stupid", "annoying"]
    private static let greetings: Set<String> = ["hi", "hello", "hey", "hiya", "yo", "howdy", "sup"]

    static func interpret(_ message: String, asleep: Bool, scenario: DogScenario) -> ChatIntent {
        // Normalise smart quotes (macOS inserts them automatically) and punctuation.
        let lower = message.lowercased().replacingOccurrences(of: "’", with: "'")
        let words = lower
            .components(separatedBy: CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "'")).inverted)
            .filter { !$0.isEmpty }
        let wordSet = Set(words)
        let padded = " " + words.joined(separator: " ") + " "
        func hasPhrase(_ list: [String]) -> Bool { list.contains { padded.contains(" \($0) ") } }

        // Commands, unless the message is negated ("don't feed him").
        if wordSet.isDisjoint(with: negations) {
            if asleep, !wordSet.isDisjoint(with: wakeWords) { return .wake }
            if !wordSet.isDisjoint(with: feedWords) { return .feed }
            if !wordSet.isDisjoint(with: playWords) { return .play }
            if !wordSet.isDisjoint(with: cleanWords) { return .clean }
            if !asleep, !wordSet.isDisjoint(with: napWords) { return .nap }
        }

        if asleep {
            return .reply(text: ["Zzz… *mumbles happily*", "*snores* …treats… 💤", "*twitches paws in a dream*"].randomElement()!, happinessDelta: 0)
        }

        if hasPhrase(praise) {
            return .reply(text: ["*happy wiggle* I love you! ❤️", "*tail wags furiously* Woof!", "Best human ever! 🐾",
                                 "*licks your hand* 🐶", "Arf! That makes me so happy! 💖"].randomElement()!, happinessDelta: 10)
        }
        if hasPhrase(scolding) {
            return .reply(text: ["*whimpers softly* 🥺", "*droopy ears* I'm sorry…", "*hides nose under paws* 😔",
                                 "*tail tucks* I'll be good…"].randomElement()!, happinessDelta: -10)
        }
        if !wordSet.isDisjoint(with: greetings) {
            return .reply(text: ["Woof! Hello! 🐾", "*excited tail wag* Hi!", "Bork bork! Glad you're here! 🐾",
                                 "Did someone say friend?! 🎉"].randomElement()!, happinessDelta: 3)
        }
        if lower.contains("?") {
            return .reply(text: ["*tilts head* Bork?", "*perks ears up* Woof?", "Aroo? *wags tail* 🐾",
                                 "*intense puppy stare*"].randomElement()!, happinessDelta: 1)
        }
        return .reply(text: scenario.randomLine, happinessDelta: 2)
    }
}
