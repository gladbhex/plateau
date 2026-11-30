//
//  AppDelegate.swift
//  Plateau
//

import AppKit
import Carbon
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var welcomeWindow: NSWindow?
    private var sessionObserver: NSObjectProtocol?
    /// When true, Plateau may become active (user opened the window from the menu bar).
    private var allowActivation = false

    #if DEBUG
    private var debugCommandObserver: NSObjectProtocol?
    #endif

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Menu-bar companion by default — reduces Touch Bar–driven activation.
        NSApp.setActivationPolicy(.accessory)
        configureStatusItem()
        attachStandardTouchBarToApplication()
        observeSessionChanges()
        #if DEBUG
        observeDebugCommands()
        #endif

        LaunchAtLoginController.shared.refresh()

        if PlateauPreferences.shared.autoEnableTouchBar,
           BackgroundTouchBarController.shared.isAPIAvailable {
            BackgroundTouchBarController.shared.enable(presentModal: true)
        }

        // Login-item launches stay in the menu bar; no forced main window.
        if !Self.launchedAsLoginItem {
            showWelcomeWindow()
        }
    }

    #if DEBUG
    /// Debug-only automation hook for local screenshots / validation (no network).
    private func observeDebugCommands() {
        debugCommandObserver = DistributedNotificationCenter.default().addObserver(
            forName: Notification.Name("dev.arkmedes.plateau.command"),
            object: nil,
            queue: .main
        ) { notification in
            Task { @MainActor in
                let command = (notification.userInfo?["cmd"] as? String)
                    ?? (notification.object as? String)
                    ?? ""
                switch command {
                case "start":
                    FocusSessionController.shared.startFocus()
                case "pause":
                    FocusSessionController.shared.pause()
                case "resume":
                    FocusSessionController.shared.resume()
                case "skip":
                    FocusSessionController.shared.skip()
                case "stop":
                    FocusSessionController.shared.stop()
                case "open":
                    AppDelegate.sharedShowWindow()
                case "settings":
                    AppDelegate.sharedShowWindow()
                    NotificationCenter.default.post(name: .plateauOpenSettings, object: nil)
                case "about":
                    AppDelegate.sharedShowWindow()
                    NotificationCenter.default.post(name: .plateauOpenAbout, object: nil)
                default:
                    break
                }
            }
        }
    }
    #endif

    /// True when macOS opened the app as a login item.
    private static var launchedAsLoginItem: Bool {
        guard let event = NSAppleEventManager.shared().currentAppleEvent,
              event.eventID == AEEventID(kAEOpenApplication),
              let prop = event.paramDescriptor(forKeyword: AEKeyword(keyAEPropData)) else {
            return false
        }
        return prop.enumCodeValue == AEKeyword(keyAELaunchedAsLogInItem)
    }

    static func sharedShowWindow() {
        if let delegate = NSApp.delegate as? AppDelegate {
            delegate.showWelcomeWindow()
        }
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
                self?.refreshStatusItem()
            }
        }
    }

    private func configureStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = item.button {
            button.toolTip = "Plateau — A little space to focus."
            button.imagePosition = .imageLeading
        }
        statusItem = item
        rebuildMenu()
        refreshStatusItem()
    }

    private func rebuildMenu() {
        guard let statusItem else { return }
        let session = FocusSessionController.shared
        let menu = NSMenu()

        let header = NSMenuItem(
            title: "Plateau · \(session.statusText)",
            action: nil,
            keyEquivalent: ""
        )
        header.isEnabled = false
        menu.addItem(header)

        if session.phase != .idle {
            let countdown = NSMenuItem(
                title: "Remaining  \(session.countdownText)",
                action: nil,
                keyEquivalent: ""
            )
            countdown.isEnabled = false
            menu.addItem(countdown)
        }

        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Open Plateau", action: #selector(openPlateauMenu(_:)), keyEquivalent: "o"))
        menu.addItem(NSMenuItem.separator())

        switch session.phase {
        case .idle:
            menu.addItem(NSMenuItem(title: "Start Focusing", action: #selector(startFocusMenu(_:)), keyEquivalent: "s"))
        case .focus, .breakTime:
            menu.addItem(NSMenuItem(title: "Pause", action: #selector(toggleSessionMenu(_:)), keyEquivalent: "p"))
        case .paused:
            menu.addItem(NSMenuItem(title: "Resume", action: #selector(toggleSessionMenu(_:)), keyEquivalent: "p"))
        }

        menu.addItem(NSMenuItem(title: "Skip Phase", action: #selector(skipSessionMenu(_:)), keyEquivalent: "n"))
        menu.addItem(NSMenuItem(title: "Stop", action: #selector(stopSessionMenu(_:)), keyEquivalent: "."))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Show Touch Bar", action: #selector(showTouchBarMenu(_:)), keyEquivalent: "t"))
        menu.addItem(NSMenuItem(title: "Dismiss Touch Bar", action: #selector(dismissTouchBarMenu(_:)), keyEquivalent: "d"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Settings…", action: #selector(openSettingsMenu(_:)), keyEquivalent: ","))
        menu.addItem(NSMenuItem(title: "About Plateau", action: #selector(openAboutMenu(_:)), keyEquivalent: ""))
        menu.addItem(NSMenuItem(title: "Quit Plateau", action: #selector(quitMenu(_:)), keyEquivalent: "q"))
        statusItem.menu = menu
    }

    private func refreshStatusItem() {
        guard let button = statusItem?.button else {
            rebuildMenu()
            return
        }
        let session = FocusSessionController.shared
        let accent = NSColor(red: 0.42, green: 0.58, blue: 0.46, alpha: 1)
        let mark = BrandIconRenderer.image(size: 16, accent: accent, template: true)
        mark.isTemplate = true
        button.image = mark
        button.title = session.menuBarTitle
        button.imagePosition = session.menuBarTitle.isEmpty ? .imageOnly : .imageLeading
        rebuildMenu()
    }

    @objc private func openPlateauMenu(_ sender: Any?) {
        showWelcomeWindow()
    }

    @objc private func openSettingsMenu(_ sender: Any?) {
        showWelcomeWindow()
        Self.openSettingsWindow()
    }

    /// Opens the SwiftUI Settings scene (reliable height + scrolling).
    static func openSettingsWindow() {
        NSApp.activate(ignoringOtherApps: true)
        DispatchQueue.main.async {
            _ = NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        }
    }

    @objc private func openAboutMenu(_ sender: Any?) {
        showWelcomeWindow()
        NotificationCenter.default.post(name: .plateauOpenAbout, object: nil)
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

        if let welcomeWindow {
            welcomeWindow.contentViewController = NSHostingController(rootView: ContentView())
            welcomeWindow.setContentSize(NSSize(width: PlateauTheme.windowWidth, height: PlateauTheme.windowMinHeight))
            welcomeWindow.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                self?.allowActivation = false
            }
            return
        }

        let hosting = NSHostingController(rootView: ContentView())
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: PlateauTheme.windowWidth, height: PlateauTheme.windowMinHeight),
            styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "Plateau"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.isMovableByWindowBackground = true
        window.contentViewController = hosting
        window.delegate = self
        window.setContentSize(NSSize(width: PlateauTheme.windowWidth, height: PlateauTheme.windowMinHeight))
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
        allowActivation = false
        NSApp.setActivationPolicy(.accessory)
    }
}

extension Notification.Name {
    static let plateauOpenSettings = Notification.Name("dev.arkmedes.plateau.openSettings")
    static let plateauOpenAbout = Notification.Name("dev.arkmedes.plateau.openAbout")
}
