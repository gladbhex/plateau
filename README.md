# Plateau

**A little space to focus.**

Plateau is a playful, minimal focus and break timer for MacBook Pro computers with a Touch Bar. Sessions are controlled from a persistent Touch Bar experience and a small macOS menu bar presence.

Current local candidate: **v0.5.0 (build 8)**.

## Install (local DMG)

See [docs/RELEASE.md](docs/RELEASE.md).

```bash
open dist/Plateau-0.5.0-build8.dmg
# Drag Plateau → Applications
```

Ad-hoc signed builds may need **right-click → Open** the first time. Not notarised.

## Requirements

- macOS 12.0 or later (launch-at-login needs macOS 13+)
- Xcode 15+ to build from source
- A MacBook Pro with Touch Bar for the defining feature (the timer still works without one)

## Local build

```bash
./scripts/build.sh       # Release universal → build/Plateau.app
./scripts/package.sh     # DMG + sha256 → dist/
```

Or:

```bash
xcodebuild -project Plateau.xcodeproj -scheme Plateau \
  -configuration Debug -destination 'platform=macOS' build
```

### Bundle identifier

```text
dev.arkmedes.plateau
```

### Architectures

Universal `x86_64` + `arm64` Release builds are produced by `scripts/build.sh`.

## Features

- Focus / break timer with menu bar + Touch Bar controls
- Illustrated Pip companion, landscapes, and Plateau Horizon Touch Bar track
- Optional completion sounds and local notifications
- Optional open-at-login (macOS 13+)
- About sheet with live version/build
- Sleep pauses active sessions

## Privacy

Local-only. No accounts, analytics, or network features.

## Licence

MIT — see [LICENSE](LICENSE). Character and landscape artwork were supplied by the owner (AI-generated); see [docs/ASSETS.md](docs/ASSETS.md).

## Documentation

- [docs/PRODUCT.md](docs/PRODUCT.md)
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- [docs/TOUCHBAR.md](docs/TOUCHBAR.md)
- [docs/PROGRESS.md](docs/PROGRESS.md)
- [docs/RELEASE.md](docs/RELEASE.md)
- [docs/ASSETS.md](docs/ASSETS.md)
