# Architecture — Plateau (P03)

## Overview

```text
Plateau.app
├── SwiftUI companion window (ContentView + SettingsView)
├── Design/ (theme, glass surfaces, Pip, circular progress, motif)
├── AppKit AppDelegate (menu bar, activation policy, window lifecycle)
├── Session/ (SessionEngine, FocusSessionController, PlateauPreferences)
└── TouchBar/
    ├── TouchBarPrivateBridge     ← hardware-accepted; do not rewrite lightly
    ├── BackgroundTouchBarController
    ├── TouchBarItemFactory + TouchBarProgressView (visual polish)
    └── StandardTouchBarController
```

## Visual / glass

| Platform | Approach |
| --- | --- |
| macOS 26+ | SwiftUI `.glassEffect(_:in:)` on compact surfaces |
| Earlier / Reduce Transparency / Increase Contrast | `.regularMaterial` / opaque control backgrounds |

Accent colours follow phase: sage (focus), sky (break), amber (paused).

## Session truth

`FocusSessionController` remains the single source of truth for window, menu bar, and Touch Bar.

## Version

- Marketing: `0.2.0`
- Build: `3`
