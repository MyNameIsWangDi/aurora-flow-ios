import SwiftUI

enum Palette {
    static let ink = Color(red: 0.024, green: 0.027, blue: 0.075)
    static let cyan = Color(red: 0.22, green: 0.86, blue: 0.98)
    static let violet = Color(red: 0.56, green: 0.38, blue: 0.99)
    static let magenta = Color(red: 0.98, green: 0.32, blue: 0.70)
    static let mint = Color(red: 0.30, green: 0.95, blue: 0.74)
    static let amber = Color(red: 1.00, green: 0.72, blue: 0.36)

    static let accentGradient = LinearGradient(
        colors: [cyan, violet, magenta],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

struct GlassPanel: ViewModifier {
    var cornerRadius: CGFloat = 26

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color.white.opacity(0.07))
            )
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .opacity(0.55)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.30), Color.white.opacity(0.04)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
    }
}

extension View {
    func glassPanel(cornerRadius: CGFloat = 26) -> some View {
        modifier(GlassPanel(cornerRadius: cornerRadius))
    }
}
