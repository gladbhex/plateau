# Release — Plateau local candidate

## Version

- Marketing: **0.4.0**
- Build: **5**
- Bundle ID: `dev.arkmedes.plateau`

## Install from DMG

1. Open `dist/Plateau-0.4.0-build5.dmg`.
2. Drag **Plateau** into **Applications**.
3. Launch from Applications (first launch of an ad-hoc signed build may require right-click → Open).
4. Uninstall: quit Plateau, delete `Plateau.app` from Applications.

## Build from source

```bash
./scripts/build.sh      # Release → build/Plateau.app
./scripts/package.sh    # DMG + sha256 → dist/
```

Debug:

```bash
xcodebuild -project Plateau.xcodeproj -scheme Plateau \
  -configuration Debug -destination 'platform=macOS' build
```

Brand icons: `swift scripts/generate_brand_icons.swift "$(pwd)"`

## Tested configuration

- Development / packaging host: Intel MacBookPro16,2
- Tooling: Xcode with macOS 26.x SDK
- Deployment target: macOS 12.0
- Universal binary: `x86_64` + `arm64` (verified with `lipo`)

Runtime compatibility with every macOS 12+ machine is not claimed beyond the deployment target and this host’s validation.

## Signing & notarisation

- Local Release DMG is **ad-hoc signed** (`codesign` identity `-`) unless you override `CODE_SIGN_IDENTITY`.
- **Not notarised.** Gatekeeper will warn on other Macs until Developer ID + notarisation are added.
- An Apple Development identity may exist on the build machine; it is not claimed as Developer ID distribution signing.

## Private API

Touch Bar Control Strip persistence uses private APIs (see `docs/TOUCHBAR.md`). Unsuitable for Mac App Store. Behaviour accepted on physical Touch Bar hardware in P02.

## Privacy

No accounts, analytics, network features, or remote notifications. Optional local UserNotifications only. Preferences stay in UserDefaults on-device.

## Known limitations

- Ad-hoc signing / no notarisation.
- Launch at login uses `SMAppService` (macOS 13+); earlier systems show the toggle disabled.
- Login items often need the app installed under `/Applications`.
- Completion sounds use built-in system sounds (`Glass`, `Purr`).
