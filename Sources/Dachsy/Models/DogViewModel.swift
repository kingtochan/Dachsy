import Foundation
import AppKit
import SwiftUI

// MARK: - Dog View Model

@MainActor
final class DogViewModel: ObservableObject {
    static let shared = DogViewModel()

    @Published var stats = DogStats()
    @Published var currentScenario: DogScenario = .default
    @Published var speechText: String? = nil
    @Published var isInteracting = false
    @Published var isLoadingAI = false

    // Settings
    @Published var alwaysOnTop: Bool = UserDefaults.standard.bool(forKey: "alwaysOnTop")
    @Published var muteSounds: Bool = UserDefaults.standard.bool(forKey: "muteSounds")
    @Published var aiConfig: AIConfig

    // Pomodoro Focus Session
    @Published var pomodoroTimeRemaining: Int? = nil
    @Published var isPomodoroRunning: Bool = false
    @Published var isWorkLocked: Bool = false

    private var decayTimer: Timer?
    private var speechTimer: Timer?
    private var pomodoroTimer: Timer?
    private var pomodoroTotalSeconds: Int = 0
    private var isForcedSleeping = false

    init() {
        let providerString = UserDefaults.standard.string(forKey: "aiProvider") ?? AIProvider.claude.rawValue
        let provider = AIProvider(rawValue: providerString) ?? .claude
        let key = UserDefaults.standard.string(forKey: "claudeApiKey") ?? ""
        let model = UserDefaults.standard.string(forKey: "ollamaModel") ?? "llama3.2:1b"
        let aiEnabled = UserDefaults.standard.object(forKey: "aiEnabled") as? Bool ?? (!key.isEmpty)

        self.aiConfig = AIConfig(
            enabled: aiEnabled,
            provider: provider,
            claudeApiKey: key,
            ollamaModel: model
        )

        updateScenario()
        startDecayTimer()
    }

    deinit {
        decayTimer?.invalidate()
        speechTimer?.invalidate()
        pomodoroTimer?.invalidate()
    }

    // MARK: - Stat Decay & Scenario

