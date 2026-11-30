# Architecture — Plateau (P04)

## Overview

```text
Plateau.app
├── SwiftUI companion window (ContentView + SettingsView)
├── Design/
│   ├── BrandMark (mesa paths, tile, landscape, BrandIconRenderer)
│   ├── theme, glass surfaces, Pip, circular progress
│   └── MountainMotif (compat wrappers)
├── AppKit AppDelegate (menu bar template icon, activation policy)
├── Session/ (SessionEngine, FocusSessionController, PlateauPreferences)
└── TouchBar/
    ├── TouchBarPrivateBridge     ← hardware-accepted; do not rewrite lightly
    ├── BackgroundTouchBarController
    ├── TouchBarItemFactory + TouchBarProgressView (Plateau Track)
    └── StandardTouchBarController
```

## Visual / glass

| Platform | Approach |
| --- | --- |
| macOS 26+ | SwiftUI `.glassEffect(_:in:)` on compact surfaces |
| Earlier / Reduce Transparency / Increase Contrast | `.regularMaterial` / opaque control backgrounds |

Accent colours follow phase: sage (focus), sky (break), amber (paused).

Brand mark is a layered flat-topped plateau silhouette shared by AppIcon, header tile, menu bar, Control Strip, and landscape footer.

## Session truth

`FocusSessionController` remains the single source of truth for window, menu bar, and Touch Bar.

## Version

- Marketing: `0.3.0`
- Build: `4`
