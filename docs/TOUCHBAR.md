# Touch Bar investigation — Plateau

## Summary

Persistent Touch Bar while another app is frontmost is **not** available through public AppKit APIs. Public `NSTouchBar` is contextual to the frontmost app’s responder chain.

Background persistence requires undocumented Control Strip / system-modal APIs. Plateau isolates those calls in `TouchBarPrivateBridge` and resolves DFRFoundation symbols at runtime.

**P01 hardware UAT (owner, Intel MacBook Pro with Touch Bar) showed that API availability alone is not enough.** Five persistence / interaction behaviours failed on device and are mandatory P02 fixes.

## Environment verification (development Mac)

| Check | Result |
| --- | --- |
| Model | MacBookPro16,2 (Intel 2020, Touch Bar hardware) |
| `TouchBarServer` in I/O Registry | Present |
| DFRFoundation load via `dlopen` | Success (binary lives in dyld shared cache; on-disk symlink may appear broken) |
| `DFRElementSetControlStripPresenceForIdentifier` | Resolved |
| `DFRSystemModalShowsCloseBoxWhenFrontMost` | Resolved |
| `presentSystemModalTouchBar:systemTrayItemIdentifier:` | Responds |
| `presentSystemModalTouchBar:placement:systemTrayItemIdentifier:` | Responds |
| `dismissSystemModalTouchBar:` / `minimizeSystemModalTouchBar:` | Responds |
| `addSystemTrayItem:` / `removeSystemTrayItem:` | Responds |

## P01 physical hardware UAT (owner-provided)

### PASS — 5/10

- Plateau Control Strip mountain icon appears.
- Tapping the icon opens Plateau's Touch Bar.
- Progress bar and countdown are clearly visible.
- Progress fills and drains correctly.
- Quitting Plateau removes its custom Touch Bar controls.

### FAIL — 5/10

- Switching to Cursor or Safari keeps Plateau visible.
- Play/pause works while another application is active.
- Touch Bar interaction does not activate the Plateau window.
- Dismiss restores the normal macOS Touch Bar.
- Plateau can be reopened from the Control Strip.

Do **not** treat these failures as passed. Do **not** claim full background Touch Bar success from API resolution or in-app `isPresented` flags alone.

## Root-cause findings (P02 investigation)

| Failure | Likely cause | Targeted fix |
| --- | --- | --- |
| Disappears after app switch | macOS dismisses system-modal Touch Bar when another app activates | Re-assert Control Strip presence + re-present cached modal after short debounce on `NSWorkspace.didActivateApplicationNotification` |
| Play/pause while other app active | Same as above (bar gone) + activation stealing focus | Persist modal across switches; accessory activation policy when window hidden |
| TB activates Plateau window | `.regular` app + Touch Bar button hits activate the owning app | Prefer `.accessory` while menu-bar-only; refuse first responder on TB controls; never `NSApp.activate` from TB actions |
| Dismiss does not restore system TB | `minimize` may not fully yield the bar to the frontmost app | Use `dismissSystemModalTouchBar` for user dismiss while **keeping** Control Strip item |
| Cannot reopen from Control Strip | Presence/item lost or dismiss path removed tray item; reopen gated incorrectly | Keep tray item installed after dismiss; Control Strip tap always re-presents |

## Public API (supported)

- Provide `NSTouchBar` from responders / `NSApplication.touchBar`
- Visible only while Plateau is frontmost

## Private API approach (background)

1. Create `NSCustomTouchBarItem` for Control Strip and `addSystemTrayItem`
2. `DFRElementSetControlStripPresenceForIdentifier(id, true)`
3. Prefer `presentSystemModalTouchBar:placement:systemTrayItemIdentifier:` with placement `0` when available
4. Reuse one `NSTouchBar` instance across re-presents
5. On app activation changes: re-assert presence; if user wants the modal visible, re-present (debounced; do not hammer)
6. User dismiss → `dismissSystemModalTouchBar` + keep Control Strip; strip tap reopens
7. Quit → clear presence + `removeSystemTrayItem`

### Compatibility risks

- Private selectors may change or vanish
- Unsuitable for App Store
- Over-aggressive re-present can rate-limit Touch Bar clients — debounce and skip redundant presents

## Reference projects (behaviour only; no code copied)

| Project | Licence |
| --- | --- |
| [Toxblh/MTMR](https://github.com/Toxblh/MTMR) | MIT |
| [mrmekon/touchtest](https://github.com/mrmekon/touchtest) | see repo |
| [L1cardo/TouchBarKit](https://github.com/L1cardo/TouchBarKit) | MIT |
| [a2/touch-baer](https://github.com/a2/touch-baer) | MIT |

Also consulted community write-ups on app-switch re-presentation (e.g. bttopn / ClaudeBar design notes).
