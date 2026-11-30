//
//  SessionCompletion.swift
//  Plateau
//
//  Pure helpers for genuine phase-completion events (testable without AppKit).
//

import Foundation

enum SessionCompletionKind: Equatable {
    case focusCompleted
    case breakCompleted
}

enum SessionCompletion {
    /// Detects a genuine automatic completion between two engine phases.
    /// Skip/stop paths never call this with transitional states from `advanced(to:)`.
    static func kind(from before: SessionPhase, to after: SessionPhase) -> SessionCompletionKind? {
        if before == .focus && after == .breakTime {
            return .focusCompleted
        }
        if before == .breakTime && after == .idle {
            return .breakCompleted
        }
        return nil
    }
}
