import Foundation

// MARK: - AI Provider

enum AIProvider: String, CaseIterable, Identifiable {
    case claude = "Claude"
    case ollama = "Ollama"

    var id: String { rawValue }
}

// MARK: - AI Configuration

struct AIConfig: Equatable {
    var enabled: Bool = false
    var provider: AIProvider = .claude
    var claudeApiKey: String = ""
    var ollamaModel: String = "llama3.2:1b"

    var isReady: Bool {
        guard enabled else { return false }
        switch provider {
        case .claude:
            return !claudeApiKey.trimmingCharacters(in: .whitespaces).isEmpty
        case .ollama:
            return !ollamaModel.trimmingCharacters(in: .whitespaces).isEmpty
        }
    }
}

// MARK: - Optional AI Service

actor AIService {
    static let shared = AIService()

    // MARK: - Chat Response

    func generateChatResponse(
        config: AIConfig,
        userMessage: String,
        stats: DogStats
    ) async -> (text: String, happinessDelta: Double)? {
        guard config.isReady else { return nil }

        let systemPrompt = """
        You are Dachsy, an adorable sausage dog (dachshund) desktop pet with a big personality.
        The human is talking to you. Analyse whether their message is positive, negative, or neutral toward you.
        Reply ONLY with valid JSON, no extra text:
        {"text": "<your dog reaction, under 60 chars, use dog sounds woof/bork/arf, *actions*, 1-2 emojis>", "mood": <integer -15 to 15>}
        mood > 0 for kind/fun/complimentary messages, mood < 0 for mean/rude/sad messages, 0 for neutral.
        Hunger: \(Int(stats.hunger))%, Happiness: \(Int(stats.happiness))%, Energy: \(Int(stats.energy))%, Cleanliness: \(Int(stats.cleanliness))%.
        """
        let userContent = "The human said: \"\(userMessage)\""

        let rawResponse: String?
        switch config.provider {
        case .ollama:
            rawResponse = await fetchOllama(model: config.ollamaModel, system: systemPrompt, userContent: userContent)
        case .claude:
            rawResponse = await fetchClaude(apiKey: config.claudeApiKey, system: systemPrompt, userContent: userContent)
        }

        guard let text = rawResponse else { return nil }
        return parseChatJSON(text)
    }

    // MARK: - Claude API

    private func fetchClaude(apiKey: String, system: String, userContent: String) async -> String? {
        guard let url = URL(string: "https://api.anthropic.com/v1/messages") else { return nil }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.timeoutInterval = 10

        let body: [String: Any] = [
            "model": "claude-3-5-haiku-latest",
            "max_tokens": 100,
            "system": system,
            "messages": [["role": "user", "content": userContent]]
        ]

        guard let httpBody = try? JSONSerialization.data(withJSONObject: body) else { return nil }
        request.httpBody = httpBody

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                return nil
            }

            struct ClaudeMessageResponse: Decodable {
                struct ContentBlock: Decodable {
                    let text: String
                }
                let content: [ContentBlock]?
            }

            let decoded = try JSONDecoder().decode(ClaudeMessageResponse.self, from: data)
            return decoded.content?.first?.text.trimmingCharacters(in: .whitespacesAndNewlines)
        } catch {
            return nil
        }
    }

    // MARK: - Ollama API

    private func fetchOllama(model: String, system: String, userContent: String) async -> String? {
        guard let url = URL(string: "http://localhost:11434/api/chat") else { return nil }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 12

        let body: [String: Any] = [
            "model": model.isEmpty ? "llama3.2:1b" : model,
            "stream": false,
            "messages": [
                ["role": "system", "content": system],
                ["role": "user", "content": userContent]
            ]
        ]

        guard let httpBody = try? JSONSerialization.data(withJSONObject: body) else { return nil }
        request.httpBody = httpBody

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                return nil
            }

            struct OllamaChatResponse: Decodable {
                struct Message: Decodable {
                    let content: String
                }
                let message: Message?
            }

            let decoded = try JSONDecoder().decode(OllamaChatResponse.self, from: data)
            return decoded.message?.content.trimmingCharacters(in: .whitespacesAndNewlines)
        } catch {
            return nil
        }
    }

    // MARK: - Response Parsing

    private func parseChatJSON(_ rawText: String) -> (text: String, happinessDelta: Double)? {
        let stripped = rawText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let data = stripped.data(using: .utf8) else { return nil }

        struct ParsedOutput: Decodable {
            let text: String
            let mood: Double?
        }

        if let parsed = try? JSONDecoder().decode(ParsedOutput.self, from: data) {
            return (parsed.text, parsed.mood ?? 0.0)
        }
        return nil
    }
}
