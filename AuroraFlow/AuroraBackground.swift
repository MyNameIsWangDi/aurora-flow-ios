import SwiftUI

/// Animated aurora backdrop: drifting blurred colour blobs, twinkling stars and a soft vignette.
/// Every position is a pure function of `t` (seconds), so freezing `t` pauses the whole scene.
struct AuroraBackground: View {
    var t: Double

    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height

            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.ink))

            context.blendMode = .screen

            drawBlob(
                &context,
                center: CGPoint(x: w * (0.24 + 0.20 * sin(t * 0.21)), y: h * (0.20 + 0.10 * cos(t * 0.17))),
                radius: w * 0.82,
                color: Palette.violet,
                alpha: 0.68,
                blur: 56
            )
            drawBlob(
                &context,
                center: CGPoint(x: w * (0.82 + 0.16 * cos(t * 0.19 + 1.2)), y: h * (0.30 + 0.12 * sin(t * 0.23 + 0.4))),
                radius: w * 0.72,
                color: Palette.cyan,
                alpha: 0.56,
                blur: 54
            )
            drawBlob(
                &context,
                center: CGPoint(x: w * (0.26 + 0.20 * cos(t * 0.16 + 2.1)), y: h * (0.56 + 0.13 * sin(t * 0.20 + 1.7))),
                radius: w * 0.74,
                color: Palette.magenta,
                alpha: 0.50,
                blur: 60
            )
            drawBlob(
                &context,
                center: CGPoint(x: w * (0.80 + 0.15 * sin(t * 0.18 + 0.9)), y: h * (0.70 + 0.11 * cos(t * 0.15 + 2.4))),
                radius: w * 0.64,
                color: Palette.mint,
                alpha: 0.40,
                blur: 54
            )
            drawBlob(
                &context,
                center: CGPoint(x: w * (0.50 + 0.24 * sin(t * 0.13 + 3.0)), y: h * (0.88 + 0.05 * cos(t * 0.19))),
                radius: w * 0.58,
                color: Palette.amber,
                alpha: 0.26,
                blur: 56
            )

            context.blendMode = .normal

            drawStars(&context, size: size)
            drawVignette(&context, size: size)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    private func drawBlob(
        _ ctx: inout GraphicsContext,
        center: CGPoint,
        radius: CGFloat,
        color: Color,
        alpha: Double,
        blur: CGFloat
    ) {
        ctx.drawLayer { layer in
            layer.blendMode = .normal
            layer.addFilter(.blur(radius: blur))
            let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
            let shading = GraphicsContext.Shading.radialGradient(
                Gradient(colors: [color.opacity(alpha), color.opacity(alpha * 0.55), color.opacity(0)]),
                center: center,
                startRadius: 0,
                endRadius: radius
            )
            layer.fill(Path(ellipseIn: rect), with: shading)
        }
    }

    private func drawStars(_ ctx: inout GraphicsContext, size: CGSize) {
        var seed: UInt64 = 0x9E3779B97F4A7C15
        for i in 0..<64 {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            let rx = Double((seed >> 33) & 0x7FFFFF) / Double(0x7FFFFF)
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            let ry = Double((seed >> 33) & 0x7FFFFF) / Double(0x7FFFFF)

            let x = rx * size.width
            let y = ry * size.height * 0.90
            let phase = Double(i) * 0.73
            let speed = 0.7 + Double(i % 5) * 0.21
            let twinkle = 0.5 + 0.5 * sin(t * speed + phase)
            let alpha = 0.10 + 0.55 * twinkle * twinkle
            let r = 0.7 + Double(i % 4) * 0.45

            let core = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
            let glow = CGRect(x: x - r * 2.8, y: y - r * 2.8, width: r * 5.6, height: r * 5.6)
            ctx.fill(Path(ellipseIn: glow), with: .color(Color.white.opacity(alpha * 0.16)))
            ctx.fill(Path(ellipseIn: core), with: .color(Color.white.opacity(alpha)))
        }
    }

    private func drawVignette(_ ctx: inout GraphicsContext, size: CGSize) {
        let rect = CGRect(origin: .zero, size: size)
        let radius = max(size.width, size.height) * 0.78
        let shading = GraphicsContext.Shading.radialGradient(
            Gradient(stops: [
                .init(color: Color.clear, location: 0.45),
                .init(color: Color.black.opacity(0.42), location: 1.0)
            ]),
            center: CGPoint(x: size.width / 2, y: size.height * 0.42),
            startRadius: 0,
            endRadius: radius
        )
        ctx.fill(Path(rect), with: shading)
    }
}
