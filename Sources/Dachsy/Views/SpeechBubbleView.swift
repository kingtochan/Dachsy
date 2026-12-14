import SwiftUI

// MARK: - Retro Speech Bubble

struct SpeechBubbleView: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.pixel(11, .semibold))
            .foregroundStyle(Theme.lcdInk)
            .multilineTextAlignment(.center)
            .lineLimit(3)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 10)
            .padding(.top, 7)
            .padding(.bottom, 7 + BubbleShape.tailHeight)
            .background(
                ZStack {
                    BubbleShape().fill(Theme.lcdInk).offset(x: 2, y: 2)
                    BubbleShape().fill(Color(red: 0.99, green: 0.98, blue: 0.93))
                    BubbleShape().stroke(Theme.lcdInk, lineWidth: 1.5)
                }
            )
            .accessibilityLabel(text)
    }
}

/// A rounded box with a small tail pointing down at the dog.
struct BubbleShape: Shape {
    static let tailHeight: CGFloat = 7

    func path(in rect: CGRect) -> Path {
        let body = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height - Self.tailHeight)
        var path = Path(roundedRect: body, cornerRadius: 6)
        var tail = Path()
        tail.move(to: CGPoint(x: body.midX - 7, y: body.maxY - 0.5))
        tail.addLine(to: CGPoint(x: body.midX, y: rect.maxY))
        tail.addLine(to: CGPoint(x: body.midX + 7, y: body.maxY - 0.5))
        tail.closeSubpath()
        path = path.union(tail)
        return path
    }
}
