//
//  GlassSurface.swift
//  Plateau
//
//  Liquid Glass on macOS 26+, Material fallback on earlier systems.
//

import SwiftUI

struct GlassSurface<Content: View>: View {
    var cornerRadius: CGFloat = PlateauTheme.cornerRadius
    var padding: CGFloat = 16
    @ViewBuilder var content: () -> Content

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        Group {
            if reduceTransparency || contrast == .increased {
                content()
                    .padding(padding)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(shape.fill(Color(nsColor: .controlBackgroundColor)))
            } else if #available(macOS 26.0, *) {
                content()
                    .padding(padding)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassEffect(.regular, in: shape)
            } else {
                content()
                    .padding(padding)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(shape.fill(.regularMaterial))
            }
        }
    }
}

struct PlateauBackground: View {
    var phase: SessionPhase
    var pausedFrom: SessionPhase?

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        let accent = PlateauTheme.accent(for: phase, pausedFrom: pausedFrom)

        ZStack {
            if reduceTransparency {
                Color(nsColor: .windowBackgroundColor)
            } else if colorScheme == .dark {
                LinearGradient(
                    colors: [
                        Color(red: 0.09, green: 0.12, blue: 0.14),
                        Color(red: 0.07, green: 0.14, blue: 0.16),
                        accent.opacity(0.22)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            } else {
                LinearGradient(
                    colors: [
                        Color(red: 0.97, green: 0.97, blue: 0.95),
                        PlateauTheme.mist,
                        accent.opacity(0.26)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }

            VStack {
                Spacer()
                LandscapeFooter(phase: phase, pausedFrom: pausedFrom, height: 124)
            }
        }
        .ignoresSafeArea()
        .animation(motionAnimation, value: phase)
    }

    private var motionAnimation: Animation? {
        if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            return nil
        }
        return .easeInOut(duration: 0.35)
    }
}
