#!/usr/bin/env python3
"""Generate launcher icons for the عثمان ماركت apps from the brand logo.

Usage:
    python3 tool/generate_icons.py path/to/logo.jpg

Outputs:
    android/app/src/main/res/...                 customer icons (wired in)
    android/app/src/main/res/...                 merchant icons (ic_launcher_merchant*, wired in)
    tool/icons/android-delivery/res/...          delivery icons (staged for the delivery app)
    tool/icons/ios/<app>/AppIcon.appiconset/...  iOS icon sets (staged; ios/ target comes in Stage 5)
"""
import json
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / "android/app/src/main/res"

# Android legacy launcher sizes (48dp) and adaptive foreground sizes (108dp).
DENSITIES = {
    "mdpi": (48, 108),
    "hdpi": (72, 162),
    "xhdpi": (96, 216),
    "xxhdpi": (144, 324),
    "xxxhdpi": (192, 432),
}

IOS_SLOTS = [
    ("iphone", "20x20", 2), ("iphone", "20x20", 3),
    ("iphone", "29x29", 2), ("iphone", "29x29", 3),
    ("iphone", "40x40", 2), ("iphone", "40x40", 3),
    ("iphone", "60x60", 2), ("iphone", "60x60", 3),
    ("ipad", "20x20", 1), ("ipad", "20x20", 2),
    ("ipad", "29x29", 1), ("ipad", "29x29", 2),
    ("ipad", "40x40", 1), ("ipad", "40x40", 2),
    ("ipad", "76x76", 1), ("ipad", "76x76", 2),
    ("ipad", "83.5x83.5", 2),
    ("ios-marketing", "1024x1024", 1),
]

# Per-app background color. Customer keeps the brand blue sampled from the
# logo; market/delivery get darker sibling shades so the three installed apps
# are distinguishable at a glance.
APPS = {}


def load_logo(path: Path) -> Image.Image:
    im = Image.open(path).convert("RGBA")
    return im


def trim(im: Image.Image, thresh: int = 18) -> Image.Image:
    """Crop near-white margins."""
    from PIL import ImageChops
    bg = Image.new("RGBA", im.size, (255, 255, 255, 255))
    diff = ImageChops.difference(im, bg).convert("L")
    # Amplify so faint blue outlines count as content.
    mask = diff.point(lambda p: 255 if p > thresh else 0)
    bbox = mask.getbbox()
    return im.crop(bbox) if bbox else im


def key_out_white(im: Image.Image, thresh: int = 42) -> Image.Image:
    """Make the exterior white background transparent.

    Flood-fills near-white from the corners so interior whites (the ماركت
    wordmark, eyes, highlights) survive, then maps the fill to transparency.
    """
    from PIL import ImageDraw
    im = im.convert("RGBA")
    sentinel = (255, 0, 255, 255)
    w, h = im.size
    for seed in [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)]:
        ImageDraw.floodfill(im, seed, sentinel, thresh=thresh)
    data = [
        (0, 0, 0, 0) if (abs(r - 255) < 8 and g < 8 and abs(b - 255) < 8)
        else (r, g, b, a)
        for (r, g, b, a) in im.getdata()
    ]
    im.putdata(data)
    return im


