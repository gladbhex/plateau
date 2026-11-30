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
    private var sessionObserver: NSObjectProtocol?
    /// When true, Plateau may become active (user opened the window from the menu bar).
    private var allowActivation = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Menu-bar companion by default — reduces Touch Bar–driven activation.
        NSApp.setActivationPolicy(.accessory)
        configureStatusItem()
        attachStandardTouchBarToApplication()
        observeSessionChanges()

        if PlateauPreferences.shared.autoEnableTouchBar,
           BackgroundTouchBarController.shared.isAPIAvailable {
            BackgroundTouchBarController.shared.enable(presentModal: true)
        }

        showWelcomeWindow()
    }

    func applicationWillTerminate(_ notification: Notification) {
        BackgroundTouchBarController.shared.teardown()
        FocusSessionController.shared.stop()
        TestAnimationController.shared.stop()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        // If activation was not requested (e.g. Touch Bar tap), drop back to accessory
        // so Cursor/Safari keep keyboard focus and on-screen primacy.
        guard !allowActivation else { return }
        let windowVisible = welcomeWindow?.isVisible == true
        if !windowVisible {
            NSApp.setActivationPolicy(.accessory)
        }
    }

    private func observeSessionChanges() {
        sessionObserver = NotificationCenter.default.addObserver(
            forName: .plateauSessionDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refreshStatusItemTitle()
            }
        }
    }

    private func configureStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = item.button {
            button.title = "⛰"
            button.toolTip = "Plateau — A little space to focus."
        }

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Open Plateau", action: #selector(openPlateauMenu(_:)), keyEquivalent: "o"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Start Focus", action: #selector(startFocusMenu(_:)), keyEquivalent: "s"))
        menu.addItem(NSMenuItem(title: "Play / Pause", action: #selector(toggleSessionMenu(_:)), keyEquivalent: "p"))
        menu.addItem(NSMenuItem(title: "Skip Phase", action: #selector(skipSessionMenu(_:)), keyEquivalent: "n"))
        menu.addItem(NSMenuItem(title: "Stop", action: #selector(stopSessionMenu(_:)), keyEquivalent: "."))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Show Touch Bar", action: #selector(showTouchBarMenu(_:)), keyEquivalent: "t"))
        menu.addItem(NSMenuItem(title: "Dismiss Touch Bar", action: #selector(dismissTouchBarMenu(_:)), keyEquivalent: "d"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit Plateau", action: #selector(quitMenu(_:)), keyEquivalent: "q"))
        item.menu = menu
        statusItem = item
        refreshStatusItemTitle()
    }

    private func refreshStatusItemTitle() {
        statusItem?.button?.title = FocusSessionController.shared.menuBarTitle
    }

    @objc private func openPlateauMenu(_ sender: Any?) {
        showWelcomeWindow()
    }

    @objc private func startFocusMenu(_ sender: Any?) {
        FocusSessionController.shared.startFocus()
    }

    @objc private func toggleSessionMenu(_ sender: Any?) {
        FocusSessionController.shared.togglePlayPause()
    }

    @objc private func skipSessionMenu(_ sender: Any?) {
        FocusSessionController.shared.skip()
    }

    @objc private func stopSessionMenu(_ sender: Any?) {
        FocusSessionController.shared.stop()
    }

    @objc private func showTouchBarMenu(_ sender: Any?) {
        BackgroundTouchBarController.shared.enable(presentModal: true)
    }

    @objc private func dismissTouchBarMenu(_ sender: Any?) {
        BackgroundTouchBarController.shared.dismissModalKeepingControlStrip()
    }

    @objc private func quitMenu(_ sender: Any?) {
        NSApp.terminate(nil)
    }

    func showWelcomeWindow() {
        allowActivation = true
        NSApp.setActivationPolicy(.regular)

        if let welcomeWindow, welcomeWindow.isVisible {
            welcomeWindow.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                self?.allowActivation = false
            }
            return
        }

        let rootView = ContentView()
            .frame(minWidth: 520, minHeight: 600)

        let hosting = NSHostingController(rootView: rootView)
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 560, height: 640),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "Plateau"
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.contentViewController = hosting
        window.delegate = self
        window.center()
        window.makeKeyAndOrderFront(nil)
        welcomeWindow = window
        NSApp.activate(ignoringOtherApps: true)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.allowActivation = false
        }
    }

    private func attachStandardTouchBarToApplication() {
        NSApplication.shared.touchBar = StandardTouchBarController.shared.makeTouchBar()
    }
}

extension AppDelegate: NSWindowDelegate {
    func windowWillClose(_ notification: Notification) {
        // Return to menu-bar companion mode so Touch Bar use does not keep Plateau active.
        allowActivation = false
        NSApp.setActivationPolicy(.accessory)
    }
}
