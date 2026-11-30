//
//  LaunchAtLoginController.swift
//  Plateau
//
//  SMAppService login item on macOS 13+. Disabled / unavailable on earlier OS.
//

import Foundation
import ServiceManagement

@MainActor
final class LaunchAtLoginController: ObservableObject {
    static let shared = LaunchAtLoginController()

    @Published private(set) var isAvailable: Bool = false
    @Published private(set) var isEnabled: Bool = false
    @Published private(set) var statusMessage: String = ""

    private init() {
        refresh()
    }

    func refresh() {
        if #available(macOS 13.0, *) {
            isAvailable = true
            let status = SMAppService.mainApp.status
            isEnabled = (status == .enabled)
            switch status {
            case .enabled:
                statusMessage = "Opens quietly in the menu bar at login."
            case .notRegistered:
                statusMessage = "Off — Plateau will not open at login."
            case .notFound:
                statusMessage = "Unavailable — install Plateau (e.g. to Applications) first."
                isAvailable = false
            case .requiresApproval:
                statusMessage = "Waiting for approval in System Settings → Login Items."
            @unknown default:
                statusMessage = "Status unknown."
            }
        } else {
            isAvailable = false
            isEnabled = false
            statusMessage = "Requires macOS 13 or later."
        }

        // Keep preference mirror aligned with reality.
        if PlateauPreferences.shared.launchAtLogin != isEnabled {
            PlateauPreferences.shared.launchAtLogin = isEnabled
        }
    }

    @discardableResult
    func setEnabled(_ enabled: Bool) -> Bool {
        guard #available(macOS 13.0, *) else {
            statusMessage = "Requires macOS 13 or later."
            return false
        }

        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            refresh()
            return isEnabled == enabled || SMAppService.mainApp.status == .requiresApproval
        } catch {
            statusMessage = "Couldn’t update login item: \(error.localizedDescription)"
            refresh()
            return false
        }
    }
}
