//
//  TouchBarItemFactory.swift
//  Plateau
//
//  Shared NSTouchBar item construction for standard and system-modal bars.
//

import AppKit

@MainActor
final class TouchBarItemFactory: NSObject {
    weak var dismissTarget: AnyObject?
    var dismissAction: Selector?

    private var brandButton: NSButton?
    private var progressIndicator: NSProgressIndicator?
    private var countdownLabel: NSTextField?
    private var playPauseButton: NSButton?

    func makeItem(for identifier: NSTouchBarItem.Identifier) -> NSTouchBarItem? {
        switch identifier {
        case TouchBarIdentifiers.brand:
            return makeBrandItem()
        case TouchBarIdentifiers.progress:
            return makeProgressItem()
        case TouchBarIdentifiers.countdown:
            return makeCountdownItem()
        case TouchBarIdentifiers.playPause:
            return makePlayPauseItem()
        case TouchBarIdentifiers.dismiss:
            return makeDismissItem()
        default:
            return nil
        }
    }

    func refreshVisibleControls() {
        let session = FocusSessionController.shared
        progressIndicator?.doubleValue = session.progress * 100
        countdownLabel?.stringValue = session.phase == .idle ? "--:--" : session.countdownText
        brandButton?.title = brandTitle(for: session)

        let symbolName: String
        switch session.phase {
        case .focus, .breakTime:
            symbolName = "pause.fill"
        case .paused, .idle:
            symbolName = "play.fill"
        }
        if let image = NSImage(systemSymbolName: symbolName, accessibilityDescription: nil) {
            playPauseButton?.image = image
        }
    }

    private func brandTitle(for session: FocusSessionController) -> String {
        switch session.phase {
        case .idle:
            return "⛰ Plateau"
        case .focus:
            return "⛰ Focus"
        case .breakTime:
            return "⛰ Break"
        case .paused:
            return "⛰ Paused"
        }
    }

    private func makeBrandItem() -> NSTouchBarItem {
        let item = NSCustomTouchBarItem(identifier: TouchBarIdentifiers.brand)
        let button = NSButton(
            title: brandTitle(for: FocusSessionController.shared),
            target: nil,
            action: nil
        )
        button.isEnabled = false
        button.refusesFirstResponder = true
        button.bezelColor = NSColor.controlAccentColor.withAlphaComponent(0.35)
        brandButton = button
        item.view = button
        return item
    }

    private func makeProgressItem() -> NSTouchBarItem {
        let item = NSCustomTouchBarItem(identifier: TouchBarIdentifiers.progress)
        let indicator = NSProgressIndicator(frame: NSRect(x: 0, y: 0, width: 160, height: 22))
        indicator.style = .bar
        indicator.isIndeterminate = false
        indicator.minValue = 0
        indicator.maxValue = 100
        indicator.doubleValue = FocusSessionController.shared.progress * 100
        indicator.isDisplayedWhenStopped = true
        progressIndicator = indicator
        item.view = indicator
        return item
    }

    private func makeCountdownItem() -> NSTouchBarItem {
        let item = NSCustomTouchBarItem(identifier: TouchBarIdentifiers.countdown)
        let session = FocusSessionController.shared
        let text = session.phase == .idle ? "--:--" : session.countdownText
        let label = NSTextField(labelWithString: text)
        label.font = NSFont.monospacedDigitSystemFont(ofSize: 15, weight: .medium)
        label.alignment = .center
        label.textColor = .labelColor
        countdownLabel = label
        item.view = label
        return item
    }

    private func makePlayPauseItem() -> NSTouchBarItem {
        let item = NSCustomTouchBarItem(identifier: TouchBarIdentifiers.playPause)
        let image = NSImage(systemSymbolName: "play.fill", accessibilityDescription: "Play or pause")
        let button = NSButton(
            image: image ?? NSImage(),
            target: self,
            action: #selector(playPausePressed(_:))
        )
        button.bezelColor = NSColor.systemGreen.withAlphaComponent(0.45)
        button.refusesFirstResponder = true
        playPauseButton = button
        item.view = button
        refreshVisibleControls()
        return item
    }

    private func makeDismissItem() -> NSTouchBarItem {
        let item = NSCustomTouchBarItem(identifier: TouchBarIdentifiers.dismiss)
        let image = NSImage(systemSymbolName: "xmark.circle.fill", accessibilityDescription: "Dismiss")
        let button = NSButton(
            image: image ?? NSImage(),
            target: dismissTarget,
            action: dismissAction
        )
        button.bezelColor = NSColor.systemRed.withAlphaComponent(0.4)
        button.refusesFirstResponder = true
        item.view = button
        return item
    }

    @objc private func playPausePressed(_ sender: Any?) {
        // Intentionally avoid activating Plateau.
        FocusSessionController.shared.togglePlayPause()
        refreshVisibleControls()
    }
}
