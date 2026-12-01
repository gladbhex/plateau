# Release — Plateau

## Version

- Marketing: **0.5.0**
- Build: **8**
- Bundle ID: `dev.arkmedes.plateau`
- Accepted application commit: **`58bca18`**
- Owner-accepted DMG SHA-256:  
  `9dd30d41e528d2987c636ac8068d37e24c7651f75f9b912b1e135ad1283ce5bd`

## Install from DMG

1. Download `Plateau-0.5.0-build8.dmg` from GitHub Releases (or use the local `dist/` copy).
2. Open the disk image and drag **Plateau** into **Applications**.
3. Launch from Applications.
4. Uninstall: quit Plateau, delete `Plateau.app`. Optional: `defaults delete dev.arkmedes.plateau`.

### Signing disclosure

The first public beta is **ad hoc signed**, **not** Developer ID signed, and **not notarised**. Gatekeeper may restrict downloads. Do not disable SIP or Gatekeeper globally. See Apple’s guidance: https://support.apple.com/en-gb/102445

## Build from source

```bash
./scripts/build.sh      # Release → build/Plateau.app
./scripts/package.sh    # DMG + sha256 → dist/
```

```bash
xcodebuild -project Plateau.xcodeproj -scheme Plateau \
  -configuration Debug -destination 'platform=macOS' build test
```

## Verified configuration

| Area | Detail |
|------|--------|
| Hardware | Intel MacBookPro16,2, physical Touch Bar |
| OS (UAT) | macOS 26.7.2 |
| Tooling | Xcode 26.5 / Swift 6.x (local); CI selects Xcode 26.5 on `macos-26` |
| Deployment target | macOS 12.0 |
| Architecture | Universal `x86_64` + `arm64` |
| Owner UAT | 30 PASS / 0 FAIL / 0 NOT TESTED |

Apple Silicon runtime and older macOS runtimes are **not** independently verified.

## Artifact provenance

| Artifact | Provenance |
|----------|------------|
| **Published** `Plateau-0.5.0-build8.dmg` | Owner-accepted local build from `58bca18`, physically UAT’d; published **2026-12-01T07:50:32Z** as pre-release `v0.5.0` |
| CI Release workflow | Rebuild for repeatability — checksum may differ; not the published beta binary |

Published SHA-256: `9dd30d41e528d2987c636ac8068d37e24c7651f75f9b912b1e135ad1283ce5bd`  
Release: https://github.com/gladbhex/plateau/releases/tag/v0.5.0

Do not mix checksums across artifacts.

## Private API

Touch Bar Control Strip persistence uses private APIs (see `docs/TOUCHBAR.md`). Unsuitable for Mac App Store.

## Privacy

No accounts, analytics SDKs, or remote push in source. Optional local UserNotifications only.

## Known limitations

- Ad-hoc signing / no notarisation
- Launch at login: `SMAppService`, macOS 13+, typically Applications install
- App icon master resolution limited by supplied concept art
- Animation frame archives not bundled
