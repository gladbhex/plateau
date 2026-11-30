//
//  StandardTouchBarController.swift
//  Plateau
//
//  Public NSTouchBar provider — visible only while Plateau is frontmost.
//

import AppKit

@MainActor
final class StandardTouchBarController: NSObject, NSTouchBarDelegate {
    static let shared = StandardTouchBarController()

    private let itemFactory = TouchBarItemFactory()
    private var refreshObserver: NSObjectProtocol?
    private(set) var isAttached = false

    override init() {
        super.init()
        itemFactory.dismissTarget = self
        itemFactory.dismissAction = #selector(dismissHint(_:))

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

    func makeTouchBar() -> NSTouchBar {
        isAttached = true
        let bar = NSTouchBar()
        bar.delegate = self
        bar.customizationIdentifier = TouchBarIdentifiers.standardBar
        bar.defaultItemIdentifiers = [
            TouchBarIdentifiers.brand,
            TouchBarIdentifiers.progress,
            TouchBarIdentifiers.countdown,
            TouchBarIdentifiers.playPause,
            TouchBarIdentifiers.skip
        ]
        itemFactory.refreshVisibleControls()
        return bar
    }

    func touchBar(
        _ touchBar: NSTouchBar,
        makeItemForIdentifier identifier: NSTouchBarItem.Identifier
    ) -> NSTouchBarItem? {
        itemFactory.makeItem(for: identifier)
    }

    @objc private func dismissHint(_ sender: Any?) {
        // Standard bars have no system-modal dismiss; no-op.
    }
}
