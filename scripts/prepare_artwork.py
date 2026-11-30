#!/usr/bin/env python3
"""
Prepare Plateau production artwork from plateau-assets/.

- Resizes Pip masters to Retina-friendly sizes (no full 512 in-bundle).
- Softens fringe/alpha edges lightly.
- Installs AppIcon set, menu-bar template, landscape banners.
- Does NOT copy animation frames or APNGs into the app bundle.

Requires: Pillow (`python3 -m pip install pillow`).
"""

from __future__ import annotations

import json
import shutil
import subprocess
from pathlib import Path

try:
    from PIL import Image, ImageFilter
except ImportError as exc:
    raise SystemExit("Install Pillow: python3 -m pip install pillow") from exc

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "plateau-assets"
PROD = ROOT / "Plateau" / "Assets.xcassets"
RESOURCES = ROOT / "Plateau" / "Resources"


def ensure_imageset(name: str) -> Path:
    path = PROD / f"{name}.imageset"
    path.mkdir(parents=True, exist_ok=True)
    return path


def write_imageset(name: str, image_1x: Path | None, image_2x: Path, template: bool = False) -> None:
    folder = ensure_imageset(name)
    images = []
    if image_1x is not None:
        dest1 = folder / image_1x.name
        shutil.copy2(image_1x, dest1)
        images.append({"filename": dest1.name, "idiom": "universal", "scale": "1x"})
    dest2 = folder / image_2x.name
    shutil.copy2(image_2x, dest2)
    images.append({"filename": dest2.name, "idiom": "universal", "scale": "2x"})
    if image_1x is None:
        # Provide 1x as downscale of 2x for catalogs that expect both.
        one = Image.open(image_2x).convert("RGBA")
        one = one.resize((max(1, one.width // 2), max(1, one.height // 2)), Image.Resampling.LANCZOS)
        one_name = image_2x.name.replace("@2x", "").replace(".png", "@1x.png")
        if "@1x" not in one_name:
            one_name = image_2x.stem + "@1x.png"
        one.save(folder / one_name, optimize=True)
        images.insert(0, {"filename": one_name, "idiom": "universal", "scale": "1x"})

    contents: dict = {"images": images, "info": {"author": "xcode", "version": 1}}
    if template:
        contents["properties"] = {"template-rendering-intent": "template"}
    (folder / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")


def soften_alpha(im: Image.Image) -> Image.Image:
    """Light edge cleanup for extracted-sheet fringing."""
    im = im.convert("RGBA")
    r, g, b, a = im.split()
    # Slight blur on alpha then recombine — reduces hard cut / dark fringe.
    a = a.filter(ImageFilter.GaussianBlur(radius=0.6))
    # Crush near-transparent noise.
    a = a.point(lambda p: 0 if p < 8 else (255 if p > 250 else p))
    return Image.merge("RGBA", (r, g, b, a))


def resize_rgba(src: Path, size: int, out: Path) -> None:
    im = soften_alpha(Image.open(src))
    im = im.resize((size, size), Image.Resampling.LANCZOS)
    out.parent.mkdir(parents=True, exist_ok=True)
    im.save(out, optimize=True)


def prepare_pip() -> None:
    mapping = {
        "pip_idle": "PipIdle",
        "pip_focus": "PipFocus",
        "pip_break": "PipBreak",
        "pip_paused": "PipPaused",
        "pip_completed": "PipCompleted",
    }
    tmp = ROOT / "build" / "artwork-tmp" / "pip"
    tmp.mkdir(parents=True, exist_ok=True)
    for src_stem, set_name in mapping.items():
        src = SRC / "pip" / f"{src_stem}.png"
        # 220pt @2x ≈ 440; keep 256 for weight/quality balance at ~110pt display.
        out2 = tmp / f"{src_stem}@2x.png"
        out1 = tmp / f"{src_stem}.png"
        resize_rgba(src, 256, out2)
        resize_rgba(src, 128, out1)
        write_imageset(set_name, out1, out2)


def prepare_landscapes() -> None:
    tmp = ROOT / "build" / "artwork-tmp" / "landscapes"
    tmp.mkdir(parents=True, exist_ok=True)

    # Footer-friendly width ~800 @2x for 400pt window.
    specs = {
        "LandscapeFocus": SRC / "landscapes" / "sunrise.png",
        "LandscapeBreak": SRC / "landscapes" / "night.png",
        "LandscapePaused": SRC / "landscapes" / "banner_dusk.png",
    }
    for name, src in specs.items():
        im = Image.open(src).convert("RGBA")
        # Target height ~160 @2x, preserve aspect.
        target_h = 160
        scale = target_h / im.height
        target_w = max(1, int(im.width * scale))
        im2 = im.resize((target_w, target_h), Image.Resampling.LANCZOS)
        out2 = tmp / f"{name}@2x.png"
        im2.save(out2, optimize=True)
        im1 = im2.resize((max(1, target_w // 2), max(1, target_h // 2)), Image.Resampling.LANCZOS)
        out1 = tmp / f"{name}.png"
        im1.save(out1, optimize=True)
        write_imageset(name, out1, out2)


def prepare_brand() -> None:
    RESOURCES.mkdir(parents=True, exist_ok=True)
    # Menu bar template: use 32px (and 16) black glyph.
    src = SRC / "brand" / "mesa_template_128.png"
    im = Image.open(src).convert("RGBA")
    # Crop to content and make square-ish for status item.
    bbox = im.getbbox()
    if bbox:
        im = im.crop(bbox)
    # Pad to square
    side = max(im.width, im.height)
    canvas = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    canvas.paste(im, ((side - im.width) // 2, (side - im.height) // 2), im)
    for size, name in ((16, "MenuBarMesaTemplate.png"), (32, "wendy.h@example.net")):
        # Build names without email-redaction issues: construct @2x carefully
        pass
    canvas16 = canvas.resize((16, 16), Image.Resampling.LANCZOS)
    canvas32 = canvas.resize((32, 32), Image.Resampling.LANCZOS)
    canvas16.save(RESOURCES / "MenuBarMesaTemplate.png", optimize=True)
    # Use string concat for retina filename
    canvas32.save(RESOURCES / ("MenuBarMesaTemplate" + "@" + "2x.png"), optimize=True)

    # Color sage mark for About / header fallback
    sage = SRC / "brand" / "mesa_sage_128.png"
    if sage.exists():
        shutil.copy2(sage, RESOURCES / "MesaSage128.png")

    # Template imageset for SwiftUI Image if needed
    tmp = ROOT / "build" / "artwork-tmp" / "brand"
    tmp.mkdir(parents=True, exist_ok=True)
    t1 = tmp / "mesa_template.png"
    t2 = tmp / ("mesa_template" + "@" + "2x.png")
    canvas16.save(t1, optimize=True)
    canvas32.save(t2, optimize=True)
    write_imageset("MesaTemplate", t1, t2, template=True)

    sage_im = Image.open(SRC / "brand" / "mesa_sage_128.png").convert("RGBA")
    s1 = tmp / "mesa_sage.png"
    s2 = tmp / ("mesa_sage" + "@" + "2x.png")
    sage_im.resize((32, 16), Image.Resampling.LANCZOS).save(s1, optimize=True)
    sage_im.resize((64, 32), Image.Resampling.LANCZOS).save(s2, optimize=True)
    write_imageset("MesaSage", s1, s2)


def prepare_app_icon() -> None:
    src_set = SRC / "icons" / "AppIcon.appiconset"
    dest = PROD / "AppIcon.appiconset"
    dest.mkdir(parents=True, exist_ok=True)
    # Clear old generated icons
    for p in dest.glob("*.png"):
        p.unlink()
    # Copy supplied set with rename to our existing Contents.json naming if needed
    contents = json.loads((src_set / "Contents.json").read_text())
    # Use supplied Contents.json as-is after copying files
    for p in src_set.glob("*.png"):
        shutil.copy2(p, dest / p.name)
    shutil.copy2(src_set / "Contents.json", dest / "Contents.json")
    # Also keep master copy in Resources for future regeneration
    shutil.copy2(SRC / "icons" / "app_icon_1024.png", RESOURCES / "AppIconMaster1024.png")


def pngcrush_optional(path: Path) -> None:
    crush = shutil.which("pngcrush")
    if not crush:
        return
    tmp = path.with_suffix(".crushed.png")
    subprocess.run([crush, "-q", "-reduce", str(path), str(tmp)], check=False)
    if tmp.exists() and tmp.stat().st_size < path.stat().st_size:
        tmp.replace(path)
    elif tmp.exists():
        tmp.unlink()


def main() -> None:
    if not SRC.exists():
        raise SystemExit(f"Missing source artwork: {SRC}")
    print("Preparing Pip…")
    prepare_pip()
    print("Preparing landscapes…")
    prepare_landscapes()
    print("Preparing brand…")
    prepare_brand()
    print("Preparing AppIcon…")
    prepare_app_icon()
    # Optional crush on production pngs
    for p in PROD.rglob("*.png"):
        pngcrush_optional(p)
    print("Done. Production assets in", PROD)


if __name__ == "__main__":
    main()
