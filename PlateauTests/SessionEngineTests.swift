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
        // Outstanding P02 validation: focus → break is automatic in the engine.
        var engine = SessionEngine(focusDuration: 5, breakDuration: 10)
        let start = Date(timeIntervalSince1970: 9_000)
        engine.startFocus(at: start)

        let afterFocus = engine.advanced(to: start.addingTimeInterval(5))
        XCTAssertEqual(afterFocus.phase, .breakTime)

        let midBreak = afterFocus.snapshot(at: start.addingTimeInterval(5 + 5))
        XCTAssertEqual(midBreak.phase, .breakTime)
        // Break drains from full toward empty.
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

    func testPreferencesSurviveAcrossUserDefaultsSuite() {
        // Outstanding P02 validation: preferences persist via UserDefaults.
        XCTAssertTrue(
            PlateauPreferencePersistence.roundTrip(suiteName: "dev.arkmedes.plateau.tests.prefs")
        )
    }
}
