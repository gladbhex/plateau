//
//  TestAnimationController.swift
//  Plateau
//
//  Short ~20s fill-then-drain sequence for Touch Bar progress verification.
//

import AppKit
import Combine
import Foundation

@MainActor
final class TestAnimationController: ObservableObject {
    enum Phase: String {
        case idle
        case filling
        case draining
        case paused
    }

    static let shared = TestAnimationController()

    /// Progress from 0...1. Filling increases; draining decreases.
    @Published private(set) var progress: Double = 0
    @Published private(set) var remainingSeconds: Int = 0
    @Published private(set) var phase: Phase = .idle
    @Published private(set) var isRunning = false

    private var timer: Timer?
    private var phaseStartedAt: Date?
    private var phaseDuration: TimeInterval = 10
    private var phaseStartProgress: Double = 0
    private var phaseEndProgress: Double = 1
    private var pausedElapsed: TimeInterval = 0

    /// Total sequence length in seconds (fill + drain).
    let totalDuration: TimeInterval = 20

    var countdownText: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var statusText: String {
        switch phase {
        case .idle:
            return "Idle"
        case .filling:
            return "Filling"
        case .draining:
            return "Draining"
        case .paused:
            return "Paused"
        }
    }

    func start() {
        stopTimer()
        progress = 0
        phase = .filling
        isRunning = true
        phaseDuration = totalDuration / 2
        phaseStartProgress = 0
        phaseEndProgress = 1
        phaseStartedAt = Date()
        pausedElapsed = 0
        updateRemaining()
        startTimer()
        NotificationCenter.default.post(name: .plateauTouchBarNeedsRefresh, object: nil)
    }

    func stop() {
        stopTimer()
        isRunning = false
        phase = .idle
        progress = 0
        remainingSeconds = 0
        phaseStartedAt = nil
        pausedElapsed = 0
        NotificationCenter.default.post(name: .plateauTouchBarNeedsRefresh, object: nil)
    }

    func togglePlayPause() {
        if phase == .paused {
            resume()
        } else if isRunning {
            pause()
        } else {
            start()
        }
    }

    private func pause() {
        guard isRunning, phase == .filling || phase == .draining else { return }
        if let started = phaseStartedAt {
            pausedElapsed = Date().timeIntervalSince(started)
        }
        phase = .paused
        stopTimer()
        NotificationCenter.default.post(name: .plateauTouchBarNeedsRefresh, object: nil)
    }

    private func resume() {
        guard phase == .paused else { return }
        phase = progress >= 0.999 ? .draining : (phaseStartProgress < phaseEndProgress ? .filling : .draining)
        // Recompute phase based on progress direction intent stored in endpoints.
        if phaseStartProgress < phaseEndProgress, progress < 1 {
            phase = .filling
        } else {
            phase = .draining
        }
        phaseStartedAt = Date().addingTimeInterval(-pausedElapsed)
        startTimer()
        NotificationCenter.default.post(name: .plateauTouchBarNeedsRefresh, object: nil)
    }

    private func startTimer() {
        let timer = Timer(timeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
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
        guard let started = phaseStartedAt else { return }
        let elapsed = Date().timeIntervalSince(started)
        let t = min(max(elapsed / phaseDuration, 0), 1)
        progress = phaseStartProgress + (phaseEndProgress - phaseStartProgress) * t
        updateRemaining()

        if t >= 1 {
            if phase == .filling {
                phase = .draining
                phaseStartProgress = 1
                phaseEndProgress = 0
                phaseStartedAt = Date()
                pausedElapsed = 0
                NotificationCenter.default.post(name: .plateauTouchBarNeedsRefresh, object: nil)
            } else {
                stop()
            }
        } else {
            NotificationCenter.default.post(name: .plateauTouchBarNeedsRefresh, object: nil)
        }
    }

    private func updateRemaining() {
        guard isRunning || phase == .paused else {
            remainingSeconds = 0
            return
        }
        let fillHalf = totalDuration / 2
        let elapsedInPhase: TimeInterval
        if let started = phaseStartedAt, phase != .paused {
            elapsedInPhase = Date().timeIntervalSince(started)
        } else {
            elapsedInPhase = pausedElapsed
        }

        let remainingInPhase = max(fillHalf - elapsedInPhase, 0)
        if phase == .filling || (phase == .paused && phaseStartProgress < phaseEndProgress) {
            remainingSeconds = Int(ceil(remainingInPhase + fillHalf))
        } else {
            remainingSeconds = Int(ceil(remainingInPhase))
        }
    }
}

extension Notification.Name {
    static let plateauTouchBarNeedsRefresh = Notification.Name("dev.arkmedes.plateau.touchBarNeedsRefresh")
}
