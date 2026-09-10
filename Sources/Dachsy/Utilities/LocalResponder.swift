import Foundation

// MARK: - Built-in Local Chat Responder (Instant, No Network Required)

struct LocalResponder {
    static func respond(to message: String, scenario: DogScenario) -> (text: String, happinessDelta: Double) {
        let lower = message.lowercased()

        // Praise & Affection
        if lower.contains("good boy") || lower.contains("good dog") || lower.contains("love you") ||
           lower.contains("cute") || lower.contains("best boy") || lower.contains("sweet") ||
           lower.contains("pretty") || lower.contains("clever") {
            let praise = [
                "*happy wiggle* I love you! ❤️",
                "*tail wags furiously* Woof!",
                "Best human ever! 🐾",
                "*licks your hand happily* 🐶",
                "Arf! That makes me so happy! 💖"
            ]
            return (praise.randomElement() ?? "Woof! ❤️", 10)
        }

        // Reprimand
        if lower.contains("bad dog") || lower.contains("bad boy") || lower.contains("shut up") ||
           lower.contains("quiet") || lower.contains("hate") || lower.contains("no!") ||
           lower.contains("stop it") {
            let scold = [
                "*whimpers softly* 🥺",
                "*droopy ears* I'm sorry...",
                "*hides nose under paws* 😔",
                "Woof... *looks down sadly*",
                "*tail tucks* I'll be good..."
            ]
            return (scold.randomElement() ?? "*whimpers*", -10)
        }

        // Greetings
        if lower.contains("hello") || lower.contains("hi ") || lower == "hi" ||
           lower.contains("hey") || lower.contains("sup") || lower.contains("morning") {
            let greetings = [
                "Woof! Hello! 🐾",
                "*excited tail wag* Hi!",
                "Bork bork! Glad you're here! 🐾",
                "Woof! Did someone say friend?! 🎉"
            ]
            return (greetings.randomElement() ?? "Woof!", 3)
        }

        // Questions / Talk
        if lower.contains("?") {
            let questions = [
                "*tilts head curiously* Bork?",
                "*perks ears up* Woof?",
                "Aroo? *wags tail* 🐾",
                "*intense puppy stare* Bork bork?"
            ]
            return (questions.randomElement() ?? "Bork?", 1)
        }

        // Default scenario fallback
        let text = scenario.responses.randomElement() ?? "Woof! 🐾"
        return (text, 2)
    }
}
