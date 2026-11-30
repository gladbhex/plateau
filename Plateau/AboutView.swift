//
//  AboutView.swift
//  Plateau
//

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

            BrandMarkView(size: 56, accent: PlateauTheme.focus, style: .tile)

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
