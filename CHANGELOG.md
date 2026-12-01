# Changelog

## 0.5.0 (build 8) — 2026-12-01 · first public beta published

Application binary unchanged from the owner-accepted local Release candidate (`58bca18`).

### Published

- Public pre-release: https://github.com/gladbhex/plateau/releases/tag/v0.5.0
- DMG: `Plateau-0.5.0-build8.dmg` (ad hoc; not notarised)
- SHA-256: `9dd30d41e528d2987c636ac8068d37e24c7651f75f9b912b1e135ad1283ce5bd`

### Documentation & repository (P06)

- Public README, CONTRIBUTING, NOTICE, issue templates
- GitHub Actions CI and Release workflows
- Owner UAT recorded: **30 PASS**

## 0.5.0 (build 8) — 2026-11-30

First local installable release candidate.

### Fixed
- Settings clipping of Companion rows — opens the native Settings scene (380×580) with Done; ⌘, / gear / menu
- Running/paused vertical balance above the landscape footer

### Verified
- Pip animation, completion celebration, Reduce Motion, sounds, local notifications
- Launch at login (`SMAppService`, macOS 13+), About, sleep/wake pause
- Universal Release packaging via `scripts/build.sh` / `scripts/package.sh`
- Debug command bus excluded from Release (`#if DEBUG`)

### Changed
- Version **0.5.0** / build **8**
- Automated tests: **17**

### Notes
- Ad-hoc signed; **not notarised**
- Private Touch Bar APIs — not App Store suitable
- No remote GitHub publish in this milestone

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

Local release candidate features (sounds, notifications, login item, About, sleep/wake, packaging scripts).

## 0.3.0 (build 4) — 2026-11-30

Brand identity: Plateau mark, Track progress, Pip polish.

## 0.2.0 (build 3) — 2026-11-30

Premium glass UI, Pip, settings.

## 0.1.0 (build 2) — 2026-11-30

Functional focus companion and Touch Bar persistence fixes.

## 0.1.0 (build 1) — 2026-11-30

Initial foundation and Touch Bar proof of concept.
