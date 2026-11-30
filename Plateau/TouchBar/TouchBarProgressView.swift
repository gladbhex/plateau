//
//  TouchBarProgressView.swift
//  Plateau
//
//  “Plateau Horizon” — miniature layered terrain track for the Touch Bar.
//  Visual only; no private API. Inspired by supplied touchbar references.
//

import AppKit

final class TouchBarProgressView: NSView {
    var progress: Double = 0 {
        didSet {
            let a = Int((oldValue * 200).rounded())
            let b = Int((progress * 200).rounded())
            if a != b { needsDisplay = true }
        }
    }

    var fillColor: NSColor = NSColor(red: 0.42, green: 0.58, blue: 0.46, alpha: 1) {
        didSet { needsDisplay = true }
    }

    override var intrinsicContentSize: NSSize {
        NSSize(width: 180, height: 26)
    }

    override func draw(_ dirtyRect: NSRect) {
        let p = min(max(progress, 0), 1)
        let track = bounds.insetBy(dx: 1, dy: 4)
        let radius = track.height / 2

        // Dark trench (OLED-friendly)
        let trench = NSBezierPath(roundedRect: track, xRadius: radius, yRadius: radius)
        NSColor.black.withAlphaComponent(0.35).setFill()
        trench.fill()
        NSColor.labelColor.withAlphaComponent(0.08).setStroke()
        trench.lineWidth = 1
        trench.stroke()

        NSGraphicsContext.saveGraphicsState()
        trench.addClip()

        // Unfilled hinterland silhouette (always visible, muted)
        let fullTerrain = terrainPath(in: track, amplitude: track.height * 0.42)
        fillColor.withAlphaComponent(0.18).setFill()
        fullTerrain.fill()

        // Progress-clipped illuminated terrain
        let fillWidth = max(radius * 1.6, track.width * CGFloat(p))
        let fillClip = NSBezierPath(rect: NSRect(x: track.minX, y: track.minY, width: fillWidth, height: track.height))
        fillClip.addClip()

        let lit = terrainPath(in: track, amplitude: track.height * 0.48)
        fillColor.withAlphaComponent(0.92).setFill()
        lit.fill()

        // Soft ridge highlight along crest
        let ridge = crestStroke(in: track, amplitude: track.height * 0.48)
        NSColor.white.withAlphaComponent(0.45).setStroke()
        ridge.lineWidth = 1.2
        ridge.lineCapStyle = .round
        ridge.stroke()

        NSGraphicsContext.restoreGraphicsState()

        // Leading sun / marker at progress edge
        if p > 0.02 {
            let markerX = track.minX + fillWidth - 3
            let markerY = track.midY + track.height * 0.12
            let r: CGFloat = 3.2
            let sun = NSBezierPath(ovalIn: NSRect(x: markerX - r, y: markerY - r, width: r * 2, height: r * 2))
            (fillColor.blended(withFraction: 0.45, of: .white) ?? .white).setFill()
            sun.fill()
            NSColor.white.withAlphaComponent(0.55).setStroke()
            sun.lineWidth = 0.8
            sun.stroke()
        }
    }

    /// Rolling plateau silhouette filling the lower portion of the track.
    private func terrainPath(in track: NSRect, amplitude: CGFloat) -> NSBezierPath {
        let path = NSBezierPath()
        let baseY = track.minY
        let crestY = track.minY + amplitude
        let w = track.width
        let x0 = track.minX

        path.move(to: NSPoint(x: x0, y: baseY))
        path.line(to: NSPoint(x: x0, y: baseY + amplitude * 0.35))
        path.line(to: NSPoint(x: x0 + w * 0.10, y: baseY + amplitude * 0.55))
        path.line(to: NSPoint(x: x0 + w * 0.18, y: baseY + amplitude * 0.52))
        // Flat crest
        path.line(to: NSPoint(x: x0 + w * 0.28, y: crestY))
        path.line(to: NSPoint(x: x0 + w * 0.46, y: crestY))
        path.line(to: NSPoint(x: x0 + w * 0.54, y: baseY + amplitude * 0.62))
        path.line(to: NSPoint(x: x0 + w * 0.66, y: baseY + amplitude * 0.72))
        path.line(to: NSPoint(x: x0 + w * 0.78, y: baseY + amplitude * 0.50))
        path.line(to: NSPoint(x: x0 + w * 0.90, y: baseY + amplitude * 0.58))
        path.line(to: NSPoint(x: x0 + w, y: baseY + amplitude * 0.30))
        path.line(to: NSPoint(x: x0 + w, y: baseY))
        path.close()
        return path
    }

    private func crestStroke(in track: NSRect, amplitude: CGFloat) -> NSBezierPath {
        let path = NSBezierPath()
        let crestY = track.minY + amplitude
        let w = track.width
        let x0 = track.minX
        path.move(to: NSPoint(x: x0 + w * 0.28, y: crestY))
        path.line(to: NSPoint(x: x0 + w * 0.46, y: crestY))
        return path
    }
}
