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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            PlateauBackground(phase: session.phase, pausedFrom: session.pausedFrom)

            VStack(spacing: 18) {
                header
                timerHero
                phaseContent
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.28), value: session.phase)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, PlateauTheme.contentPadding)
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
        .frame(width: PlateauTheme.windowWidth)
        .frame(minHeight: 520)
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .onReceive(NotificationCenter.default.publisher(for: .plateauOpenSettings)) { _ in
            showSettings = true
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
            PlateauMark(size: 30, color: PlateauTheme.accent(for: session.phase, pausedFrom: session.pausedFrom))

            VStack(alignment: .leading, spacing: 2) {
                Text("Plateau")
                    .font(.system(size: 22, weight: .semibold, design: .rounded))
                Text("A little space to focus.")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 14, weight: .medium))
                    .padding(8)
            }
            .buttonStyle(.plain)
            .modifier(GlassChipModifier())
            .help("Settings")
            .accessibilityLabel("Settings")
        }
    }

    private var timerHero: some View {
        let accent = PlateauTheme.accent(for: session.phase, pausedFrom: session.pausedFrom)
        let progressValue = session.phase == .idle ? 0 : session.progress

        return GlassSurface(padding: 20) {
            VStack(spacing: 14) {
                ZStack {
                    CircularProgressView(progress: progressValue, accent: accent, lineWidth: 9)
                        .frame(width: 196, height: 196)

                    VStack(spacing: 8) {
                        PipView(
                            mood: PipMood(phase: session.phase, pausedFrom: session.pausedFrom),
                            size: 48
                        )

                        Text(session.phase == .idle ? session.configuredFocusCountdown : session.countdownText)
                            .font(.system(size: 44, weight: .ultraLight, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.primary)
                            // Fixed-width digits prevent per-second layout jumps.
                            .frame(minWidth: 140)
                            .accessibilityLabel("Countdown \(session.phase == .idle ? session.configuredFocusCountdown : session.countdownText)")

                        Text(session.statusText.uppercased())
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .tracking(1.2)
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
        VStack(spacing: 14) {
            GlassSurface(padding: 14) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Durations")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.secondary)

                    HStack(spacing: 8) {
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
                                    .strokeBorder(selected ? PlateauTheme.focus.opacity(0.55) : Color.clear, lineWidth: 1)
                            )
                            .help("Focus \(preset.focusMinutes) min, break \(preset.breakMinutes) min")
                            .accessibilityLabel("Preset \(preset.label)")
                            .accessibilityAddTraits(selected ? .isSelected : [])
                        }
                    }

                    HStack {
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

    private func secondaryButton(title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
        }
        .buttonStyle(.plain)
        .modifier(GlassChipModifier(cornerRadius: PlateauTheme.controlRadius))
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

private struct GlassChipModifier: ViewModifier {
    var cornerRadius: CGFloat = 10
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if reduceTransparency {
            content.background(shape.fill(Color(nsColor: .controlBackgroundColor)))
        } else if #available(macOS 26.0, *) {
            content.glassEffect(.regular.interactive(), in: shape)
        } else {
            content.background(shape.fill(.thinMaterial))
        }
    }
}

#Preview {
    ContentView()
}
