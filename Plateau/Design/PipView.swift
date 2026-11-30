//
//  PipView.swift
//  Plateau
//
//  Pip — original sprout micro-mascot with lightweight native motion.
//

import AppKit
import SwiftUI

enum PipMood {
    case idle
    case focus
    case breakTime
    case paused
    case completed

    init(phase: SessionPhase, pausedFrom: SessionPhase? = nil, completed: Bool = false) {
        if completed, phase == .idle {
            self = .completed
            return
        }
        switch phase {
        case .idle:
            self = .idle
        case .focus:
            self = .focus
        case .breakTime:
            self = .breakTime
        case .paused:
            self = pausedFrom == .breakTime ? .breakTime : .paused
        }
    }
}

struct PipView: View {
    var mood: PipMood
    var size: CGFloat = 72
    /// When false (or Reduce Motion), Pip stays on static expressions.
    var animationsEnabled: Bool = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        let motionAllowed = animationsEnabled
            && !reduceMotion
            && !systemReduceMotion
            && scenePhase != .background

        Group {
            if motionAllowed {
                TimelineView(.animation(minimumInterval: mood == .paused ? 1.0 : 1.0 / 8.0, paused: false)) { timeline in
                    pipCanvas(date: timeline.date)
                }
            } else {
                pipCanvas(date: nil)
            }
        }
        .frame(width: size, height: size)
        .accessibilityLabel(accessibilityLabel)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.28), value: mood)
    }

    private var systemReduceMotion: Bool {
        NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    }

    private var accessibilityLabel: String {
        switch mood {
        case .idle: return "Pip, waiting"
        case .focus: return "Pip, focusing"
        case .breakTime: return "Pip, resting"
        case .paused: return "Pip, paused"
        case .completed: return "Pip, celebrating"
        }
    }

    private func pipCanvas(date: Date?) -> some View {
        Canvas { context, canvasSize in
            let scale = min(canvasSize.width, canvasSize.height) / 72
            context.scaleBy(x: scale, y: scale)
            let motion = PipMotion.sample(mood: mood, date: date)
            drawPip(context: context, motion: motion)
        }
    }

    private func drawPip(context: GraphicsContext, motion: PipMotion) {
        var context = context
        context.translateBy(x: 0, y: motion.bob)

        // Soft ground shadow
        context.fill(
            Path(ellipseIn: CGRect(x: 22, y: 62, width: 28, height: 5)),
            with: .color(.primary.opacity(0.08))
        )

        // Pot
        var pot = Path()
        pot.move(to: CGPoint(x: 24, y: 48))
        pot.addLine(to: CGPoint(x: 21, y: 61))
        pot.addQuadCurve(to: CGPoint(x: 51, y: 61), control: CGPoint(x: 36, y: 64))
        pot.addLine(to: CGPoint(x: 48, y: 48))
        pot.closeSubpath()
        context.fill(pot, with: .color(Color(red: 0.58, green: 0.42, blue: 0.32)))

        context.fill(
            Path(ellipseIn: CGRect(x: 23, y: 45, width: 26, height: 7)),
            with: .color(Color(red: 0.36, green: 0.28, blue: 0.22))
        )

        context.fill(
            Path(roundedRect: CGRect(x: 21, y: 45, width: 30, height: 5.5), cornerRadius: 2),
            with: .color(Color(red: 0.70, green: 0.54, blue: 0.40))
        )

        // Stem
        var stem = Path()
        stem.move(to: CGPoint(x: 36, y: 47))
        stem.addQuadCurve(
            to: CGPoint(x: 36 + motion.sway, y: 28),
            control: CGPoint(x: 34.5 + motion.sway * 0.5, y: 38)
        )
        context.stroke(stem, with: .color(PlateauTheme.focus), style: StrokeStyle(lineWidth: 3, lineCap: .round))

        drawLeaf(
            context: context,
            rect: CGRect(x: 16 + motion.sway, y: 26 + motion.bob * 0.3, width: 16, height: 11),
            color: PlateauTheme.focusSoft,
            tilt: -0.35 + motion.leafTilt
        )
        drawLeaf(
            context: context,
            rect: CGRect(x: 36 + motion.sway, y: 24 + motion.bob * 0.3, width: 16, height: 11),
            color: PlateauTheme.focus,
            tilt: 0.35 - motion.leafTilt
        )

        let headX = 27 + motion.sway
        let head = Path(ellipseIn: CGRect(x: headX, y: 10, width: 18, height: 18))
        context.fill(head, with: .color(Color(red: 0.94, green: 0.96, blue: 0.91)))
        context.stroke(head, with: .color(PlateauTheme.focus.opacity(0.25)), lineWidth: 1)

        if mood == .completed || mood == .idle {
            var tuft = Path()
            tuft.move(to: CGPoint(x: 36 + motion.sway, y: 10))
            tuft.addQuadCurve(
                to: CGPoint(x: 36 + motion.sway, y: 4 - motion.celebrate),
                control: CGPoint(x: 33 + motion.sway, y: 7)
            )
            context.stroke(tuft, with: .color(PlateauTheme.focus), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }

        drawEyes(context: context, motion: motion, headX: headX)
        drawMouth(context: context, headX: headX)

        if mood == .completed {
            context.stroke(
                Path { p in
                    p.move(to: CGPoint(x: 18, y: 14 - motion.celebrate))
                    p.addLine(to: CGPoint(x: 21, y: 14 - motion.celebrate))
                    p.move(to: CGPoint(x: 19.5, y: 12.5 - motion.celebrate))
                    p.addLine(to: CGPoint(x: 19.5, y: 15.5 - motion.celebrate))
                },
                with: .color(PlateauTheme.paused.opacity(0.8)),
                lineWidth: 1.2
            )
            context.stroke(
                Path { p in
                    p.move(to: CGPoint(x: 52, y: 16 - motion.celebrate * 0.6))
                    p.addLine(to: CGPoint(x: 55, y: 16 - motion.celebrate * 0.6))
                    p.move(to: CGPoint(x: 53.5, y: 14.5 - motion.celebrate * 0.6))
                    p.addLine(to: CGPoint(x: 53.5, y: 17.5 - motion.celebrate * 0.6))
                },
                with: .color(PlateauTheme.focusSoft.opacity(0.9)),
                lineWidth: 1.2
            )
        }
    }

    private func drawLeaf(context: GraphicsContext, rect: CGRect, color: Color, tilt: Double) {
        let leaf = Path(ellipseIn: rect)
        context.drawLayer { layer in
            layer.translateBy(x: rect.midX, y: rect.midY)
            layer.rotate(by: .radians(tilt))
            layer.translateBy(x: -rect.midX, y: -rect.midY)
            layer.fill(leaf, with: .color(color))
        }
    }

    private func drawEyes(context: GraphicsContext, motion: PipMotion, headX: CGFloat) {
        let lx = headX + 4.4
        let rx = headX + 11.4
        if motion.blink {
            strokeArc(context, from: CGPoint(x: lx, y: 18), to: CGPoint(x: lx + 4, y: 18), control: CGPoint(x: lx + 2, y: 19.5))
            strokeArc(context, from: CGPoint(x: rx, y: 18), to: CGPoint(x: rx + 4, y: 18), control: CGPoint(x: rx + 2, y: 19.5))
            return
        }

        switch mood {
        case .breakTime:
            strokeArc(context, from: CGPoint(x: lx, y: 18), to: CGPoint(x: lx + 4, y: 18), control: CGPoint(x: lx + 2, y: 19.8))
            strokeArc(context, from: CGPoint(x: rx, y: 18), to: CGPoint(x: rx + 4, y: 18), control: CGPoint(x: rx + 2, y: 19.8))
        case .focus:
            context.fill(Path(ellipseIn: CGRect(x: lx + 0.4, y: 16.8, width: 2.6, height: 3.4)), with: .color(.primary.opacity(0.88)))
            context.fill(Path(ellipseIn: CGRect(x: rx + 0.4, y: 16.8, width: 2.6, height: 3.4)), with: .color(.primary.opacity(0.88)))
            strokeArc(context, from: CGPoint(x: lx - 0.5, y: 16), to: CGPoint(x: lx + 3.5, y: 15.5), control: CGPoint(x: lx + 1.5, y: 14.8))
            strokeArc(context, from: CGPoint(x: rx - 0.5, y: 15.5), to: CGPoint(x: rx + 3.5, y: 16), control: CGPoint(x: rx + 1.5, y: 14.8))
        case .paused:
            context.fill(Path(ellipseIn: CGRect(x: lx + 0.2, y: 17, width: 2.8, height: 2.8)), with: .color(.primary.opacity(0.72)))
            context.fill(Path(ellipseIn: CGRect(x: rx + 0.2, y: 17, width: 2.8, height: 2.8)), with: .color(.primary.opacity(0.72)))
        case .completed:
            context.fill(Path(ellipseIn: CGRect(x: lx - 0.2, y: 16.5, width: 3.2, height: 3.2)), with: .color(.primary.opacity(0.85)))
            context.fill(Path(ellipseIn: CGRect(x: rx - 0.2, y: 16.5, width: 3.2, height: 3.2)), with: .color(.primary.opacity(0.85)))
            context.fill(Path(ellipseIn: CGRect(x: lx + 0.4, y: 17, width: 1.1, height: 1.1)), with: .color(.white.opacity(0.85)))
            context.fill(Path(ellipseIn: CGRect(x: rx + 0.4, y: 17, width: 1.1, height: 1.1)), with: .color(.white.opacity(0.85)))
        case .idle:
            context.fill(Path(ellipseIn: CGRect(x: lx, y: 16.5, width: 3, height: 3)), with: .color(.primary.opacity(0.82)))
            context.fill(Path(ellipseIn: CGRect(x: rx + 0.2, y: 16.5, width: 3, height: 3)), with: .color(.primary.opacity(0.82)))
            context.fill(Path(ellipseIn: CGRect(x: lx + 0.7, y: 17, width: 1, height: 1)), with: .color(.white.opacity(0.9)))
            context.fill(Path(ellipseIn: CGRect(x: rx + 0.9, y: 17, width: 1, height: 1)), with: .color(.white.opacity(0.9)))
        }
    }

    private func drawMouth(context: GraphicsContext, headX: CGFloat) {
        let cx = headX + 9
        var mouth = Path()
        switch mood {
        case .idle:
            mouth.addArc(center: CGPoint(x: cx, y: 22), radius: 2.6, startAngle: .degrees(18), endAngle: .degrees(162), clockwise: false)
        case .focus:
            mouth.move(to: CGPoint(x: cx - 2.5, y: 22.5))
            mouth.addLine(to: CGPoint(x: cx + 2.5, y: 22.5))
        case .breakTime:
            mouth.addArc(center: CGPoint(x: cx, y: 21.5), radius: 2.8, startAngle: .degrees(12), endAngle: .degrees(168), clockwise: false)
        case .paused:
            mouth.addArc(center: CGPoint(x: cx, y: 22.8), radius: 1.8, startAngle: .degrees(40), endAngle: .degrees(140), clockwise: false)
        case .completed:
            mouth.addArc(center: CGPoint(x: cx, y: 21.2), radius: 3.2, startAngle: .degrees(10), endAngle: .degrees(170), clockwise: false)
        }
        context.stroke(mouth, with: .color(.primary.opacity(0.7)), style: StrokeStyle(lineWidth: 1.25, lineCap: .round))
    }

    private func strokeArc(_ context: GraphicsContext, from: CGPoint, to: CGPoint, control: CGPoint) {
        var path = Path()
        path.move(to: from)
        path.addQuadCurve(to: to, control: control)
        context.stroke(path, with: .color(.primary.opacity(0.75)), style: StrokeStyle(lineWidth: 1.3, lineCap: .round))
    }
}

