# Progress — Plateau

## P02 physical hardware UAT (owner) — ACCEPTED

**Results: 16 PASS, 0 FAIL, 2 NOT TESTED** (later validated in P03 where noted). Full list retained from P02 acceptance.

## P04 brand identity — shipped as v0.3.0 build 4 (`a402c23`)

Owner advanced to P05 (local release candidate) without recording a separate FAIL list against P04. P05 includes minor polish (About, settings completeness, header clearance already present) rather than a visual redesign.

## Completed (P05)

- [x] Pip lightweight native animation + preference / Reduce Motion
- [x] Optional completion sounds + local notifications
- [x] Launch at login (`SMAppService`, macOS 13+)
- [x] About Plateau
- [x] Sleep/wake pauses active sessions
- [x] Debug command bus excluded from Release
- [x] Expanded unit tests (15)
- [x] Version **0.4.0** build **5**
- [x] `scripts/build.sh` / `scripts/package.sh` + DMG + sha256
- [x] `docs/RELEASE.md`
- [x] Local commit; no remote publish

## Known issues / limitations

- Ad-hoc signing; not notarised — Gatekeeper warns on other Macs
- Private Touch Bar APIs — not App Store suitable
- Launch at login needs macOS 13+ and typically an Applications install
- FileProvider `com.apple.provenance` xattrs on some machines require unsigned→manual codesign in `build.sh`

## P05 owner UAT checklist

1. Install or launch Release candidate; About shows 0.4.0 (5)
2. Focus → break completes with optional sound/notification once
3. Skip/Stop do not play completion cues
4. Sleep during focus leaves session paused after wake
5. Pip animates gently; off with Reduce Motion / preference
6. Open at login toggle reflects real SMAppService state (13+)
7. **Regression:** P02 Touch Bar 16 PASS behaviours still hold


## Completed (P05-A)

- [x] Integrated owner-supplied Pip / landscape / brand / app icon artwork
- [x] Native Pip motion (no bundled frame sequences)
- [x] Plateau Horizon Touch Bar visual (bridge untouched)
- [x] Screenshots refreshed; tests 15/15
- [x] Version **0.4.1**, build **6**
- [x] `docs/ASSETS.md` + prepare_artwork.py

## P05-A owner UAT checklist

1. Pip looks premium and distinct in idle / focus / break / paused
2. Landscape footer adds atmosphere without hurting contrast
3. App icon recognisable in Dock / About
4. Menu bar glyph is monochrome template
5. Touch Bar horizon track reads as Plateau, not a generic pill
6. Animations calm; Reduce Motion / preference respected
7. **Regression:** P02 Touch Bar lifecycle + P05 preferences still work

## Completed (P05-A.1)

Owner UAT on 0.4.1 found layout overflow, clipped durations/presets, edge-to-edge primary button, and a missing Settings gear. Targeted correction only — artwork and Touch Bar lifecycle preserved.

- [x] Root cause: landscape `scaledToFill` inflated intrinsic width; header Settings lost layout priority vs traffic-light spacer
- [x] Bounded `LandscapeFooter` (clear frame + clipped overlay)
- [x] Restored header Settings gear (visible all phases)
- [x] Consistent ~410×~580–612 content window, 20pt horizontal padding
- [x] Flexible preset row + equal Focus/Break duration cards
- [x] Distinct contextual messages; padded countdown (`05:00`)
- [x] Screenshots refreshed; tests 15/15
- [x] Version **0.4.2**, build **7**
- [x] Local commit; no DMG / remote publish

## P05-A.1 owner UAT checklist

1. Entire idle UI fits inside the window with even left/right margins
2. Settings gear visible and opens existing Settings
3. Presets and duration values never clip; long values (90m / 180m) still fit
4. Start / Pause / Resume / Skip / Stop stay inside content margins
5. Landscape decorative only — does not widen the window
6. Light + dark look correct; Tagline only in header
7. **Regression:** timer, prefs, menu bar, Touch Bar presentation unchanged

