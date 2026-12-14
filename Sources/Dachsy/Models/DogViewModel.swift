import AppKit
import Combine
import SwiftUI

// MARK: - Dog View Model

@MainActor
final class DogViewModel: ObservableObject {
    static let shared = DogViewModel()

    @Published private(set) var stats: DogStats
    @Published private(set) var scenario: DogScenario = .default
    @Published private(set) var speech: String?
    @Published private(set) var isAsleep: Bool
    @Published private(set) var sessionsCompleted: Int

    // Focus session
    @Published private(set) var focus: FocusSession?
    @Published private(set) var focusRemaining: Int = 0

    /// A short-lived animation scenario (eating, playing…) that overrides the mood.
    private var activeAction: DogScenario?
    private var actionReset: DispatchWorkItem?

    private var decayTimer: Timer?
    private var focusTimer: Timer?
    private var speechTimer: Timer?
    private var lastTick = Date()
    private var cancellables = Set<AnyCancellable>()

    private static let stateKey = "dachsy.state.v2"
    private static let tickInterval: TimeInterval = 30
    /// Gaps longer than this (Mac asleep, app suspended) are treated as time away.
    private static let awayThreshold: TimeInterval = 5 * 60

    private struct SavedState: Codable {
        var stats: DogStats
        var isAsleep: Bool
        var sessionsCompleted: Int
        var savedAt: Date
    }

    private init() {
        var greeting: String?
        if let data = UserDefaults.standard.data(forKey: Self.stateKey),
           let saved = try? JSONDecoder().decode(SavedState.self, from: data) {
            var restored = saved.stats
            let away = Date().timeIntervalSince(saved.savedAt)
            if away > Self.awayThreshold {
                restored.catchUp(minutes: away / 60)
                isAsleep = false
                greeting = away > 30 * 60 ? "You're back! I missed you! 🐾" : nil
            } else {
                isAsleep = saved.isAsleep
            }
            stats = restored
            sessionsCompleted = saved.sessionsCompleted
        } else {
            stats = DogStats()
            isAsleep = false
            sessionsCompleted = 0
            greeting = "Woof! Nice to meet you! 🐾"
        }

        refreshScenario(announce: false)
        startDecayTimer()
        observeForSaving()
        observeSystemSleep()
        if let greeting { speak(greeting) }
    }

    // MARK: - Availability

    func availability(of action: PetAction) -> ActionAvailability {
        let name = AppSettings.shared.displayName
        if focus != nil && action != .pet {
            return .disabled("\(name) is focusing with you")
        }
        switch action {
        case .feed, .clean:
            return isAsleep ? .disabled("\(name) is napping") : .enabled
        case .play:
            if isAsleep { return .disabled("\(name) is napping") }
            return stats.energy < DogStats.minEnergyToPlay ? .disabled("Too tired to play. Try a nap") : .enabled
        case .pet:
            return .enabled
        case .nap:
            if isAsleep && stats.energy < DogStats.minEnergyToWake {
                return .disabled("Too sleepy to wake up yet")
            }
            return .enabled
        }
    }

    func perform(_ action: PetAction) {
        guard availability(of: action).isEnabled else {
            if let reason = availability(of: action).reason { speak(reason) }
            return
        }
        switch action {
        case .feed: feed()
        case .play: play()
        case .clean: clean()
        case .pet: pet()
        case .nap: isAsleep ? wake() : nap()
        }
    }

    // MARK: - Interactions

    private func feed() {
        guard stats.hunger < 95 else {
            speak("*burp* I'm stuffed! 🫃")
            return
        }
        stats.feed()
        SoundManager.shared.playFeed()
        animate(.feeding, for: 2.0)
    }

    private func play() {
        stats.play()
        SoundManager.shared.playPlay()
        animate(.playing, for: 2.5)
    }

    private func clean() {
        guard stats.cleanliness < 95 else {
            speak("Already squeaky clean! ✨")
            return
        }
        stats.clean()
        SoundManager.shared.playClean()
        animate(.happy, for: 2.0, line: ["*splish splash* 🛁", "*shakes off water*", "So fresh! ✨", "Bubbles!! 🫧"].randomElement())
    }

    private func pet() {
        SoundManager.shared.playPet()
        if isAsleep {
            stats.pet(gentle: true)
            speak("*snuggles closer* Zzz… 💕")
        } else if focus != nil {
            stats.pet(gentle: true)
            speak(["You've got this! 💪", "*happy tail thump* Keep going!", "*nudges you back to work* 📚"].randomElement()!)
        } else {
            stats.pet()
            animate(.excited, for: 2.0)
        }
    }

    private func nap() {
        cancelAction()
        isAsleep = true
        SoundManager.shared.playNap()
        refreshScenario(announce: false)
        speak("Nap time… 💤")
    }

    private func wake() {
        isAsleep = false
        refreshScenario(announce: false)
        speak("*stretches* Good morning! ☀️")
    }

    private func animate(_ scenario: DogScenario, for duration: TimeInterval, line: String? = nil) {
        cancelAction()
        activeAction = scenario
        refreshScenario(announce: false)
        speak(line ?? scenario.randomLine)

        let reset = DispatchWorkItem { [weak self] in
            self?.activeAction = nil
            self?.refreshScenario(announce: false)
        }
        actionReset = reset
        DispatchQueue.main.asyncAfter(deadline: .now() + duration, execute: reset)
    }

