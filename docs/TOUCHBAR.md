# Touch Bar — Plateau

## Summary

Persistent Touch Bar while another app is frontmost uses **private** Control Strip + system-modal APIs isolated in `TouchBarPrivateBridge`. Public `NSTouchBar` remains frontmost-only and is insufficient for Plateau’s background companion experience.

**P02 owner hardware UAT accepted the background integration.** Do not rewrite that bridge for cosmetics.

## Why private APIs

Apple’s public Touch Bar API presents a bar for the **frontmost** application. Plateau’s product goal is a persistent, interactive focus companion while you work in other apps. That requires Control Strip registration and system-modal presentation via private interfaces resolved at runtime.

## Isolation and risk

- All private API usage lives in `Plateau/TouchBar/TouchBarPrivateBridge.*`
- Visual Horizon rendering does **not** use private APIs
- Symbols are resolved dynamically; unavailable APIs should leave the main window and menu bar usable
- **macOS updates may break or change behaviour** — not officially supported by Apple
- Unsuitable for Mac App Store distribution as the initial channel

## Using and dismissing

- Control Strip item opens / re-presents Plateau’s bar
- In-bar dismiss restores the frontmost app’s normal Touch Bar
- Manual dismissal is respected across app switches until you reopen from the Control Strip
- Quitting Plateau removes custom Control Strip presentation

## Owner hardware acceptance

P02: **16 PASS** on physical Touch Bar (see earlier progress notes).  
P05-B full UAT Touch Bar section: **9/9 PASS** on MacBookPro16,2 (macOS 26.7.2).

## Visuals

**Plateau Horizon** (`TouchBarProgressView`): layered terrain clipped by live progress. Focus fills; break drains; pause freezes. Private bridge unchanged through P05–P06.

## Attribution

Bridge techniques were informed by publicly discussed MIT-licensed community projects (see NOTICE). Plateau’s bridge code is original to this repository.
