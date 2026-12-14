import SwiftUI

// MARK: - Focus Session Panel

struct FocusPanelView: View {
    @ObservedObject var viewModel: DogViewModel
    @ObservedObject var settings: AppSettings
    let onClose: () -> Void

    private let presets = [15, 25, 45, 60]

    var body: some View {
        VStack(spacing: 10) {
            if let focus = viewModel.focus {
                running(focus)
            } else {
                setup
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.black.opacity(0.18))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(.white.opacity(0.08)))
        )
    }

    // MARK: Setup

    private var setup: some View {
        VStack(spacing: 10) {
            HStack {
                Text("FOCUS SESSION")
                    .font(Theme.pixel(10))
                    .foregroundStyle(Theme.shellTextDim)
                Spacer()
                if viewModel.sessionsCompleted > 0 {
                    Label("\(viewModel.sessionsCompleted) done", systemImage: "checkmark.seal.fill")
                        .font(Theme.pixel(9, .semibold))
                        .foregroundStyle(Theme.accent)
                }
            }

            HStack(spacing: 6) {
                ForEach(presets, id: \.self) { minutes in
                    let selected = settings.focusMinutes == minutes
                    Button("\(minutes)m") { settings.focusMinutes = minutes }
                        .font(Theme.pixel(11))
                        .buttonStyle(RetroButtonStyle(face: selected ? Theme.accent : Theme.key,
                                                      edge: selected ? Theme.accentEdge : Theme.keyEdge))
                        .frame(height: 28)
                }
            }

            HStack(spacing: 8) {
                Button { settings.focusMinutes = max(1, settings.focusMinutes - 1) } label: { Image(systemName: "minus") }
                    .buttonStyle(RetroButtonStyle()).frame(width: 30, height: 26)
                    .disabled(settings.focusMinutes <= 1)
                Text("\(settings.focusMinutes) min")
                    .font(Theme.pixel(15))
                    .foregroundStyle(Theme.shellText)
                    .monospacedDigit()
                    .frame(maxWidth: .infinity)
                Button { settings.focusMinutes = min(120, settings.focusMinutes + 1) } label: { Image(systemName: "plus") }
                    .buttonStyle(RetroButtonStyle()).frame(width: 30, height: 26)
                    .disabled(settings.focusMinutes >= 120)
            }

            HStack(spacing: 8) {
                Button("Back", action: onClose)
                    .font(Theme.pixel(11))
                    .buttonStyle(RetroButtonStyle())
                    .keyboardShortcut(.cancelAction)
                Button {
                    viewModel.startFocus(minutes: settings.focusMinutes)
                } label: {
                    Label("Start", systemImage: "play.fill").font(Theme.pixel(11))
                }
                .buttonStyle(RetroButtonStyle(face: Theme.accent, edge: Theme.accentEdge))
                .keyboardShortcut(.defaultAction)
            }
            .frame(height: 30)
        }
    }

    // MARK: Running

    private func running(_ focus: FocusSession) -> some View {
        VStack(spacing: 8) {
            Text(viewModel.focusRemaining.clockString)
                .font(Theme.pixel(30, .heavy))
                .foregroundStyle(Theme.shellText)
                .monospacedDigit()
                .contentTransition(.numericText(countsDown: true))

            ProgressSegments(progress: focus.progress(), color: Theme.accent)

            Text(viewModel.scenario == .focus ? "Deep focus. Over halfway! 🔥" : "Studying together 📚")
                .font(Theme.pixel(10, .medium))
                .foregroundStyle(Theme.shellTextDim)

            HStack(spacing: 8) {
                Button {
                    viewModel.perform(.pet)
                } label: {
                    Label("Pet", systemImage: "heart.fill").font(Theme.pixel(11))
                }
                .buttonStyle(RetroButtonStyle())
                Button {
                    viewModel.stopFocus()
                } label: {
                    Label("Stop", systemImage: "stop.fill").font(Theme.pixel(11))
                }
                .buttonStyle(RetroButtonStyle(face: Theme.danger.opacity(0.85), edge: Color(red: 0.5, green: 0.12, blue: 0.12)))
            }
            .frame(height: 30)
        }
    }
}

private struct ProgressSegments: View {
    let progress: Double
    let color: Color
    private let count = 20

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<count, id: \.self) { i in
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Double(i) < progress * Double(count) ? color : Color.white.opacity(0.08))
                    .frame(height: 8)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Focus progress")
        .accessibilityValue("\(Int(progress * 100)) percent")
    }
}
