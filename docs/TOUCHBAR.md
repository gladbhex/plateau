# Touch Bar — Plateau

## Summary

Persistent Touch Bar while another app is frontmost uses private Control Strip + system-modal APIs isolated in `TouchBarPrivateBridge`. Public `NSTouchBar` remains frontmost-only.

**P02 owner hardware UAT accepted the background integration (16 PASS).** P03 must not rewrite that bridge.

## P02 physical hardware UAT (owner)

**16 PASS, 0 FAIL, 2 NOT TESTED** (see `docs/PROGRESS.md` for the full list).

Previously failing items that now **PASS** on hardware:

- Switching to Cursor or Safari keeps Plateau visible.
- Play/pause works while another application is active.
- Touch Bar interaction does not activate the Plateau window.
- Dismiss restores the normal macOS Touch Bar.
- Plateau can be reopened from the Control Strip.

## P03 Touch Bar changes (visual only)

- Phase-coloured custom progress bar (`TouchBarProgressView`)
- Stronger monospaced countdown contrast
- Skip control added beside play/pause
- Brand / bezel colours follow Focus (sage), Break (sky), Paused (amber)

**Unchanged:** `TouchBarPrivateBridge`, Control Strip registration, app-switch re-presentation, dismiss/reopen, termination cleanup.

## Compatibility risks

Private APIs may change; unsuitable for App Store; debounce re-presents to avoid rate-limiting.
