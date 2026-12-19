import SwiftUI

/// Central "now playing" orb: expanding ripples, rotating conic glow rings,
/// a 64-bar radial spectrum and a glossy core disc.
struct OrbView: View {
    var t: Double
    var size: CGFloat

    private let barCount = 64

    var body: some View {
        ZStack {
            ripples
            halo
            bars
            core
        }
        .frame(width: size, height: size)
    }

    // MARK: - Ripples

    private var ripples: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { i in
                ripple(i)
            }
        }
    }

    private func ripple(_ i: Int) -> some View {
        let phase: Double = (t * 0.22 + Double(i) / 3.0).truncatingRemainder(dividingBy: 1.0)
        let scale: CGFloat = 0.78 + CGFloat(phase) * 0.44
        let fade: Double = 1.0 - phase
        let colors: [Color] = [
            Palette.cyan.opacity(fade * 0.65),
            Palette.violet.opacity(fade * 0.45),
            Palette.magenta.opacity(fade * 0.60)
        ]
        let strokeStyle = LinearGradient(
            colors: colors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        return Circle()
            .stroke(strokeStyle, lineWidth: 1.6)
            .frame(width: size * 0.82, height: size * 0.82)
            .scaleEffect(scale)
    }

    // MARK: - Halo rings

    private var halo: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Palette.violet.opacity(0.55), Palette.magenta.opacity(0.20), Color.clear],
                        center: .center,
                        startRadius: size * 0.08,
                        endRadius: size * 0.50
                    )
                )
                .frame(width: size * 1.04, height: size * 1.04)
                .blur(radius: 14)

            Circle()
                .stroke(
                    AngularGradient(
                        colors: [Palette.cyan, Palette.violet, Palette.magenta, Palette.amber, Palette.cyan],
                        center: .center
                    ),
                    lineWidth: 5
                )
                .frame(width: size * 0.78, height: size * 0.78)
                .blur(radius: 7)
                .opacity(0.80)
                .rotationEffect(.degrees(t * 24))

            Circle()
                .trim(from: 0, to: 0.70)
                .stroke(
                    AngularGradient(
                        colors: [Palette.cyan.opacity(0), Palette.cyan, Palette.violet],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 2.2, lineCap: .round)
                )
                .frame(width: size * 0.86, height: size * 0.86)
                .rotationEffect(.degrees(-t * 42))

            Circle()
                .trim(from: 0, to: 0.42)
                .stroke(
                    AngularGradient(
                        colors: [Palette.magenta.opacity(0), Palette.magenta, Palette.amber],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 1.6, lineCap: .round)
                )
                .frame(width: size * 0.92, height: size * 0.92)
                .rotationEffect(.degrees(t * 30 + 120))
                .opacity(0.80)
        }
    }

    // MARK: - Radial spectrum bars

    private var bars: some View {
        ZStack {
            ForEach(0..<barCount, id: \.self) { i in
                bar(i)
            }
        }
    }

    private func bar(_ i: Int) -> some View {
        let u: CGFloat = size / 300.0
        let idx: Double = Double(i)
        let waveA: Double = 0.5 + 0.5 * sin(t * 3.1 + idx * 0.48)
        let waveB: Double = 0.5 + 0.5 * sin(t * 1.7 - idx * 0.23)
        let waveC: Double = 0.5 + 0.5 * sin(t * 5.3 + idx * 0.11)
        let amp: Double = waveA * 0.52 + waveB * 0.30 + waveC * 0.18
        let h: CGFloat = CGFloat(9.0 + 39.0 * amp) * u
        let angle: Double = idx / Double(barCount) * 360.0
        let colors: [Color] = [
            Palette.magenta.opacity(0.90),
            Palette.violet.opacity(0.95),
            Palette.cyan.opacity(0.95)
        ]
        let barGradient = LinearGradient(colors: colors, startPoint: .bottom, endPoint: .top)
        let offsetY: CGFloat = -(90.0 * u + h / 2)
        let barOpacity: Double = 0.28 + 0.68 * amp
        return Capsule(style: .continuous)
            .fill(barGradient)
            .frame(width: 3.4 * u, height: h)
            .offset(y: offsetY)
            .rotationEffect(.degrees(angle))
            .opacity(barOpacity)
    }

    // MARK: - Core disc

    private var core: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 0.20, green: 0.14, blue: 0.42),
                            Color(red: 0.05, green: 0.045, blue: 0.14)
                        ],
                        center: .center,
                        startRadius: size * 0.02,
                        endRadius: size * 0.31
                    )
                )
                .frame(width: size * 0.56, height: size * 0.56)
                .overlay(
                    Circle().stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.45), Color.white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.2
                    )
                )
                .shadow(color: Palette.violet.opacity(0.75), radius: 26, x: 0, y: 0)

            Circle()
                .fill(
                    AngularGradient(
                        gradient: Gradient(stops: [
                            .init(color: Color.white.opacity(0.0), location: 0.00),
                            .init(color: Color.white.opacity(0.26), location: 0.10),
                            .init(color: Color.white.opacity(0.0), location: 0.24),
                            .init(color: Color.white.opacity(0.0), location: 0.50),
                            .init(color: Palette.cyan.opacity(0.22), location: 0.62),
                            .init(color: Color.white.opacity(0.0), location: 0.78)
                        ]),
                        center: .center
                    )
                )
                .frame(width: size * 0.54, height: size * 0.54)
                .rotationEffect(.degrees(t * 58))
                .blendMode(.screen)

            ForEach(0..<2, id: \.self) { i in
                pulseRing(i)
            }

            Image(systemName: "waveform")
                .font(.system(size: size * 0.105, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Palette.cyan, Color.white, Palette.magenta],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Palette.cyan.opacity(0.85), radius: 10)
                .scaleEffect(1.0 + 0.08 * sin(t * 3.0))
        }
    }

    private func pulseRing(_ i: Int) -> some View {
        let p: Double = (t * 0.45 + Double(i) * 0.5).truncatingRemainder(dividingBy: 1.0)
        let s: CGFloat = 0.30 + CGFloat(p) * 0.52
        let ringColor: Color = Palette.cyan.opacity((1.0 - p) * 0.50)
        return Circle()
            .stroke(ringColor, lineWidth: 1.2)
            .frame(width: size * 0.54, height: size * 0.54)
            .scaleEffect(s)
    }
}
