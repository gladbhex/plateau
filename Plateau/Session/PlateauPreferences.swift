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

    enum Key {
        static let focusMinutes = "plateau.focusMinutes"
        static let breakMinutes = "plateau.breakMinutes"
        static let autoEnableTouchBar = "plateau.autoEnableTouchBar"
        static let continuousCycles = "plateau.continuousCycles"
        static let showMenuBarCountdown = "plateau.showMenuBarCountdown"
    }

    /// Injectable for persistence tests.
    private let defaults: UserDefaults

    @Published var focusMinutes: Int {
        didSet { defaults.set(focusMinutes, forKey: Key.focusMinutes) }
    }

    @Published var breakMinutes: Int {
        didSet { defaults.set(breakMinutes, forKey: Key.breakMinutes) }
    }

    @Published var autoEnableTouchBar: Bool {
        didSet { defaults.set(autoEnableTouchBar, forKey: Key.autoEnableTouchBar) }
    }

    /// When true, finishing a break starts the next focus automatically.
    @Published var continuousCycles: Bool {
        didSet { defaults.set(continuousCycles, forKey: Key.continuousCycles) }
    }

    @Published var showMenuBarCountdown: Bool {
        didSet { defaults.set(showMenuBarCountdown, forKey: Key.showMenuBarCountdown) }
    }

    private init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let focus = defaults.object(forKey: Key.focusMinutes) as? Int ?? 25
        let brk = defaults.object(forKey: Key.breakMinutes) as? Int ?? 5
        focusMinutes = min(max(focus, 1), 180)
        breakMinutes = min(max(brk, 1), 60)

        if defaults.object(forKey: Key.autoEnableTouchBar) == nil {
            autoEnableTouchBar = true
        } else {
            autoEnableTouchBar = defaults.bool(forKey: Key.autoEnableTouchBar)
        }

        if defaults.object(forKey: Key.continuousCycles) == nil {
            continuousCycles = false
        } else {
            continuousCycles = defaults.bool(forKey: Key.continuousCycles)
        }

        if defaults.object(forKey: Key.showMenuBarCountdown) == nil {
            showMenuBarCountdown = true
        } else {
            showMenuBarCountdown = defaults.bool(forKey: Key.showMenuBarCountdown)
        }
    }

    func applyPreset(_ preset: DurationPreset) {
        // Only mutates durations; active sessions ignore until idle restart.
        focusMinutes = preset.focusMinutes
        breakMinutes = preset.breakMinutes
    }
}

/// Nonisolated helper so unit tests can verify UserDefaults persistence without MainActor.
enum PlateauPreferencePersistence {
    static func roundTrip(suiteName: String) -> Bool {
        guard let suite = UserDefaults(suiteName: suiteName) else { return false }
        suite.removePersistentDomain(forName: suiteName)

        suite.set(40, forKey: PlateauPreferences.Key.focusMinutes)
        suite.set(8, forKey: PlateauPreferences.Key.breakMinutes)
        suite.set(false, forKey: PlateauPreferences.Key.autoEnableTouchBar)
        suite.set(true, forKey: PlateauPreferences.Key.continuousCycles)
        suite.set(false, forKey: PlateauPreferences.Key.showMenuBarCountdown)
        suite.synchronize()

        let focusOK = suite.integer(forKey: PlateauPreferences.Key.focusMinutes) == 40
        let breakOK = suite.integer(forKey: PlateauPreferences.Key.breakMinutes) == 8
        let autoOK = suite.object(forKey: PlateauPreferences.Key.autoEnableTouchBar) as? Bool == false
        let cyclesOK = suite.bool(forKey: PlateauPreferences.Key.continuousCycles) == true
        let menuOK = suite.object(forKey: PlateauPreferences.Key.showMenuBarCountdown) as? Bool == false

        suite.removePersistentDomain(forName: suiteName)
        return focusOK && breakOK && autoOK && cyclesOK && menuOK
    }
}
