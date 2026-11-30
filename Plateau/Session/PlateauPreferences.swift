//
//  PlateauPreferences.swift
//  Plateau
//
//  Local UserDefaults-backed preferences. No network, no accounts.
//

import Foundation

@MainActor
final class PlateauPreferences: ObservableObject {
    static let shared = PlateauPreferences()

    private enum Key {
        static let focusMinutes = "plateau.focusMinutes"
        static let breakMinutes = "plateau.breakMinutes"
        static let autoEnableTouchBar = "plateau.autoEnableTouchBar"
    }

    @Published var focusMinutes: Int {
        didSet { UserDefaults.standard.set(focusMinutes, forKey: Key.focusMinutes) }
    }

    @Published var breakMinutes: Int {
        didSet { UserDefaults.standard.set(breakMinutes, forKey: Key.breakMinutes) }
    }

    @Published var autoEnableTouchBar: Bool {
        didSet { UserDefaults.standard.set(autoEnableTouchBar, forKey: Key.autoEnableTouchBar) }
    }

    private init() {
        let defaults = UserDefaults.standard
        let focus = defaults.object(forKey: Key.focusMinutes) as? Int ?? 25
        let brk = defaults.object(forKey: Key.breakMinutes) as? Int ?? 5
        focusMinutes = min(max(focus, 1), 180)
        breakMinutes = min(max(brk, 1), 60)
        if defaults.object(forKey: Key.autoEnableTouchBar) == nil {
            autoEnableTouchBar = true
        } else {
            autoEnableTouchBar = defaults.bool(forKey: Key.autoEnableTouchBar)
        }
    }
}
