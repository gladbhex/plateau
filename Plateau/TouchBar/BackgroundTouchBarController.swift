//
//  BackgroundTouchBarController.swift
//  Plateau
//
//  Persistent Touch Bar via Control Strip + system-modal presentation (private API bridge).
//  Re-presents on app switch because macOS dismisses system-modal bars when focus changes.
//

import AppKit
import Combine

@MainActor
final class BackgroundTouchBarController: NSObject, ObservableObject, NSTouchBarDelegate {
    static let shared = BackgroundTouchBarController()

    /// Control Strip item is installed.
    @Published private(set) var isEnabled = false
    /// User wants the expanded system-modal bar visible (may lag hardware until re-asserted).
    @Published private(set) var wantsPresented = false
    @Published private(set) var lastError: String?

    private let itemFactory = TouchBarItemFactory()
    private var systemModalTouchBar: NSTouchBar?
    private var controlStripItem: NSCustomTouchBarItem?
    private var refreshObserver: NSObjectProtocol?
    private var workspaceObserver: NSObjectProtocol?
    private var reassertWorkItem: DispatchWorkItem?
    private var lastPresentAt: Date?

    override init() {
        super.init()
        itemFactory.dismissTarget = self
        itemFactory.dismissAction = #selector(dismissPresentedTouchBar(_:))

        refreshObserver = NotificationCenter.default.addObserver(
            forName: .plateauTouchBarNeedsRefresh,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.itemFactory.refreshVisibleControls()
            }
        }

        workspaceObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            Task { @MainActor in
                self?.handleApplicationActivation(notification)
            }
        }
    }

    deinit {
        if let refreshObserver {
            NotificationCenter.default.removeObserver(refreshObserver)
        }
        if let workspaceObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(workspaceObserver)
        }
    }

    var isAPIAvailable: Bool {
        PlateauTouchBarPrivateAPI.isBackgroundPresentationAvailable()
    }

    var unavailabilityReason: String? {
        PlateauTouchBarPrivateAPI.unavailabilityReason()
    }

    /// Install Control Strip item and present the system-modal Touch Bar.
    func enable(presentModal: Bool = true) {
        lastError = nil

        guard isAPIAvailable else {
            lastError = unavailabilityReason ?? "Background Touch Bar API unavailable."
            isEnabled = false
            return
        }

        installControlStripItemIfNeeded()
        guard controlStripItem != nil else { return }

        PlateauTouchBarPrivateAPI.setSystemModalShowsCloseBoxWhenFrontMost(false)
        assertControlStripPresence()

        isEnabled = true
        if presentModal {
            wantsPresented = true
            presentSystemModal(reason: "enable")
        }
    }

    /// Remove Control Strip item and any modal presentation (used on quit / full disable).
    func teardown() {
        reassertWorkItem?.cancel()
        reassertWorkItem = nil
        wantsPresented = false

        if let bar = systemModalTouchBar {
            PlateauTouchBarPrivateAPI.dismissSystemModalTouchBar(bar)
        }

        if let controlStripItem {
            PlateauTouchBarPrivateAPI.setControlStripPresence(
                false,
                forIdentifier: TouchBarIdentifiers.controlStripItem
            )
            PlateauTouchBarPrivateAPI.removeSystemTrayItem(controlStripItem)
        }

        // Keep the cached bar/item instances for faster re-enable, but mark disabled.
        isEnabled = false
        lastError = nil
    }

    /// Collapse the modal bar so the frontmost app’s normal Touch Bar returns,
    /// while leaving the Control Strip Plateau item for reopen.
    func dismissModalKeepingControlStrip() {
        guard isEnabled else { return }
        wantsPresented = false
        reassertWorkItem?.cancel()

        if let bar = systemModalTouchBar {
            PlateauTouchBarPrivateAPI.dismissSystemModalTouchBar(bar)
        }
        assertControlStripPresence()
    }

    func presentFromControlStrip() {
        guard isEnabled || controlStripItem != nil else {
            enable(presentModal: true)
            return
        }
        if !isEnabled {
            isEnabled = true
        }
        assertControlStripPresence()
        wantsPresented = true
        presentSystemModal(reason: "controlStrip")
    }

    @objc private func controlStripPressed(_ sender: Any?) {
        // Never activate Plateau from the Control Strip.
        presentFromControlStrip()
    }

    @objc private func dismissPresentedTouchBar(_ sender: Any?) {
        dismissModalKeepingControlStrip()
    }

    private func handleApplicationActivation(_ notification: Notification) {
        guard isEnabled else { return }

        // Ignore activation of Plateau itself for re-present storms; still fine to re-assert.
        let activated = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
        let isPlateau = activated?.bundleIdentifier == Bundle.main.bundleIdentifier

        assertControlStripPresence()

        guard wantsPresented else { return }
        if isPlateau {
            // Soft re-assert without delaying when we are frontmost.
            presentSystemModal(reason: "plateauActive")
            return
        }

        scheduleReassert()
    }

    private func scheduleReassert() {
        reassertWorkItem?.cancel()
        let work = DispatchWorkItem { [weak self] in
            Task { @MainActor in
                guard let self, self.isEnabled, self.wantsPresented else { return }
                self.assertControlStripPresence()
                self.presentSystemModal(reason: "appSwitch")
            }
        }
        reassertWorkItem = work
        // Allow TouchBarServer to finish the app-switch transition before re-presenting.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: work)
    }

    private func presentSystemModal(reason: String) {
        guard isAPIAvailable else {
            lastError = unavailabilityReason
            return
        }

        installControlStripItemIfNeeded()
        assertControlStripPresence()

        let bar = cachedSystemModalTouchBar()
        // Avoid hammering the Touch Bar server (can rate-limit clients).
        if let lastPresentAt, Date().timeIntervalSince(lastPresentAt) < 0.05, reason == "appSwitch" {
            return
        }

        PlateauTouchBarPrivateAPI.presentSystemModalTouchBar(
            bar,
            placement: 0,
            systemTrayItemIdentifier: TouchBarIdentifiers.controlStripItem
        )
        lastPresentAt = Date()
        wantsPresented = true
        itemFactory.refreshVisibleControls()
    }

    private func installControlStripItemIfNeeded() {
        if controlStripItem == nil {
            let item = NSCustomTouchBarItem(identifier: TouchBarIdentifiers.controlStripItem)
            let glyph = BrandIconRenderer.image(
                size: 18,
                accent: NSColor(red: 0.42, green: 0.58, blue: 0.46, alpha: 1),
                template: false
            )
            let button = NSButton(
                image: glyph,
                target: self,
                action: #selector(controlStripPressed(_:))
            )
            button.toolTip = "Plateau"
            button.refusesFirstResponder = true
            item.view = button
            controlStripItem = item
        }

        guard let controlStripItem else { return }
        PlateauTouchBarPrivateAPI.addSystemTrayItem(controlStripItem)
    }

    private func assertControlStripPresence() {
        let ok = PlateauTouchBarPrivateAPI.setControlStripPresence(
            true,
            forIdentifier: TouchBarIdentifiers.controlStripItem
        )
        if !ok {
            lastError = "Control Strip presence function unresolved."
        }
    }

    private func cachedSystemModalTouchBar() -> NSTouchBar {
        let bar = systemModalTouchBar ?? NSTouchBar()
        bar.delegate = self
        bar.customizationIdentifier = TouchBarIdentifiers.systemModalBar
        // Visual layout only — private presentation / Control Strip logic is unchanged.
        bar.defaultItemIdentifiers = [
            TouchBarIdentifiers.brand,
            TouchBarIdentifiers.progress,
            TouchBarIdentifiers.countdown,
            TouchBarIdentifiers.playPause,
            TouchBarIdentifiers.skip,
            TouchBarIdentifiers.dismiss
        ]
        systemModalTouchBar = bar
        return bar
    }

    func touchBar(
        _ touchBar: NSTouchBar,
        makeItemForIdentifier identifier: NSTouchBarItem.Identifier
    ) -> NSTouchBarItem? {
        itemFactory.makeItem(for: identifier)
    }
}
