//
//  PipView.swift
//  Plateau
//
//  Illustrated Pip from owner-supplied artwork + lightweight native motion.
//  Frame sequences / APNGs are kept as source only — not loaded at runtime.
//

import AppKit
import SwiftUI

enum PipMood: Equatable {
    case idle
    case focus
    case breakTime
    case paused
    case completed

    init(phase: SessionPhase, pausedFrom: SessionPhase? = nil, completed: Bool = false) {
        if completed, phase == .idle {
            self = .completed
            return
        }
        switch phase {
        case .idle:
            self = .idle
        case .focus:
            self = .focus
        case .breakTime:
            self = .breakTime
        case .paused:
            self = pausedFrom == .breakTime ? .breakTime : .paused
        }
    }

    var imageName: String {
        switch self {
        case .idle: return "PipIdle"
        case .focus: return "PipFocus"
        case .breakTime: return "PipBreak"
        case .paused: return "PipPaused"
        case .completed: return "PipCompleted"
        }
    }
}

struct PipView: View {
    var mood: PipMood
    var size: CGFloat = 110
    var animationsEnabled: Bool = true
    var celebrationToken: Int = 0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    @State private var breath: CGFloat = 0
    @State private var celebrateScale: CGFloat = 1
    @State private var celebrateLift: CGFloat = 0

    var body: some View {
        let motionAllowed = animationsEnabled
            && !reduceMotion
            && !systemReduceMotion
            && scenePhase != .background

        Image(mood.imageName)
            .resizable()
            .interpolation(.high)
            .aspectRatio(contentMode: .fit)
            .frame(width: size, height: size)
            .scaleEffect(1 + breath * motionScale + (celebrateScale - 1))
            .offset(y: -breath * 2.2 * motionOffset + celebrateLift)
            .accessibilityLabel(accessibilityLabel)
            .onAppear {
                if motionAllowed { startBreathing() }
            }
            .onChange(of: mood) { newMood in
                breath = 0
                if motionAllowed {
                    startBreathing()
                    if newMood == .completed {
                        playCelebration()
                    }
                }
            }
            .onChange(of: celebrationToken) { _ in
                if mood == .completed, motionAllowed {
                    playCelebration()
                }
            }
            .onChange(of: animationsEnabled) { enabled in
                if enabled, motionAllowed {
                    startBreathing()
                } else {
                    withAnimation(nil) { breath = 0 }
                }
            }
            .onChange(of: scenePhase) { phase in
                if phase == .background {
                    breath = 0
                } else if motionAllowed {
                    startBreathing()
                }
            }
    }

    private var motionScale: CGFloat {
        switch mood {
        case .paused: return 0
        case .focus: return 0.012
        case .breakTime: return 0.018
        case .completed: return 0.02
        case .idle: return 0.016
        }
    }

    private var motionOffset: CGFloat {
        switch mood {
        case .paused: return 0
        case .focus: return 0.55
        case .breakTime: return 1.0
        case .completed: return 0.8
        case .idle: return 0.85
        }
    }

    private var systemReduceMotion: Bool {
        NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    }

    private var accessibilityLabel: String {
        switch mood {
        case .idle: return "Pip, waiting"
        case .focus: return "Pip, focusing"
        case .breakTime: return "Pip, resting"
        case .paused: return "Pip, paused"
        case .completed: return "Pip, celebrating"
        }
    }

    private func startBreathing() {
        guard mood != .paused else {
            withAnimation(.easeInOut(duration: 0.2)) { breath = 0 }
            return
        }
        let duration: Double
        switch mood {
        case .focus: duration = 2.4
        case .breakTime: duration = 3.2
        case .completed: duration = 1.6
        default: duration = 2.8
        }
        withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
            breath = 1
        }
    }

    private func playCelebration() {
        celebrateScale = 1
        celebrateLift = 0
        withAnimation(.spring(response: 0.38, dampingFraction: 0.55)) {
            celebrateScale = 1.08
            celebrateLift = -6
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            withAnimation(.easeOut(duration: 0.45)) {
                celebrateScale = 1
                celebrateLift = 0
            }
        }
    }
}
