//
//  PlateauTheme.swift
//  Plateau
//
//  Small coherent palette and metrics — not a heavyweight design system.
//

import SwiftUI

enum PlateauTheme {
    // Focus — sage green
    static let focus = Color(red: 0.42, green: 0.58, blue: 0.46)
    static let focusSoft = Color(red: 0.55, green: 0.68, blue: 0.56)

    // Break — soft sky blue
    static let breakPhase = Color(red: 0.45, green: 0.62, blue: 0.78)
    static let breakSoft = Color(red: 0.62, green: 0.74, blue: 0.86)

    // Paused — warm muted amber
    static let paused = Color(red: 0.78, green: 0.62, blue: 0.38)

    // Landscape accents
    static let earth = Color(red: 0.55, green: 0.48, blue: 0.38)
    static let mist = Color(red: 0.88, green: 0.90, blue: 0.88)

    static let windowWidth: CGFloat = 400
    static let contentPadding: CGFloat = 22
    static let cornerRadius: CGFloat = 18
    static let controlRadius: CGFloat = 12

    static func accent(for phase: SessionPhase, pausedFrom: SessionPhase? = nil) -> Color {
        switch phase {
        case .idle:
            return focus
        case .focus:
            return focus
        case .breakTime:
            return breakPhase
        case .paused:
            if pausedFrom == .breakTime {
                return breakPhase.opacity(0.85)
            }
            return paused
        }
    }

    static func friendlyMessage(for phase: SessionPhase, pausedFrom: SessionPhase? = nil) -> String {
        switch phase {
        case .idle:
            return "A little space to focus."
        case .focus:
            return "Settle in. One thing at a time."
        case .breakTime:
            return "Take a little breather."
        case .paused:
            if pausedFrom == .breakTime {
                return "Whenever you're ready."
            }
            return "Paused — your place is saved."
        }
    }
}

enum DurationPreset: Equatable, Identifiable, CaseIterable {
    case fifteenThree
    case twentyFiveFive
    case fiftyTen
    case ninetyFifteen

    var id: String { label }

    var focusMinutes: Int {
        switch self {
        case .fifteenThree: return 15
        case .twentyFiveFive: return 25
        case .fiftyTen: return 50
        case .ninetyFifteen: return 90
        }
    }

    var breakMinutes: Int {
        switch self {
        case .fifteenThree: return 3
        case .twentyFiveFive: return 5
        case .fiftyTen: return 10
        case .ninetyFifteen: return 15
        }
    }

    var label: String {
        "\(focusMinutes)/\(breakMinutes)"
    }

    static func matching(focus: Int, breakMinutes: Int) -> DurationPreset? {
        allCases.first { $0.focusMinutes == focus && $0.breakMinutes == breakMinutes }
    }
}
