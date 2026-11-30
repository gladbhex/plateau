//
//  BrandMark.swift
//  Plateau
//
//  Brand mark: illustrated mesa asset for UI; vector paths retained for Touch Bar drawing.
//

import AppKit
import SwiftUI

/// Layered mesa silhouette — used by Touch Bar horizon and lightweight fallbacks.
enum PlateauBrandPaths {
    static func mesa(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let o = rect.origin

        path.move(to: CGPoint(x: o.x + w * 0.02, y: o.y + h))
        path.addLine(to: CGPoint(x: o.x + w * 0.10, y: o.y + h * 0.58))
        path.addLine(to: CGPoint(x: o.x + w * 0.22, y: o.y + h * 0.58))
        path.addLine(to: CGPoint(x: o.x + w * 0.30, y: o.y + h * 0.28))
        path.addLine(to: CGPoint(x: o.x + w * 0.58, y: o.y + h * 0.28))
        path.addLine(to: CGPoint(x: o.x + w * 0.66, y: o.y + h * 0.48))
        path.addLine(to: CGPoint(x: o.x + w * 0.78, y: o.y + h * 0.42))
        path.addLine(to: CGPoint(x: o.x + w * 0.90, y: o.y + h * 0.62))
        path.addLine(to: CGPoint(x: o.x + w * 0.98, y: o.y + h))
        path.closeSubpath()
        return path
    }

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
        case tile
        case plain
        case monochrome
    }

    var body: some View {
        Group {
            switch style {
            case .tile:
                ZStack {
                    RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [accent.opacity(0.20), accent.opacity(0.08)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                        .strokeBorder(accent.opacity(0.28), lineWidth: 1)
                    Image("MesaSage")
                        .resizable()
                        .interpolation(.high)
                        .aspectRatio(contentMode: .fit)
                        .frame(width: size * 0.72, height: size * 0.52)
                        .offset(y: size * 0.04)
                }
                .frame(width: size, height: size)
            case .plain:
                Image("MesaSage")
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: size, height: size * 0.72)
            case .monochrome:
                Image("MesaTemplate")
                    .renderingMode(.template)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
                    .foregroundStyle(accent)
                    .frame(width: size, height: size * 0.72)
            }
        }
        .accessibilityHidden(true)
    }
}

struct LandscapeFooter: View {
    var phase: SessionPhase
    var pausedFrom: SessionPhase?
    var height: CGFloat = 128

    @Environment(\.colorScheme) private var colorScheme

    private var imageName: String {
        switch phase {
        case .breakTime:
            return "LandscapeBreak"
        case .paused:
            return pausedFrom == .breakTime ? "LandscapeBreak" : "LandscapePaused"
        case .focus, .idle:
            return "LandscapeFocus"
        }
    }

    var body: some View {
        // Color.clear establishes bounded layout size so scaledToFill cannot
        // inflate the window's intrinsic width (P05-A.1 overflow root cause).
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay(
                Image(imageName)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFill()
            )
            .clipped()
            .opacity(colorScheme == .dark ? 0.50 : 0.62)
            .mask(
                LinearGradient(
                    colors: [.clear, .black.opacity(0.35), .black.opacity(0.85)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

enum BrandIconRenderer {
    /// Menu bar / Control Strip glyph from the template asset (falls back to vector mesa).
    static func image(size: CGFloat, accent: NSColor, template: Bool = false) -> NSImage {
        if template, let named = NSImage(named: "MesaTemplate") {
            let scaled = NSImage(size: NSSize(width: size, height: size))
            scaled.lockFocus()
            let rect = NSRect(x: 0, y: size * 0.15, width: size, height: size * 0.7)
            named.draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1)
            scaled.unlockFocus()
            scaled.isTemplate = true
            return scaled
        }

        if let named = NSImage(named: "MesaSage") {
            let scaled = NSImage(size: NSSize(width: size, height: size))
            scaled.lockFocus()
            let rect = NSRect(x: 0, y: size * 0.15, width: size, height: size * 0.7)
            named.draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1)
            scaled.unlockFocus()
            return scaled
        }

        let image = NSImage(size: NSSize(width: size, height: size))
        image.lockFocus()
        defer { image.unlockFocus() }
        let rect = NSRect(x: size * 0.08, y: size * 0.18, width: size * 0.84, height: size * 0.62)
        let back = mesaBezier(in: hinterlandRect(rect), hinterland: true)
        (template ? NSColor.black.withAlphaComponent(0.35) : accent.withAlphaComponent(0.35)).setFill()
        back.fill()
        let front = mesaBezier(in: rect, hinterland: false)
        (template ? NSColor.black : accent).setFill()
        front.fill()
        if template { image.isTemplate = true }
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
