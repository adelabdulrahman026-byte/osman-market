#!/usr/bin/env python3
"""Put the shop's finished app icons on the merchant and delivery apps.

The artwork arrives as a finished rounded tile on a black JPEG matte. Nothing
about the drawing is changed: the black matte is trimmed off, the tile's own
blue fills the corners of the square icons, and the adaptive foreground keeps
the tile inside the safe zone over the same blue.

    python3 tool/apply_brand_icons.py --merchant trader.jpg --delivery delivery.jpg
"""
import argparse
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / 'android/app/src/main/res'
DENSITIES = {'mdpi': (48, 108), 'hdpi': (72, 162), 'xhdpi': (96, 216),
             'xxhdpi': (144, 324), 'xxxhdpi': (192, 432)}


def trim_matte(im):
    bg = Image.new('RGB', im.size, (0, 0, 0))
    diff = ImageChops.difference(im.convert('RGB'), bg).convert('L')
    mask = diff.point(lambda p: 255 if p > 20 else 0)
    bbox = mask.getbbox()
    return im.crop(bbox) if bbox else im


def key_out_matte(im, blue):
    """The tile's own rounded corners sit on the JPEG's black matte: flood the
    black in from the four corners and paint it the tile's blue, so a square
    icon has no black corners. Nothing inside the tile is touched."""
    im = im.convert('RGB')
    sentinel = (255, 0, 255)
    w, h = im.size
    for seed in [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)]:
        ImageDraw.floodfill(im, seed, sentinel, thresh=40)
    px = im.load()
    for y in range(h):
        for x in range(w):
            if px[x, y] == sentinel:
                px[x, y] = blue
    return im


def blue_of(im):
    w, h = im.size
    return im.convert('RGB').getpixel((w // 2, max(1, h // 40)))


def circle(im):
    mask = Image.new('L', im.size, 0)
    ImageDraw.Draw(mask).ellipse([0, 0, im.width - 1, im.height - 1], fill=255)
    out = Image.new('RGBA', im.size, (0, 0, 0, 0))
    out.paste(im, (0, 0), mask)
    return out


def square(tile, blue, size):
    """The tile on its own blue, so the square icon has no black corners."""
    out = Image.new('RGBA', (size, size), blue + (255,))
    art = tile.resize((size, size), Image.LANCZOS).convert('RGBA')
    out.alpha_composite(art, (0, 0))
    return out


def foreground(tile, size):
    """Adaptive foreground: the whole tile inside the 66dp safe zone."""
    out = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    inner = round(size * 0.66)
    art = tile.resize((inner, inner), Image.LANCZOS).convert('RGBA')
    out.alpha_composite(art, ((size - inner) // 2, (size - inner) // 2))
    return out


def write(prefix, path):
    tile = trim_matte(Image.open(path))
    blue = blue_of(tile)
    tile = key_out_matte(tile, blue)
    master = square(tile, blue, 1024)
    hexcol = '#%02X%02X%02X' % blue
    print(prefix, 'artwork', tile.size, 'blue', blue, hexcol)
    for density, (legacy, fg) in DENSITIES.items():
        d = RES / f'mipmap-{density}'
        master.resize((legacy, legacy), Image.LANCZOS).save(d / f'{prefix}.png')
        circle(master.resize((legacy, legacy), Image.LANCZOS)).save(
            d / f'{prefix}_round.png')
        foreground(tile, fg).save(d / f'{prefix}_foreground.png')
    (RES / 'values' / f'{prefix}_colors.xml').write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        f'    <color name="{prefix}_background">{hexcol}</color>\n'
        '</resources>\n')
    preview = ROOT / f'tool/icons/preview_{prefix}.png'
    preview.parent.mkdir(parents=True, exist_ok=True)
    master.resize((512, 512), Image.LANCZOS).convert('RGB').save(preview)
    # What a round launcher shows.
    circle(master.resize((512, 512), Image.LANCZOS)).save(
        ROOT / f'tool/icons/preview_{prefix}_round.png')


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('--merchant')
    ap.add_argument('--delivery')
    a = ap.parse_args()
    if a.merchant:
        write('ic_launcher_merchant', a.merchant)
    if a.delivery:
        write('ic_launcher_delivery', a.delivery)
