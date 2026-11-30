//
//  AboutView.swift
//  Plateau
//

import AppKit
import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    private var versionText: String {
        let short = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "—"
        return "Version \(short) (\(build))"
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Spacer()
                Button("Done") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }

            Image(nsImage: NSApplication.shared.applicationIconImage)
                .resizable()
                .interpolation(.high)
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: .black.opacity(0.12), radius: 6, y: 2)

            VStack(spacing: 4) {
                Text("Plateau")
                    .font(.system(size: 22, weight: .semibold, design: .rounded))
                Text("A little space to focus.")
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(.secondary)
                Text(versionText)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .padding(.top, 2)
            }

            GlassSurface(padding: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Open source · local only")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                    Text("Plateau never accounts, syncs, or phones home. Preferences and sessions stay on this Mac.")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Licence: MIT — Copyright © 2026 Arkmedes")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                    Text("Character and landscape artwork supplied by the owner (AI-generated).")
                        .font(.system(size: 10))
                        .foregroundStyle(.tertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(18)
        .frame(width: 320)
        .fixedSize(horizontal: false, vertical: true)
        .background {
            PlateauBackground(phase: .idle, pausedFrom: nil)
        }
    }
}
