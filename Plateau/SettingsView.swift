//
//  SettingsView.swift
//  Plateau
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject private var preferences = PlateauPreferences.shared
    @ObservedObject private var session = FocusSessionController.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                BrandMarkView(size: 28, accent: PlateauTheme.focus, style: .tile)
                Text("Settings")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                Spacer()
                Button("Done") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }

            GlassSurface(padding: 14) {
                VStack(alignment: .leading, spacing: 12) {
                    sectionLabel("Session")

                    durationControl(
                        title: "Focus length",
                        subtitle: "Minutes of deep work",
                        value: $preferences.focusMinutes,
                        range: 1...180
                    )
                    Divider().opacity(0.35)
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

                    Divider().opacity(0.35)

                    Toggle(isOn: $preferences.continuousCycles) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Continuous cycles")
                            Text("Start the next focus when a break ends.")
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .toggleStyle(.switch)
                }
            }

            GlassSurface(padding: 14) {
                VStack(alignment: .leading, spacing: 12) {
                    sectionLabel("Companion")

                    Toggle(isOn: $preferences.showMenuBarCountdown) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Menu bar countdown")
                            Text("Show remaining time beside the Plateau mark.")
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .toggleStyle(.switch)

                    Divider().opacity(0.35)

                    Toggle(isOn: $preferences.autoEnableTouchBar) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Touch Bar on launch")
                            Text("Present Plateau on the Control Strip automatically.")
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .toggleStyle(.switch)
                }
            }
        }
        .padding(18)
        .frame(width: 340)
        .fixedSize(horizontal: false, vertical: true)
        .background {
            PlateauBackground(phase: .idle, pausedFrom: nil)
        }
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title.uppercased())
            .font(.system(size: 11, weight: .semibold, design: .rounded))
            .tracking(0.8)
            .foregroundStyle(.secondary)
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
