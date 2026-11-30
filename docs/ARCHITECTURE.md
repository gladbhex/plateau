# Architecture — Plateau (P05)

## Overview

```text
Plateau.app
├── SwiftUI companion window (ContentView, SettingsView, AboutView)
├── Design/ (BrandMark, theme, glass, Pip motion, circular progress)
├── AppKit AppDelegate (menu bar, activation policy, login-item launch)
├── Session/
│   ├── SessionEngine (+ SessionCompletion helpers)
│   ├── FocusSessionController (timer, sleep/wake, feedback hooks)
│   ├── PlateauPreferences
│   ├── CompletionFeedback (NSSound + UserNotifications)
│   └── LaunchAtLoginController (SMAppService, macOS 13+)
└── TouchBar/
    ├── TouchBarPrivateBridge     ← hardware-accepted; do not rewrite lightly
    ├── BackgroundTouchBarController
    ├── TouchBarItemFactory + TouchBarProgressView (Plateau Track)
    └── StandardTouchBarController
```

## Session truth

`FocusSessionController` is the single source of truth for window, menu bar, and Touch Bar. Timing is deadline-based in `SessionEngine`; the controller ticks at 1 Hz.

Sleep (`NSWorkspace.willSleepNotification`) pauses active focus/break. Wake leaves the session paused.

## Version

- Marketing: `0.4.0`
- Build: `5`
