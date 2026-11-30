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
    @Published private(set) var pausedFrom: SessionPhase?
    @Published private(set) var justCompletedCycle = false

    private var engine: SessionEngine
    private var timer: Timer?
    private var sleepObserver: NSObjectProtocol?
    private var wakeObserver: NSObjectProtocol?
    /// Prevents duplicate completion feedback for the same transition.
    private var lastCompletionToken: String?

    private init() {
        let prefs = PlateauPreferences.shared
        engine = SessionEngine(
            focusDuration: TimeInterval(prefs.focusMinutes * 60),
            breakDuration: TimeInterval(prefs.breakMinutes * 60)
        )
        observeSleepWake()
    }

    var countdownText: String {
        Self.formatCountdown(seconds: remainingSeconds)
    }

    var displayCountdown: String {
        phase == .idle ? configuredFocusCountdown : countdownText
    }

    var configuredFocusCountdown: String {
        Self.formatCountdown(seconds: PlateauPreferences.shared.focusMinutes * 60)
    }

    /// Pads minutes to two digits under 100 (e.g. 05:00); keeps full minutes beyond that (e.g. 120:00).
    nonisolated static func formatCountdown(seconds: Int) -> String {
        let total = max(seconds, 0)
        let minutes = total / 60
        let secs = total % 60
        if minutes < 100 {
            return String(format: "%02d:%02d", minutes, secs)
        }
        return String(format: "%d:%02d", minutes, secs)
    }

    var statusText: String {
        switch phase {
        case .idle:
            return "Ready"
        case .focus:
            return "Focus"
        case .breakTime:
            return "Break"
        case .paused:
            if pausedFrom == .breakTime {
                return "Paused · Break"
            }
            return "Paused · Focus"
        }
    }

    var friendlyMessage: String {
        PlateauTheme.friendlyMessage(for: phase, pausedFrom: pausedFrom)
    }

    var menuBarTitle: String {
        let prefs = PlateauPreferences.shared
        if phase == .idle || !prefs.showMenuBarCountdown {
            return ""
        }
        return countdownText
    }

    func syncDurationsFromPreferencesIfIdle() {
        guard phase == .idle else { return }
        let prefs = PlateauPreferences.shared
        engine.focusDuration = TimeInterval(prefs.focusMinutes * 60)
        engine.breakDuration = TimeInterval(prefs.breakMinutes * 60)
        publish()
    }

    func startFocus() {
        justCompletedCycle = false
        lastCompletionToken = nil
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
        justCompletedCycle = false
        lastCompletionToken = nil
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
        // Manual skip must not trigger completion sounds/notifications.
        justCompletedCycle = false
        lastCompletionToken = "skip-\(UUID().uuidString)"
        engine.skip()
        if engine.phase == .idle {
            stopTimer()
        } else if timer == nil {
            startTimer()
        }
        publish()
        notifyTouchBar()
    }

    private func observeSleepWake() {
        let center = NSWorkspace.shared.notificationCenter
        sleepObserver = center.addObserver(
            forName: NSWorkspace.willSleepNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.handleWillSleep()
            }
        }
        wakeObserver = center.addObserver(
            forName: NSWorkspace.didWakeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.handleDidWake()
            }
        }
    }

    /// Sleep pauses active focus/break so sleep time is not counted as work.
    private func handleWillSleep() {
        guard phase == .focus || phase == .breakTime else { return }
        pause()
    }

    private func handleDidWake() {
        // Remain paused after wake; user resumes deliberately.
        publish()
        notifyTouchBar()
    }

    private func startTimer() {
        stopTimer()
        // Deadline-based engine — 1 Hz is enough for countdown/progress sync.
        let timer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        // Immediate tick so UI is not a second behind after start/resume.
        tick()
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        let before = engine.phase
        engine = engine.advanced(to: Date())
        let after = engine.phase

        if let kind = SessionCompletion.kind(from: before, to: after) {
            handleGenuineCompletion(kind)
        }

        if before == .breakTime && after == .idle {
            if PlateauPreferences.shared.continuousCycles {
                engine.startFocus()
                publish()
                notifyTouchBar()
                return
            }
            justCompletedCycle = true
            stopTimer()
            publish()
            notifyTouchBar()
            return
        }

        if before == .focus && after == .breakTime {
            publish()
            notifyTouchBar()
            return
        }

        publish()
        if after != before || after != .idle {
            notifyTouchBar()
        }
        if after == .idle {
            stopTimer()
            notifyTouchBar()
        }
    }

    private func handleGenuineCompletion(_ kind: SessionCompletionKind) {
        let token = "\(kind)-\(Date().timeIntervalSince1970.rounded())"
        if lastCompletionToken == token { return }
        lastCompletionToken = token
        CompletionFeedback.deliver(kind)
    }

    private func publish() {
        let snap = engine.snapshot()
        phase = snap.phase
        progress = snap.progress
        remainingSeconds = max(snap.remainingSeconds, 0)
        isRunning = snap.isRunning
        pausedFrom = snap.pausedFrom
        NotificationCenter.default.post(name: .plateauSessionDidChange, object: nil)
    }

    private func notifyTouchBar() {
        NotificationCenter.default.post(name: .plateauTouchBarNeedsRefresh, object: nil)
    }
}

extension Notification.Name {
    static let plateauSessionDidChange = Notification.Name("dev.arkmedes.plateau.sessionDidChange")
}
