//
//  PlateauApp.swift
//  Plateau
//

import SwiftUI

@main
struct PlateauApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // Native Settings scene (⌘,) — same view as the in-window sheet.
        Settings {
            SettingsView()
        }
        .commands {
            // Replace the system About panel with Plateau's custom About sheet.
            CommandGroup(replacing: .appInfo) {
                Button("About Plateau") {
                    AppDelegate.sharedShowWindow()
                    NotificationCenter.default.post(name: .plateauOpenAbout, object: nil)
                }
            }
        }
    }
}