    private func startDecayTimer() {
        decayTimer = Timer.scheduledTimer(withTimeInterval: 20, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.decayStats()
            }
        }
    }

    private func decayStats() {
        guard !isPomodoroRunning else { return }

        let isSleeping = (currentScenario == .sleeping)
        stats.applyDecay(isSleeping: isSleeping)

        if isSleeping && stats.energy >= 100 {
            isForcedSleeping = false
        }

        if !isInteracting {
            updateScenario()
        }
    }

    func updateScenario() {
        if isForcedSleeping {
            currentScenario = .sleeping
        } else if isPomodoroRunning {
            return
        } else {
            currentScenario = stats.currentScenario
        }
    }

    // MARK: - Core Pet Interactions

    func feed() {
        isForcedSleeping = false
        guard !isInteracting else { return }
        guard stats.energy > 15 else {
            speak(text: "Zzz... later... 💤")
            return
        }
        stats.feed()
        SoundManager.shared.playFeed()
        performInteraction(scenario: .feeding, duration: 2.0)
    }

    func play() {
        isForcedSleeping = false
        guard !isInteracting else { return }
        guard stats.energy > 15 else {
            speak(text: "Too tired... need sleep 😴")
            return
        }
        stats.play()
        SoundManager.shared.playPlay()
        performInteraction(scenario: .playing, duration: 2.5)
    }

    func clean() {
        isForcedSleeping = false
        guard !isInteracting else { return }
        stats.clean()
        SoundManager.shared.playFeed()
        performInteraction(scenario: .happy, duration: 2.0)
    }

    func pet() {
        isForcedSleeping = false
        guard !isInteracting else { return }
        guard stats.energy > 15 else {
            speak(text: "Zzz... 💤")
            return
        }
        stats.pet()
        SoundManager.shared.playPet()
        performInteraction(scenario: .excited, duration: 2.0)
    }

    private func performInteraction(scenario: DogScenario, duration: Double) {
        isInteracting = true
        currentScenario = scenario
        speak(text: scenario.responses.randomElement() ?? "Woof! 🐾")

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
            self?.isInteracting = false
            self?.updateScenario()
        }
    }

    // MARK: - Pomodoro

    func startPomodoro(totalSeconds: Int) {
        guard !isPomodoroRunning else { return }
        isForcedSleeping = false
        pomodoroTotalSeconds = totalSeconds
        pomodoroTimeRemaining = totalSeconds
        isPomodoroRunning = true
        isWorkLocked = true
        stats.resetForFocus()
        currentScenario = .studying
        speak(text: DogScenario.studying.responses.randomElement() ?? "*hits the books* 📚")

        pomodoroTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tickPomodoro()
            }
        }
    }

    private func tickPomodoro() {
        guard let remaining = pomodoroTimeRemaining else { return }

        if remaining <= 0 {
            finishPomodoro()
            return
        }

        let next = remaining - 1
        pomodoroTimeRemaining = next

        if next == pomodoroTotalSeconds / 2 {
            currentScenario = .focus
        }
    }

    private func finishPomodoro() {
        pomodoroTimer?.invalidate()
        pomodoroTimer = nil
        isPomodoroRunning = false
        isWorkLocked = false
        pomodoroTimeRemaining = nil
        SoundManager.shared.playPomodoroFinish()
        performInteraction(scenario: .excited, duration: 3.0)
    }

    // MARK: - Chat Processing

    private func detectAndApplyChatAction(from message: String) -> DogScenario? {
        let lower = message.lowercased()
        guard !lower.contains("don't") && !lower.contains("do not") else { return nil }

        let feedKeywords = ["feed", "eat", "food", "hungry", "treat", "snack", "bone", "meal"]
        let playKeywords = ["play", "fetch", "run", "walk", "ball", "game", "fun"]
        let sleepKeywords = ["sleep", "nap", "rest", "bed", "tired", "sleepy", "night"]

        if feedKeywords.contains(where: { lower.contains($0) }) {
            guard stats.energy > 15 else { return nil }
            stats.feed()
            SoundManager.shared.playFeed()
            return .feeding
        } else if playKeywords.contains(where: { lower.contains($0) }) {
            guard stats.energy > 15 else { return nil }
            stats.play()
            SoundManager.shared.playPlay()
            return .playing
        } else if sleepKeywords.contains(where: { lower.contains($0) }) {
            return .sleeping
        }
        return nil
    }

    func chat(message: String) {
        let trimmed = message.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, !isInteracting else { return }

        isForcedSleeping = false
        let actionScenario = detectAndApplyChatAction(from: trimmed)

        if actionScenario == .sleeping {
            isForcedSleeping = true
            currentScenario = .sleeping
        } else if let scenario = actionScenario {
            currentScenario = scenario
        }

        // Check if optional AI is active
        if aiConfig.isReady {
            isLoadingAI = true
            let capturedConfig = aiConfig
            let capturedStats = stats

            Task {
                let aiResult = await AIService.shared.generateChatResponse(
                    config: capturedConfig,
                    userMessage: trimmed,
                    stats: capturedStats
                )

                self.isLoadingAI = false

                if let result = aiResult {
                    self.stats.happiness = min(100, max(0, self.stats.happiness + (result.happinessDelta == 0 ? 2 : result.happinessDelta)))
                    self.speak(text: result.text)
                } else {
                    // Fallback to local responder if AI request fails or times out
                    let fallback = LocalResponder.respond(to: trimmed, scenario: self.currentScenario)
                    self.stats.happiness = min(100, max(0, self.stats.happiness + fallback.happinessDelta))
                    self.speak(text: fallback.text)
                }
            }
        } else {
            // Instant built-in local response
            let localResponse = LocalResponder.respond(to: trimmed, scenario: currentScenario)
            stats.happiness = min(100, max(0, stats.happiness + localResponse.happinessDelta))
            speak(text: localResponse.text)
        }
    }

    // MARK: - Speech Display

    func speak(text: String) {
        speechTimer?.invalidate()
        speechText = text
        speechTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: false) { [weak self] _ in
            Task { @MainActor in
                withAnimation(.easeOut(duration: 0.4)) {
                    self?.speechText = nil
                }
            }
        }
    }

    // MARK: - Settings Persistence

    func saveSettings() {
        UserDefaults.standard.set(alwaysOnTop, forKey: "alwaysOnTop")
        UserDefaults.standard.set(muteSounds, forKey: "muteSounds")
        UserDefaults.standard.set(aiConfig.enabled, forKey: "aiEnabled")
        UserDefaults.standard.set(aiConfig.provider.rawValue, forKey: "aiProvider")
        UserDefaults.standard.set(aiConfig.claudeApiKey, forKey: "claudeApiKey")
        UserDefaults.standard.set(aiConfig.ollamaModel, forKey: "ollamaModel")
        NotificationCenter.default.post(name: .alwaysOnTopChanged, object: nil)
    }
}
