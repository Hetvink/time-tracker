"""Generates the Time Trak icon set (app, macOS, Android adaptive, tray).

    python3 assets/icon/make_icons.py assets/icon
    dart run flutter_launcher_icons

The mark is the app's day dial: work in green, a break in amber, the rest of
the day as an open track, and a red hand at "now". BrandPainter in
lib/core/widgets/brand_mark.dart draws the same geometry.
"""
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFilter

OUT = sys.argv[1]
SS = 4  # supersampling factor

INK = (22, 26, 24, 255)
PAPER = (243, 244, 239, 255)
TRACK = (66, 75, 70, 255)
GREEN = (47, 167, 122, 255)
AMBER = (224, 154, 46, 255)
RED = (228, 72, 54, 255)
CLEAR = (0, 0, 0, 0)

# Fractions of a full turn, clockwise from the top.
WORK_END, BREAK_END = 0.56, 0.70


def dial(size, scale=1.0, mono=False):
    """The mark on a transparent canvas; [mono] is the macOS menu bar template."""
    img = Image.new('RGBA', (size, size), CLEAR)
    d = ImageDraw.Draw(img)
    c = size / 2
    r = size * 0.36 * scale
    width = r * 0.30
    box = (c - r, c - r, c + r, c + r)
    black = (0, 0, 0, 255)

    def arc(a, b, color):
        d.arc(box, a * 360 - 90, b * 360 - 90, fill=color, width=round(width))

    gap = 0.014
    arc(gap, WORK_END - gap, black if mono else GREEN)
    arc(WORK_END + gap, BREAK_END - gap, black if mono else AMBER)
    arc(BREAK_END + gap, 1 - gap, (0, 0, 0, 90) if mono else TRACK)

    def hand(turn, length, w, color):
        a = turn * 2 * math.pi
        x, y = c + math.sin(a) * r * length, c - math.cos(a) * r * length
        d.line((c, c, x, y), fill=color, width=round(r * w))
        h = r * w / 2
        d.ellipse((x - h, y - h, x + h, y + h), fill=color)

    hand(0, 0.50, 0.15, black if mono else PAPER)
    hand(BREAK_END, 0.50, 0.15, black if mono else RED)
    h = r * 0.125
    d.ellipse((c - h, c - h, c + h, c + h), fill=black if mono else PAPER)
    return img


def tile(size, scale=1.0):
    big = size * SS
    img = Image.alpha_composite(Image.new('RGBA', (big, big), INK), dial(big, scale))
    return img.resize((size, size), Image.LANCZOS)


def save(img, name, **kw):
    img.save(os.path.join(OUT, name), **kw)


# iOS / Android legacy / web / Windows: opaque, full bleed
save(tile(1024).convert('RGB'), 'app_icon.png')

# macOS: rounded tile inside the standard 1024 canvas with a drop shadow
big = 1024 * SS
mask = Image.new('L', (big, big), 0)
ImageDraw.Draw(mask).rounded_rectangle(
    [v * SS for v in (100, 100, 924, 924)], radius=185 * SS, fill=255)
shadow = Image.new('L', (big, big), 0)
shadow.paste(mask.point(lambda v: int(v * 0.35)), (0, 12 * SS))
canvas = Image.new('RGBA', (big, big), CLEAR)
canvas.putalpha(shadow.filter(ImageFilter.GaussianBlur(14 * SS)))
face = Image.alpha_composite(Image.new('RGBA', (big, big), INK), dial(big, 824 / 1024))
face.putalpha(mask)
save(Image.alpha_composite(canvas, face).resize((1024, 1024), Image.LANCZOS),
     'app_icon_macos.png')

# Android adaptive: flutter_launcher_icons adds a 16% inset (safe zone)
save(dial(big).resize((1024, 1024), Image.LANCZOS), 'adaptive_foreground.png')
save(Image.new('RGB', (1024, 1024), INK[:3]), 'adaptive_background.png')

# Tray: black template for the macOS menu bar, coloured .ico for Windows
save(dial(64 * SS, 1.3, mono=True).resize((64, 64), Image.LANCZOS), 'tray_icon.png')
save(tile(256, 1.15), 'tray_icon.ico',
     sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (256, 256)])

# Native launch screens: the dial alone, 120 points wide, on the ink colour
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
edge = round(big * 0.14)  # crop to the outer edge of the ring
logo = dial(big).crop((edge, edge, big - edge, big - edge))


def launch(px, *path):
    target = os.path.join(ROOT, *path)
    os.makedirs(os.path.dirname(target), exist_ok=True)
    logo.resize((px, px), Image.LANCZOS).save(target)


for n, suffix in ((1, ''), (2, '@2x'), (3, '@3x')):
    launch(120 * n, 'ios/Runner/Assets.xcassets/LaunchImage.imageset',
           f'LaunchImage{suffix}.png')
for density, n in (('mdpi', 1), ('hdpi', 1.5), ('xhdpi', 2), ('xxhdpi', 3), ('xxxhdpi', 4)):
    launch(round(120 * n), 'android/app/src/main/res', f'drawable-{density}', 'launch_logo.png')

print('icons written to', OUT)
