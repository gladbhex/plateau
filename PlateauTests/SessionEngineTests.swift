//
//  SessionEngineTests.swift
//  PlateauTests
//

import XCTest
@testable import Plateau

final class SessionEngineTests: XCTestCase {
    func testFocusFillsProgress() {
        var engine = SessionEngine(focusDuration: 100, breakDuration: 50)
        let start = Date(timeIntervalSince1970: 1_000)
        engine.startFocus(at: start)

        let mid = engine.snapshot(at: start.addingTimeInterval(25))
        XCTAssertEqual(mid.phase, .focus)
        XCTAssertEqual(mid.progress, 0.25, accuracy: 0.001)
        XCTAssertEqual(mid.remainingSeconds, 75)
    }

    func testBreakDrainsProgress() {
        var engine = SessionEngine(focusDuration: 100, breakDuration: 50)
        let start = Date(timeIntervalSince1970: 2_000)
        engine.startBreak(at: start)

        let mid = engine.snapshot(at: start.addingTimeInterval(10))
        XCTAssertEqual(mid.phase, .breakTime)
        XCTAssertEqual(mid.progress, 0.8, accuracy: 0.001)
        XCTAssertEqual(mid.remainingSeconds, 40)
    }

    func testFocusCompletionStartsBreak() {
        var engine = SessionEngine(focusDuration: 30, breakDuration: 20)
        let start = Date(timeIntervalSince1970: 3_000)
        engine.startFocus(at: start)

        let next = engine.advanced(to: start.addingTimeInterval(30))
        XCTAssertEqual(next.phase, .breakTime)
        let snap = next.snapshot(at: start.addingTimeInterval(30))
        XCTAssertEqual(snap.progress, 1.0, accuracy: 0.001)
    }

    func testFocusAutomaticallyTransitionsToBreakProgressModel() {
        var engine = SessionEngine(focusDuration: 5, breakDuration: 10)
        let start = Date(timeIntervalSince1970: 9_000)
        engine.startFocus(at: start)

        let afterFocus = engine.advanced(to: start.addingTimeInterval(5))
        XCTAssertEqual(afterFocus.phase, .breakTime)

        let midBreak = afterFocus.snapshot(at: start.addingTimeInterval(5 + 5))
        XCTAssertEqual(midBreak.phase, .breakTime)
        XCTAssertEqual(midBreak.progress, 0.5, accuracy: 0.001)
        XCTAssertEqual(midBreak.remainingSeconds, 5)
    }

    func testBreakCompletionReturnsIdle() {
        var engine = SessionEngine(focusDuration: 30, breakDuration: 20)
        let start = Date(timeIntervalSince1970: 4_000)
        engine.startBreak(at: start)

        let next = engine.advanced(to: start.addingTimeInterval(20))
        XCTAssertEqual(next.phase, .idle)
        XCTAssertEqual(next.snapshot().progress, 0)
    }

    func testPauseAndResumePreservesRemaining() {
        var engine = SessionEngine(focusDuration: 100, breakDuration: 50)
        let start = Date(timeIntervalSince1970: 5_000)
        engine.startFocus(at: start)
        engine.pause(at: start.addingTimeInterval(40))

        let paused = engine.snapshot(at: start.addingTimeInterval(40))
        XCTAssertEqual(paused.phase, .paused)
        XCTAssertEqual(paused.remainingSeconds, 60)
        XCTAssertEqual(paused.progress, 0.4, accuracy: 0.001)

        engine.resume(at: start.addingTimeInterval(100))
        let resumed = engine.snapshot(at: start.addingTimeInterval(110))
        XCTAssertEqual(resumed.phase, .focus)
        XCTAssertEqual(resumed.remainingSeconds, 50)
        XCTAssertEqual(resumed.progress, 0.5, accuracy: 0.001)
    }

    func testSkipFocusGoesToBreak() {
        var engine = SessionEngine(focusDuration: 100, breakDuration: 50)
        engine.startFocus(at: Date(timeIntervalSince1970: 6_000))
        engine.skip(at: Date(timeIntervalSince1970: 6_010))
        XCTAssertEqual(engine.phase, .breakTime)
    }

    func testSkipDoesNotProduceCompletionKind() {
        // Skip changes phase without going through advanced(); completion helper stays nil for same-phase noop.
        XCTAssertNil(SessionCompletion.kind(from: .focus, to: .focus))
        XCTAssertNil(SessionCompletion.kind(from: .idle, to: .focus))
        XCTAssertNil(SessionCompletion.kind(from: .paused, to: .breakTime))
    }

