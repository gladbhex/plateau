# Architecture — Plateau (P02)

## Overview

```text
Plateau.app
├── SwiftUI companion window (ContentView)
├── AppKit AppDelegate (menu bar, activation policy, window lifecycle)
├── Session/
│   ├── SessionEngine            (pure timing math)
│   ├── FocusSessionController   (live session + notifications)
│   └── PlateauPreferences       (UserDefaults)
└── TouchBar/
    ├── TouchBarPrivateBridge    (isolated private API)
    ├── BackgroundTouchBarController (Control Strip + system modal)
    ├── StandardTouchBarController   (frontmost-only public bar)
    ├── TouchBarItemFactory
    └── TestAnimationController      (legacy PoC helper; unused by P02 UI)
```

## Key decisions

| Decision | Choice | Why |
| --- | --- | --- |
| Background persistence | Re-present on app switch + reuse one `NSTouchBar` | macOS dismisses system-modal bars on activation changes |
| Present API | `placement: 0` when available | Community agents use this for function-row modal persistence |
| User dismiss | `dismissSystemModalTouchBar` + keep Control Strip | Restores normal app Touch Bar; strip remains for reopen |
| Activation | `.accessory` when window closed; `.regular` when opening UI | Reduces Touch Bar–driven activation of Plateau |
| Progress model | Fill during focus, drain during break | Product vision |
| Dependencies | None | Hobby-scale clarity |

## Touch Bar lifecycle

1. `enable(presentModal:)` installs Control Strip item, asserts presence, presents modal
2. On `NSWorkspace.didActivateApplicationNotification`, re-assert presence; if `wantsPresented`, debounced re-present
3. Dismiss control → `dismissModalKeepingControlStrip()` sets `wantsPresented = false`
4. Control Strip tap → `presentFromControlStrip()` without activating the app
5. Quit → `teardown()` removes tray item and dismisses modal

## Version

- Marketing: `0.1.0`
- Build: `2`
