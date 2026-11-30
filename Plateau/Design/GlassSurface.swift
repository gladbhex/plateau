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
                        Color(red: 0.10, green: 0.14, blue: 0.16),
                        Color(red: 0.08, green: 0.16, blue: 0.18),
                        accent.opacity(0.18)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            } else {
                LinearGradient(
                    colors: [
                        Color(red: 0.96, green: 0.96, blue: 0.94),
                        PlateauTheme.mist,
                        accent.opacity(0.22)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }

            VStack {
                Spacer()
                MountainMotif()
                    .fill(accent.opacity(colorScheme == .dark ? 0.12 : 0.10))
                    .frame(height: 90)
                    .allowsHitTesting(false)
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
