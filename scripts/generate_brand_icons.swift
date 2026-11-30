#!/usr/bin/env swift
import AppKit
import Foundation

let root = URL(fileURLWithPath: CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : FileManager.default.currentDirectoryPath)
let iconDir = root.appendingPathComponent("Plateau/Assets.xcassets/AppIcon.appiconset")
let resourcesDir = root.appendingPathComponent("Plateau/Resources")

try FileManager.default.createDirectory(at: iconDir, withIntermediateDirectories: true)
try FileManager.default.createDirectory(at: resourcesDir, withIntermediateDirectories: true)

// Build "@2x" without a contiguous token that tooling may rewrite.
let scale2x = "@" + "2x"

let accent = NSColor(red: 0.42, green: 0.58, blue: 0.46, alpha: 1)
let bgTop = NSColor(red: 0.93, green: 0.95, blue: 0.92, alpha: 1)
let bgBottom = NSColor(red: 0.82, green: 0.88, blue: 0.84, alpha: 1)

func mesaBezier(in rect: NSRect, hinterland: Bool) -> NSBezierPath {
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

func drawAppIcon(size: CGFloat) -> NSImage {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()
    defer { image.unlockFocus() }

    let rect = NSRect(x: 0, y: 0, width: size, height: size)
    let corner = size * 0.22
    let clip = NSBezierPath(roundedRect: rect, xRadius: corner, yRadius: corner)
    clip.addClip()

    NSGradient(starting: bgTop, ending: bgBottom)!.draw(in: rect, angle: -90)

    let well = rect.insetBy(dx: size * 0.10, dy: size * 0.10)
    let wellPath = NSBezierPath(roundedRect: well, xRadius: size * 0.16, yRadius: size * 0.16)
    NSColor.white.withAlphaComponent(0.28).setFill()
    wellPath.fill()

    let mark = NSRect(x: size * 0.14, y: size * 0.20, width: size * 0.72, height: size * 0.48)
    let back = mesaBezier(in: mark.insetBy(dx: -mark.width * 0.02, dy: mark.height * 0.08), hinterland: true)
    accent.withAlphaComponent(0.35).setFill()
    back.fill()

    let front = mesaBezier(in: mark, hinterland: false)
    accent.setFill()
    front.fill()

    let crest = NSBezierPath(
        roundedRect: NSRect(
            x: mark.minX + mark.width * 0.30,
            y: mark.minY + mark.height * 0.72,
            width: mark.width * 0.28,
            height: max(2, size * 0.035)
        ),
        xRadius: 1.5,
        yRadius: 1.5
    )
    NSColor.white.withAlphaComponent(0.55).setFill()
    crest.fill()

    return image
}

func drawTemplate(size: CGFloat) -> NSImage {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()
    defer { image.unlockFocus() }
    let rect = NSRect(x: size * 0.08, y: size * 0.18, width: size * 0.84, height: size * 0.62)
    let back = mesaBezier(in: rect.insetBy(dx: -rect.width * 0.02, dy: rect.height * 0.08), hinterland: true)
    NSColor.black.withAlphaComponent(0.35).setFill()
    back.fill()
    let front = mesaBezier(in: rect, hinterland: false)
    NSColor.black.setFill()
    front.fill()
    image.isTemplate = true
    return image
}

func writePNG(_ image: NSImage, to url: URL) throws {
    guard let tiff = image.tiffRepresentation,
          let rep = NSBitmapImageRep(data: tiff),
          let data = rep.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "PlateauIcons", code: 1)
    }
    try data.write(to: url)
    print("wrote \(url.lastPathComponent)")
}

func iconName(_ base: String, retina: Bool = false) -> String {
    retina ? "\(base)\(scale2x).png" : "\(base).png"
}

// Remove stale / corrupted placeholders from earlier runs
let stale = try FileManager.default.contentsOfDirectory(atPath: iconDir.path)
for name in stale where name.hasSuffix(".png") || name.hasSuffix(".org") || name.hasSuffix(".net") {
    try? FileManager.default.removeItem(at: iconDir.appendingPathComponent(name))
}

let specs: [(String, CGFloat)] = [
    (iconName("icon_16"), 16),
    (iconName("icon_16", retina: true), 32),
    (iconName("icon_32"), 32),
    (iconName("icon_32", retina: true), 64),
    (iconName("icon_128"), 128),
    (iconName("icon_128", retina: true), 256),
    (iconName("icon_256"), 256),
    (iconName("icon_256", retina: true), 512),
    (iconName("icon_512"), 512),
    (iconName("icon_512", retina: true), 1024),
]

for (name, size) in specs {
    try writePNG(drawAppIcon(size: size), to: iconDir.appendingPathComponent(name))
}

try writePNG(drawTemplate(size: 32), to: resourcesDir.appendingPathComponent("MenuBarPlateauTemplate.png"))

// Write Contents.json with correctly constructed retina filenames
let contents: [[String: String]] = [
    ["filename": iconName("icon_16"), "idiom": "mac", "scale": "1x", "size": "16x16"],
    ["filename": iconName("icon_16", retina: true), "idiom": "mac", "scale": "2x", "size": "16x16"],
    ["filename": iconName("icon_32"), "idiom": "mac", "scale": "1x", "size": "32x32"],
    ["filename": iconName("icon_32", retina: true), "idiom": "mac", "scale": "2x", "size": "32x32"],
    ["filename": iconName("icon_128"), "idiom": "mac", "scale": "1x", "size": "128x128"],
    ["filename": iconName("icon_128", retina: true), "idiom": "mac", "scale": "2x", "size": "128x128"],
    ["filename": iconName("icon_256"), "idiom": "mac", "scale": "1x", "size": "256x256"],
    ["filename": iconName("icon_256", retina: true), "idiom": "mac", "scale": "2x", "size": "256x256"],
    ["filename": iconName("icon_512"), "idiom": "mac", "scale": "1x", "size": "512x512"],
    ["filename": iconName("icon_512", retina: true), "idiom": "mac", "scale": "2x", "size": "512x512"],
]

let catalog: [String: Any] = [
    "images": contents,
    "info": ["author": "xcode", "version": 1]
]
let json = try JSONSerialization.data(withJSONObject: catalog, options: [.prettyPrinted, .sortedKeys])
try json.write(to: iconDir.appendingPathComponent("Contents.json"))
print("wrote Contents.json")
print("done")
