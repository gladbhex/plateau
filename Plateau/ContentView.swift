//
//  ContentView.swift
//  Plateau
//

import SwiftUI

struct ContentView: View {
    @ObservedObject private var session = FocusSessionController.shared
    @ObservedObject private var preferences = PlateauPreferences.shared
    @ObservedObject private var backgroundTouchBar = BackgroundTouchBarController.shared

    @State private var showSettings = false
    @State private var showAbout = false
    @State private var celebrationToken = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            PlateauBackground(phase: session.phase, pausedFrom: session.pausedFrom)

            VStack(spacing: 16) {
                header
                timerHero
                phaseContent
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.28), value: session.phase)
                Spacer(minLength: 4)
            }
            .padding(.horizontal, PlateauTheme.contentPadding)
            // fullSizeContentView draws under traffic lights — clear the titlebar.
            .padding(.top, 36)
            .padding(.bottom, 18)
        }
        .frame(width: PlateauTheme.windowWidth)
        .frame(minHeight: 580)
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showAbout) {
            AboutView()
        }
        .onReceive(NotificationCenter.default.publisher(for: .plateauOpenSettings)) { _ in
            showSettings = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .plateauOpenAbout)) { _ in
            showAbout = true
        }
        .onChange(of: session.justCompletedCycle) { completed in
            if completed {
                celebrationToken += 1
            }
        }
        .onChange(of: preferences.focusMinutes) { _ in
            session.syncDurationsFromPreferencesIfIdle()
        }
        .onChange(of: preferences.breakMinutes) { _ in
            session.syncDurationsFromPreferencesIfIdle()
        }
        .onChange(of: preferences.showMenuBarCountdown) { _ in
            NotificationCenter.default.post(name: .plateauSessionDidChange, object: nil)
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 10) {
            // Clear traffic-light cluster (fullSizeContentView).
            Color.clear.frame(width: 52, height: 1)

            BrandMarkView(
                size: 36,
                accent: PlateauTheme.accent(for: session.phase, pausedFrom: session.pausedFrom),
                style: .tile
            )

            VStack(alignment: .leading, spacing: 2) {
                Text("Plateau")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                Text("A little space to focus.")
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 30, height: 30)
            }
            .buttonStyle(.plain)
            .background(Circle().fill(Color.primary.opacity(0.06)))
            .help("Settings")
            .accessibilityLabel("Settings")
        }
    }

    private var timerHero: some View {
        let accent = PlateauTheme.accent(for: session.phase, pausedFrom: session.pausedFrom)
        let progressValue = session.phase == .idle ? 0 : session.progress
        let pipMood = PipMood(
            phase: session.phase,
            pausedFrom: session.pausedFrom,
            completed: session.justCompletedCycle
        )

        return GlassSurface(padding: 16) {
            VStack(spacing: 10) {
                ZStack {
                    CircularProgressView(progress: progressValue, accent: accent, lineWidth: 11)
                        .frame(width: 236, height: 236)

                    VStack(spacing: 4) {
                        PipView(
                            mood: pipMood,
                            size: 112,
                            animationsEnabled: preferences.pipAnimationEnabled,
                            celebrationToken: celebrationToken
                        )
                        .offset(y: -4)

                        Text(session.phase == .idle ? session.configuredFocusCountdown : session.countdownText)
                            .font(.system(size: 40, weight: .ultraLight, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.primary)
                            .frame(minWidth: 140)
                            .accessibilityLabel(
                                "Countdown \(session.phase == .idle ? session.configuredFocusCountdown : session.countdownText)"
                            )

                        Text(session.statusText.uppercased())
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .tracking(1.3)
                            .foregroundStyle(accent)
                    }
                }

                Text(session.friendlyMessage)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)

                if session.justCompletedCycle && session.phase == .idle {
                    Text("Nice work — you've earned a moment.")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(PlateauTheme.focus)
                        .transition(.opacity)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    @ViewBuilder
    private var phaseContent: some View {
        switch session.phase {
        case .idle:
            idleControls
        case .focus, .breakTime:
            runningControls(primaryTitle: "Pause", primarySystemImage: "pause.fill") {
                session.pause()
            }
        case .paused:
            runningControls(primaryTitle: "Resume", primarySystemImage: "play.fill") {
                session.resume()
            }
        }
    }

    private var idleControls: some View {
        VStack(spacing: 12) {
            GlassSurface(padding: 14) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Durations")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.secondary)

                    HStack(spacing: 7) {
                        ForEach(DurationPreset.allCases) { preset in
                            let selected = DurationPreset.matching(
                                focus: preferences.focusMinutes,
                                breakMinutes: preferences.breakMinutes
                            ) == preset
                            Button {
                                preferences.applyPreset(preset)
                                session.syncDurationsFromPreferencesIfIdle()
                            } label: {
                                Text(preset.label)
                                    .font(.system(size: 12, weight: selected ? .semibold : .medium, design: .rounded))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                            }
                            .buttonStyle(.plain)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(selected ? PlateauTheme.focus.opacity(0.22) : Color.primary.opacity(0.05))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder(selected ? PlateauTheme.focus.opacity(0.5) : Color.clear, lineWidth: 1)
                            )
                            .help("Focus \(preset.focusMinutes) min, break \(preset.breakMinutes) min")
                            .accessibilityLabel("Preset \(preset.label)")
                            .accessibilityAddTraits(selected ? .isSelected : [])
                        }
                    }

                    HStack(spacing: 12) {
                        compactStepper(title: "Focus", value: $preferences.focusMinutes, range: 1...180)
                        compactStepper(title: "Break", value: $preferences.breakMinutes, range: 1...60)
                    }
                }
            }

            Button {
                session.startFocus()
                if backgroundTouchBar.isAPIAvailable {
                    backgroundTouchBar.enable(presentModal: true)
                }
            } label: {
                Text("Start focusing")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.white)
            .background(
                RoundedRectangle(cornerRadius: PlateauTheme.controlRadius, style: .continuous)
                    .fill(PlateauTheme.focus)
            )
            .help("Start a focus session")
            .keyboardShortcut(.defaultAction)
            .accessibilityLabel("Start focusing")
        }
    }

    private func runningControls(primaryTitle: String, primarySystemImage: String, primaryAction: @escaping () -> Void) -> some View {
        VStack(spacing: 10) {
            Button(action: primaryAction) {
                Label(primaryTitle, systemImage: primarySystemImage)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.white)
            .background(
                RoundedRectangle(cornerRadius: PlateauTheme.controlRadius, style: .continuous)
                    .fill(PlateauTheme.accent(for: session.phase, pausedFrom: session.pausedFrom))
            )
            .help(primaryTitle)
            .keyboardShortcut(.defaultAction)

            HStack(spacing: 10) {
                secondaryButton(title: "Skip", systemImage: "forward.fill") {
                    session.skip()
                }
                secondaryButton(title: "Stop", systemImage: "stop.fill") {
                    session.stop()
                }
            }
        }
    }

    private func secondaryButton(title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.primary.opacity(0.85))
        .background(
            RoundedRectangle(cornerRadius: PlateauTheme.controlRadius, style: .continuous)
                .fill(Color.primary.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: PlateauTheme.controlRadius, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
        .help(title)
        .accessibilityLabel(title)
    }

    private func compactStepper(title: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
            Stepper(value: value, in: range) {
                Text("\(value.wrappedValue)m")
                    .font(.system(size: 13, design: .monospaced))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    ContentView()
}
