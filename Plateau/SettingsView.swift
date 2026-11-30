//
//  SettingsView.swift
//  Plateau
//

import AppKit
import SwiftUI

struct SettingsView: View {
    @ObservedObject private var preferences = PlateauPreferences.shared
    @ObservedObject private var session = FocusSessionController.shared
    @ObservedObject private var launchAtLogin = LaunchAtLoginController.shared
    @Environment(\.dismiss) private var dismiss

    private let panelWidth: CGFloat = 380
    /// Tall enough for Session + Companion rows on the Settings scene without clipping.
    private let panelHeight: CGFloat = 580

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                BrandMarkView(size: 26, accent: PlateauTheme.focus, style: .tile)
                Text("Settings")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                Spacer(minLength: 8)
                Button("Done") {
                    dismiss()
                    // Settings scene: ensure the window closes on older macOS too.
                    NSApp.keyWindow?.close()
                }
                .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 8)

            ScrollView(.vertical, showsIndicators: true) {
                VStack(alignment: .leading, spacing: 10) {
                    sessionSection
                    companionSection
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
        }
        .frame(width: panelWidth, height: panelHeight)
        .background {
            PlateauBackground(phase: .idle, pausedFrom: nil)
        }
    }

    private var sessionSection: some View {
        GlassSurface(padding: 10) {
            VStack(alignment: .leading, spacing: 8) {
                sectionLabel("Session")

                durationControl(
                    title: "Focus length",
                    subtitle: "Minutes of deep work",
                    value: $preferences.focusMinutes,
                    range: 1...180
                )
                Divider().opacity(0.3)
                durationControl(
                    title: "Break length",
                    subtitle: "Minutes to recharge",
                    value: $preferences.breakMinutes,
                    range: 1...60
                )

                if session.isRunning {
                    Text("Changes apply to the next session.")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }

                Divider().opacity(0.3)

                Toggle(isOn: $preferences.continuousCycles) {
                    labeled("Continuous cycles", "Start the next focus when a break ends.")
                }
                .toggleStyle(.switch)
            }
        }
    }

    private var companionSection: some View {
        GlassSurface(padding: 10) {
            VStack(alignment: .leading, spacing: 7) {
                sectionLabel("Companion")

                Toggle(isOn: $preferences.showMenuBarCountdown) {
                    labeled("Menu bar countdown", "Show remaining time beside the Plateau mark.")
                }
                .toggleStyle(.switch)

                Divider().opacity(0.3)

                Toggle(isOn: $preferences.autoEnableTouchBar) {
                    labeled("Touch Bar on launch", "Present Plateau on the Control Strip automatically.")
                }
                .toggleStyle(.switch)

                Divider().opacity(0.3)

                Toggle(isOn: $preferences.pipAnimationEnabled) {
                    labeled("Pip animation", "Gentle motion when Reduce Motion is off.")
                }
                .toggleStyle(.switch)

                Divider().opacity(0.3)

                Toggle(isOn: $preferences.soundEnabled) {
                    labeled("Completion sounds", "Quiet system sounds when a phase ends naturally.")
                }
                .toggleStyle(.switch)

                Divider().opacity(0.3)

                Toggle(isOn: $preferences.notificationsEnabled) {
                    labeled("Completion notifications", "Local alerts only — never remote or networked.")
                }
                .toggleStyle(.switch)
                .onChange(of: preferences.notificationsEnabled) { enabled in
                    if enabled {
                        CompletionFeedback.requestNotificationAuthorizationIfNeeded()
                    }
                }

                Divider().opacity(0.3)

                Toggle(isOn: Binding(
                    get: { launchAtLogin.isEnabled },
                    set: { launchAtLogin.setEnabled($0) }
                )) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Open at login")
                        Text(launchAtLogin.statusMessage)
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .toggleStyle(.switch)
                .disabled(!launchAtLogin.isAvailable)
                .onAppear { launchAtLogin.refresh() }
            }
        }
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title.uppercased())
            .font(.system(size: 11, weight: .semibold, design: .rounded))
            .tracking(0.8)
            .foregroundStyle(.secondary)
    }

    private func labeled(_ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            Text(subtitle)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func durationControl(
        title: String,
        subtitle: String,
        value: Binding<Int>,
        range: ClosedRange<Int>
    ) -> some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Stepper(value: value, in: range) {
                Text("\(value.wrappedValue)m")
                    .font(.system(.body, design: .monospaced))
                    .frame(minWidth: 40, alignment: .trailing)
            }
            .disabled(session.isRunning)
        }
    }
}
