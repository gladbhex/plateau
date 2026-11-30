//
//  PipView.swift
//  Plateau
//
//  Pip — original sprout micro-mascot with clearer silhouette and expressions.
//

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

    var body: some View {
        Canvas { context, canvasSize in
            let scale = min(canvasSize.width, canvasSize.height) / 72
            context.scaleBy(x: scale, y: scale)
            drawPip(context: context)
        }
        .frame(width: size, height: size)
        .accessibilityLabel(accessibilityLabel)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.28), value: mood)
    }

    private var reduceMotion: Bool {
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

    private func drawPip(context: GraphicsContext) {
        // Soft ground shadow
        context.fill(
            Path(ellipseIn: CGRect(x: 22, y: 62, width: 28, height: 5)),
            with: .color(.primary.opacity(0.08))
        )

        // Pot — tapered, rounded
        var pot = Path()
        pot.move(to: CGPoint(x: 24, y: 48))
        pot.addLine(to: CGPoint(x: 21, y: 61))
        pot.addQuadCurve(to: CGPoint(x: 51, y: 61), control: CGPoint(x: 36, y: 64))
        pot.addLine(to: CGPoint(x: 48, y: 48))
        pot.closeSubpath()
        context.fill(pot, with: .color(Color(red: 0.58, green: 0.42, blue: 0.32)))

        // Soil
        context.fill(
            Path(ellipseIn: CGRect(x: 23, y: 45, width: 26, height: 7)),
            with: .color(Color(red: 0.36, green: 0.28, blue: 0.22))
        )

        // Rim
        context.fill(
            Path(roundedRect: CGRect(x: 21, y: 45, width: 30, height: 5.5), cornerRadius: 2),
            with: .color(Color(red: 0.70, green: 0.54, blue: 0.40))
        )

        // Stem
        var stem = Path()
        stem.move(to: CGPoint(x: 36, y: 47))
        stem.addQuadCurve(to: CGPoint(x: 36, y: 28), control: CGPoint(x: 34.5, y: 38))
        context.stroke(stem, with: .color(PlateauTheme.focus), style: StrokeStyle(lineWidth: 3, lineCap: .round))

        // Leaves — clearer silhouette
        drawLeaf(context: context, rect: CGRect(x: 16, y: 26, width: 16, height: 11), color: PlateauTheme.focusSoft, tilt: -0.35)
        drawLeaf(context: context, rect: CGRect(x: 36, y: 24, width: 16, height: 11), color: PlateauTheme.focus, tilt: 0.35)

        // Sprout bud / head
        let head = Path(ellipseIn: CGRect(x: 27, y: 10, width: 18, height: 18))
        context.fill(head, with: .color(Color(red: 0.94, green: 0.96, blue: 0.91)))
        context.stroke(head, with: .color(PlateauTheme.focus.opacity(0.25)), lineWidth: 1)

        // Tiny sprout tuft
        if mood == .completed || mood == .idle {
            var tuft = Path()
            tuft.move(to: CGPoint(x: 36, y: 10))
            tuft.addQuadCurve(to: CGPoint(x: 36, y: 4), control: CGPoint(x: 33, y: 7))
            context.stroke(tuft, with: .color(PlateauTheme.focus), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }

        drawEyes(context: context)
        drawMouth(context: context)

        if mood == .completed {
            // Soft spark marks
            context.stroke(
                Path { p in
                    p.move(to: CGPoint(x: 18, y: 14))
                    p.addLine(to: CGPoint(x: 21, y: 14))
                    p.move(to: CGPoint(x: 19.5, y: 12.5))
                    p.addLine(to: CGPoint(x: 19.5, y: 15.5))
                },
                with: .color(PlateauTheme.paused.opacity(0.8)),
                lineWidth: 1.2
            )
            context.stroke(
                Path { p in
                    p.move(to: CGPoint(x: 52, y: 16))
                    p.addLine(to: CGPoint(x: 55, y: 16))
                    p.move(to: CGPoint(x: 53.5, y: 14.5))
                    p.addLine(to: CGPoint(x: 53.5, y: 17.5))
                },
                with: .color(PlateauTheme.focusSoft.opacity(0.9)),
                lineWidth: 1.2
            )
        }
    }

    private func drawLeaf(context: GraphicsContext, rect: CGRect, color: Color, tilt: Double) {
        var leaf = Path(ellipseIn: rect)
        context.drawLayer { layer in
            layer.translateBy(x: rect.midX, y: rect.midY)
            layer.rotate(by: .radians(tilt))
            layer.translateBy(x: -rect.midX, y: -rect.midY)
            layer.fill(leaf, with: .color(color))
        }
    }

    private func drawEyes(context: GraphicsContext) {
        switch mood {
        case .breakTime:
            strokeArc(context, from: CGPoint(x: 31, y: 18), to: CGPoint(x: 35, y: 18), control: CGPoint(x: 33, y: 19.8))
            strokeArc(context, from: CGPoint(x: 38, y: 18), to: CGPoint(x: 42, y: 18), control: CGPoint(x: 40, y: 19.8))
        case .focus:
            context.fill(Path(ellipseIn: CGRect(x: 31.4, y: 16.8, width: 2.6, height: 3.4)), with: .color(.primary.opacity(0.88)))
            context.fill(Path(ellipseIn: CGRect(x: 38.4, y: 16.8, width: 2.6, height: 3.4)), with: .color(.primary.opacity(0.88)))
            // Soft brow
            strokeArc(context, from: CGPoint(x: 30.5, y: 16), to: CGPoint(x: 34.5, y: 15.5), control: CGPoint(x: 32.5, y: 14.8))
            strokeArc(context, from: CGPoint(x: 37.5, y: 15.5), to: CGPoint(x: 41.5, y: 16), control: CGPoint(x: 39.5, y: 14.8))
        case .paused:
            context.fill(Path(ellipseIn: CGRect(x: 31.2, y: 17, width: 2.8, height: 2.8)), with: .color(.primary.opacity(0.72)))
            context.fill(Path(ellipseIn: CGRect(x: 38.2, y: 17, width: 2.8, height: 2.8)), with: .color(.primary.opacity(0.72)))
        case .completed:
            context.fill(Path(ellipseIn: CGRect(x: 30.8, y: 16.5, width: 3.2, height: 3.2)), with: .color(.primary.opacity(0.85)))
            context.fill(Path(ellipseIn: CGRect(x: 38.2, y: 16.5, width: 3.2, height: 3.2)), with: .color(.primary.opacity(0.85)))
            // Happy squint highlight
            context.fill(Path(ellipseIn: CGRect(x: 31.4, y: 17, width: 1.1, height: 1.1)), with: .color(.white.opacity(0.85)))
            context.fill(Path(ellipseIn: CGRect(x: 38.8, y: 17, width: 1.1, height: 1.1)), with: .color(.white.opacity(0.85)))
        case .idle:
            context.fill(Path(ellipseIn: CGRect(x: 31, y: 16.5, width: 3, height: 3)), with: .color(.primary.opacity(0.82)))
            context.fill(Path(ellipseIn: CGRect(x: 38.2, y: 16.5, width: 3, height: 3)), with: .color(.primary.opacity(0.82)))
            context.fill(Path(ellipseIn: CGRect(x: 31.7, y: 17, width: 1, height: 1)), with: .color(.white.opacity(0.9)))
            context.fill(Path(ellipseIn: CGRect(x: 38.9, y: 17, width: 1, height: 1)), with: .color(.white.opacity(0.9)))
        }
    }

    private func drawMouth(context: GraphicsContext) {
        var mouth = Path()
        switch mood {
        case .idle:
            mouth.addArc(center: CGPoint(x: 36, y: 22), radius: 2.6, startAngle: .degrees(18), endAngle: .degrees(162), clockwise: false)
        case .focus:
            mouth.move(to: CGPoint(x: 33.5, y: 22.5))
            mouth.addLine(to: CGPoint(x: 38.5, y: 22.5))
        case .breakTime:
            mouth.addArc(center: CGPoint(x: 36, y: 21.5), radius: 2.8, startAngle: .degrees(12), endAngle: .degrees(168), clockwise: false)
        case .paused:
            mouth.addArc(center: CGPoint(x: 36, y: 22.8), radius: 1.8, startAngle: .degrees(40), endAngle: .degrees(140), clockwise: false)
        case .completed:
            mouth.addArc(center: CGPoint(x: 36, y: 21.2), radius: 3.2, startAngle: .degrees(10), endAngle: .degrees(170), clockwise: false)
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
