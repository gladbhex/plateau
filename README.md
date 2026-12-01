# Plateau

<p align="center">
  <img src="docs/readme/app-icon.png" width="128" height="128" alt="Plateau application icon">
</p>

<p align="center"><strong>A little space to focus.</strong></p>

<p align="center">
A beautifully simple macOS focus companion that transforms your MacBook’s Touch Bar into a little landscape of progress.
</p>

<p align="center">
Set your focus time, take meaningful breaks, and let Pip keep you company while you work.
</p>

<p align="center">
  <a href="https://github.com/gladbhex/plateau/releases"><img src="https://img.shields.io/github/v/release/gladbhex/plateau?include_prereleases&label=release" alt="Release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-MIT-blue" alt="MIT licence"></a>
  <img src="https://img.shields.io/badge/macOS-12%2B-black" alt="macOS 12+">
</p>

---

## Features

- Interactive system-wide Touch Bar focus companion
- **Plateau Horizon** terrain-inspired progress (fills on focus, drains on break)
- Animated Pip character
- Native macOS glass interface with light and dark appearance
- Custom durations and quick presets (15/3, 25/5, 50/10, 90/15)
- Menu bar countdown
- Optional continuous focus cycles
- Gentle completion sounds and local notifications
- Launch at login on macOS 13+
- Sleep-aware session handling
- Reduce Motion support
- Entirely local operation

**No account. No subscription. No analytics or telemetry.** Plateau does not require a backend or cloud service. Preferences and sessions stay on your Mac.

---

## Screenshots

<p align="center">
  <img src="docs/readme/01-idle-light.png" width="280" alt="Idle — light">
  &nbsp;
  <img src="docs/readme/02-focus-light.png" width="280" alt="Focus — light">
</p>
<p align="center">
  <img src="docs/readme/04-break-light.png" width="280" alt="Break — light">
  &nbsp;
  <img src="docs/readme/06-idle-dark.png" width="280" alt="Idle — dark">
</p>
<p align="center">
  <img src="docs/readme/08-settings-light.png" width="360" alt="Settings">
</p>

The Touch Bar experience is best seen on a MacBook Pro with a physical Touch Bar. See [docs/TOUCHBAR.md](docs/TOUCHBAR.md). Design references live under `plateau-assets/touchbar/` (not product photographs).

---

## Install (first public beta)

1. Download **`Plateau-0.5.0-build8.dmg`** from [Releases](https://github.com/gladbhex/plateau/releases).
2. Open the disk image and drag **Plateau** into **Applications**.
3. Launch Plateau from Applications.
4. Open **Settings** from the gear button, the menu bar companion, or ⌘,.

**SHA-256** (owner-accepted local Release candidate):

```text
9dd30d41e528d2987c636ac8068d37e24c7651f75f9b912b1e135ad1283ce5bd
```

### Signing disclosure

This beta is **ad hoc signed** and **not notarised** by Apple. It is **not** Developer ID signed. Gatekeeper may block or warn on first launch on some Macs.

Do **not** disable SIP or Gatekeeper globally. Prefer Apple’s guidance on opening applications safely:  
[https://support.apple.com/en-gb/102445](https://support.apple.com/en-gb/102445)

Building from source (below) is a reliable alternative if a downloaded build will not open.

### Uninstall

Quit Plateau, delete `Plateau.app` from Applications. Optionally: `defaults delete dev.arkmedes.plateau`.

---

## Compatibility

### Verified (owner hardware UAT)

| Item | Detail |
|------|--------|
| Hardware | Intel **MacBookPro16,2** with physical Touch Bar |
| OS | macOS **26.7.2** (owner UAT host) |
| Install | DMG → Applications |
| Touch Bar | Background Control Strip + Horizon progress |
| Sleep / wake | Active session pauses; remaining time preserved |
| Launch at login | Works from Applications (macOS 13+) |
| Acceptance | **30 PASS**, 0 FAIL, 0 NOT TESTED |

### Build verified

- Universal binary: **x86_64** + **arm64**
- Minimum deployment target: **macOS 12.0**

### Not independently runtime verified

- Apple Silicon hardware
- Other Intel MacBook models
- Older macOS versions (12.x–15.x)
- Other Touch Bar hardware configurations

Macs **without** a Touch Bar can still use the main window and menu bar companion. Broad hardware runtime testing is not claimed.

**Launch at login** uses `SMAppService` and requires **macOS 13+**.

---

## Private Touch Bar APIs

Plateau’s defining background Touch Bar experience uses **private** macOS Control Strip / system-modal interfaces. Public `NSTouchBar` alone only applies while Plateau is frontmost.

- Private usage is isolated in `Plateau/TouchBar/TouchBarPrivateBridge.*`
- Unsupported APIs should degrade gracefully (main app + menu bar still work)
- macOS updates may break or change Touch Bar behaviour
- Dismiss restores normal system Touch Bar controls; Control Strip can reopen Plateau
- **Not** an initial Mac App Store target

See [docs/TOUCHBAR.md](docs/TOUCHBAR.md).

---

## Build from source

**Prerequisites:** a Mac, Xcode with a macOS SDK, and Git.

```bash
git clone https://github.com/gladbhex/plateau.git
cd plateau

# Debug
xcodebuild -project Plateau.xcodeproj -scheme Plateau \
  -configuration Debug -destination 'platform=macOS' build

# Tests
xcodebuild -project Plateau.xcodeproj -scheme Plateau \
  -configuration Debug -destination 'platform=macOS' test

# Universal Release app + DMG
./scripts/build.sh
./scripts/package.sh
```

Open `Plateau.xcodeproj` in Xcode and select the shared **Plateau** scheme if you prefer the IDE. Local development does not require a paid Apple Developer account.

---

## Privacy

Plateau is designed to run locally. There are no accounts, analytics SDKs, or remote push services in the source. Optional **local** UserNotifications and system sounds may be enabled in Settings. This is not a legal warranty — review the source and licence for your own use.

---

## Licence

Code: [MIT](LICENSE) — Copyright © 2026 Arkmedes.

Artwork: owner-supplied AI-generated Pip, landscapes, and icons, integrated and optimised locally. See [docs/ASSETS.md](docs/ASSETS.md) and [NOTICE](NOTICE). Redistribution of bundled assets with Plateau is permitted under the same MIT grant for this project, subject to applicable rights; AI-generated works may have different copyright treatment by jurisdiction.

---

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Touch Bar bugs need macOS version and Mac model. Automated tests do not replace physical Touch Bar validation.

---

## Documentation

- [docs/PRODUCT.md](docs/PRODUCT.md)
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- [docs/TOUCHBAR.md](docs/TOUCHBAR.md)
- [docs/RELEASE.md](docs/RELEASE.md)
- [docs/PROGRESS.md](docs/PROGRESS.md)
- [docs/ASSETS.md](docs/ASSETS.md)
- [AGENTS.md](AGENTS.md) — guidance for AI-assisted development
