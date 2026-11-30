//
//  TouchBarProgressView.swift
//  Plateau
//
//  Lightweight custom progress for OLED contrast — no private API.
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
        NSSize(width: 150, height: 18)
    }

    override func draw(_ dirtyRect: NSRect) {
        let bounds = self.bounds.insetBy(dx: 1, dy: 4)
        let radius = bounds.height / 2

        let track = NSBezierPath(roundedRect: bounds, xRadius: radius, yRadius: radius)
        NSColor.labelColor.withAlphaComponent(0.18).setFill()
        track.fill()

        let width = max(bounds.height, bounds.width * CGFloat(min(max(progress, 0), 1)))
        var fillRect = bounds
        fillRect.size.width = width
        let fill = NSBezierPath(roundedRect: fillRect, xRadius: radius, yRadius: radius)
        fillColor.setFill()
        fill.fill()
    }
}
