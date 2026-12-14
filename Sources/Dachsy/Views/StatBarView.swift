import SwiftUI

// MARK: - Segmented Retro Stat Bar

struct StatBarView: View {
    let label: String
    let value: Double
    let color: Color

    private static let segments = 10

    private var filled: Int {
        guard value > 0 else { return 0 }
        return max(1, Int((value / 100 * Double(Self.segments)).rounded()))
    }

    private var isLow: Bool { value < DogStats.lowThreshold }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 0) {
                Text(label)
                    .foregroundStyle(Theme.shellTextDim)
                Spacer(minLength: 4)
                Text("\(Int(value.rounded()))")
                    .foregroundStyle(isLow ? Theme.danger : Theme.shellText)
                    .monospacedDigit()
            }
            .font(Theme.pixel(9))

            HStack(spacing: 2) {
                ForEach(0..<Self.segments, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(i < filled ? (isLow ? Theme.danger : color) : Color.white.opacity(0.08))
                        .frame(height: 7)
                }
            }
            .animation(.easeOut(duration: 0.25), value: filled)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue("\(Int(value.rounded())) percent")
    }
}
