# Release — Plateau local candidate

## Version

- Marketing: **0.5.0**
- Build: **8**
- Bundle ID: `dev.arkmedes.plateau`

## Install from DMG

1. Open `dist/Plateau-0.5.0-build8.dmg`.
2. Drag **Plateau** into **Applications**.
3. Launch from Applications (first launch of an ad-hoc signed build may require right-click → Open).
4. Uninstall: quit Plateau, delete `Plateau.app` from Applications. Optional: remove `defaults` domain `dev.arkmedes.plateau`.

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

- Development / packaging host: Intel MacBookPro16,2 (physical Touch Bar)
- Tooling: Xcode with macOS 26.x SDK
- Deployment target: macOS 12.0
- Universal binary: `x86_64` + `arm64` (verified with `lipo` on the Release artifact)

Apple Silicon runtime and older macOS runtimes are not claimed beyond the deployment target unless separately exercised.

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
- App icon master resolution is limited by the supplied concept artwork.
- Unused animation frame archives are not bundled (source-only under `plateau-assets/`).
