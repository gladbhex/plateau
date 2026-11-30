//
//  ContentView.swift
//  Plateau
//

import SwiftUI

struct ContentView: View {
    @ObservedObject private var animation = TestAnimationController.shared
    @ObservedObject private var backgroundTouchBar = BackgroundTouchBarController.shared

    @State private var standardTouchBarNote = "Standard Touch Bar attaches when Plateau is frontmost."

    var body: some View {
        ZStack {
            background

            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    header
                    statusCard
                    controls
                    checklist
                }
                .padding(32)
                .frame(maxWidth: 560, alignment: .leading)
            }
        }
        .frame(minWidth: 520, minHeight: 560)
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
                .font(.system(size: 44, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary)

            Text("A little space to focus.")
                .font(.system(size: 18, weight: .regular, design: .rounded))
                .foregroundStyle(.secondary)

            Text("v0.1.0 — Touch Bar proof of concept")
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundStyle(.tertiary)
                .padding(.top, 4)
        }
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            labeledRow("Animation", animation.statusText)
            labeledRow("Countdown", animation.countdownText)
            ProgressView(value: animation.progress)
                .progressViewStyle(.linear)
                .tint(Color(red: 0.20, green: 0.55, blue: 0.45))

            labeledRow(
                "Background API",
                backgroundTouchBar.isAPIAvailable ? "Available" : "Unavailable"
            )
            labeledRow(
                "Control Strip",
                backgroundTouchBar.isEnabled ? "Enabled" : "Disabled"
            )
            labeledRow(
                "System modal",
                backgroundTouchBar.isPresented ? "Presented" : "Not presented"
            )

            if let error = backgroundTouchBar.lastError {
                Text(error)
                    .font(.system(size: 12))
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            } else if !backgroundTouchBar.isAPIAvailable, let reason = backgroundTouchBar.unavailabilityReason {
                Text(reason)
                    .font(.system(size: 12))
                    .foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Text(standardTouchBarNote)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Touch Bar tests")
                .font(.system(size: 14, weight: .semibold, design: .rounded))

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                actionButton("Show standard Touch Bar", systemImage: "laptopcomputer") {
                    NSApplication.shared.touchBar = StandardTouchBarController.shared.makeTouchBar()
                    NSApp.activate(ignoringOtherApps: true)
                    standardTouchBarNote = "Standard Touch Bar refreshed. Visible only while Plateau is frontmost."
                }

                actionButton("Enable background Touch Bar", systemImage: "rectangle.bottomthird.inset.filled") {
                    backgroundTouchBar.enable()
                }

                actionButton("Dismiss background Touch Bar", systemImage: "xmark.circle") {
                    backgroundTouchBar.dismiss()
                }

                actionButton("Start test animation", systemImage: "play.fill") {
                    animation.start()
                }

                actionButton("Stop test animation", systemImage: "stop.fill") {
                    animation.stop()
                }
            }
        }
    }

    private var checklist: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Manual checks")
                .font(.system(size: 14, weight: .semibold, design: .rounded))

            Text("1. Enable background Touch Bar, then switch to Safari or Finder.")
            Text("2. Confirm the Control Strip still shows the Plateau item.")
            Text("3. Open the system-modal bar and start the animation.")
            Text("4. Confirm fill → drain continues while another app is frontmost.")
            Text("5. Tap Play/Pause and Dismiss without Plateau coming forward.")
        }
        .font(.system(size: 12))
        .foregroundStyle(.secondary)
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
