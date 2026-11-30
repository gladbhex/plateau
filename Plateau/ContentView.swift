//
//  ContentView.swift
//  Plateau
//

import SwiftUI

struct ContentView: View {
    @ObservedObject private var session = FocusSessionController.shared
    @ObservedObject private var preferences = PlateauPreferences.shared
    @ObservedObject private var backgroundTouchBar = BackgroundTouchBarController.shared

    @State private var showAbout = false
    @State private var celebrationToken = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            PlateauBackground(phase: session.phase, pausedFrom: session.pausedFrom)

            VStack(spacing: 12) {
                header
                timerHero
                if session.phase == .idle {
                    phaseContent
                        .animation(reduceMotion ? nil : .easeInOut(duration: 0.28), value: session.phase)
                } else {
                    // Running/paused have fewer controls — distribute remaining height
                    // so actions sit nearer the landscape without resizing the window.
                    Spacer(minLength: 16)
                    phaseContent
                        .animation(reduceMotion ? nil : .easeInOut(duration: 0.28), value: session.phase)
                    Spacer(minLength: 28)
                }
            }
            .padding(.horizontal, PlateauTheme.contentPadding)
            .padding(.top, 34)
            .padding(.bottom, session.phase == .idle ? 16 : 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .frame(width: PlateauTheme.windowWidth)
        .frame(minHeight: PlateauTheme.windowMinHeight)
        .clipped()
        .sheet(isPresented: $showAbout) {
            AboutView()
        }
        .onReceive(NotificationCenter.default.publisher(for: .plateauOpenSettings)) { _ in
            AppDelegate.openSettingsWindow()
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
            // Traffic lights sit in the transparent titlebar; keep content clear of them.
            Color.clear.frame(width: 48, height: 1)

            BrandMarkView(
                size: 32,
                accent: PlateauTheme.accent(for: session.phase, pausedFrom: session.pausedFrom),
                style: .tile
            )
            .layoutPriority(1)

            VStack(alignment: .leading, spacing: 1) {
                Text("Plateau")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                Text("A little space to focus.")
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .layoutPriority(1)

            Spacer(minLength: 4)

            Button {
                AppDelegate.openSettingsWindow()
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 28, height: 28)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .background(Circle().fill(Color.primary.opacity(0.06)))
            .help("Settings")
            .accessibilityLabel("Settings")
            .layoutPriority(2)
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

        return GlassSurface(padding: 14) {
            VStack(spacing: 8) {
                ZStack {
                    CircularProgressView(progress: progressValue, accent: accent, lineWidth: 10)
                        .frame(width: 220, height: 220)

                    VStack(spacing: 2) {
                        PipView(
                            mood: pipMood,
                            size: 100,
                            animationsEnabled: preferences.pipAnimationEnabled,
                            celebrationToken: celebrationToken
                        )

                        Text(session.displayCountdown)
                            .font(.system(size: 36, weight: .ultraLight, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.primary)
                            .accessibilityLabel("Countdown \(session.displayCountdown)")

                        Text(session.statusText.uppercased())
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .tracking(1.2)
                            .foregroundStyle(accent)
                    }
                }
                .frame(maxWidth: .infinity)

                Text(session.friendlyMessage)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)

                if session.justCompletedCycle && session.phase == .idle {
                    Text("Nicely done.")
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
        VStack(spacing: 10) {
            GlassSurface(padding: 12) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Durations")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.secondary)

                    HStack(spacing: 6) {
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
                                    .font(.system(size: 11, weight: selected ? .semibold : .medium, design: .rounded))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 7)
                            }
                            .buttonStyle(.plain)
                            .background(
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(selected ? PlateauTheme.focus.opacity(0.22) : Color.primary.opacity(0.05))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .strokeBorder(selected ? PlateauTheme.focus.opacity(0.5) : Color.clear, lineWidth: 1)
                            )
                            .help("Focus \(preset.focusMinutes) min, break \(preset.breakMinutes) min")
                            .accessibilityLabel("Preset \(preset.label)")
                            .accessibilityAddTraits(selected ? .isSelected : [])
                        }
                    }

                    HStack(spacing: 8) {
                        durationCard(title: "Focus", value: $preferences.focusMinutes, range: 1...180)
                        durationCard(title: "Break", value: $preferences.breakMinutes, range: 1...60)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            primaryButton(title: "Start focusing", systemImage: nil) {
                session.startFocus()
                if backgroundTouchBar.isAPIAvailable {
                    backgroundTouchBar.enable(presentModal: true)
                }
            }
        }
    }

    private func runningControls(primaryTitle: String, primarySystemImage: String, primaryAction: @escaping () -> Void) -> some View {
        VStack(spacing: 8) {
            primaryButton(title: primaryTitle, systemImage: primarySystemImage, action: primaryAction)

            HStack(spacing: 8) {
                secondaryButton(title: "Skip", systemImage: "forward.fill") {
                    session.skip()
                }
                secondaryButton(title: "Stop", systemImage: "stop.fill") {
                    session.stop()
                }
            }
        }
    }

    private func primaryButton(title: String, systemImage: String?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Group {
                if let systemImage {
                    Label(title, systemImage: systemImage)
                } else {
                    Text(title)
                }
            }
            .font(.system(size: 15, weight: .semibold, design: .rounded))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.white)
        .background(
            RoundedRectangle(cornerRadius: PlateauTheme.controlRadius, style: .continuous)
                .fill(PlateauTheme.accent(for: session.phase, pausedFrom: session.pausedFrom))
        )
        .help(title)
        .keyboardShortcut(.defaultAction)
        .accessibilityLabel(title)
    }

    private func secondaryButton(title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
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

    private func durationCard(title: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)

            HStack(spacing: 6) {
                durationStepButton(systemImage: "minus") {
                    value.wrappedValue = max(range.lowerBound, value.wrappedValue - 1)
                }
                .disabled(session.isRunning || value.wrappedValue <= range.lowerBound)

                Text("\(value.wrappedValue)m")
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .frame(maxWidth: .infinity)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                durationStepButton(systemImage: "plus") {
                    value.wrappedValue = min(range.upperBound, value.wrappedValue + 1)
                }
                .disabled(session.isRunning || value.wrappedValue >= range.upperBound)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.primary.opacity(0.04))
        )
    }

    private func durationStepButton(systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 11, weight: .bold))
                .frame(width: 26, height: 26)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(Color.primary.opacity(0.07))
        )
        .disabled(session.isRunning)
    }
}

#Preview {
    ContentView()
}
