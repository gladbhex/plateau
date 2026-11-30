# Product — Plateau

## Vision

Plateau is a playful, minimal focus and break timer designed primarily for MacBook Pro computers with a Touch Bar.

**Tagline:** A little space to focus.

The user configures focus and break durations in a beautiful native glass-like macOS interface. The app continues from the menu bar. The defining feature is a persistent Touch Bar session that remains available while working in other applications.

During focus, a progress bar gradually fills. During breaks, it gradually drains. Users can control sessions from the Touch Bar.

A small sprout companion named **Pip** sits inside the timer with phase-aware expressions.

## Version one / P02 (functional focus companion)

- Configurable focus and break durations
- Menu bar presence with live status
- Persistent interactive Touch Bar progress + controls (private API; see TOUCHBAR.md)
- Native macOS visual design (glass-like materials)
- Local-only preferences (no accounts)
- Graceful behaviour without Touch Bar hardware
- Pip companion with phase expressions (refined in P04)

## Explicit exclusions (for now)

- Backend services, sync, accounts
- Analytics / telemetry
- Internet connectivity requirements
- iOS / iPadOS / Watch companions
- App Store submission tooling in early phases
- Complex plugin systems or third-party dependency stacks

## Milestone status

- **P01:** Foundation + Touch Bar feasibility
- **P02:** Functional focus companion — **accepted** (16 PASS hardware UAT)
- **P03:** Premium native glass UI / Pip / settings — visual milestone `0.2.0`
- **P04:** Brand asset system, Plateau Track, Pip/settings polish — `0.3.0`
- **P05:** Local release candidate — sounds, notifications, login item, packaging — `0.4.0`

## Open-source model

Intended licence: **MIT**. Hobby-friendly, readable codebase. Local DMG only until owner approves public publication.