private struct PipMotion {
    var bob: CGFloat = 0
    var sway: CGFloat = 0
    var leafTilt: Double = 0
    var blink: Bool = false
    var celebrate: CGFloat = 0

    static func sample(mood: PipMood, date: Date?) -> PipMotion {
        guard let date else { return PipMotion() }
        let t = date.timeIntervalSinceReferenceDate

        switch mood {
        case .idle:
            let bob = CGFloat(sin(t * 1.4) * 1.2)
            let blinkWindow = t.truncatingRemainder(dividingBy: 4.2)
            return PipMotion(bob: bob, sway: CGFloat(sin(t * 0.9) * 0.4), leafTilt: sin(t * 1.1) * 0.04, blink: blinkWindow < 0.12)
        case .focus:
            return PipMotion(
                bob: CGFloat(sin(t * 2.2) * 0.55),
                sway: CGFloat(sin(t * 1.6) * 0.7),
                leafTilt: sin(t * 1.8) * 0.03,
                blink: t.truncatingRemainder(dividingBy: 5.5) < 0.1
            )
        case .breakTime:
            return PipMotion(
                bob: CGFloat(sin(t * 0.9) * 1.6),
                sway: CGFloat(sin(t * 0.7) * 0.35),
                leafTilt: sin(t * 0.8) * 0.05,
                blink: false
            )
        case .paused:
            return PipMotion(bob: 0, sway: 0, leafTilt: 0, blink: false)
        case .completed:
            let pulse = abs(sin(t * 4.0))
            return PipMotion(
                bob: CGFloat(pulse * -2.2),
                sway: CGFloat(sin(t * 3.0) * 0.8),
                leafTilt: sin(t * 3.2) * 0.08,
                blink: false,
                celebrate: CGFloat(pulse * 2.5)
            )
        }
    }
}
