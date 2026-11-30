# Changelog

All notable changes to Plateau are documented in this file.

## 0.1.0 (build 1) — 2026-11-30

### Added

- Initial native macOS Xcode project (SwiftUI + AppKit)
- Welcome window with Plateau branding and Touch Bar test controls
- Menu bar status item so the app can remain running in the background
- Public standard `NSTouchBar` path for frontmost use
- Private-API bridge for Control Strip + system-modal Touch Bar presentation
- ~20 second fill → drain Touch Bar animation proof of concept
- Project documentation (`README`, `AGENTS`, `docs/*`) and MIT licence intent

### Notes

- Temporary bundle identifier: `dev.arkmedes.plateau`
- Deployment target: macOS 12.0
- No remote repository or CI in this release
