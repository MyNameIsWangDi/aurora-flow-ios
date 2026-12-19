import SwiftUI

/// Animated aurora backdrop: drifting blurred colour blobs, twinkling stars and a soft vignette.
/// Every position is a pure function of `t` (seconds), so freezing `t` pauses the whole scene.
struct AuroraBackground: View {
    var t: Double

    var body: some View {
        Canvas { context, size in
            render(&context, size: size)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    // MARK: - Render pipeline

    private func render(_ ctx: inout GraphicsContext, size: CGSize) {
        let w: CGFloat = size.width
        let h: CGFloat = size.height

        ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.ink))

        ctx.blendMode = .screen
        drawAurora(&ctx, w: w, h: h)
        ctx.blendMode = .normal

        drawStars(&ctx, size: size)
        drawVignette(&ctx, size: size)
    }

    private func point(_ nx: Double, _ ny: Double, _ w: CGFloat, _ h: CGFloat) -> CGPoint {
        let x: CGFloat = CGFloat(nx) * w
        let y: CGFloat = CGFloat(ny) * h
        return CGPoint(x: x, y: y)
    }

    // MARK: - Aurora blobs

    private func drawAurora(_ ctx: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        let tt: Double = t

        let violetX: Double = 0.24 + 0.20 * sin(tt * 0.21)
        let violetY: Double = 0.20 + 0.10 * cos(tt * 0.17)
        drawBlob(&ctx, center: point(violetX, violetY, w, h), radius: w * 0.82, color: Palette.violet, alpha: 0.68, blur: 56)

        let cyanX: Double = 0.82 + 0.16 * cos(tt * 0.19 + 1.2)
        let cyanY: Double = 0.30 + 0.12 * sin(tt * 0.23 + 0.4)
        drawBlob(&ctx, center: point(cyanX, cyanY, w, h), radius: w * 0.72, color: Palette.cyan, alpha: 0.56, blur: 54)

        let magentaX: Double = 0.26 + 0.20 * cos(tt * 0.16 + 2.1)
        let magentaY: Double = 0.56 + 0.13 * sin(tt * 0.20 + 1.7)
        drawBlob(&ctx, center: point(magentaX, magentaY, w, h), radius: w * 0.74, color: Palette.magenta, alpha: 0.50, blur: 60)

        let mintX: Double = 0.80 + 0.15 * sin(tt * 0.18 + 0.9)
        let mintY: Double = 0.70 + 0.11 * cos(tt * 0.15 + 2.4)
        drawBlob(&ctx, center: point(mintX, mintY, w, h), radius: w * 0.64, color: Palette.mint, alpha: 0.40, blur: 54)

        let amberX: Double = 0.50 + 0.24 * sin(tt * 0.13 + 3.0)
        let amberY: Double = 0.88 + 0.05 * cos(tt * 0.19)
        drawBlob(&ctx, center: point(amberX, amberY, w, h), radius: w * 0.58, color: Palette.amber, alpha: 0.26, blur: 56)
    }

    private func drawBlob(
        _ ctx: inout GraphicsContext,
        center: CGPoint,
        radius: CGFloat,
        color: Color,
        alpha: Double,
        blur: CGFloat
    ) {
        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        let colors: [Color] = [
            color.opacity(alpha),
            color.opacity(alpha * 0.55),
            color.opacity(0.0)
        ]
        let gradient = Gradient(colors: colors)
        let shading = GraphicsContext.Shading.radialGradient(
            gradient,
            center: center,
            startRadius: 0,
            endRadius: radius
        )
        ctx.drawLayer { layer in
            layer.blendMode = .normal
            layer.addFilter(.blur(radius: blur))
            layer.fill(Path(ellipseIn: rect), with: shading)
        }
    }

    // MARK: - Stars

    private func drawStars(_ ctx: inout GraphicsContext, size: CGSize) {
        let tt: Double = t
        let width: Double = Double(size.width)
        let height: Double = Double(size.height)
        var seed: UInt64 = 0x9E3779B97F4A7C15

        for i in 0..<64 {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            let rx: Double = Double((seed >> 33) & 0x7FFFFF) / Double(0x7FFFFF)
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            let ry: Double = Double((seed >> 33) & 0x7FFFFF) / Double(0x7FFFFF)

            let x: Double = rx * width
            let y: Double = ry * height * 0.90
            let phase: Double = Double(i) * 0.73
            let speed: Double = 0.7 + Double(i % 5) * 0.21
            let twinkle: Double = 0.5 + 0.5 * sin(tt * speed + phase)
            let alpha: Double = 0.10 + 0.55 * twinkle * twinkle
            let r: Double = 0.7 + Double(i % 4) * 0.45

            let core = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
            let glowRadius: Double = r * 2.8
            let glow = CGRect(x: x - glowRadius, y: y - glowRadius, width: glowRadius * 2, height: glowRadius * 2)

            let glowColor: Color = Color.white.opacity(alpha * 0.16)
            let coreColor: Color = Color.white.opacity(alpha)
            ctx.fill(Path(ellipseIn: glow), with: .color(glowColor))
            ctx.fill(Path(ellipseIn: core), with: .color(coreColor))
        }
    }

    // MARK: - Vignette

    private func drawVignette(_ ctx: inout GraphicsContext, size: CGSize) {
        let rect = CGRect(origin: .zero, size: size)
        let radius: CGFloat = max(size.width, size.height) * 0.78
        let stops: [Gradient.Stop] = [
            Gradient.Stop(color: Color.clear, location: 0.45),
            Gradient.Stop(color: Color.black.opacity(0.42), location: 1.0)
        ]
        let center = CGPoint(x: size.width / 2, y: size.height * 0.42)
        let shading = GraphicsContext.Shading.radialGradient(
            Gradient(stops: stops),
            center: center,
            startRadius: 0,
            endRadius: radius
        )
        ctx.fill(Path(rect), with: shading)
    }
}
