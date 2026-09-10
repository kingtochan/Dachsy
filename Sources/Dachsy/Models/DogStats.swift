import Foundation

// MARK: - Dog Stats

struct DogStats {
    var hunger: Double = 80       // 0-100, decreases over time
    var happiness: Double = 80    // 0-100, decreases over time
    var energy: Double = 80       // 0-100, play costs energy, sleep restores
    var cleanliness: Double = 80  // 0-100, decreases slowly

    var currentScenario: DogScenario {
        if energy <= 10 { return .sleeping }
        if energy <= 25 { return .tired }
        if hunger <= 20 { return .hungry }
        if cleanliness <= 20 { return .dirty }
        if happiness >= 88 { return .excited }
        if happiness >= 65 { return .happy }
        if happiness <= 25 { return .sad }
        return .default
    }

    mutating func applyDecay(isSleeping: Bool) {
        if isSleeping {
            energy = min(100, energy + 8)
            happiness = max(0, happiness - 1)
        } else {
            hunger = max(0, hunger - 4)
            happiness = max(0, happiness - 2)
            energy = max(0, energy - 2)
            cleanliness = max(0, cleanliness - 1.5)
        }
    }

    mutating func feed() {
        hunger = min(100, hunger + 35)
        happiness = min(100, happiness + 8)
    }

    mutating func play() {
        happiness = min(100, happiness + 28)
        energy = max(0, energy - 22)
        hunger = max(0, hunger - 8)
        cleanliness = max(0, cleanliness - 5)
    }

    mutating func clean() {
        cleanliness = min(100, cleanliness + 45)
        happiness = min(100, happiness + 12)
    }

    mutating func pet() {
        happiness = min(100, happiness + 18)
    }

    mutating func resetForFocus() {
        hunger = 100
        happiness = 100
        energy = 100
        cleanliness = 100
    }
}
