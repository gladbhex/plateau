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
        let animation = TestAnimationController.shared
        progressIndicator?.doubleValue = animation.progress * 100
        countdownLabel?.stringValue = animation.countdownText

        let symbolName: String
        if animation.phase == .paused || !animation.isRunning {
            symbolName = "play.fill"
        } else {
            symbolName = "pause.fill"
        }
        if let image = NSImage(systemSymbolName: symbolName, accessibilityDescription: nil) {
            playPauseButton?.image = image
        }
    }

    private func makeBrandItem() -> NSTouchBarItem {
        let item = NSCustomTouchBarItem(identifier: TouchBarIdentifiers.brand)
        let button = NSButton(
            title: "⛰ Plateau",
            target: nil,
            action: nil
        )
        button.isEnabled = false
        button.bezelColor = NSColor.controlAccentColor.withAlphaComponent(0.35)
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
        indicator.doubleValue = TestAnimationController.shared.progress * 100
        indicator.isDisplayedWhenStopped = true
        progressIndicator = indicator
        item.view = indicator
        return item
    }

    private func makeCountdownItem() -> NSTouchBarItem {
        let item = NSCustomTouchBarItem(identifier: TouchBarIdentifiers.countdown)
        let label = NSTextField(labelWithString: TestAnimationController.shared.countdownText)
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
        item.view = button
        return item
    }

    @objc private func playPausePressed(_ sender: Any?) {
        // Intentionally avoid activating Plateau — Touch Bar should stay usable while other apps are frontmost.
        TestAnimationController.shared.togglePlayPause()
        refreshVisibleControls()
    }
}
