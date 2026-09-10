import SwiftUI

// MARK: - Animated Stat Bar

struct StatBarView: View {
    let icon: String
    let label: String
    let value: Double
    let color: Color

    private var fillColor: Color {
        if value < 25 { return .red }
        if value < 50 { return .orange }
        return color
    }

    var body: some View {
        HStack(spacing: 6) {
            Text(icon)
                .font(.system(size: 13))
                .frame(width: 18)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(0.15))
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(fillColor)
                        .frame(width: geo.size.width * CGFloat(max(0, min(100, value)) / 100), height: 8)
                        .animation(.easeInOut(duration: 0.5), value: value)
                }
            }
            .frame(height: 8)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
                .frame(width: 46, alignment: .leading)
        }
    }
}
