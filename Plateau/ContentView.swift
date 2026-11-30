//
//  ContentView.swift
//  Plateau
//

import SwiftUI

struct ContentView: View {
    @ObservedObject private var session = FocusSessionController.shared
    @ObservedObject private var preferences = PlateauPreferences.shared
    @ObservedObject private var backgroundTouchBar = BackgroundTouchBarController.shared

    var body: some View {
        ZStack {
            background

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    sessionCard
                    durationCard
                    sessionControls
                    touchBarCard
                    uatChecklist
                }
                .padding(28)
                .frame(maxWidth: 560, alignment: .leading)
            }
        }
        .frame(minWidth: 520, minHeight: 600)
    }

    private var background: some View {
        LinearGradient(
            colors: [
                Color(nsColor: .windowBackgroundColor),
                Color(red: 0.78, green: 0.88, blue: 0.84).opacity(0.55),
                Color(red: 0.93, green: 0.90, blue: 0.82).opacity(0.7)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Plateau")
                .font(.system(size: 42, weight: .semibold, design: .rounded))

            Text("A little space to focus.")
                .font(.system(size: 17, weight: .regular, design: .rounded))
                .foregroundStyle(.secondary)

            Text("v0.1.0 (2) — Functional focus companion")
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundStyle(.tertiary)
        }
    }

    private var sessionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            labeledRow("Phase", session.statusText)
            labeledRow("Remaining", session.phase == .idle ? "--:--" : session.countdownText)
            ProgressView(value: session.progress)
                .progressViewStyle(.linear)
                .tint(session.phase == .breakTime
                      ? Color(red: 0.55, green: 0.45, blue: 0.25)
                      : Color(red: 0.20, green: 0.55, blue: 0.45))
        }
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var durationCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Durations")
                .font(.system(size: 14, weight: .semibold, design: .rounded))

            Stepper(value: $preferences.focusMinutes, in: 1...180) {
                HStack {
                    Text("Focus")
                    Spacer()
                    Text("\(preferences.focusMinutes) min")
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
            }
            .disabled(session.isRunning)

            Stepper(value: $preferences.breakMinutes, in: 1...60) {
                HStack {
                    Text("Break")
                    Spacer()
                    Text("\(preferences.breakMinutes) min")
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
            }
            .disabled(session.isRunning)

            Toggle("Auto-enable Touch Bar on launch", isOn: $preferences.autoEnableTouchBar)
                .toggleStyle(.checkbox)
        }
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var sessionControls: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Session")
                .font(.system(size: 14, weight: .semibold, design: .rounded))

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                actionButton("Start focus", systemImage: "play.fill") {
                    session.startFocus()
                    ensureTouchBarPresented()
                }
                actionButton("Play / Pause", systemImage: "pause.fill") {
                    session.togglePlayPause()
                }
                actionButton("Skip phase", systemImage: "forward.fill") {
                    session.skip()
                }
                actionButton("Stop", systemImage: "stop.fill") {
                    session.stop()
                }
            }
        }
    }

    private var touchBarCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Touch Bar")
                .font(.system(size: 14, weight: .semibold, design: .rounded))

            labeledRow(
                "Background API",
                backgroundTouchBar.isAPIAvailable ? "Available" : "Unavailable"
            )
            labeledRow(
                "Control Strip",
                backgroundTouchBar.isEnabled ? "Installed" : "Removed"
            )
            labeledRow(
                "Modal wanted",
                backgroundTouchBar.wantsPresented ? "Yes" : "No (dismissed)"
            )

            if let error = backgroundTouchBar.lastError {
                Text(error)
                    .font(.system(size: 12))
                    .foregroundStyle(.red)
            } else if !backgroundTouchBar.isAPIAvailable, let reason = backgroundTouchBar.unavailabilityReason {
                Text(reason)
                    .font(.system(size: 12))
                    .foregroundStyle(.orange)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                actionButton("Show Touch Bar", systemImage: "rectangle.bottomthird.inset.filled") {
                    backgroundTouchBar.enable(presentModal: true)
                }
                actionButton("Dismiss Touch Bar", systemImage: "xmark.circle") {
                    backgroundTouchBar.dismissModalKeepingControlStrip()
                }
                actionButton("Remove Control Strip", systemImage: "trash") {
                    backgroundTouchBar.teardown()
                }
            }

            Text("Dismiss keeps the ⛰ Control Strip item so you can reopen without activating Plateau.")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var uatChecklist: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Hardware UAT (P02)")
                .font(.system(size: 14, weight: .semibold, design: .rounded))

            Group {
                Text("Regression (must still pass)")
                    .fontWeight(.medium)
                Text("• Control Strip mountain icon appears")
                Text("• Tapping the icon opens Plateau’s Touch Bar")
                Text("• Progress + countdown visible; fill/drain correct")
                Text("• Quitting removes custom Touch Bar controls")
            }

            Group {
                Text("Previously failed — must pass for P02 acceptance")
                    .fontWeight(.medium)
                    .padding(.top, 4)
                Text("• Switch to Cursor/Safari — Plateau Touch Bar stays visible")
                Text("• Play/pause while another app is active")
                Text("• Touch Bar use does not activate Plateau’s window")
                Text("• Dismiss restores the normal macOS Touch Bar")
                Text("• Reopen Plateau’s bar from the Control Strip")
            }
        }
        .font(.system(size: 12))
        .foregroundStyle(.secondary)
    }

    private func ensureTouchBarPresented() {
        if backgroundTouchBar.isAPIAvailable {
            backgroundTouchBar.enable(presentModal: true)
        }
    }

    private func labeledRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(.body, design: .monospaced))
        }
        .font(.system(size: 13))
    }

    private func actionButton(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 8)
                .padding(.horizontal, 4)
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
    }
}

#Preview {
    ContentView()
}