## Completed (P05-B)

P05-A.1 accepted. Final local installable release candidate.

### P05 feature status (inspected — reuse, no duplicates)

| Feature | Status |
|---------|--------|
| Pip breathing + celebration | Present (`PipView`) |
| Reduce Motion / animation preference | Present |
| Completion sounds (`Glass`/`Purr`) | Present (`CompletionFeedback`) |
| Local UserNotifications | Present |
| Launch at login (`SMAppService` 13+) | Present |
| About Plateau | Present |
| Sleep/wake pause | Present |
| Build / package scripts | Present |
| Debug command bus `#if DEBUG` | Present |

### P05-B work

- [x] Settings scene (380×580) so every Companion row including Open at login is reachable
- [x] Running/paused vertical balance (Spacers; stable window size)
- [x] Sleep-pause unit coverage + countdown format tests (17 total)
- [x] Version **0.5.0**, build **8**
- [x] Universal Release + DMG + sha256 (`dist/Plateau-0.5.0-build8.dmg`)
- [x] Docs / screenshots refreshed
- [x] Local commit; **no** remote publish

## P05-B owner UAT — ACCEPTED

**Total: 30 PASS, 0 FAIL, 0 NOT TESTED.** Owner feedback: None.

Accepted application commit: `58bca18` · Version **0.5.0** build **8**  
Accepted DMG SHA-256: `9dd30d41e528d2987c636ac8068d37e24c7651f75f9b912b1e135ad1283ce5bd`  
Installed into Applications and physically tested by the owner. **Approved for publication preparation.**

### Installation and appearance — 8/8 PASS

- DMG opens and Plateau installs into Applications.
- Installed application launches successfully.
- About displays version 0.5.0, build 8.
- App icon looks correct in Finder and Dock.
- Main window has correct margins and no clipping.
- All Settings options are visible and accessible.
- Pip artwork and animations look attractive.
- Light and dark appearances look good.

### Focus companion — 9/9 PASS

- Custom durations and presets work.
- Start, pause, resume, stop and skip work.
- Actual focus session automatically transitions to break.
- Break completes correctly.
- Continuous cycles work when enabled.
- Completion sounds work.
- Notifications work when enabled.
- Preferences survive quitting and relaunching.
- Closing the window leaves the menu bar timer running.

### Physical Touch Bar — 9/9 PASS

- Control Strip icon opens Plateau.
- Horizon progress design looks attractive and readable.
- Focus progress fills and break progress drains.
- Switching applications keeps Plateau visible.
- Touch controls work without activating Plateau.
- Dismiss restores normal system controls.
- Control Strip reopens Plateau correctly.
- Manual dismissal is respected when switching apps.
- Quitting removes Plateau's custom Touch Bar controls.

### Reliability — 4/4 PASS

- Sleep pauses the active session and wake preserves remaining time.
- Launch at login works from Applications.
- Reduce Motion is respected.
- No noticeable lag, excessive CPU usage or distracting animation.

## Completed (P06)

Open-source GitHub publication preparation and draft public beta.

- [x] Owner UAT recorded (30 PASS)
- [x] Source / asset / secret audit
- [x] Public README, CONTRIBUTING, NOTICE, issue templates
- [x] CI + Release workflows
- [x] Draft pre-release with owner-accepted DMG

## Completed (P06-FINAL)

Owner approved publication of Plateau v0.5.0 (build 8) as a **public pre-release**.

- Published: **2026-12-01T07:50:32Z**
- Release: https://github.com/gladbhex/plateau/releases/tag/v0.5.0
- Artifact: owner-accepted DMG (SHA-256 `9dd30d41…`) — CI draft with a different checksum was deleted
- Verified: public page HTTP 200; unauthenticated DMG + checksum download; recomputed SHA match

## Next

Developer ID signing and notarisation remain future work. No further feature development in this phase.
