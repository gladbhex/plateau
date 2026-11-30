# Plateau

**A little space to focus.**

Plateau is a playful, minimal focus and break timer for MacBook Pro computers with a Touch Bar. Sessions are controlled from a persistent Touch Bar experience and a small macOS menu bar presence.

This repository is at **P02** — functional focus companion (v0.1.0 build 2), including fixes for P01 Touch Bar hardware failures.

## Requirements

- macOS 12.0 or later (developed and verified on macOS 26.x tooling)
- Xcode 15+ (P01 built with Xcode 26.5)
- A MacBook Pro with Touch Bar for the defining feature (app still launches without one)

## Local build

```bash
git clone <local-path-or-future-remote>
cd plataeu   # or Plateau, depending on checkout path
open Plateau.xcodeproj
```

Or from the command line:

```bash
xcodebuild \
  -project Plateau.xcodeproj \
  -scheme Plateau \
  -configuration Debug \
  -destination 'platform=macOS' \
  CODE_SIGN_IDENTITY="-" \
  build
```

Then run the app from Xcode (**Product → Run**) or launch the built `Plateau.app` from DerivedData / the build products directory.

### Bundle identifier

Temporary development identifier:

```text
dev.arkmedes.plateau
```

No paid Apple Developer account is required for local Debug builds (ad-hoc signing with `CODE_SIGN_IDENTITY="-"`).

### Architectures

The Xcode project uses the standard macOS architecture set (`x86_64` and `arm64`).

## What works in P02

- Focus/break sessions with configurable durations (local preferences)
- Menu bar companion with live countdown
- Touch Bar progress: fills during focus, drains during break
- Control Strip + system-modal private API bridge with app-switch re-presentation
- Dismiss keeps Control Strip for reopen; quit removes Plateau’s Touch Bar items

See [docs/TOUCHBAR.md](docs/TOUCHBAR.md) for API details, P01 hardware results, and outstanding UAT.

### Tests

```bash
xcodebuild -project Plateau.xcodeproj -scheme Plateau -destination 'platform=macOS' test
```

## Open-source intent

Plateau is intended to be released under the **MIT License** (see `LICENSE`). Nothing has been published remotely yet — no GitHub repository, Actions workflows, or distribution builds in P01.

## Documentation

| Document | Purpose |
| --- | --- |
| [AGENTS.md](AGENTS.md) | Instructions for future AI agents |
| [docs/PRODUCT.md](docs/PRODUCT.md) | Product vision and scope |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Technical structure |
| [docs/TOUCHBAR.md](docs/TOUCHBAR.md) | Touch Bar investigation |
| [docs/PROGRESS.md](docs/PROGRESS.md) | Status and next phase |
| [CHANGELOG.md](CHANGELOG.md) | Release notes |

## Licence notes for references

P01 does **not** copy source from third-party projects. Technical behaviour was cross-checked against publicly documented MIT-licensed examples:

- [Toxblh/MTMR](https://github.com/Toxblh/MTMR) (MIT)
- [mrmekon/touchtest](https://github.com/mrmekon/touchtest)
- [L1cardo/TouchBarKit](https://github.com/L1cardo/TouchBarKit) (MIT)
- [a2/touch-baer](https://github.com/a2/touch-baer) (MIT)
