import SwiftUI

// MARK: - Settings (shown in the gear popover and in Dachsy ▸ Settings…)

struct SettingsView: View {
    @ObservedObject var settings: AppSettings = .shared
    @ObservedObject var viewModel: DogViewModel = .shared
    @State private var confirmReset = false

    var body: some View {
        Form {
            Section {
                TextField("Pet name", text: $settings.petName, prompt: Text("Dachsy"))
            }
            Section {
                Toggle("Always on top", isOn: $settings.alwaysOnTop)
                Toggle("Show on all Spaces", isOn: $settings.showOnAllSpaces)
                Toggle("Sound effects", isOn: $settings.soundEnabled)
            }
            Section {
                LabeledContent("Focus sessions completed", value: "\(viewModel.sessionsCompleted)")
                Button("Reset \(settings.displayName)…", role: .destructive) { confirmReset = true }
            } footer: {
                Text("⌘1 Feed · ⌘2 Play · ⌘3 Bath · ⌘4 Pet\n⌘5 Nap or Wake · ⌘F Focus · ⌘W Hide")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 320)
        .fixedSize(horizontal: false, vertical: true)
        .confirmationDialog("Reset \(settings.displayName)?", isPresented: $confirmReset) {
            Button("Reset", role: .destructive) { viewModel.resetPet() }
        } message: {
            Text("All stats and the focus-session count will start over.")
        }
    }
}
