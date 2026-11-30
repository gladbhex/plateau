//
//  PlateauApp.swift
//  Plateau
//
//  Version 0.1.0 (1) — Touch Bar feasibility proof of concept.
//

import SwiftUI

@main
struct PlateauApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // Window is created from AppDelegate so we also keep a menu-bar presence
        // after the welcome window closes.
        Settings {
            SettingsView()
        }
    }
}
