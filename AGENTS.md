# AGENTS.md — Plateau

Instructions for AI coding agents working on this repository.

## Project identity

Plateau is a small, beautiful, open-source hobby macOS focus/break timer. Tagline: **A little space to focus.**

The defining feature is a persistent, interactive Touch Bar experience while the user works in other apps. Pip (a friendly animated sprout) is planned for a later phase — not in P01.

## Non-negotiables

- Native Swift with SwiftUI + AppKit. Prefer zero third-party dependencies.
- No backend, accounts, analytics, or network features.
- Do not create remote GitHub repositories, Actions workflows, or publish builds unless the human explicitly asks.
- Never modify unrelated projects outside this workspace.
- Do not disable SIP, Gatekeeper, or other system protections.
- Do not use `sudo` unless separately authorised.
- Keep the implementation clean, lightweight, and understandable. Do not over-engineer.

## Touch Bar rules

- Public `NSTouchBar` is fine for foreground-only UI.
- Background/Control Strip persistence requires private APIs. Keep **all** private API usage inside `Plateau/TouchBar/TouchBarPrivateBridge.*`.
- Resolve DFR symbols at runtime (`dlopen`/`dlsym`). Fail gracefully — never crash if symbols are missing.
- Never claim background Touch Bar support based only on a foreground `NSTouchBar`.
- Touch Bar actions must not unnecessarily activate/bring Plateau to the foreground.
- The app must remain functional on Macs without Touch Bar hardware.

## Coding principles

- Match existing style. Prefer small, readable types over abstraction layers.
- Isolate AppKit Touch Bar code from SwiftUI views.
- Use availability checks for newer APIs; deployment target is macOS 12.0.
- Temporary development bundle ID: `dev.arkmedes.plateau`.
- Version format: marketing `0.1.0`, build `1` for P01.
- Document meaningful behaviour changes in `CHANGELOG.md` and `docs/PROGRESS.md`.

## Documentation map

- `docs/PRODUCT.md` — vision and scope
- `docs/ARCHITECTURE.md` — structure and decisions
- `docs/TOUCHBAR.md` — API investigation and risks
- `docs/PROGRESS.md` — completed work and next phase

## Current phase

Stop at the active phase boundary. P02 is the functional focus companion plus mandatory fixes for the five P01 hardware Touch Bar failures. Do not implement Pip animations or release packaging unless asked.

Never mark the five P01 FAIL hardware behaviours as passed without new owner confirmation on physical Touch Bar hardware.
