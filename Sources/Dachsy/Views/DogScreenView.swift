import SwiftUI
import AppKit

// MARK: - LCD Screen with the Dog

struct DogScreenView: View {
    @ObservedObject var viewModel: DogViewModel
    @State private var bounce: CGFloat = 1

    var body: some View {
        ZStack {
            Theme.lcd
            RadialGradient(colors: [.clear, Theme.lcdShade.opacity(0.7)], center: .center, startRadius: 60, endRadius: 190)
            PixelGrid()

            VStack(spacing: 0) {
                statusRow
                Spacer(minLength: 0)
                Image(nsImage: DogSprites.image(for: viewModel.scenario))
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: 148, height: 148)
                    .scaleEffect(bounce, anchor: .bottom)
                    .contentShape(Rectangle())
                    .onTapGesture { viewModel.perform(.pet) }
                    .onHover { inside in inside ? NSCursor.pointingHand.push() : NSCursor.pop() }
                    .help("Click to pet \(AppSettings.shared.displayName)")
                    .accessibilityLabel("\(AppSettings.shared.displayName), \(viewModel.scenario.title)")
                    .accessibilityAddTraits(.isButton)
            }
            .padding(.horizontal, 10)
            .padding(.top, 8)
            .padding(.bottom, 6)

            if let speech = viewModel.speech {
                VStack {
                    SpeechBubbleView(text: speech)
                        .frame(maxWidth: 210)
                        .padding(.top, 28)
                        .id(speech)
                        .transition(.scale(scale: 0.85, anchor: .bottom).combined(with: .opacity))
                    Spacer()
                }
            }
        }
        .frame(height: 214)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(Theme.lcdInk.opacity(0.35), lineWidth: 1)
        )
        .padding(7)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Theme.bezel)
                .shadow(color: .black.opacity(0.35), radius: 0, x: 0, y: 2)
        )
        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: viewModel.speech)
        .onChange(of: viewModel.scenario) { _, _ in
            bounce = 0.9
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { bounce = 1 }
        }
    }

    private var statusRow: some View {
        HStack(spacing: 6) {
            Text(viewModel.scenario.title.uppercased())
            Spacer()
            if viewModel.focus != nil {
                Label(viewModel.focusRemaining.clockString, systemImage: "timer")
                    .monospacedDigit()
            } else if viewModel.isAsleep {
                Text("Z Z Z")
            } else {
                HStack(spacing: 3) {
                    ForEach(0..<5, id: \.self) { i in
                        Image(systemName: Double(i) < viewModel.stats.happiness / 20 ? "heart.fill" : "heart")
                    }
                }
                .font(.system(size: 8, weight: .bold))
                .accessibilityLabel("Happiness \(Int(viewModel.stats.happiness)) percent")
            }
        }
        .font(Theme.pixel(10))
        .foregroundStyle(Theme.lcdInk)
        .padding(.horizontal, 4)
    }
}
