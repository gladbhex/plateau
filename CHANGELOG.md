# Changelog

## 0.4.2 (build 7) — 2026-11-30

### Fixed
- Main-window horizontal overflow caused by landscape `scaledToFill` intrinsic width
- Missing Settings gear in the header (layout priority + traffic-light clearance)
- Preset / duration / primary-button clipping past content margins
- Excess vertical whitespace between timer and duration controls

### Changed
- Compact content width (~410pt) with consistent 20pt horizontal padding
- Duration row as equal-width Focus/Break step cards
- Contextual copy below the timer (tagline stays in the header only)
- Countdown pads minutes under 100 (`05:00`)
- Version **0.4.2** / build **7**

## 0.4.1 (build 6) — 2026-11-30

### Added
- Owner-supplied illustrated Pip, landscapes, mesa brand marks, and app icon
- Plateau Horizon Touch Bar terrain track (live draw; bridge unchanged)
- `scripts/prepare_artwork.py` + `docs/ASSETS.md`

### Changed
- Pip uses raster artwork with native breathing / one-shot celebration
- Main window composition (~112pt Pip, illustrated footer)
- Menu bar / Control Strip use mesa template glyph
- Version **0.4.1** / build **6** (artwork pass on top of P05)

### Notes
- Animation frame packs / APNGs not shipped in the app bundle
- App icon master resolution limited by supplied concept enlarge

## 0.4.0 (build 5) — 2026-11-30

Local release candidate.

### Added

- Lightweight Pip motion (breathing / blink / celebrate) with Reduce Motion + preference
- Optional completion sounds (system `Glass` / `Purr`) on genuine phase ends
- Optional local UserNotifications for focus/break completion
- Launch at login via `SMAppService` (macOS 13+; off by default)
- About Plateau sheet (version from bundle metadata, privacy/MIT blurb)
- Sleep auto-pauses active sessions so sleep time is not counted as focus
- `scripts/build.sh` and `scripts/package.sh` → universal Release app + DMG
- `docs/RELEASE.md` installation and signing notes

### Changed

- Session timer tick reduced to 1 Hz (deadline-based engine unchanged)
- Debug distributed command bus compiled out of Release (`#if DEBUG`)
- Version **0.4.0** / build **5**; Info.plist uses `$(MARKETING_VERSION)` / `$(CURRENT_PROJECT_VERSION)`

### Notes

- P02 Touch Bar private bridge untouched
- Packaging uses ad-hoc codesign; not notarised
- Automated tests: 15

## 0.3.0 (build 4) — 2026-11-30

Brand identity: Plateau mark, Track progress, Pip polish.

## 0.2.0 (build 3) — 2026-11-30

Premium glass UI, Pip, settings.

## 0.1.0 (build 2) — 2026-11-30

Functional focus companion and Touch Bar persistence fixes.

## 0.1.0 (build 1) — 2026-11-30

Initial foundation and Touch Bar proof of concept.
