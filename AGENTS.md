# AGENTS.md — Plateau

Instructions for AI coding agents working on this repository.

## Project identity

Plateau is a small, beautiful, open-source hobby macOS focus/break timer. Tagline: **A little space to focus.**

Defining feature: persistent interactive Touch Bar while the user works in other apps. Pip is a friendly sprout companion.

## Non-negotiables

- Native Swift with SwiftUI + AppKit. Prefer zero third-party dependencies.
- No backend, accounts, analytics, or network features.
- Do not create remote repositories, publish releases, or change CI/signing secrets unless the owner explicitly asks.
- Never modify unrelated projects outside this workspace.
- Do not disable SIP, Gatekeeper, or other system protections.
- Do not use `sudo` unless separately authorised.
- Keep the implementation clean, lightweight, and understandable.

## Touch Bar rules

- Keep **all** private API usage inside `Plateau/TouchBar/TouchBarPrivateBridge.*`.
- **P02 hardware-accepted** Control Strip / system-modal behaviour must not be rewritten for cosmetics.
- Visual Touch Bar changes are fine; presentation lifecycle changes need demonstrated cause.
- Touch Bar actions must not unnecessarily activate Plateau.

## Coding principles

- `FocusSessionController` is the single session source of truth.
- Deployment target: macOS 12.0 with availability checks for newer APIs (including Liquid Glass on macOS 26+ and SMAppService on 13+).
- Bundle ID: `dev.arkmedes.plateau`.
- Document meaningful behaviour in `CHANGELOG.md` and `docs/PROGRESS.md`.
- Debug automation (`dev.arkmedes.plateau.command`) must stay behind `#if DEBUG`.
- Release packaging: `scripts/build.sh` / `scripts/package.sh`. Keep `dist/` and `build/` out of Git.

## Current phase

Stop after the active phase. **P06** is open-source GitHub publication of the accepted **v0.5.0 (8)** app (`58bca18`). Documentation and workflows only unless a publication blocker requires an app change. Draft pre-releases need owner approval before public publish.
