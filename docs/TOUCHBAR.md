# Touch Bar — Plateau

## Summary

Persistent Touch Bar while another app is frontmost uses private Control Strip + system-modal APIs isolated in `TouchBarPrivateBridge`. Public `NSTouchBar` remains frontmost-only.

**P02 owner hardware UAT accepted the background integration (16 PASS).** Do not rewrite that bridge for cosmetics.

## P02 physical hardware UAT (owner)

**16 PASS, 0 FAIL, 2 NOT TESTED** (see `docs/PROGRESS.md` for the full list).

Previously failing items that now **PASS** on hardware:

- Switching to Cursor or Safari keeps Plateau visible.
- Play/pause works while another application is active.
- Touch Bar interaction does not activate the Plateau window.
- Dismiss restores the normal macOS Touch Bar.
- Plateau can be reopened from the Control Strip.

## P03 / P04 Touch Bar changes (visual only)

- **Plateau Track** progress (`TouchBarProgressView`): crest/horizon fill in a soft trench — not a generic pill
- Phase colours: Focus (sage), Break (sky), Paused (amber)
- Brand mesa glyph on Control Strip and Touch Bar leading item
- Skip control beside play/pause; stronger monospaced countdown

**Unchanged:** `TouchBarPrivateBridge`, Control Strip registration, app-switch re-presentation, dismiss/reopen, termination cleanup.

## Compatibility risks

Private APIs may change; unsuitable for App Store; debounce re-presents to avoid rate-limiting.
