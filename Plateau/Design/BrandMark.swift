//
//  BrandMark.swift
//  Plateau
//
//  Cohesive flat-topped plateau mark used across window, menu bar, Touch Bar, and icons.
//

import AppKit
import SwiftUI

/// Layered mesa silhouette — readable from 16pt menu-bar size up to app-icon size.
enum PlateauBrandPaths {
    /// Primary filled plateau (flat crest).
    static func mesa(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let o = rect.origin

        path.move(to: CGPoint(x: o.x + w * 0.02, y: o.y + h))
        path.addLine(to: CGPoint(x: o.x + w * 0.10, y: o.y + h * 0.58))
        path.addLine(to: CGPoint(x: o.x + w * 0.22, y: o.y + h * 0.58))
        path.addLine(to: CGPoint(x: o.x + w * 0.30, y: o.y + h * 0.28))
        // Flat crest — the “plateau”
        path.addLine(to: CGPoint(x: o.x + w * 0.58, y: o.y + h * 0.28))
        path.addLine(to: CGPoint(x: o.x + w * 0.66, y: o.y + h * 0.48))
        path.addLine(to: CGPoint(x: o.x + w * 0.78, y: o.y + h * 0.42))
        path.addLine(to: CGPoint(x: o.x + w * 0.90, y: o.y + h * 0.62))
        path.addLine(to: CGPoint(x: o.x + w * 0.98, y: o.y + h))
        path.closeSubpath()
        return path
    }

    /// Soft hinterland ridge behind the mesa.
    static func hinterland(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let o = rect.origin

        path.move(to: CGPoint(x: o.x, y: o.y + h))
        path.addLine(to: CGPoint(x: o.x + w * 0.18, y: o.y + h * 0.52))
        path.addLine(to: CGPoint(x: o.x + w * 0.36, y: o.y + h * 0.46))
        path.addLine(to: CGPoint(x: o.x + w * 0.55, y: o.y + h * 0.36))
        path.addLine(to: CGPoint(x: o.x + w * 0.72, y: o.y + h * 0.50))
        path.addLine(to: CGPoint(x: o.x + w * 0.88, y: o.y + h * 0.44))
        path.addLine(to: CGPoint(x: o.x + w, y: o.y + h))
        path.closeSubpath()
        return path
    }

    /// Thin crest highlight along the flat top.
    static func crestCap(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let o = rect.origin
        let y = o.y + h * 0.28
        path.move(to: CGPoint(x: o.x + w * 0.30, y: y))
        path.addLine(to: CGPoint(x: o.x + w * 0.58, y: y))
        path.addLine(to: CGPoint(x: o.x + w * 0.58, y: y + h * 0.045))
        path.addLine(to: CGPoint(x: o.x + w * 0.30, y: y + h * 0.045))
        path.closeSubpath()
        return path
    }
}

struct BrandMarkView: View {
    var size: CGFloat = 32
    var accent: Color = PlateauTheme.focus
    var style: Style = .tile

    enum Style {
        case tile      // rounded header badge
        case plain     // mark only
        case monochrome
    }

