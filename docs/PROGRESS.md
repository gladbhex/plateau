# Progress — Plateau

## P02 physical hardware UAT (owner) — ACCEPTED

**Results: 16 PASS, 0 FAIL, 2 NOT TESTED** (later validated in P03 where noted).

### PASS

- Control Strip mountain icon appears.
- Tapping the icon opens Plateau’s Touch Bar.
- Progress and countdown are clearly visible.
- Progress fills during focus and drains during break.
- Quitting removes Plateau’s custom Touch Bar controls.
- Switching to Cursor or Safari keeps Plateau visible.
- Play/pause works while another application is active.
- Touch Bar interactions do not activate Plateau’s window.
- Dismiss restores the normal macOS Touch Bar.
- Plateau can be reopened from the Control Strip.
- Set durations and start focus from window or menu bar.
- Menu bar displays a live countdown.
- Closing the window leaves Plateau running.
- Rapid application switching causes no flickering or disappearing controls.
- Manually dismissed Touch Bar stays dismissed when switching apps.
- Main window, menu bar and Touch Bar remain synchronised.

### NOT TESTED during P02 owner session (validated in P03)

- Preferences survive quitting and relaunching — **automated + process relaunch check: PASS**
- Focus automatically transitions to break — **SessionEngine unit test: PASS**

All five previously failing background Touch Bar behaviours now pass physical hardware UAT.

## Completed (P03)

- [x] Recorded P02 acceptance (16 PASS / 0 FAIL / 2 NOT TESTED)
- [x] Premium compact main window with phase-aware accents
- [x] Liquid Glass surfaces on macOS 26+ with Material fallback
- [x] Pip static sprout expressions (idle / focus / break / paused)
- [x] Circular progress, presets, settings sheet
- [x] Menu bar refinement (phase-aware titles; native menu retained)
- [x] Touch Bar visual polish only (progress, colours, skip) — private bridge untouched
- [x] Outstanding P02 validations covered
- [x] Screenshots under `docs/screenshots/`
- [x] Version **0.2.0**, build **3**
- [x] Tests, universal binary, local commit, launched for UAT

## Known issues / limitations

- Liquid Glass is macOS 26+ only; earlier OS versions use SwiftUI Materials (intentional, designed fallback)
- Full Pip animation and app icon packaging deferred to P04
- Screencapture of materials can look flatter than live Glass rendering on device
- Debug distributed notification `dev.arkmedes.plateau.command` exists for local automation/screenshots

## P03 owner UAT checklist

1. Idle window looks calm and native (light + dark)
2. Start focusing → Focus accent, Pip concentrates, countdown live
3. Pause / Resume clear and amber-accented when paused
4. Break mood is softer blue; copy feels friendly
5. Settings sheet: durations, continuous cycles, menu bar countdown, auto Touch Bar
6. Preferences survive quit/relaunch
7. Focus → break happens automatically after a short focus (or confirm with 1-minute focus)
8. Menu bar countdown readable; window close does not quit
9. **Regression:** all 16 P02 Touch Bar / companion PASS items still hold

## Next — P04 recommendation

Pip animation polish, application icon, and packaging (DMG) — only after P03 visual acceptance. Do not publish remotely yet.
