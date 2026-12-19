import SwiftUI
import Foundation

struct Track: Identifiable {
    let id: Int
    let title: String
    let shortTitle: String
    let artist: String
    let coverColors: [Color]
}

struct ContentView: View {
    @State private var isPlaying = true
    @State private var pausedAt: Date?
    @State private var shuffled = false
    @State private var repeating = false
    @State private var selectedTrack = 0

    private let tracks: [Track] = [
        Track(
            id: 0,
            title: "Midnight City Lights",
            shortTitle: "Midnight",
            artist: "Aurora Dreams",
            coverColors: [Palette.cyan, Palette.violet]
        ),
        Track(
            id: 1,
            title: "Neon Rain",
            shortTitle: "Neon Rain",
            artist: "Kira Sato",
            coverColors: [Palette.magenta, Palette.amber]
        ),
        Track(
            id: 2,
            title: "Lunar Tide",
            shortTitle: "Lunar Tide",
            artist: "Ocean Haze",
            coverColors: [Palette.mint, Palette.cyan]
        )
    ]

    private var currentTrack: Track {
        tracks[selectedTrack % tracks.count]
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            let now = pausedAt ?? timeline.date
            let t = now.timeIntervalSinceReferenceDate
            GeometryReader { geo in
                let orbSize = min(geo.size.width * 0.72, 286)
                ZStack {
                    AuroraBackground(t: t)

                    VStack(spacing: 0) {
                        header
                        titleBlock
                        Spacer(minLength: 2)
                        OrbView(t: t, size: orbSize)
                        Spacer(minLength: 2)
                        trackInfo
                        progressBar(t: t)
                        controls
                        queuePanel
                    }
                    .padding(.bottom, 6)
                }
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("周六 · 12月19日")
                    .font(.system(size: 12, weight: .semibold))
                    .tracking(1.2)
                    .foregroundStyle(Color.white.opacity(0.50))
                Text("晚上好，Wang Di")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.92))
            }
            Spacer()
            HStack(spacing: 10) {
                circleIcon("bell")
                avatar
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 6)
    }

    private func circleIcon(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(Color.white.opacity(0.85))
            .frame(width: 38, height: 38)
            .glassPanel(cornerRadius: 19)
    }

    private var avatar: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Palette.cyan, Palette.violet, Palette.magenta],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 38, height: 38)
            Text("WD")
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
        }
        .shadow(color: Palette.violet.opacity(0.70), radius: 10)
    }

    // MARK: - Title

    private var titleBlock: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 3) {
                Text("今晚想听点什么？")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.white, Color(red: 0.82, green: 0.86, blue: 1.0)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                Text("沉浸式极光声场 · 为你精选")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.52))
            }
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
    }

    // MARK: - Track info

    private var trackInfo: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Circle()
                    .fill(Palette.cyan)
                    .frame(width: 6, height: 6)
                    .shadow(color: Palette.cyan, radius: 4)
                Text("NOW PLAYING")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(2.4)
                    .foregroundStyle(Palette.cyan.opacity(0.95))
            }
            Text(currentTrack.title)
                .font(.system(size: 25, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.70)
                .contentTransition(.opacity)
            Text(currentTrack.artist + " · Lo-Fi Mix")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.55))
                .contentTransition(.opacity)
        }
        .padding(.horizontal, 24)
        .animation(.easeInOut(duration: 0.25), value: selectedTrack)
    }

    // MARK: - Progress

    private func progressBar(t: Double) -> some View {
        let bases: [Double] = [0.34, 0.20, 0.58]
        let base = bases[selectedTrack % bases.count]
        let progress = min(max(base + 0.045 * sin(t * 0.5) + 0.015 * sin(t * 1.3), 0.04), 0.96)
        return VStack(spacing: 7) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.14))
                        .frame(height: 4)
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [Palette.cyan, Palette.violet, Palette.magenta],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(geo.size.width * CGFloat(progress), 8), height: 4)
                        .shadow(color: Palette.violet.opacity(0.8), radius: 5)
                    Circle()
                        .fill(.white)
                        .frame(width: 11, height: 11)
                        .shadow(color: Palette.cyan.opacity(0.95), radius: 7)
                        .offset(x: max(geo.size.width * CGFloat(progress) - 5.5, 0))
                }
                .frame(maxHeight: .infinity, alignment: .center)
            }
            .frame(height: 12)
            HStack {
                Text(elapsedText(progress))
                Spacer()
                Text(remainingText(progress))
            }
            .font(.system(size: 11, weight: .semibold, design: .monospaced))
            .foregroundStyle(Color.white.opacity(0.50))
        }
        .padding(.horizontal, 30)
        .padding(.top, 16)
    }

    private func elapsedText(_ p: Double) -> String {
        let total = 215.0
        let sec = Int(total * p)
        return String(format: "%d:%02d", sec / 60, sec % 60)
    }

    private func remainingText(_ p: Double) -> String {
        let total = 215.0
        let sec = Int(total * (1.0 - p))
        return String(format: "-%d:%02d", sec / 60, sec % 60)
    }

    // MARK: - Controls

    private var controls: some View {
        HStack {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    shuffled.toggle()
                }
            } label: {
                Image(systemName: "shuffle")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(shuffled ? Palette.cyan : Color.white.opacity(0.55))
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)

            Spacer()

            Button {
                previous()
            } label: {
                Image(systemName: "backward.end.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 46, height: 46)
            }
            .buttonStyle(.plain)

            Spacer()

            playButton

            Spacer()

            Button {
                next()
            } label: {
                Image(systemName: "forward.end.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 46, height: 46)
            }
            .buttonStyle(.plain)

            Spacer()

            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    repeating.toggle()
                }
            } label: {
                Image(systemName: "repeat")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(repeating ? Palette.magenta : Color.white.opacity(0.55))
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 30)
        .padding(.top, 12)
    }

    private var playButton: some View {
        Button {
            togglePlay()
        } label: {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Palette.cyan, Palette.violet, Palette.magenta],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 74, height: 74)
                    .shadow(color: Palette.violet.opacity(0.85), radius: 20, x: 0, y: 8)
                    .shadow(color: Palette.cyan.opacity(0.45), radius: 8, x: 0, y: 0)
                Circle()
                    .stroke(Color.white.opacity(0.45), lineWidth: 1)
                    .frame(width: 72, height: 72)
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
                    .offset(x: isPlaying ? 0 : 2)
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(isPlaying ? 1.0 : 0.96)
        .animation(.spring(response: 0.3, dampingFraction: 0.55), value: isPlaying)
    }

    private func togglePlay() {
        if isPlaying {
            pausedAt = Date()
        } else {
            pausedAt = nil
        }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.55)) {
            isPlaying.toggle()
        }
    }

    private func next() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            selectedTrack = (selectedTrack + 1) % tracks.count
        }
    }

    private func previous() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            selectedTrack = (selectedTrack - 1 + tracks.count) % tracks.count
        }
    }

    // MARK: - Up next queue

    private var queuePanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("接下来播放")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.90))
                Spacer()
                Text("共 \(tracks.count) 首 · 28 分钟")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.45))
            }
            HStack(spacing: 8) {
                ForEach(tracks) { track in
                    trackCell(track)
                }
            }
        }
        .padding(12)
        .glassPanel(cornerRadius: 26)
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }

    private func trackCell(_ track: Track) -> some View {
        let isSelected = track.id == selectedTrack
        return Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                selectedTrack = track.id
            }
        } label: {
            HStack(spacing: 7) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: track.coverColors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 38, height: 38)
                    Image(systemName: isSelected ? "waveform" : "music.note")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                        .shadow(color: Color.black.opacity(0.35), radius: 2)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(track.shortTitle)
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                    Text(track.artist)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.50))
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                }
                Spacer(minLength: 0)
            }
            .padding(7)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isSelected ? Color.white.opacity(0.13) : Color.white.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        isSelected ? AnyShapeStyle(Palette.accentGradient) : AnyShapeStyle(Color.white.opacity(0.08)),
                        lineWidth: isSelected ? 1.5 : 1
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ContentView()
}