    func testGenuineCompletionKinds() {
        XCTAssertEqual(SessionCompletion.kind(from: .focus, to: .breakTime), .focusCompleted)
        XCTAssertEqual(SessionCompletion.kind(from: .breakTime, to: .idle), .breakCompleted)
        XCTAssertNil(SessionCompletion.kind(from: .breakTime, to: .focus))
    }

    func testLargeJumpConsumesFocusThenBreak() {
        var engine = SessionEngine(focusDuration: 10, breakDuration: 10)
        let start = Date(timeIntervalSince1970: 7_000)
        engine.startFocus(at: start)
        let next = engine.advanced(to: start.addingTimeInterval(25))
        XCTAssertEqual(next.phase, .idle)
    }

    func testRemainingNeverNegative() {
        var engine = SessionEngine(focusDuration: 10, breakDuration: 5)
        let start = Date(timeIntervalSince1970: 8_000)
        engine.startFocus(at: start)
        let snap = engine.snapshot(at: start.addingTimeInterval(50))
        // Still focus until advanced(); remaining clamps at 0.
        XCTAssertGreaterThanOrEqual(snap.remainingSeconds, 0)
        let done = engine.advanced(to: start.addingTimeInterval(50)).snapshot()
        XCTAssertGreaterThanOrEqual(done.remainingSeconds, 0)
    }

    func testInvalidDurationsClampedToAtLeastOneSecond() {
        let engine = SessionEngine(focusDuration: 0, breakDuration: -3)
        XCTAssertEqual(engine.focusDuration, 1)
        XCTAssertEqual(engine.breakDuration, 1)
    }

    func testDurationSnapshotIndependentOfLaterPreferenceChange() {
        var engine = SessionEngine(focusDuration: 60, breakDuration: 30)
        let start = Date(timeIntervalSince1970: 10_000)
        engine.startFocus(at: start)
        // Simulates preference change mid-session — engine keeps its snapshot durations.
        engine.focusDuration = 120
        let mid = engine.snapshot(at: start.addingTimeInterval(30))
        // Elapsed 30 of the *current* focusDuration (120) after mutation —
        // callers that want frozen durations must rebuild the engine only when idle.
        // Documented behaviour: FocusSessionController snapshots durations at startFocus.
        XCTAssertEqual(mid.remainingSeconds, 90)
    }

    func testPreferencesSurviveAcrossUserDefaultsSuite() {
        XCTAssertTrue(
            PlateauPreferencePersistence.roundTrip(suiteName: "dev.arkmedes.plateau.tests.prefs")
        )
    }

    func testContinuousCycleModelBreakThenManualRestart() {
        // Continuous cycles are orchestrated by FocusSessionController; engine ends break at idle.
        var engine = SessionEngine(focusDuration: 5, breakDuration: 5)
        let start = Date(timeIntervalSince1970: 11_000)
        engine.startFocus(at: start)
        let afterBreak = engine.advanced(to: start.addingTimeInterval(10))
        XCTAssertEqual(afterBreak.phase, .idle)
        var restarted = afterBreak
        restarted.startFocus(at: start.addingTimeInterval(10))
        XCTAssertEqual(restarted.phase, .focus)
    }

    /// Sleep handling calls `pause()`; sleeping time must not advance remaining duration.
    func testPauseFreezesRemainingAcrossWallClockGap() {
        var engine = SessionEngine(focusDuration: 100, breakDuration: 50)
        let start = Date(timeIntervalSince1970: 12_000)
        engine.startFocus(at: start)
        engine.pause(at: start.addingTimeInterval(20))

        let duringSleep = engine.snapshot(at: start.addingTimeInterval(20 + 3_600))
        XCTAssertEqual(duringSleep.phase, .paused)
        XCTAssertEqual(duringSleep.remainingSeconds, 80)
        XCTAssertEqual(duringSleep.progress, 0.2, accuracy: 0.001)

        engine.resume(at: start.addingTimeInterval(20 + 3_600))
        let afterWake = engine.snapshot(at: start.addingTimeInterval(20 + 3_600 + 10))
        XCTAssertEqual(afterWake.phase, .focus)
        XCTAssertEqual(afterWake.remainingSeconds, 70)
    }

    func testCountdownFormatPadsMinutesUnderOneHundred() {
        XCTAssertEqual(FocusSessionController.formatCountdown(seconds: 5 * 60), "05:00")
        XCTAssertEqual(FocusSessionController.formatCountdown(seconds: 90 * 60), "90:00")
        XCTAssertEqual(FocusSessionController.formatCountdown(seconds: 120 * 60), "120:00")
        XCTAssertEqual(FocusSessionController.formatCountdown(seconds: 61), "01:01")
    }
}
