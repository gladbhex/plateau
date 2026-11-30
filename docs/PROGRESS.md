# Progress — Plateau

## Completed (P01)

- [x] Inspected empty workspace and local toolchain
- [x] Created native Xcode macOS app (`Plateau.xcodeproj`)
- [x] SwiftUI welcome window + AppKit `AppDelegate`
- [x] Menu bar status item; app survives window close
- [x] Shared scheme `Plateau`
- [x] Ad-hoc local Debug signing (`dev.arkmedes.plateau`)
- [x] Private API bridge with runtime symbol resolution
- [x] PoC controls: standard / enable background / dismiss / start / stop animation
- [x] System-modal Touch Bar content: brand, progress, countdown, play/pause, dismiss
- [x] ~20s fill → drain test animation
- [x] Documentation set + MIT licence intent
- [x] `xcodebuild` Debug build succeeded; app launches
- [x] Universal `x86_64` + `arm64` Debug binary produced
- [x] Automated UI check: Background API Available; Control Strip Enabled; system modal Presented; fill→drain continued while Finder was frontmost

## Known issues / limitations

- Owner should still visually confirm Control Strip glyph + modal progress on the physical Touch Bar
- Touch Bar press → “does not activate Plateau” still needs manual confirmation
- Hardened Runtime is disabled when using ad-hoc codesign in Debug (Xcode note) — expected for local unsigned/adhoc runs
- No app icon assets yet (placeholder catalog entries)
- SwiftUI `Settings { EmptyView() }` is only a lifecycle anchor; real preferences UI comes later
- Private APIs are inherently fragile across OS updates

## Manual test checklist (owner)

1. Open `Plateau.xcodeproj` and Run
2. Confirm welcome window shows **Plateau** / tagline / controls
3. Confirm menu bar ⛰ item appears; quit window and reopen via status item
4. **Show standard Touch Bar** — with Plateau frontmost, confirm bar content
5. **Enable background Touch Bar** — confirm Control Strip shows Plateau item
6. Switch to Safari/Finder — confirm Control Strip item remains
7. Present modal bar; **Start test animation** — confirm fill then drain (~20s)
8. While another app is frontmost, tap Play/Pause — confirm Plateau does **not** jump forward
9. **Dismiss background Touch Bar** — confirm normal Touch Bar/Control Strip restore
10. Quit Plateau — confirm no leftover Control Strip item

## Next development phase (P02 recommendation)

**P02 — Core timer model and menu-bar session UX**

- Focus/break duration model and state machine
- Wire Touch Bar progress to real session phases (fill on focus, drain on break)
- Simple duration configuration in the main window
- Persist preferences locally (`UserDefaults`)
- Polish Control Strip icon and idle/active states
- Expand manual Touch Bar regression checklist after owner verification of P01

Stop before Pip character work and before packaging/distribution.
