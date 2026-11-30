# Changelog

All notable changes to Plateau are documented in this file.

## 0.1.0 (build 2) — 2026-11-30

### Added

- Functional focus/break companion session model (`SessionEngine`, `FocusSessionController`)
- Configurable focus/break durations with local `UserDefaults` persistence
- Menu bar countdown and session actions
- Companion window UI replacing the P01 PoC control board
- Unit tests for session timing math

### Fixed

- Targeted fixes for P01 hardware failures around background Touch Bar persistence:
  - Re-present system-modal Touch Bar after app switches (debounced)
  - Re-assert Control Strip presence on activation changes
  - Dismiss yields the normal macOS Touch Bar while keeping the Control Strip item
  - Control Strip tap reopens without calling `NSApp.activate`
  - Accessory activation policy when the window is closed to reduce focus stealing

### Notes

- Version remains `0.1.0`; build number is `2`
- P02 acceptance still requires owner hardware UAT of the five previously failing Touch Bar behaviours

## 0.1.0 (build 1) — 2026-11-30

### Added

- Initial native macOS Xcode project (SwiftUI + AppKit)
- Touch Bar proof of concept and private-API bridge
- Documentation set and MIT licence intent