def brand_color(im: Image.Image) -> tuple:
    """Dominant saturated color of the logo (the blue circle)."""
    small = im.convert("RGB").resize((64, 64))
    px = list(small.getdata())
    best, best_score = (27, 75, 155), -1
    counts = {}
    for r, g, b in px:
        mx, mn = max(r, g, b), min(r, g, b)
        sat = mx - mn
        if sat < 40 or mx > 245:
            continue
        key = (r // 16 * 16, g // 16 * 16, b // 16 * 16)
        counts[key] = counts.get(key, 0) + sat
    if counts:
        best = max(counts, key=counts.get)
    return best


def shade(color: tuple, factor: float) -> tuple:
    return tuple(max(0, min(255, round(c * factor))) for c in color)


def compose(logo: Image.Image, bg: tuple, size: int, fill: float) -> Image.Image:
    """Logo centered on a solid brand background; `fill` = logo width fraction."""
    out = Image.new("RGBA", (size, size), bg + (255,))
    lw = round(size * fill)
    scale = lw / logo.width
    lh = round(logo.height * scale)
    if lh > size * fill:  # logo taller than wide: cap by height
        scale = (size * fill) / logo.height
        lh = round(logo.height * scale)
        lw = round(logo.width * scale)
    resized = logo.resize((lw, lh), Image.LANCZOS)
    out.alpha_composite(resized, ((size - lw) // 2, (size - lh) // 2))
    return out


def round_mask(im: Image.Image) -> Image.Image:
    from PIL import ImageDraw
    mask = Image.new("L", im.size, 0)
    ImageDraw.Draw(mask).ellipse([0, 0, im.width - 1, im.height - 1], fill=255)
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    out.paste(im, (0, 0), mask)
    return out


def write_android_set(res: Path, prefix: str, logo: Image.Image, bg: tuple,
                      master: Image.Image, fg_master: Image.Image,
                      bg_hex: str, adaptive: bool):
    for density, (legacy_px, fg_px) in DENSITIES.items():
        d = res / f"mipmap-{density}"
        d.mkdir(parents=True, exist_ok=True)
        master.resize((legacy_px, legacy_px), Image.LANCZOS).save(d / f"{prefix}.png")
        round_mask(master.resize((legacy_px, legacy_px), Image.LANCZOS)).save(
            d / f"{prefix}_round.png")
        if adaptive:
            fg_master.resize((fg_px, fg_px), Image.LANCZOS).save(
                d / f"{prefix}_foreground.png")
    if adaptive:
        anydpi = res / "mipmap-anydpi-v26"
        anydpi.mkdir(parents=True, exist_ok=True)
        xml = (
            '<?xml version="1.0" encoding="utf-8"?>\n'
            '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
            f'    <background android:drawable="@color/{prefix}_background"/>\n'
            f'    <foreground android:drawable="@mipmap/{prefix}_foreground"/>\n'
            '</adaptive-icon>\n')
        (anydpi / f"{prefix}.xml").write_text(xml)
        (anydpi / f"{prefix}_round.xml").write_text(xml)
        colors = res / "values" / f"{prefix}_colors.xml"
        colors.parent.mkdir(parents=True, exist_ok=True)
        colors.write_text(
            '<?xml version="1.0" encoding="utf-8"?>\n'
            '<resources>\n'
            f'    <color name="{prefix}_background">{bg_hex}</color>\n'
            '</resources>\n')


def write_ios_set(out_dir: Path, master: Image.Image):
    icons = []
    for idiom, size, scale in IOS_SLOTS:
        points = float(size.split("x")[0])
        px = round(points * scale)
        filename = f"Icon-App-{size}@{scale}x.png"
        if idiom == "ios-marketing":
            filename = "Icon-App-1024x1024@1x.png"
        master.resize((px, px), Image.LANCZOS).convert("RGB").save(
            out_dir / filename)
        icons.append({
            "size": size, "idiom": idiom,
            "filename": filename, "scale": f"{scale}x",
        })
    contents = {"images": icons, "info": {"version": 1, "author": "xcode"}}
    (out_dir / "Contents.json").write_text(json.dumps(contents, indent=2))


def main():
    logo_path = Path(sys.argv[1])
    logo = key_out_white(trim(load_logo(logo_path)))
    print("trimmed logo:", logo.size)

    blue = brand_color(logo)
    print("brand color:", blue)
    apps = {
        "customer": (blue, "ic_launcher"),
        "merchant": (shade(blue, 0.5), "ic_launcher_merchant"),
        "delivery": ((13, 124, 91), "ic_launcher"),
    }

    for app, (bg, prefix) in apps.items():
        bg_hex = "#{:02X}{:02X}{:02X}".format(*bg)
        master = compose(logo, bg, 1024, 0.84)
        # Adaptive foreground: transparent canvas, logo in the 66dp safe zone
        # (~61% of the 108dp viewport).
        fg = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
        inner = compose(logo, (0, 0, 0), 1024, 0.60)
        fg.alpha_composite(inner)

        if app in ("customer", "merchant"):
            write_android_set(RES, prefix, logo, bg, master, fg, bg_hex, True)
        else:
            staged = ROOT / "tool/icons/android-delivery/res"
            write_android_set(staged, prefix, logo, bg, master, fg, bg_hex, True)

        ios_dir = ROOT / f"tool/icons/ios/{app}/AppIcon.appiconset"
        ios_dir.mkdir(parents=True, exist_ok=True)
        write_ios_set(ios_dir, master)

        # Reference previews for the user.
        prev = ROOT / f"tool/icons/preview_{app}.png"
        master.resize((512, 512), Image.LANCZOS).convert("RGB").save(prev)

    print("done")


if __name__ == "__main__":
    main()
