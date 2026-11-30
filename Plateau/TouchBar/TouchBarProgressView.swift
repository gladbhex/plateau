//
//  TouchBarProgressView.swift
//  Plateau
//
//  “Plateau Track” — horizon / terrain-inspired progress for the Touch Bar.
//  Visual only; no private API.
//

import AppKit

final class TouchBarProgressView: NSView {
    var progress: Double = 0 {
        didSet { needsDisplay = true }
    }

    var fillColor: NSColor = NSColor(red: 0.42, green: 0.58, blue: 0.46, alpha: 1) {
        didSet { needsDisplay = true }
    }

    override var intrinsicContentSize: NSSize {
        NSSize(width: 168, height: 24)
    }

    override func draw(_ dirtyRect: NSRect) {
        let p = min(max(progress, 0), 1)
        let track = bounds.insetBy(dx: 1, dy: 5)

        // Soft trench / sky band
        let trench = NSBezierPath(roundedRect: track, xRadius: track.height / 2, yRadius: track.height / 2)
        NSColor.labelColor.withAlphaComponent(0.12).setFill()
        trench.fill()

        // Terrain fill grows as a ridge silhouette clipped to progress width
        let fillWidth = max(track.height * 0.9, track.width * CGFloat(p))
        let fillRect = NSRect(x: track.minX, y: track.minY, width: fillWidth, height: track.height)

        NSGraphicsContext.saveGraphicsState()
        let clip = NSBezierPath(roundedRect: track, xRadius: track.height / 2, yRadius: track.height / 2)
        clip.addClip()

        // Base fill capsule
        let base = NSBezierPath(roundedRect: fillRect, xRadius: fillRect.height / 2, yRadius: fillRect.height / 2)
        fillColor.withAlphaComponent(0.92).setFill()
        base.fill()

        // Terrain ridge along the top of the fill (plateau-inspired)
        if fillWidth > track.height {
            let ridge = NSBezierPath()
            let yMid = fillRect.midY
            let yTop = fillRect.maxY - 1.5
            let x0 = fillRect.minX + 4
            let x1 = fillRect.maxX - 3
            ridge.move(to: NSPoint(x: x0, y: yMid))
            ridge.line(to: NSPoint(x: x0 + fillWidth * 0.12, y: yMid - 1))
            ridge.line(to: NSPoint(x: x0 + fillWidth * 0.22, y: yMid + 1.5))
            // Flat crest
            let crestStart = x0 + fillWidth * 0.34
            let crestEnd = min(x1 - 8, x0 + fillWidth * 0.62)
            ridge.line(to: NSPoint(x: crestStart, y: yTop))
            ridge.line(to: NSPoint(x: crestEnd, y: yTop))
            ridge.line(to: NSPoint(x: crestEnd + 6, y: yMid + 1))
            ridge.line(to: NSPoint(x: x1, y: yMid))
            ridge.line(to: NSPoint(x: x1, y: fillRect.minY + 1))
            ridge.line(to: NSPoint(x: x0, y: fillRect.minY + 1))
            ridge.close()
            fillColor.blended(withFraction: 0.25, of: .white)?.setFill()
            ridge.fill()

            // Crest highlight
            let cap = NSBezierPath(
                roundedRect: NSRect(x: crestStart, y: yTop - 1.2, width: max(4, crestEnd - crestStart), height: 2.2),
                xRadius: 1,
                yRadius: 1
            )
            NSColor.white.withAlphaComponent(0.55).setFill()
            cap.fill()
        }

        NSGraphicsContext.restoreGraphicsState()

        // Leading “trailhead” pip
        let pipR: CGFloat = 2.4
        let pipCenter = NSPoint(x: track.minX + pipR + 2, y: track.midY)
        let pip = NSBezierPath(ovalIn: NSRect(x: pipCenter.x - pipR, y: pipCenter.y - pipR, width: pipR * 2, height: pipR * 2))
        NSColor.white.withAlphaComponent(0.85).setFill()
        pip.fill()
    }
}
