# Contributing to Plateau

Plateau is a small hobby macOS app. Keep changes focused and easy to review.

## Reporting bugs

Please include:

- Plateau version and build (About Plateau)
- macOS version (`sw_vers`)
- Mac model (About This Mac)
- Whether a **physical Touch Bar** is present
- Steps to reproduce
- Expected vs actual behaviour
- Screenshot or short notes when useful

Touch Bar issues almost always need hardware context. GitHub Actions cannot exercise a physical Touch Bar.

## Building locally

See the README “Build from source” section.

```bash
xcodebuild -project Plateau.xcodeproj -scheme Plateau \
  -configuration Debug -destination 'platform=macOS' test
```

## Pull requests

- Prefer small, single-purpose changes
- Do not rewrite `TouchBarPrivateBridge` for cosmetics
- Preserve macOS 12 deployment-target fallbacks and Reduce Motion behaviour
- Avoid new third-party dependencies unless clearly necessary
- Include screenshots for visual changes
- Distinguish **automated tests** from **physical hardware UAT** in the description

## AI-assisted development

`AGENTS.md` captures non-negotiables for agents working in this repository.

## Licence

By contributing, you agree your contributions are licensed under the MIT Licence (see LICENSE), with artwork notes in NOTICE / docs/ASSETS.md where applicable.
