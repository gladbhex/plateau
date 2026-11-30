//
//  SessionEngine.swift
//  Plateau
//
//  Pure focus/break timing math — unit-testable without AppKit.
//

import Foundation

enum SessionPhase: String, Equatable {
    case idle
    case focus
    case breakTime
    case paused
}

struct SessionSnapshot: Equatable {
    var phase: SessionPhase
    /// 0...1 — fills during focus, drains during break.
    var progress: Double
    var remainingSeconds: Int
    var isRunning: Bool
    /// Phase that was active before pause (focus or breakTime).
    var pausedFrom: SessionPhase?
}

struct SessionEngine: Equatable {
    var focusDuration: TimeInterval
    var breakDuration: TimeInterval
    var phase: SessionPhase = .idle
    var phaseStartedAt: Date?
    var pausedElapsed: TimeInterval = 0
    var pausedFrom: SessionPhase?
    /// Wall-clock remaining when paused.
    var pausedRemaining: TimeInterval = 0

    init(focusDuration: TimeInterval, breakDuration: TimeInterval) {
        self.focusDuration = max(focusDuration, 1)
        self.breakDuration = max(breakDuration, 1)
    }

    mutating func startFocus(at date: Date = Date()) {
        phase = .focus
        phaseStartedAt = date
        pausedElapsed = 0
        pausedFrom = nil
        pausedRemaining = 0
    }

    mutating func startBreak(at date: Date = Date()) {
        phase = .breakTime
        phaseStartedAt = date
        pausedElapsed = 0
        pausedFrom = nil
        pausedRemaining = 0
    }

    mutating func stop() {
        phase = .idle
        phaseStartedAt = nil
        pausedElapsed = 0
        pausedFrom = nil
        pausedRemaining = 0
    }

    mutating func pause(at date: Date = Date()) {
        guard phase == .focus || phase == .breakTime, let started = phaseStartedAt else { return }
        let elapsed = date.timeIntervalSince(started)
        let duration = currentDuration
        pausedElapsed = min(max(elapsed, 0), duration)
        pausedRemaining = max(duration - pausedElapsed, 0)
        pausedFrom = phase
        phase = .paused
        phaseStartedAt = nil
    }

    mutating func resume(at date: Date = Date()) {
        guard phase == .paused, let from = pausedFrom else { return }
        phase = from
        phaseStartedAt = date.addingTimeInterval(-pausedElapsed)
        pausedFrom = nil
        pausedRemaining = 0
    }

    mutating func skip(at date: Date = Date()) {
        switch phase {
        case .focus:
            startBreak(at: date)
        case .breakTime:
            stop()
        case .paused:
            if pausedFrom == .focus {
                startBreak(at: date)
            } else {
                stop()
            }
        case .idle:
            startFocus(at: date)
        }
    }

    func snapshot(at date: Date = Date()) -> SessionSnapshot {
        switch phase {
        case .idle:
            return SessionSnapshot(
                phase: .idle,
                progress: 0,
                remainingSeconds: 0,
                isRunning: false,
                pausedFrom: nil
            )
        case .paused:
            let duration = duration(for: pausedFrom ?? .focus)
            let progress = progressValue(elapsed: pausedElapsed, duration: duration, phase: pausedFrom ?? .focus)
            return SessionSnapshot(
                phase: .paused,
                progress: progress,
                remainingSeconds: Int(ceil(pausedRemaining)),
                isRunning: true,
                pausedFrom: pausedFrom
            )
        case .focus, .breakTime:
            let started = phaseStartedAt ?? date
            let elapsed = min(max(date.timeIntervalSince(started), 0), currentDuration)
            let remaining = max(currentDuration - elapsed, 0)
            return SessionSnapshot(
                phase: phase,
                progress: progressValue(elapsed: elapsed, duration: currentDuration, phase: phase),
                remainingSeconds: Int(ceil(remaining)),
                isRunning: true,
                pausedFrom: nil
            )
        }
    }

    /// Returns a new engine after applying elapsed time, including automatic focus→break→idle transitions.
    func advanced(to date: Date = Date()) -> SessionEngine {
        var next = self
        guard next.phase == .focus || next.phase == .breakTime else { return next }
        guard let started = next.phaseStartedAt else { return next }

        let elapsed = date.timeIntervalSince(started)
        if elapsed < next.currentDuration {
            return next
        }

        // Consume completed phases (supports large time jumps in tests).
        var cursor = started.addingTimeInterval(next.currentDuration)
        if next.phase == .focus {
            next.startBreak(at: cursor)
        } else {
            next.stop()
            return next
        }

        while next.phase == .breakTime || next.phase == .focus {
            guard let phaseStart = next.phaseStartedAt else { break }
            let phaseElapsed = date.timeIntervalSince(phaseStart)
            if phaseElapsed < next.currentDuration {
                break
            }
            cursor = phaseStart.addingTimeInterval(next.currentDuration)
            if next.phase == .focus {
                next.startBreak(at: cursor)
            } else {
                next.stop()
                break
            }
        }
        return next
    }

    private var currentDuration: TimeInterval {
        duration(for: phase == .paused ? (pausedFrom ?? .focus) : phase)
    }

    private func duration(for phase: SessionPhase) -> TimeInterval {
        switch phase {
        case .focus:
            return focusDuration
        case .breakTime:
            return breakDuration
        case .idle, .paused:
            return focusDuration
        }
    }

    private func progressValue(elapsed: TimeInterval, duration: TimeInterval, phase: SessionPhase) -> Double {
        let t = duration > 0 ? min(max(elapsed / duration, 0), 1) : 0
        switch phase {
        case .focus:
            return t // fill
        case .breakTime:
            return 1 - t // drain
        case .idle, .paused:
            return t
        }
    }
}
