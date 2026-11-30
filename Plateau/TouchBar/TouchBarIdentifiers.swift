//
//  TouchBarIdentifiers.swift
//  Plateau
//

import AppKit

enum TouchBarIdentifiers {
    static let controlStripItem = NSTouchBarItem.Identifier("dev.arkmedes.plateau.controlStrip")
    static let standardBar = NSTouchBar.CustomizationIdentifier("dev.arkmedes.plateau.standard")
    static let systemModalBar = NSTouchBar.CustomizationIdentifier("dev.arkmedes.plateau.systemModal")

    static let brand = NSTouchBarItem.Identifier("dev.arkmedes.plateau.brand")
    static let progress = NSTouchBarItem.Identifier("dev.arkmedes.plateau.progress")
    static let countdown = NSTouchBarItem.Identifier("dev.arkmedes.plateau.countdown")
    static let playPause = NSTouchBarItem.Identifier("dev.arkmedes.plateau.playPause")
    static let skip = NSTouchBarItem.Identifier("dev.arkmedes.plateau.skip")
    static let dismiss = NSTouchBarItem.Identifier("dev.arkmedes.plateau.dismiss")
}
