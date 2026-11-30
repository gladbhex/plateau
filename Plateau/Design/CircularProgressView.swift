//
//  CircularProgressView.swift
//  Plateau
//
//  Timer ring with a subtle plateau crest marker — less generic than a plain stroke.
//

import SwiftUI

struct CircularProgressView: View {
    var progress: Double
    var accent: Color
    var lineWidth: CGFloat = 10

    var body: some View {
        let p = min(max(progress, 0), 1)

        ZStack {
            // Soft outer wash
            Circle()
                .stroke(accent.opacity(0.08), lineWidth: lineWidth + 6)

            // Track
            Circle()
                .stroke(
                    AngularGradient(
                        colors: [accent.opacity(0.12), accent.opacity(0.22), accent.opacity(0.12)],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )

            // Progress
            Circle()
                .trim(from: 0, to: p)
                .stroke(
                    AngularGradient(
                        colors: [accent.opacity(0.75), accent, accent.opacity(0.9)],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(reduceMotion ? nil : .linear(duration: 0.2), value: progress)

            // Plateau crest tick at the progress tip (and at noon when idle)
            crestCap(progress: p == 0 ? 0.001 : p)
        }
        .accessibilityHidden(true)
    }

    private func crestCap(progress: Double) -> some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let radius = (side - lineWidth) / 2
            let angle = Angle.degrees(-90 + 360 * progress)
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let point = CGPoint(
                x: center.x + CGFloat(cos(angle.radians)) * radius,
                y: center.y + CGFloat(sin(angle.radians)) * radius
            )

            // Flat-topped micro mesa at the tip
            RoundedRectangle(cornerRadius: 1.2, style: .continuous)
                .fill(Color.white.opacity(0.9))
                .frame(width: lineWidth * 0.95, height: 3.2)
                .shadow(color: accent.opacity(0.35), radius: 1.5, y: 0.5)
                .position(point)
                .rotationEffect(angle + .degrees(90), anchor: .center)
        }
    }

    private var reduceMotion: Bool {
        NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    }
}
