# Architecture — Plateau (P01)

## Overview

Plateau is a single macOS application target:

```text
Plateau.app
├── SwiftUI welcome UI (ContentView)
├── AppKit application delegate (menu bar + window lifecycle)
└── Touch Bar layer
    ├── StandardTouchBarController   (public NSTouchBar, frontmost only)
    ├── BackgroundTouchBarController (Control Strip + system modal)
    ├── TestAnimationController      (~20s fill/drain PoC)
    └── TouchBarPrivateBridge        (isolated private API)
```

## Key decisions

| Decision | Choice | Why |
| --- | --- | --- |
| UI toolkit | SwiftUI + AppKit | Modern window UI with full Touch Bar/AppKit access |
| Dependencies | None | Keep hobby project understandable |
| Deployment target | macOS 12.0 | Proposed target; accepted by current Xcode SDK |
| Bundle ID | `dev.arkmedes.plateau` | Temporary local development ID |
| Signing | Ad-hoc (`-`) for Debug | Local builds without paid team |
| Private APIs | Runtime `dlsym` bridge | Fail soft if symbols disappear |
| Persistence mechanism | Control Strip item + `presentSystemModalTouchBar` | Only known practical approach for non-frontmost Touch Bar |

## Process model

- Activation policy: `.regular`
- Closing the welcome window does **not** quit the app (menu bar keeps it alive)
- Status item (⛰) reopens the welcome window
- On terminate: dismiss background Touch Bar and stop animation

## Touch Bar data flow

1. `TestAnimationController` owns progress state and a display-link-style timer (`Timer` on `.common` run loop modes).
2. Progress changes post `.plateauTouchBarNeedsRefresh`.
3. Item factories refresh `NSProgressIndicator`, countdown label, and play/pause glyph.
4. Play/pause and dismiss handlers intentionally avoid `NSApp.activate`.

## File map

| Path | Role |
| --- | --- |
| `Plateau/PlateauApp.swift` | `@main` SwiftUI entry |
| `Plateau/AppDelegate.swift` | Menu bar, window, app Touch Bar attach |
| `Plateau/ContentView.swift` | Welcome UI + PoC controls |
| `Plateau/TouchBar/*` | Touch Bar PoC + private bridge |
| `Plateau.xcodeproj` | Xcode project + shared scheme |

## Future (not in P01)

- Timer domain model (focus/break sessions)
- Preferences storage
- Pip character / animation system
- Richer materials and final visual design
- Notarisation / distribution packaging
