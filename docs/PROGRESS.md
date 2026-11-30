# Progress — Plateau

## P01 physical hardware UAT (owner-corrected)

### PASS — 5/10

- Plateau Control Strip mountain icon appears.
- Tapping the icon opens Plateau's Touch Bar.
- Progress bar and countdown are clearly visible.
- Progress fills and drains correctly.
- Quitting Plateau removes its custom Touch Bar controls.

### FAIL — 5/10 (mandatory P02 fixes)

- Switching to Cursor or Safari keeps Plateau visible.
- Play/pause works while another application is active.
- Touch Bar interaction does not activate the Plateau window.
- Dismiss restores the normal macOS Touch Bar.
- Plateau can be reopened from the Control Strip.

P01 is conditionally accepted. These five failures are **not** marked passed.

## Completed (P01)

- Native Xcode macOS app, Touch Bar PoC, private API bridge, docs, local git

## Completed (P02)

- [x] Recorded corrected P01 hardware PASS/FAIL results
- [x] Focus/break `SessionEngine` + `FocusSessionController`
- [x] Local preferences (`UserDefaults`) for focus/break durations + auto-enable Touch Bar
- [x] Main window companion UI (durations, session controls, Touch Bar controls)
- [x] Menu bar status with live countdown + session actions
- [x] Touch Bar wired to real session progress (fill on focus, drain on break)
- [x] App-switch re-presentation + Control Strip presence re-assert
- [x] Dismiss keeps Control Strip; reopen via strip; teardown on quit
- [x] Accessory activation policy when window closed (reduce TB activation)
- [x] Build number → 2 (version remains 0.1.0)
- [x] Unit tests for `SessionEngine`
- [x] Documentation + local commit

## Known issues / limitations

- P02 acceptance still requires owner hardware re-test of the five previously failing items
- Private APIs remain fragile / non–App Store
- Ad-hoc Debug signing disables hardened runtime
- If macOS rate-limits aggressive `presentSystemModalTouchBar`, persistence may still flake — debounce is in place; document if hardware still fails

## P02 hardware UAT checklist (owner)

### Regression (must remain PASS)

1. Control Strip mountain icon appears
2. Tapping the icon opens Plateau’s Touch Bar
3. Progress bar and countdown clearly visible
4. Progress fills (focus) and drains (break) correctly
5. Quitting Plateau removes custom Touch Bar controls

### Must newly PASS for release acceptance

6. Switch to Cursor or Safari — Plateau Touch Bar stays visible
7. Play/pause works while another application is active
8. Touch Bar interaction does **not** activate the Plateau window
9. Dismiss restores the normal macOS Touch Bar
10. Plateau can be reopened from the Control Strip

### Companion product checks

11. Configure focus/break durations; Start focus from window or menu bar
12. Menu bar shows live countdown during a session
13. Closing the window leaves Plateau running in the menu bar
14. Preferences persist across relaunch

## Next phase (P03 sketch)

- Pip character / delight polish
- Richer materials and idle/active Control Strip states
- Only after P02 hardware acceptance
