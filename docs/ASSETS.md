# Assets — Plateau artwork integration

## Provenance

Owner-supplied **AI-generated** artwork pack extracted to `plateau-assets/`, then integrated and optimised for Plateau.

Production runtime assets live in `Plateau/Assets.xcassets/`. Source masters remain under `plateau-assets/` (except oversized `animations/`, gitignored).

Redistribution of the bundled runtime assets with Plateau is intended under the project MIT grant for this repository, subject to applicable rights. AI-generated works may receive different copyright treatment by jurisdiction — see NOTICE. No warranty of exclusive ownership in every jurisdiction is claimed.

## Production mapping

| Runtime asset | Source | Use |
|---|---|---|
| `PipIdle` … `PipCompleted` | `plateau-assets/pip/*.png` | Main-window character (resized ~128/256) |
| `LandscapeFocus/Break/Paused` | landscapes sunrise / night / dusk | Soft footer atmosphere |
| `MesaSage` / `MesaTemplate` | `brand/mesa_*.png` | Header tile + menu bar template |
| `AppIcon.appiconset` | `icons/AppIcon.appiconset` | Dock / Finder / About |
| — | `animations/`, `*.apng` | **Not bundled** — procedural frames; SwiftUI motion used instead |
| — | `touchbar/*_reference.png` | Visual reference only |
| — | `references/` | Concept boards |

## Animation

Static illustrated poses + native SwiftUI breathing / spring celebration.  
Respects Reduce Motion and Settings → Pip animation. Celebration token fires once per genuine completion.

## Touch Bar

`TouchBarProgressView` draws a live **Plateau Horizon** terrain clip (vector). References inspired the silhouette; mockups are not shown as static UI. Private bridge unchanged.

## Regeneration

```bash
python3 -m pip install pillow   # once
python3 scripts/prepare_artwork.py
```

## Limitations

- App icon 1024 master is enlarged from a smaller concept — acceptable locally; re-export sharper master before public marketing.
- Transparency edges softened in `prepare_artwork.py`; residual fringe may remain on dark backgrounds.
- Sleepy Pip pose is optional and unused.
