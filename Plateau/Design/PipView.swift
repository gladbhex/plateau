//
//  PipView.swift
//  Plateau
//
//  Simple original sprout companion — static expressions for P03.
//

import SwiftUI

enum PipMood {
    case idle
    case focus
    case breakTime
    case paused

    init(phase: SessionPhase, pausedFrom: SessionPhase? = nil) {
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
    var size: CGFloat = 56

    var body: some View {
        Canvas { context, canvasSize in
            let scale = min(canvasSize.width, canvasSize.height) / 56
            context.scaleBy(x: scale, y: scale)

            // Pot
            var pot = Path()
            pot.move(to: CGPoint(x: 18, y: 40))
            pot.addLine(to: CGPoint(x: 16, y: 50))
            pot.addLine(to: CGPoint(x: 40, y: 50))
            pot.addLine(to: CGPoint(x: 38, y: 40))
            pot.closeSubpath()
            context.fill(pot, with: .color(Color(red: 0.62, green: 0.48, blue: 0.36)))

            var rim = Path(roundedRect: CGRect(x: 15, y: 37, width: 26, height: 5), cornerRadius: 2)
            context.fill(rim, with: .color(Color(red: 0.70, green: 0.55, blue: 0.42)))

            // Stem
            var stem = Path()
            stem.move(to: CGPoint(x: 28, y: 38))
            stem.addQuadCurve(to: CGPoint(x: 28, y: 22), control: CGPoint(x: 27, y: 30))
            context.stroke(stem, with: .color(PlateauTheme.focus), lineWidth: 2.5)

            // Leaves
            let leafColor = PlateauTheme.focusSoft
            var leftLeaf = Path(ellipseIn: CGRect(x: 14, y: 20, width: 14, height: 9))
            var rightLeaf = Path(ellipseIn: CGRect(x: 28, y: 18, width: 14, height: 9))
            context.fill(leftLeaf, with: .color(leafColor))
            context.fill(rightLeaf, with: .color(PlateauTheme.focus))

            // Face (head bulb)
            let head = Path(ellipseIn: CGRect(x: 21, y: 8, width: 14, height: 14))
            context.fill(head, with: .color(Color(red: 0.93, green: 0.95, blue: 0.90)))

            drawEyes(context: context)
            drawMouth(context: context)
        }
        .frame(width: size, height: size)
        .accessibilityLabel(accessibilityLabel)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: mood)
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
        }
    }

    private func drawEyes(context: GraphicsContext) {
        switch mood {
        case .breakTime:
            // Closed eyes
            var left = Path()
            left.move(to: CGPoint(x: 24, y: 14))
            left.addQuadCurve(to: CGPoint(x: 27, y: 14), control: CGPoint(x: 25.5, y: 15.5))
            var right = Path()
            right.move(to: CGPoint(x: 29, y: 14))
            right.addQuadCurve(to: CGPoint(x: 32, y: 14), control: CGPoint(x: 30.5, y: 15.5))
            context.stroke(left, with: .color(.primary.opacity(0.7)), lineWidth: 1.2)
            context.stroke(right, with: .color(.primary.opacity(0.7)), lineWidth: 1.2)
        case .focus:
            // Slightly narrowed / concentrating
            context.fill(Path(ellipseIn: CGRect(x: 24.5, y: 13.5, width: 2.2, height: 2.8)), with: .color(.primary.opacity(0.85)))
            context.fill(Path(ellipseIn: CGRect(x: 29.5, y: 13.5, width: 2.2, height: 2.8)), with: .color(.primary.opacity(0.85)))
        case .paused:
            context.fill(Path(ellipseIn: CGRect(x: 24.2, y: 13.2, width: 2.6, height: 2.6)), with: .color(.primary.opacity(0.75)))
            context.fill(Path(ellipseIn: CGRect(x: 29.2, y: 13.2, width: 2.6, height: 2.6)), with: .color(.primary.opacity(0.75)))
        case .idle:
            context.fill(Path(ellipseIn: CGRect(x: 24, y: 13, width: 2.8, height: 2.8)), with: .color(.primary.opacity(0.8)))
            context.fill(Path(ellipseIn: CGRect(x: 29.2, y: 13, width: 2.8, height: 2.8)), with: .color(.primary.opacity(0.8)))
        }
    }

    private func drawMouth(context: GraphicsContext) {
        var mouth = Path()
        switch mood {
        case .idle:
            mouth.addArc(center: CGPoint(x: 28, y: 17.5), radius: 2.2, startAngle: .degrees(20), endAngle: .degrees(160), clockwise: false)
        case .focus:
            mouth.move(to: CGPoint(x: 26.5, y: 18))
            mouth.addLine(to: CGPoint(x: 29.5, y: 18))
        case .breakTime:
            mouth.addArc(center: CGPoint(x: 28, y: 17), radius: 2.4, startAngle: .degrees(15), endAngle: .degrees(165), clockwise: false)
        case .paused:
            mouth.addArc(center: CGPoint(x: 28, y: 18), radius: 1.6, startAngle: .degrees(30), endAngle: .degrees(150), clockwise: false)
        }
        context.stroke(mouth, with: .color(.primary.opacity(0.65)), lineWidth: 1.1)
    }
}
