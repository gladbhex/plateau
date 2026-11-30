# Plateau

**A little space to focus.**

Plateau is a playful, minimal focus and break timer for MacBook Pro computers with a Touch Bar. Sessions are controlled from a persistent Touch Bar experience and a small macOS menu bar presence.

This repository is at **P05** — artwork-integrated build **v0.4.1 (build 6)** on the P05 local candidate.

## Install (local DMG)

See [docs/RELEASE.md](docs/RELEASE.md).

```bash
open dist/Plateau-0.4.0-build5.dmg
# Drag Plateau → Applications
```

## Requirements

- macOS 12.0 or later (launch-at-login needs macOS 13+)
- Xcode 15+ to build from source
- A MacBook Pro with Touch Bar for the defining feature (app still launches without one)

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

## Features (0.4.0)

- Focus / break timer with menu bar + Touch Bar controls
- Plateau Track progress, brand mark, Pip companion (optional light animation)
- Optional completion sounds and local notifications
- Optional open-at-login (macOS 13+)
- About sheet with live version/build
- Sleep pauses active sessions

## Privacy

Local-only. No accounts, analytics, or network features.

## Licence

MIT — see [LICENSE](LICENSE).

## Documentation

- [docs/PRODUCT.md](docs/PRODUCT.md)
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- [docs/TOUCHBAR.md](docs/TOUCHBAR.md)
- [docs/PROGRESS.md](docs/PROGRESS.md)
- [docs/RELEASE.md](docs/RELEASE.md)
- [docs/ASSETS.md](docs/ASSETS.md)