    var body: some View {
        let mark = ZStack {
            PlateauBrandPaths.hinterland(in: CGRect(x: 0, y: 0, width: 100, height: 70))
                .fill(accent.opacity(style == .monochrome ? 0.35 : 0.28))
            PlateauBrandPaths.mesa(in: CGRect(x: 0, y: 0, width: 100, height: 70))
                .fill(accent)
            PlateauBrandPaths.crestCap(in: CGRect(x: 0, y: 0, width: 100, height: 70))
                .fill(Color.white.opacity(style == .monochrome ? 0.55 : 0.35))
        }
        .frame(width: 100, height: 70)
        .frame(width: size * 0.78, height: size * 0.55)

        Group {
            switch style {
            case .tile:
                ZStack {
                    RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [accent.opacity(0.22), accent.opacity(0.10)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                        .strokeBorder(accent.opacity(0.28), lineWidth: 1)
                    mark
                        .offset(y: size * 0.04)
                }
                .frame(width: size, height: size)
            case .plain, .monochrome:
                mark
                    .frame(width: size, height: size)
            }
        }
        .accessibilityHidden(true)
    }
}

struct LandscapeFooter: View {
    var accent: Color
    var height: CGFloat = 110

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        GeometryReader { geo in
            let rect = CGRect(x: 0, y: 0, width: geo.size.width, height: geo.size.height)
            ZStack(alignment: .bottom) {
                PlateauBrandPaths.hinterland(in: rect)
                    .fill(accent.opacity(colorScheme == .dark ? 0.20 : 0.16))
                PlateauBrandPaths.mesa(in: rect.insetBy(dx: geo.size.width * 0.04, dy: 0))
                    .fill(accent.opacity(colorScheme == .dark ? 0.32 : 0.24))
                // Soft mist band
                LinearGradient(
                    colors: [
                        Color.clear,
                        (colorScheme == .dark ? Color.black.opacity(0.15) : Color.white.opacity(0.35))
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: height * 0.45)
            }
        }
        .frame(height: height)
        .allowsHitTesting(false)
    }
}

enum BrandIconRenderer {
    /// Renders the brand mark into an NSImage (used for menu bar + asset generation).
    static func image(size: CGFloat, accent: NSColor, template: Bool = false) -> NSImage {
        let image = NSImage(size: NSSize(width: size, height: size))
        image.lockFocus()
        defer { image.unlockFocus() }

        let rect = NSRect(x: size * 0.08, y: size * 0.18, width: size * 0.84, height: size * 0.62)

        // Hinterland
        let back = mesaBezier(in: hinterlandRect(rect), hinterland: true)
        (template ? NSColor.black.withAlphaComponent(0.35) : accent.withAlphaComponent(0.35)).setFill()
        back.fill()

        // Mesa
        let front = mesaBezier(in: rect, hinterland: false)
        (template ? NSColor.black : accent).setFill()
        front.fill()

        // Crest
        let crestY = rect.minY + rect.height * 0.72
        let crest = NSBezierPath(
            roundedRect: NSRect(
                x: rect.minX + rect.width * 0.30,
                y: crestY,
                width: rect.width * 0.28,
                height: max(1.2, size * 0.04)
            ),
            xRadius: 1,
            yRadius: 1
        )
        (template ? NSColor.black.withAlphaComponent(0.2) : NSColor.white.withAlphaComponent(0.45)).setFill()
        crest.fill()

        if template {
            image.isTemplate = true
        }
        return image
    }

    private static func hinterlandRect(_ rect: NSRect) -> NSRect {
        rect.insetBy(dx: -rect.width * 0.02, dy: rect.height * 0.08)
    }

    private static func mesaBezier(in rect: NSRect, hinterland: Bool) -> NSBezierPath {
        let path = NSBezierPath()
        let w = rect.width
        let h = rect.height
        let o = rect.origin

        if hinterland {
            path.move(to: NSPoint(x: o.x, y: o.y))
            path.line(to: NSPoint(x: o.x + w * 0.18, y: o.y + h * 0.48))
            path.line(to: NSPoint(x: o.x + w * 0.40, y: o.y + h * 0.40))
            path.line(to: NSPoint(x: o.x + w * 0.62, y: o.y + h * 0.55))
            path.line(to: NSPoint(x: o.x + w * 0.84, y: o.y + h * 0.42))
            path.line(to: NSPoint(x: o.x + w, y: o.y))
        } else {
            path.move(to: NSPoint(x: o.x + w * 0.02, y: o.y))
            path.line(to: NSPoint(x: o.x + w * 0.10, y: o.y + h * 0.42))
            path.line(to: NSPoint(x: o.x + w * 0.22, y: o.y + h * 0.42))
            path.line(to: NSPoint(x: o.x + w * 0.30, y: o.y + h * 0.72))
            path.line(to: NSPoint(x: o.x + w * 0.58, y: o.y + h * 0.72))
            path.line(to: NSPoint(x: o.x + w * 0.66, y: o.y + h * 0.52))
            path.line(to: NSPoint(x: o.x + w * 0.78, y: o.y + h * 0.58))
            path.line(to: NSPoint(x: o.x + w * 0.90, y: o.y + h * 0.38))
            path.line(to: NSPoint(x: o.x + w * 0.98, y: o.y))
        }
        path.close()
        return path
    }
}
