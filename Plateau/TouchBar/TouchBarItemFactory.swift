//
//  TouchBarItemFactory.swift
//  Plateau
//
//  Shared NSTouchBar item construction for standard and system-modal bars.
//  Visual polish only — presentation lifecycle lives in BackgroundTouchBarController.
//

import AppKit

@MainActor
final class TouchBarItemFactory: NSObject {
    weak var dismissTarget: AnyObject?
    var dismissAction: Selector?

    private var brandButton: NSButton?
    private var progressView: TouchBarProgressView?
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
        case TouchBarIdentifiers.skip:
            return makeSkipItem()
        case TouchBarIdentifiers.dismiss:
            return makeDismissItem()
        default:
            return nil
        }
    }

    func refreshVisibleControls() {
        let session = FocusSessionController.shared
        progressView?.progress = session.phase == .idle ? 0 : session.progress
        progressView?.fillColor = phaseColor(for: session)
        countdownLabel?.stringValue = session.phase == .idle ? "--:--" : session.countdownText
        countdownLabel?.textColor = phaseColor(for: session)
        let color = phaseColor(for: session)
        let glyph = BrandIconRenderer.image(size: 18, accent: color, template: false)
        let title = brandTitle(for: session)
        brandButton?.image = glyph
        brandButton?.title = title
        brandButton?.imagePosition = title.isEmpty ? .imageOnly : .imageLeading
        brandButton?.bezelColor = color.withAlphaComponent(0.35)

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
        playPauseButton?.bezelColor = phaseColor(for: session).withAlphaComponent(0.45)
    }

    private func phaseColor(for session: FocusSessionController) -> NSColor {
        switch session.phase {
        case .idle, .focus:
            return NSColor(red: 0.42, green: 0.58, blue: 0.46, alpha: 1)
        case .breakTime:
            return NSColor(red: 0.45, green: 0.62, blue: 0.78, alpha: 1)
        case .paused:
            if session.pausedFrom == .breakTime {
                return NSColor(red: 0.45, green: 0.62, blue: 0.78, alpha: 1)
            }
            return NSColor(red: 0.78, green: 0.62, blue: 0.38, alpha: 1)
        }
    }

    private func brandTitle(for session: FocusSessionController) -> String {
        switch session.phase {
        case .idle:
            return ""
        case .focus:
            return "Focus"
        case .breakTime:
            return "Break"
        case .paused:
            return "Pause"
        }
    }

    private func makeBrandItem() -> NSTouchBarItem {
        let item = NSCustomTouchBarItem(identifier: TouchBarIdentifiers.brand)
        let color = phaseColor(for: FocusSessionController.shared)
        let glyph = BrandIconRenderer.image(size: 18, accent: color, template: false)
        let title = brandTitle(for: FocusSessionController.shared)
        let button: NSButton
        if title.isEmpty {
            button = NSButton(image: glyph, target: nil, action: nil)
        } else {
            button = NSButton(title: title, image: glyph, target: nil, action: nil)
            button.imagePosition = .imageLeading
        }
        button.isEnabled = false
        button.refusesFirstResponder = true
        button.bezelColor = color.withAlphaComponent(0.35)
        brandButton = button
        item.view = button
        return item
    }

    private func makeProgressItem() -> NSTouchBarItem {
        let item = NSCustomTouchBarItem(identifier: TouchBarIdentifiers.progress)
        let view = TouchBarProgressView(frame: NSRect(x: 0, y: 0, width: 150, height: 30))
        view.progress = FocusSessionController.shared.progress
        view.fillColor = phaseColor(for: FocusSessionController.shared)
        progressView = view
        item.view = view
        return item
    }

    private func makeCountdownItem() -> NSTouchBarItem {
        let item = NSCustomTouchBarItem(identifier: TouchBarIdentifiers.countdown)
        let session = FocusSessionController.shared
        let text = session.phase == .idle ? "--:--" : session.countdownText
        let label = NSTextField(labelWithString: text)
        label.font = NSFont.monospacedDigitSystemFont(ofSize: 16, weight: .medium)
        label.alignment = .center
        label.textColor = phaseColor(for: session)
        label.setContentHuggingPriority(.required, for: .horizontal)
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
        button.bezelColor = phaseColor(for: FocusSessionController.shared).withAlphaComponent(0.45)
        button.refusesFirstResponder = true
        button.toolTip = "Play / Pause"
        playPauseButton = button
        item.view = button
        refreshVisibleControls()
        return item
    }

    private func makeSkipItem() -> NSTouchBarItem {
        let item = NSCustomTouchBarItem(identifier: TouchBarIdentifiers.skip)
        let image = NSImage(systemSymbolName: "forward.fill", accessibilityDescription: "Skip phase")
        let button = NSButton(
            image: image ?? NSImage(),
            target: self,
            action: #selector(skipPressed(_:))
        )
        button.bezelColor = NSColor.labelColor.withAlphaComponent(0.18)
        button.refusesFirstResponder = true
        button.toolTip = "Skip phase"
        item.view = button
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
        button.bezelColor = NSColor.systemRed.withAlphaComponent(0.35)
        button.refusesFirstResponder = true
        button.toolTip = "Dismiss Touch Bar"
        item.view = button
        return item
    }

    @objc private func playPausePressed(_ sender: Any?) {
        FocusSessionController.shared.togglePlayPause()
        refreshVisibleControls()
    }

    @objc private func skipPressed(_ sender: Any?) {
        FocusSessionController.shared.skip()
        refreshVisibleControls()
    }
}
