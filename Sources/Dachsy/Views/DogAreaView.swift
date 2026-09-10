import SwiftUI
import AppKit

// MARK: - Interactive Dog Display Area

struct DogAreaView: View {
    @ObservedObject var viewModel: DogViewModel
    @State private var dogImageState: NSImage? = nil
    @State private var imageScale: CGFloat = 1.0

    var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                Spacer(minLength: 40)
                if let img = dogImageState {
                    Image(nsImage: img)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 160, height: 160)
                        .scaleEffect(imageScale)
                        .onTapGesture {
                            viewModel.pet()
                            triggerBounce()
                        }
                        .help("Click to pet Dachsy!")
                } else {
                    Image(systemName: "pawprint.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .foregroundStyle(.white.opacity(0.3))
                }
                Spacer(minLength: 0)
            }
            .frame(height: 180)

            if let speech = viewModel.speechText {
                SpeechBubbleView(text: speech)
                    .frame(maxWidth: 220)
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.8).combined(with: .opacity),
                        removal: .opacity
                    ))
            } else if viewModel.isLoadingAI {
                SpeechBubbleView(text: "...")
                    .frame(maxWidth: 220)
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: viewModel.speechText)
        .animation(.easeInOut, value: viewModel.isLoadingAI)
        .onAppear {
            updateImage()
        }
        .onChange(of: viewModel.currentScenario) { _, _ in
            updateImage(bounce: true)
        }
    }

    private func updateImage(bounce: Bool = false) {
        dogImageState = dogImage(for: viewModel.currentScenario)
        if bounce {
            triggerBounce()
        }
    }

    private func triggerBounce() {
        imageScale = 0.88
        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
            imageScale = 1.0
        }
    }
}
