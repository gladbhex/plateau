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
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Settings")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                Spacer()
                Button("Done") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }

            GlassSurface {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Session")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)

                    durationRow(title: "Focus", value: $preferences.focusMinutes, range: 1...180)
                    durationRow(title: "Break", value: $preferences.breakMinutes, range: 1...60)

                    if session.isRunning {
                        Text("Duration changes apply to the next session.")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }

                    Toggle("Continuous focus cycles", isOn: $preferences.continuousCycles)
                        .help("After a break ends, start the next focus automatically.")
                }
            }

            GlassSurface {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Companion")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)

                    Toggle("Show countdown in menu bar", isOn: $preferences.showMenuBarCountdown)
                        .help("When off, the menu bar shows only the Plateau mark during a session.")

                    Toggle("Show Touch Bar automatically", isOn: $preferences.autoEnableTouchBar)
                        .help("Install the Control Strip item and present Plateau’s Touch Bar at launch.")
                }
            }

            Spacer(minLength: 0)
        }
        .padding(22)
        .frame(width: 360, height: 420)
        .background {
            PlateauBackground(phase: .idle, pausedFrom: nil)
        }
    }

    private func durationRow(title: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        HStack {
            Text(title)
            Spacer()
            Stepper(value: value, in: range) {
                Text("\(value.wrappedValue) min")
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .frame(minWidth: 64, alignment: .trailing)
            }
            .disabled(session.isRunning)
        }
    }
}
