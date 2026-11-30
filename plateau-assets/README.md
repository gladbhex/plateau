# Plateau artwork pack

For Cursor integration into Plateau v0.3.0+. Generated artwork and derived assets, not an application build.

- `pip/`: six RGBA 512×512 character canvases, extracted from generated artwork.
- `animations/`: transparent PNG frame sequences and APNG previews. 100 ms per frame for loops, 75 ms for completed (play once). These are lightweight procedural breathing/bounce transformations of the source poses, not hand-drawn blink or facial animations. Prefer native SwiftUI animation of the static assets if simpler.
- `icons/AppIcon.appiconset`: Xcode-ready icon size layout. Source is a cropped ~170px concept illustration enlarged to 1024px; review sharpness before public release.
- `brand/`: clean scalable mesa glyph SVGs and PNGs. Use black template with `NSImage.isTemplate = true`; light glyph for dark Touch Bar.
- `landscapes/`: cropped decorative illustrations, original resolution.
- `touchbar/`: visual references only; do not display as a fake static timer.
- `references/`: complete original concept boards and mascot sheet.

## Cursor integration
1. Inspect each PNG composited on light and dark backgrounds. Import Pip into separate image sets using the existing asset catalogue. Use the matching phase pose and preserve aspect ratio.
2. Replace AppIcon contents after checking small-size legibility. Use the template mesa glyph for menu bar and Control Strip.
3. Animate only visible Pip views, respect Reduce Motion, stop on window close. Do not animate the timer engine.
4. Use landscape illustrations sparingly; retain native glass and accessible text contrast.
5. Render the Touch Bar track live in AppKit, inspired by the references: terrain silhouette clipped by live progress, sage focus, blue break, amber pause. Keep text and touch controls native; no baked countdown. Preserve the hardware-accepted private bridge.
6. Build, run tests, inspect light/dark and physically retest Touch Bar. Do not change timer or publication workflows solely for artwork.

## Limitations
Generated art was extracted from sheets; transparency edges and small icon resolution need visual review. No claim of independently tested Xcode integration. Generated art and derived geometry should be documented in the repository; review applicable licensing before publication.
