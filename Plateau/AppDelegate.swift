//
//  AppDelegate.swift
//  Plateau
//

import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var welcomeWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        configureStatusItem()
        attachStandardTouchBarToApplication()
        showWelcomeWindow()
    }

    func applicationWillTerminate(_ notification: Notification) {
        BackgroundTouchBarController.shared.dismiss()
        TestAnimationController.shared.stop()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Keep running from the menu bar after the welcome window is closed.
        false
    }

    private func configureStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = item.button {
            button.title = "⛰"
            button.toolTip = "Plateau — A little space to focus."
            button.action = #selector(statusItemClicked(_:))
            button.target = self
        }
        statusItem = item
    }

    @objc private func statusItemClicked(_ sender: Any?) {
        showWelcomeWindow()
    }

    func showWelcomeWindow() {
        if let welcomeWindow, welcomeWindow.isVisible {
            welcomeWindow.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let rootView = ContentView()
            .frame(minWidth: 520, minHeight: 560)

        let hosting = NSHostingController(rootView: rootView)
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 560, height: 620),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "Plateau"
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.contentViewController = hosting
        window.center()
        window.makeKeyAndOrderFront(nil)
        welcomeWindow = window
        NSApp.activate(ignoringOtherApps: true)
    }

    private func attachStandardTouchBarToApplication() {
        // Application-level Touch Bar for when Plateau is frontmost.
        NSApplication.shared.touchBar = StandardTouchBarController.shared.makeTouchBar()
    }
}
