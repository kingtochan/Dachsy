import Foundation

// MARK: - Dog Stats

/// All values run from 0 to 100, where 100 is always "good".
/// `hunger` is shown to the user as "Food": 100 means a full tummy.
struct DogStats: Codable, Equatable {
    var hunger: Double = 80
    var happiness: Double = 80
    var energy: Double = 80
    var cleanliness: Double = 80

    static let autoSleepEnergy: Double = 10
    static let minEnergyToPlay: Double = 15
    static let minEnergyToWake: Double = 20
    static let lowThreshold: Double = 25

    /// The resting mood shown when nothing else is going on.
    var moodScenario: DogScenario {
        if energy <= Self.lowThreshold { return .tired }
        if hunger <= 20 { return .hungry }
        if cleanliness <= 20 { return .dirty }
        if happiness <= Self.lowThreshold { return .sad }
        if happiness >= 90 { return .excited }
        if happiness >= 65 { return .happy }
        return .default
    }

    // MARK: Time

    /// Live decay, in per-minute rates. Tuned so a desktop companion needs
    /// attention roughly every hour rather than every few minutes.
    mutating func tick(minutes m: Double, asleep: Bool) {
        if asleep {
            energy += 6 * m
            hunger -= 0.5 * m
            cleanliness -= 0.2 * m
        } else {
            hunger -= 1.2 * m
            happiness -= 0.8 * m
            energy -= 0.6 * m
            cleanliness -= 0.5 * m
        }
        clamp()
    }

    /// Gentle catch-up for time spent while the app was closed or the Mac was asleep.
    /// Dachsy rests while you're away, and stats never fall below 15 from absence alone.
    mutating func catchUp(minutes: Double) {
        let m = min(max(0, minutes), 8 * 60)
        func decay(_ value: inout Double, rate: Double) {
            guard value > 15 else { return }
            value = max(15, value - rate * m)
        }
        decay(&hunger, rate: 0.25)
        decay(&happiness, rate: 0.15)
        decay(&cleanliness, rate: 0.1)
        energy += m
        clamp()
    }

    // MARK: Interactions

    mutating func feed() {
        hunger += 35
        happiness += 5
        clamp()
    }

    mutating func play() {
        happiness += 25
        energy -= 15
        hunger -= 6
        cleanliness -= 6
        clamp()
    }

    mutating func clean() {
        cleanliness += 50
        happiness += 5
        clamp()
    }

    mutating func pet(gentle: Bool = false) {
        happiness += gentle ? 5 : 12
        clamp()
    }

    mutating func adjustHappiness(by delta: Double) {
        happiness += delta
        clamp()
    }

    private mutating func clamp() {
        hunger = hunger.clamped()
        happiness = happiness.clamped()
        energy = energy.clamped()
        cleanliness = cleanliness.clamped()
    }
}

private extension Double {
    func clamped() -> Double { Swift.min(100, Swift.max(0, self)) }
}
