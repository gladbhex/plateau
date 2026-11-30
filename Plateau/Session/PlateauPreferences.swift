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
        static let soundEnabled = "plateau.soundEnabled"
        static let notificationsEnabled = "plateau.notificationsEnabled"
        static let pipAnimationEnabled = "plateau.pipAnimationEnabled"
        static let launchAtLogin = "plateau.launchAtLogin"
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

    /// Gentle system sounds on genuine focus/break completion.
    @Published var soundEnabled: Bool {
        didSet { defaults.set(soundEnabled, forKey: Key.soundEnabled) }
    }

    /// Local UserNotifications for phase completion (permission requested on enable).
    @Published var notificationsEnabled: Bool {
        didSet { defaults.set(notificationsEnabled, forKey: Key.notificationsEnabled) }
    }

    /// Lightweight Pip motion when Reduce Motion is off.
    @Published var pipAnimationEnabled: Bool {
        didSet { defaults.set(pipAnimationEnabled, forKey: Key.pipAnimationEnabled) }
    }

    /// Preference mirror; actual registration is handled by LaunchAtLoginController.
    @Published var launchAtLogin: Bool {
        didSet { defaults.set(launchAtLogin, forKey: Key.launchAtLogin) }
    }

    private init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let focus = defaults.object(forKey: Key.focusMinutes) as? Int ?? 25
        let brk = defaults.object(forKey: Key.breakMinutes) as? Int ?? 5
        focusMinutes = min(max(focus, 1), 180)
        breakMinutes = min(max(brk, 1), 60)

        autoEnableTouchBar = Self.bool(defaults, Key.autoEnableTouchBar, default: true)
        continuousCycles = Self.bool(defaults, Key.continuousCycles, default: false)
        showMenuBarCountdown = Self.bool(defaults, Key.showMenuBarCountdown, default: true)
        soundEnabled = Self.bool(defaults, Key.soundEnabled, default: true)
        notificationsEnabled = Self.bool(defaults, Key.notificationsEnabled, default: false)
        pipAnimationEnabled = Self.bool(defaults, Key.pipAnimationEnabled, default: true)
        launchAtLogin = Self.bool(defaults, Key.launchAtLogin, default: false)
    }

    private static func bool(_ defaults: UserDefaults, _ key: String, default defaultValue: Bool) -> Bool {
        if defaults.object(forKey: key) == nil { return defaultValue }
        return defaults.bool(forKey: key)
    }

    func applyPreset(_ preset: DurationPreset) {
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
        suite.set(false, forKey: PlateauPreferences.Key.soundEnabled)
        suite.set(true, forKey: PlateauPreferences.Key.notificationsEnabled)
        suite.set(false, forKey: PlateauPreferences.Key.pipAnimationEnabled)
        suite.set(true, forKey: PlateauPreferences.Key.launchAtLogin)
        suite.synchronize()

        let checks: [Bool] = [
            suite.integer(forKey: PlateauPreferences.Key.focusMinutes) == 40,
            suite.integer(forKey: PlateauPreferences.Key.breakMinutes) == 8,
            suite.object(forKey: PlateauPreferences.Key.autoEnableTouchBar) as? Bool == false,
            suite.bool(forKey: PlateauPreferences.Key.continuousCycles) == true,
            suite.object(forKey: PlateauPreferences.Key.showMenuBarCountdown) as? Bool == false,
            suite.object(forKey: PlateauPreferences.Key.soundEnabled) as? Bool == false,
            suite.bool(forKey: PlateauPreferences.Key.notificationsEnabled) == true,
            suite.object(forKey: PlateauPreferences.Key.pipAnimationEnabled) as? Bool == false,
            suite.bool(forKey: PlateauPreferences.Key.launchAtLogin) == true
        ]

        suite.removePersistentDomain(forName: suiteName)
        return checks.allSatisfy { $0 }
    }
}