    private func cancelAction() {
        actionReset?.cancel()
        actionReset = nil
        activeAction = nil
    }

    // MARK: - Chat

    func chat(_ message: String) {
        let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        switch ChatResponder.interpret(trimmed, asleep: isAsleep, scenario: scenario) {
        case .feed: perform(.feed)
        case .play: perform(.play)
        case .clean: perform(.clean)
        case .nap, .wake: perform(.nap)
        case let .reply(text, delta):
            stats.adjustHappiness(by: delta)
            speak(text)
        }
    }

    // MARK: - Scenario

    private func refreshScenario(announce: Bool = true) {
        let next: DogScenario
        if let activeAction {
            next = activeAction
        } else if let focus {
            next = focus.progress() >= 0.5 ? .focus : .studying
        } else if isAsleep {
            next = .sleeping
        } else {
            next = stats.moodScenario
        }
        guard next != scenario else { return }
        scenario = next
        // Say something when a new need appears on its own (e.g. getting hungry).
        if announce && next.isNeed { speak(next.randomLine) }
    }

    // MARK: - Time

    private func startDecayTimer() {
        let timer = Timer(timeInterval: Self.tickInterval, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        timer.tolerance = 5
        // `.common` keeps the timer firing while a menu is open or the window is dragged.
        RunLoop.main.add(timer, forMode: .common)
        decayTimer = timer
    }

    private func tick() {
        let now = Date()
        let elapsed = now.timeIntervalSince(lastTick)
        lastTick = now

        if elapsed > Self.awayThreshold {
            stats.catchUp(minutes: elapsed / 60)
            if isAsleep && stats.energy >= DogStats.minEnergyToWake { isAsleep = false }
        } else if focus == nil {
            // Stats are paused during focus sessions so Dachsy doesn't nag you.
            stats.tick(minutes: elapsed / 60, asleep: isAsleep)
        }

        if focus == nil && activeAction == nil {
            if !isAsleep && stats.energy <= DogStats.autoSleepEnergy {
                isAsleep = true
                speak("*yawns* Can't… keep… eyes open… 💤")
            } else if isAsleep && stats.energy >= 100 {
                // Sleep until fully rested. Waking at the threshold caused an endless
                // doze/wake loop where energy never recovered.
                isAsleep = false
                speak("*stretches* All rested! Let's play! ☀️")
            }
        }
        refreshScenario()
    }

    private func observeSystemSleep() {
        NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.didWakeNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                MainActor.assumeIsolated {
                    self?.tick()
                    self?.focusTick()
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Focus Sessions

    func startFocus(minutes: Int) {
        guard focus == nil else { return }
        cancelAction()
        isAsleep = false
        let session = FocusSession(start: Date(), duration: TimeInterval(max(1, minutes) * 60))
        focus = session
        focusRemaining = session.remainingSeconds()
        refreshScenario(announce: false)
        speak(DogScenario.studying.randomLine)

        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.focusTick() }
        }
        timer.tolerance = 0.1
        RunLoop.main.add(timer, forMode: .common)
        focusTimer = timer
    }

    func stopFocus() {
        guard focus != nil else { return }
        endFocusTimer()
        refreshScenario(announce: false)
        speak("Break time already? Okay! 🐾")
    }

    private func focusTick() {
        guard let focus else { return }
        // Remaining time is derived from the end date, so it stays accurate even if
        // the timer is throttled by App Nap or the Mac sleeps.
        focusRemaining = focus.remainingSeconds()
        if focusRemaining <= 0 {
            completeFocus()
        } else {
            refreshScenario(announce: false)
        }
    }

    private func completeFocus() {
        endFocusTimer()
        sessionsCompleted += 1
        stats.adjustHappiness(by: 15)
        SoundManager.shared.playFocusDone()
        animate(.excited, for: 3.0, line: "Session done! Great work! 🎉")
    }

    private func endFocusTimer() {
        focusTimer?.invalidate()
        focusTimer = nil
        focus = nil
        focusRemaining = 0
        lastTick = Date()
    }

    // MARK: - Speech

    func speak(_ text: String) {
        speechTimer?.invalidate()
        speech = text
        let duration = min(7, 3 + Double(text.count) / 15)
        let timer = Timer(timeInterval: duration, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.speech = nil }
        }
        RunLoop.main.add(timer, forMode: .common)
        speechTimer = timer
    }

    // MARK: - Persistence

    func resetPet() {
        if focus != nil { endFocusTimer() }
        cancelAction()
        stats = DogStats()
        isAsleep = false
        sessionsCompleted = 0
        refreshScenario(announce: false)
        speak("Woof! A fresh start! 🐾")
        save()
    }

    private func observeForSaving() {
        Publishers.CombineLatest3($stats, $isAsleep, $sessionsCompleted)
            .dropFirst()
            .debounce(for: .seconds(1), scheduler: RunLoop.main)
            .sink { [weak self] _ in MainActor.assumeIsolated { self?.save() } }
            .store(in: &cancellables)
    }

    func save() {
        let state = SavedState(stats: stats, isAsleep: isAsleep, sessionsCompleted: sessionsCompleted, savedAt: Date())
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: Self.stateKey)
        }
    }
}
