//
//  CompletionFeedback.swift
//  Plateau
//
//  Optional local sounds + UserNotifications. No network / no push.
//

import AppKit
import Foundation
import UserNotifications

enum CompletionFeedback {
    /// Built-in macOS system sounds (Apple-provided; no redistributed assets).
    private static let focusSoundName = "Glass"
    private static let breakSoundName = "Purr"

    @MainActor
    static func deliver(_ kind: SessionCompletionKind) {
        let prefs = PlateauPreferences.shared
        if prefs.soundEnabled {
            playSound(for: kind)
        }
        if prefs.notificationsEnabled {
            postNotification(for: kind)
        }
    }

    @MainActor
    static func requestNotificationAuthorizationIfNeeded() {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .notDetermined:
                center.requestAuthorization(options: [.alert, .sound]) { _, _ in }
            case .denied, .authorized, .provisional, .ephemeral:
                break
            @unknown default:
                break
            }
        }
    }

    @MainActor
    private static func playSound(for kind: SessionCompletionKind) {
        let name: String
        switch kind {
        case .focusCompleted:
            name = focusSoundName
        case .breakCompleted:
            name = breakSoundName
        }
        // Non-blocking; NSSound plays asynchronously.
        NSSound(named: NSSound.Name(name))?.play()
    }

    @MainActor
    private static func postNotification(for kind: SessionCompletionKind) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized
                    || settings.authorizationStatus == .provisional else {
                return
            }

            let content = UNMutableNotificationContent()
            content.title = "Plateau"
            switch kind {
            case .focusCompleted:
                content.body = "Nicely done. Time for a little breather."
            case .breakCompleted:
                content.body = "Ready for another little stretch of focus?"
            }
            content.sound = nil // Prefer our optional NSSound path; avoid double audio.

            let id = "plateau.completion.\(kind == .focusCompleted ? "focus" : "break").\(UUID().uuidString)"
            let request = UNNotificationRequest(identifier: id, content: content, trigger: nil)
            center.add(request, withCompletionHandler: nil)
        }
    }
}
