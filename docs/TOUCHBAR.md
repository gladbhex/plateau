# Touch Bar investigation — Plateau P01

## Summary

Persistent Touch Bar while another app is frontmost is **not** available through public AppKit APIs. Public `NSTouchBar` is contextual to the frontmost app’s responder chain.

Background persistence requires undocumented Control Strip / system-modal APIs historically used by community projects. Plateau isolates those calls in `TouchBarPrivateBridge` and resolves DFRFoundation symbols at runtime.

## Environment verification (development Mac)

| Check | Result |
| --- | --- |
| Model | MacBookPro16,2 (Intel 2020, Touch Bar hardware) |
| `TouchBarServer` in I/O Registry | Present |
| DFRFoundation load via `dlopen` | Success (binary lives in dyld shared cache; on-disk symlink may appear broken) |
| `DFRElementSetControlStripPresenceForIdentifier` | Resolved |
| `DFRSystemModalShowsCloseBoxWhenFrontMost` | Resolved |
| `+[NSTouchBar presentSystemModalTouchBar:systemTrayItemIdentifier:]` | Responds |
| `+[NSTouchBar dismissSystemModalTouchBar:]` | Responds |
| `+[NSTouchBar minimizeSystemModalTouchBar:]` | Responds |
| `+[NSTouchBarItem addSystemTrayItem:]` / `removeSystemTrayItem:` | Responds |
| Legacy `presentSystemModalFunctionBar:` | Does **not** respond on this OS (use Touch Bar-named selectors) |

## Public API (supported)

- Provide `NSTouchBar` from responders / `NSApplication.touchBar`
- Items: buttons, labels, `NSProgressIndicator`, scrubbers, etc.
- Visible only while Plateau is frontmost (or when system chooses the app’s bar)

Plateau exposes this via **Show standard Touch Bar**.

## Private API approach (background)

Sequence used by Plateau (original implementation; behaviour cross-checked against public MIT references):

1. Create `NSCustomTouchBarItem` for Control Strip
2. `DFRSystemModalShowsCloseBoxWhenFrontMost(true/false)`
3. `+[NSTouchBarItem addSystemTrayItem:]`
4. `DFRElementSetControlStripPresenceForIdentifier(id, true)`
5. Build a modal `NSTouchBar` with progress / countdown / controls
6. `+[NSTouchBar presentSystemModalTouchBar:systemTrayItemIdentifier:]`
7. Dismiss with `dismissSystemModalTouchBar:` or minimise with `minimizeSystemModalTouchBar:`
8. On teardown: clear presence, `removeSystemTrayItem:`

### Compatibility risks

- Private selectors or DFR exports may change or vanish in future macOS releases
- App Store distribution of private Control Strip APIs is unsuitable / likely rejected
- Multiple apps fighting for Control Strip slots can conflict
- Must ship as a real `.app` bundle (daemon binaries outside a bundle are unreliable)

### Safety measures in Plateau

- All private usage confined to `TouchBarPrivateBridge.h/.m`
- `dlopen` + `dlsym` for DFR C functions
- `respondsToSelector:` before ObjC message sends
- UI surfaces an unavailability reason instead of crashing

## Reference projects (licence check)

| Project | Licence | Used how |
| --- | --- | --- |
| [Toxblh/MTMR](https://github.com/Toxblh/MTMR) | MIT | Behaviour reference only — no code copied |
| [mrmekon/touchtest](https://github.com/mrmekon/touchtest) | (see repo) | Behaviour reference — Control Strip daemon notes |
| [L1cardo/TouchBarKit](https://github.com/L1cardo/TouchBarKit) | MIT | Behaviour reference only — no code copied |
| [a2/touch-baer](https://github.com/a2/touch-baer) | MIT | Historical origin of the documented technique |

Apple documentation consulted: [NSTouchBar](https://developer.apple.com/documentation/appkit/nstouchbar).

## P01 claims vs. verification

| Claim | Status |
| --- | --- |
| Public standard Touch Bar compiles and attaches | Build + launch verified |
| Private symbols available on this Mac / OS | Runtime probe verified; in-app status shows **Background API: Available** |
| Enable background path sets Control Strip + presents system modal | Automated UI test: **Control Strip: Enabled**, **System modal: Presented** |
| Session animation continues when another app is frontmost | Automated: with **Finder** frontmost, countdown progressed Filling→Draining→Idle while status remained Enabled/Presented |
| Physical Touch Bar pixels / Control Strip glyph visibility | **Still requires owner eyeball on the hardware Touch Bar** |
| Touch Bar presses do not activate Plateau | **Requires manual verification** on the physical Touch Bar |
| Works without Touch Bar hardware | App launches; background controls report API availability / degrade |

Automated evidence supports that the private presentation path remains active in the background. It does **not** replace looking at the Touch Bar hardware to confirm glyphs and progress drawing.
