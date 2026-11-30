#!/usr/bin/env swift
import Cocoa
import Foundation

guard CommandLine.arguments.count >= 2 else {
    fputs("usage: capture_window.swift <output.png>\n", stderr)
    exit(1)
}

let dest = CommandLine.arguments[1]
let options = CGWindowListOption(arrayLiteral: .optionOnScreenOnly, .excludeDesktopElements)
guard let info = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else {
    fputs("no window list\n", stderr)
    exit(1)
}

guard let win = info.first(where: {
    ($0[kCGWindowOwnerName as String] as? String) == "Plateau"
        && ($0[kCGWindowLayer as String] as? Int) == 0
}), let wid = win[kCGWindowNumber as String] as? CGWindowID else {
    fputs("Plateau window not found\n", stderr)
    exit(2)
}

let task = Process()
task.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
task.arguments = ["-x", "-l", String(wid), dest]
try task.run()
task.waitUntilExit()
if task.terminationStatus != 0 {
    fputs("screencapture failed: \(task.terminationStatus)\n", stderr)
    exit(task.terminationStatus)
}
print("wrote \(dest) wid=\(wid)")
