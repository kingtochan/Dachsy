import SwiftUI

// MARK: - Main Window Content

struct ContentView: View {
    static let size = CGSize(width: 300, height: 500)

    @ObservedObject private var viewModel = DogViewModel.shared
    @ObservedObject private var settings = AppSettings.shared
    @State private var showFocusPanel = false
    @State private var showSettings = false
    @State private var chatInput = ""
    @FocusState private var chatFocused: Bool

    private var focusPanelVisible: Bool { showFocusPanel || viewModel.focus != nil }

    var body: some View {
        VStack(spacing: 10) {
            header
            DogScreenView(viewModel: viewModel)
            stats

            Group {
                if focusPanelVisible {
                    FocusPanelView(viewModel: viewModel, settings: settings) { showFocusPanel = false }
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                } else {
                    VStack(spacing: 8) {
                        actionGrid
                        chatRow
                    }
                    .transition(.move(edge: .leading).combined(with: .opacity))
                }
            }
            .frame(height: 150)
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: focusPanelVisible)
        }
        .padding(.horizontal, 12)
        .padding(.top, 6)
        .padding(.bottom, 12)
        .frame(width: Self.size.width, height: Self.size.height, alignment: .top)
        .background(
            LinearGradient(colors: [Theme.shellTop, Theme.shellBottom], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        )
        .preferredColorScheme(.dark)
        .onChange(of: viewModel.focus) { _, focus in
            if focus == nil { showFocusPanel = false }
        }
    }

    // MARK: Header (sits in the transparent title bar, next to the traffic lights)

    private var header: some View {
        HStack(spacing: 6) {
            Spacer().frame(width: 62)
            Text(settings.displayName.uppercased())
                .font(Theme.pixel(13, .heavy))
                .foregroundStyle(Theme.shellText)
                .lineLimit(1)
                .tracking(1.5)
            Spacer(minLength: 4)
            headerButton(settings.alwaysOnTop ? "pin.fill" : "pin",
                         help: settings.alwaysOnTop ? "Always on top: on" : "Always on top: off",
                         active: settings.alwaysOnTop) {
                settings.alwaysOnTop.toggle()
            }
            headerButton("gearshape.fill", help: "Settings (⌘,)") { showSettings.toggle() }
                .popover(isPresented: $showSettings, arrowEdge: .bottom) { SettingsView() }
        }
        .frame(height: 22)
    }

    private func headerButton(_ symbol: String, help: String, active: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(active ? Theme.accent : Theme.shellTextDim)
                .frame(width: 24, height: 22)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(help)
    }

    // MARK: Stats

    private var stats: some View {
        Grid(horizontalSpacing: 14, verticalSpacing: 6) {
            GridRow {
                StatBarView(label: "FOOD", value: viewModel.stats.hunger, color: Theme.food)
                StatBarView(label: "JOY", value: viewModel.stats.happiness, color: Theme.joy)
            }
            GridRow {
                StatBarView(label: "ENERGY", value: viewModel.stats.energy, color: Theme.energy)
                StatBarView(label: "CLEAN", value: viewModel.stats.cleanliness, color: Theme.clean)
            }
        }
        .padding(.horizontal, 4)
    }

    // MARK: Actions

    private var actionGrid: some View {
        Grid(horizontalSpacing: 6, verticalSpacing: 6) {
            GridRow {
                actionButton(.feed)
                actionButton(.play)
                actionButton(.clean)
            }
            GridRow {
                actionButton(.pet)
                actionButton(.nap)
                Button {
                    showFocusPanel = true
                } label: {
                    actionLabel(title: "Focus", symbol: "timer")
                }
                .buttonStyle(RetroButtonStyle(face: Theme.accent, edge: Theme.accentEdge))
                .keyboardShortcut("f", modifiers: .command)
                .help("Start a focus session (⌘F)")
            }
        }
        .frame(height: 104)
    }

    private func actionButton(_ action: PetAction) -> some View {
        let availability = viewModel.availability(of: action)
        return Button {
            viewModel.perform(action)
        } label: {
            actionLabel(title: action.title(asleep: viewModel.isAsleep), symbol: action.symbol(asleep: viewModel.isAsleep))
        }
        .buttonStyle(RetroButtonStyle())
        .disabled(!availability.isEnabled)
        .keyboardShortcut(KeyEquivalent(action.shortcut), modifiers: .command)
        .help(availability.reason ?? "\(action.title(asleep: viewModel.isAsleep)) (⌘\(action.shortcut))")
    }

    private func actionLabel(title: String, symbol: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .frame(height: 17)
            Text(title.uppercased())
                .font(Theme.pixel(9))
        }
    }

    // MARK: Chat

    private var canSend: Bool { !chatInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    private var chatRow: some View {
        HStack(spacing: 6) {
            TextField("", text: $chatInput, prompt: Text("Say something…").foregroundStyle(Theme.shellTextDim))
                .textFieldStyle(.plain)
                .font(Theme.pixel(11, .medium))
                .foregroundStyle(Theme.shellText)
                .focused($chatFocused)
                .onSubmit(sendChat)
                .onChange(of: chatInput) { _, value in
                    if value.count > 120 { chatInput = String(value.prefix(120)) }
                }
                .padding(.horizontal, 10)
                .frame(height: 30)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.black.opacity(0.25))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .strokeBorder(chatFocused ? Theme.accent.opacity(0.7) : .white.opacity(0.1), lineWidth: 1)
                        )
                )

            Button(action: sendChat) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 12, weight: .bold))
            }
            .buttonStyle(RetroButtonStyle(face: canSend ? Theme.accent : Theme.key,
                                          edge: canSend ? Theme.accentEdge : Theme.keyEdge, cornerRadius: 8))
            .frame(width: 34, height: 33)
            .disabled(!canSend)
            .help("Send (Return)")
        }
    }

    private func sendChat() {
        guard canSend else { return }
        viewModel.chat(chatInput)
        chatInput = ""
    }
}
