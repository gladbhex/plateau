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

## Completed (P04)

- [x] Unified brand mark family (app icon, header tile, menu bar template, Touch Bar glyph, landscape)
- [x] Plateau Track Touch Bar progress (crest/horizon fill; private API untouched)
- [x] Pip refinement (larger, clearer silhouette, completed mood)
- [x] Main window + settings visual polish
- [x] Production AppIcon assets + generator script
- [x] Screenshots refreshed under `docs/screenshots/`
- [x] Version **0.3.0**, build **4**
- [x] Build + unit tests green; app launched for visual UAT

## Known issues / limitations

- Liquid Glass is macOS 26+ only; earlier OS versions use SwiftUI Materials (intentional)
- Plateau Track uses a crest-in-capsule treatment at Touch Bar scale (full terrain silhouette is too busy at 30pt)
- App icons are vector-drawn originals rasterised for the asset catalog; further hand-polish of the Dock icon is optional
- Screencapture of materials can look flatter than live Glass rendering on device
- Debug distributed notification `dev.arkmedes.plateau.command` exists for local automation/screenshots
- DMG packaging / publication still deferred

## P04 owner UAT checklist

1. App icon / header tile / menu bar mark feel like one family
2. Touch Bar progress reads as Plateau Track (crest), not a generic pill
3. Pip is larger and expression changes are clear across idle / focus / break / paused
4. Landscape footer is visible but calm
5. Settings feels compact and intentional
6. **Regression:** all 16 P02 Touch Bar / companion PASS items still hold

## Next

Packaging (DMG) and optional icon hand-refinement — only after P04 visual acceptance. Do not publish remotely yet.
