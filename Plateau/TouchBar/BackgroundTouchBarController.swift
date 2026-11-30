//
//  BackgroundTouchBarController.swift
//  Plateau
//
//  Persistent Touch Bar via Control Strip + system-modal presentation (private API bridge).
//

import AppKit
import Combine

@MainActor
final class BackgroundTouchBarController: NSObject, ObservableObject, NSTouchBarDelegate {
    static let shared = BackgroundTouchBarController()

    @Published private(set) var isEnabled = false
    @Published private(set) var isPresented = false
    @Published private(set) var lastError: String?

    private let itemFactory = TouchBarItemFactory()
    private var systemModalTouchBar: NSTouchBar?
    private var controlStripItem: NSCustomTouchBarItem?
    private var refreshObserver: NSObjectProtocol?
    private var cancellables = Set<AnyCancellable>()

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
    }

    deinit {
        if let refreshObserver {
            NotificationCenter.default.removeObserver(refreshObserver)
        }
    }

    var isAPIAvailable: Bool {
        PlateauTouchBarPrivateAPI.isBackgroundPresentationAvailable()
    }

    var unavailabilityReason: String? {
        PlateauTouchBarPrivateAPI.unavailabilityReason()
    }

    func enable() {
        lastError = nil

        guard isAPIAvailable else {
            lastError = unavailabilityReason ?? "Background Touch Bar API unavailable."
            isEnabled = false
            return
        }

        if controlStripItem == nil {
            let item = NSCustomTouchBarItem(identifier: TouchBarIdentifiers.controlStripItem)
            // Prefer a short title for Control Strip reliability across SF Symbol versions.
            let button = NSButton(
                title: "⛰",
                target: self,
                action: #selector(controlStripPressed(_:))
            )
            button.toolTip = "Plateau"
            item.view = button
            controlStripItem = item
        }

        guard let controlStripItem else { return }

        PlateauTouchBarPrivateAPI.setSystemModalShowsCloseBoxWhenFrontMost(true)
        PlateauTouchBarPrivateAPI.addSystemTrayItem(controlStripItem)

        let presenceOK = PlateauTouchBarPrivateAPI.setControlStripPresence(
            true,
            forIdentifier: TouchBarIdentifiers.controlStripItem
        )
        if !presenceOK {
            lastError = "Control Strip presence function unresolved."
            return
        }

        isEnabled = true
        presentSystemModal(fromControlStrip: false)
    }

    func dismiss() {
        lastError = nil
        if let bar = systemModalTouchBar {
            PlateauTouchBarPrivateAPI.dismissSystemModalTouchBar(bar)
        }
        isPresented = false

        if let controlStripItem {
            PlateauTouchBarPrivateAPI.setControlStripPresence(
                false,
                forIdentifier: TouchBarIdentifiers.controlStripItem
            )
            PlateauTouchBarPrivateAPI.removeSystemTrayItem(controlStripItem)
        }

        systemModalTouchBar = nil
        isEnabled = false
    }

    func presentSystemModal(fromControlStrip: Bool) {
        guard isEnabled || fromControlStrip else { return }
        guard isAPIAvailable else {
            lastError = unavailabilityReason
            return
        }

        let bar = makeSystemModalTouchBar()
        systemModalTouchBar = bar
        PlateauTouchBarPrivateAPI.presentSystemModalTouchBar(
            bar,
            systemTrayItemIdentifier: TouchBarIdentifiers.controlStripItem
        )
        isPresented = true
        itemFactory.refreshVisibleControls()
    }

    @objc private func controlStripPressed(_ sender: Any?) {
        // Do not activate the main window.
        if isPresented {
            // Toggle minimize/restore style behaviour: re-present if already dismissed visually.
            presentSystemModal(fromControlStrip: true)
        } else {
            presentSystemModal(fromControlStrip: true)
        }
    }

    @objc private func dismissPresentedTouchBar(_ sender: Any?) {
        if let bar = systemModalTouchBar {
            PlateauTouchBarPrivateAPI.minimizeSystemModalTouchBar(bar)
        }
        isPresented = false
    }

    private func makeSystemModalTouchBar() -> NSTouchBar {
        let bar = NSTouchBar()
        bar.delegate = self
        bar.customizationIdentifier = TouchBarIdentifiers.systemModalBar
        bar.defaultItemIdentifiers = [
            TouchBarIdentifiers.brand,
            TouchBarIdentifiers.progress,
            TouchBarIdentifiers.countdown,
            TouchBarIdentifiers.playPause,
            TouchBarIdentifiers.dismiss
        ]
        return bar
    }

    func touchBar(
        _ touchBar: NSTouchBar,
        makeItemForIdentifier identifier: NSTouchBarItem.Identifier
    ) -> NSTouchBarItem? {
        itemFactory.makeItem(for: identifier)
    }
}
