//
//  FocusSessionController.swift
//  Plateau
//
//  Focus / break session orchestration for UI, menu bar, and Touch Bar.
//

import AppKit
import Foundation

@MainActor
final class FocusSessionController: ObservableObject {
    static let shared = FocusSessionController()

    @Published private(set) var phase: SessionPhase = .idle
    @Published private(set) var progress: Double = 0
    @Published private(set) var remainingSeconds: Int = 0
    @Published private(set) var isRunning = false

    private var engine: SessionEngine
    private var timer: Timer?

    private init() {
        let prefs = PlateauPreferences.shared
        engine = SessionEngine(
            focusDuration: TimeInterval(prefs.focusMinutes * 60),
            breakDuration: TimeInterval(prefs.breakMinutes * 60)
        )
    }

    var countdownText: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var statusText: String {
        switch phase {
        case .idle:
            return "Idle"
        case .focus:
            return "Focus"
        case .breakTime:
            return "Break"
        case .paused:
            if engine.pausedFrom == .breakTime {
                return "Paused · Break"
            }
            return "Paused · Focus"
        }
    }

    var menuBarTitle: String {
        if phase == .idle {
            return "⛰"
        }
        let prefix: String
        switch phase {
        case .focus:
            prefix = "●"
        case .breakTime:
            prefix = "○"
        case .paused:
            prefix = "⏸"
        case .idle:
            prefix = "⛰"
        }
        return "\(prefix)\(countdownText)"
    }

    func syncDurationsFromPreferencesIfIdle() {
        guard phase == .idle else { return }
        let prefs = PlateauPreferences.shared
        engine.focusDuration = TimeInterval(prefs.focusMinutes * 60)
        engine.breakDuration = TimeInterval(prefs.breakMinutes * 60)
    }

    func startFocus() {
        syncDurationsFromPreferencesIfIdle()
        let prefs = PlateauPreferences.shared
        engine = SessionEngine(
            focusDuration: TimeInterval(prefs.focusMinutes * 60),
            breakDuration: TimeInterval(prefs.breakMinutes * 60)
        )
        engine.startFocus()
        publish()
        startTimer()
        notifyTouchBar()
    }

    func stop() {
        stopTimer()
        engine.stop()
        publish()
        notifyTouchBar()
    }

    func togglePlayPause() {
        switch phase {
        case .idle:
            startFocus()
        case .focus, .breakTime:
            pause()
        case .paused:
            resume()
        }
    }

    func pause() {
        engine.pause()
        stopTimer()
        publish()
        notifyTouchBar()
    }

    func resume() {
        engine.resume()
        publish()
        startTimer()
        notifyTouchBar()
    }

    func skip() {
        engine.skip()
        if engine.phase == .idle {
            stopTimer()
        } else if timer == nil {
            startTimer()
        }
        publish()
        notifyTouchBar()
    }

    private func startTimer() {
        stopTimer()
        let timer = Timer(timeInterval: 1.0 / 20.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        let before = engine.phase
        engine = engine.advanced(to: Date())
        publish()
        if engine.phase != before || engine.phase != .idle {
            notifyTouchBar()
        }
        if engine.phase == .idle {
            stopTimer()
            notifyTouchBar()
        }
    }

    private func publish() {
        let snap = engine.snapshot()
        phase = snap.phase
        progress = snap.progress
        remainingSeconds = snap.remainingSeconds
        isRunning = snap.isRunning
        NotificationCenter.default.post(name: .plateauSessionDidChange, object: nil)
    }

    private func notifyTouchBar() {
        NotificationCenter.default.post(name: .plateauTouchBarNeedsRefresh, object: nil)
    }
}

extension Notification.Name {
    static let plateauSessionDidChange = Notification.Name("dev.arkmedes.plateau.sessionDidChange")
}
