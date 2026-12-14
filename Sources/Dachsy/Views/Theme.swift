import SwiftUI
import AppKit

// MARK: - Retro Handheld Theme

enum Theme {
    // Device shell
    static let shellTop = Color(red: 0.20, green: 0.15, blue: 0.29)
    static let shellBottom = Color(red: 0.12, green: 0.09, blue: 0.19)
    static let shellNS = NSColor(calibratedRed: 0.20, green: 0.15, blue: 0.29, alpha: 1)
    static let bezel = Color(red: 0.07, green: 0.05, blue: 0.11)
    static let shellText = Color(red: 0.93, green: 0.89, blue: 0.98)
    static let shellTextDim = Color(red: 0.93, green: 0.89, blue: 0.98).opacity(0.55)

    // LCD screen
    static let lcd = Color(red: 0.80, green: 0.86, blue: 0.68)
    static let lcdShade = Color(red: 0.70, green: 0.77, blue: 0.58)
    static let lcdInk = Color(red: 0.16, green: 0.21, blue: 0.12)

    // Buttons
    static let key = Color(red: 0.30, green: 0.24, blue: 0.42)
    static let keyEdge = Color(red: 0.13, green: 0.10, blue: 0.20)
    static let accent = Color(red: 0.98, green: 0.60, blue: 0.24)
    static let accentEdge = Color(red: 0.62, green: 0.32, blue: 0.08)

    // Stats
    static let food = Color(red: 0.99, green: 0.66, blue: 0.27)
    static let joy = Color(red: 0.98, green: 0.45, blue: 0.62)
    static let energy = Color(red: 0.99, green: 0.86, blue: 0.30)
    static let clean = Color(red: 0.38, green: 0.84, blue: 0.93)
    static let danger = Color(red: 1.00, green: 0.33, blue: 0.30)

    static func pixel(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}

// MARK: - Chunky 3D Button Style

struct RetroButtonStyle: ButtonStyle {
    var face: Color = Theme.key
    var edge: Color = Theme.keyEdge
    var cornerRadius: CGFloat = 9
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let depth: CGFloat = 3
        let pressed = configuration.isPressed && isEnabled
        configuration.label
            .foregroundStyle(Theme.shellText)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(face)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(.white.opacity(0.12), lineWidth: 1)
                    )
            )
            .offset(y: pressed ? depth : 0)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(edge)
                    .offset(y: depth)
            )
            .padding(.bottom, depth)
            .opacity(isEnabled ? 1 : 0.4)
            .contentShape(Rectangle())
            .animation(.easeOut(duration: 0.06), value: pressed)
    }
}

// MARK: - LCD Pixel Grid

/// Faint pixel grid drawn over the LCD to give it a retro screen texture.
struct PixelGrid: View {
    var spacing: CGFloat = 3

    var body: some View {
        Canvas { context, size in
            var path = Path()
            var x: CGFloat = 0
            while x < size.width { path.move(to: CGPoint(x: x, y: 0)); path.addLine(to: CGPoint(x: x, y: size.height)); x += spacing }
            var y: CGFloat = 0
            while y < size.height { path.move(to: CGPoint(x: 0, y: y)); path.addLine(to: CGPoint(x: size.width, y: y)); y += spacing }
            context.stroke(path, with: .color(Theme.lcdInk.opacity(0.05)), lineWidth: 0.5)
        }
        .allowsHitTesting(false)
        .drawingGroup()
    }
}
