import SwiftUI

// MARK: - Settings Sheet

struct SettingsView: View {
    @ObservedObject var viewModel: DogViewModel
    @Environment(\.dismiss) var dismiss

    @State private var draftAlwaysOnTop: Bool = false
    @State private var draftMuteSounds: Bool = false
    @State private var draftAIEnabled: Bool = false
    @State private var draftProvider: AIProvider = .claude
    @State private var draftKey: String = ""
    @State private var draftOllamaModel: String = "llama3.2:1b"

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Settings")
                .font(.headline)
                .foregroundColor(.white)

            Divider().background(Color.white.opacity(0.2))

            // General Preferences
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Always on Top")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.85))
                        Text("Keep Dachsy above other windows")
                            .font(.system(size: 10))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    Spacer()
                    Toggle("", isOn: $draftAlwaysOnTop)
                        .labelsHidden()
                }

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Mute Sound Effects")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.85))
                        Text("Disable audio feedback on actions")
                            .font(.system(size: 10))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    Spacer()
                    Toggle("", isOn: $draftMuteSounds)
                        .labelsHidden()
                }
            }

            Divider().background(Color.white.opacity(0.2))

            // Optional AI Integration
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("AI Personality (Optional)")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white.opacity(0.9))
                        Text("Connect an LLM for dynamic responses")
                            .font(.system(size: 10))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    Spacer()
                    Toggle("", isOn: $draftAIEnabled)
                        .labelsHidden()
                }

                if draftAIEnabled {
                    VStack(alignment: .leading, spacing: 10) {
                        Picker("Provider", selection: $draftProvider) {
                            ForEach(AIProvider.allCases) { provider in
                                Text(provider.rawValue).tag(provider)
                            }
                        }
                        .pickerStyle(.segmented)

                        if draftProvider == .claude {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Claude API Key")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(.white.opacity(0.8))

                                SecureField("sk-ant-...", text: $draftKey)
                                    .textFieldStyle(.roundedBorder)
                                    .font(.system(size: 11, design: .monospaced))

                                Text("Uses claude-3-5-haiku for fast, low-cost barks.")
                                    .font(.system(size: 9))
                                    .foregroundColor(.white.opacity(0.45))
                            }
                        } else {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Ollama Model Name")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(.white.opacity(0.8))

                                TextField("e.g. llama3.2:1b, phi3, mistral", text: $draftOllamaModel)
                                    .textFieldStyle(.roundedBorder)
                                    .font(.system(size: 11, design: .monospaced))

                                Text("Requires Ollama running locally at port 11434.")
                                    .font(.system(size: 9))
                                    .foregroundColor(.white.opacity(0.45))
                            }
                        }
                    }
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.white.opacity(0.06))
                    )
                } else {
                    Text("🐾 AI is off. Dachsy uses fast built-in reactions with zero network requests.")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.55))
                        .padding(.vertical, 2)
                }
            }

            Spacer(minLength: 4)

            HStack {
                Spacer()
                Button("Cancel") { dismiss() }
                    .buttonStyle(.plain)
                    .foregroundColor(.white.opacity(0.7))

                Button("Save") {
                    viewModel.alwaysOnTop = draftAlwaysOnTop
                    viewModel.muteSounds = draftMuteSounds
                    viewModel.aiConfig = AIConfig(
                        enabled: draftAIEnabled,
                        provider: draftProvider,
                        claudeApiKey: draftKey,
                        ollamaModel: draftOllamaModel
                    )
                    viewModel.saveSettings()
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(18)
        .frame(width: 320)
        .background(Color(red: 0.12, green: 0.11, blue: 0.18))
        .onAppear {
            draftAlwaysOnTop = viewModel.alwaysOnTop
            draftMuteSounds = viewModel.muteSounds
            draftAIEnabled = viewModel.aiConfig.enabled
            draftProvider = viewModel.aiConfig.provider
            draftKey = viewModel.aiConfig.claudeApiKey
            draftOllamaModel = viewModel.aiConfig.ollamaModel
        }
    }
}
