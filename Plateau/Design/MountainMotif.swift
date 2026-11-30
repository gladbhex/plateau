//
//  MountainMotif.swift
//  Plateau
//
//  Flat-topped plateau / mesa motif — original vector paths.
//

import SwiftUI

struct MountainMotif: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height

        path.move(to: CGPoint(x: 0, y: h))
        path.addLine(to: CGPoint(x: w * 0.08, y: h * 0.62))
        path.addLine(to: CGPoint(x: w * 0.18, y: h * 0.62))
        path.addLine(to: CGPoint(x: w * 0.28, y: h * 0.38))
        // Flat plateau top
        path.addLine(to: CGPoint(x: w * 0.52, y: h * 0.38))
        path.addLine(to: CGPoint(x: w * 0.62, y: h * 0.55))
        path.addLine(to: CGPoint(x: w * 0.78, y: h * 0.48))
        path.addLine(to: CGPoint(x: w * 0.92, y: h * 0.68))
        path.addLine(to: CGPoint(x: w, y: h))
        path.closeSubpath()
        return path
    }
}

struct PlateauMark: View {
    var size: CGFloat = 28
    var color: Color = PlateauTheme.focus

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                .fill(color.opacity(0.18))
                .frame(width: size, height: size)

            MountainMotif()
                .fill(color)
                .frame(width: size * 0.72, height: size * 0.52)
                .offset(y: size * 0.06)
        }
        .accessibilityHidden(true)
    }
}
