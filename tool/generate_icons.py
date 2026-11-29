"""Generates the Math Rush launcher icons and Play Store graphics.

Usage (from the project root, needs Pillow: pip install pillow):
    python tool/generate_icons.py .
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = sys.argv[1]
RES = os.path.join(ROOT, "android", "app", "src", "main", "res")
STORE = os.path.join(ROOT, "store")
FONT = "C:/Windows/Fonts/arialbd.ttf"
STOPS = [(0x7C, 0x5C, 0xFF), (0xE0, 0x47, 0x9E), (0xFF, 0x8A, 0x3D)]


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def gradient(w, h):
    img = Image.new("RGB", (w, h))
    px = img.load()
    for y in range(h):
        for x in range(w):
            t = (x / w + y / h) / 2
            c = lerp(STOPS[0], STOPS[1], t * 2) if t < 0.5 else lerp(STOPS[1], STOPS[2], (t - 0.5) * 2)
            px[x, y] = c
    return img


def symbols(draw, cx, cy, size):
    """Draw '+ −' over '× ÷' centred at (cx, cy) within a box of `size`."""
    font = ImageFont.truetype(FONT, int(size * 0.42))
    gap = size * 0.27
    for text, dy in (("+ \u2212", -gap), ("\u00d7 \u00f7", gap)):
        draw.text((cx, cy + dy), text, font=font, fill="white", anchor="mm")


def legacy_icon(px, round_mask):
    s = px * 4
    base = gradient(s, s)
    symbols(ImageDraw.Draw(base), s / 2, s / 2, s * 0.8)
    mask = Image.new("L", (s, s), 0)
    md = ImageDraw.Draw(mask)
    if round_mask:
        md.ellipse((0, 0, s - 1, s - 1), fill=255)
    else:
        md.rounded_rectangle((0, 0, s - 1, s - 1), radius=int(s * 0.22), fill=255)
    out = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    out.paste(base, (0, 0), mask)
    return out.resize((px, px), Image.LANCZOS)


def adaptive_layers(px):
    s = px * 4
    bg = gradient(s, s).resize((px, px), Image.LANCZOS)
    fg = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    # Safe zone is the central 66/108 of the layer.
    symbols(ImageDraw.Draw(fg), s / 2, s / 2, s * 66 / 108 * 0.95)
    return bg, fg.resize((px, px), Image.LANCZOS)


densities = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
for name, f in densities.items():
    d = os.path.join(RES, f"mipmap-{name}")
    os.makedirs(d, exist_ok=True)
    legacy_icon(int(48 * f), False).save(os.path.join(d, "ic_launcher.png"))
    legacy_icon(int(48 * f), True).save(os.path.join(d, "ic_launcher_round.png"))
    bg, fg = adaptive_layers(int(108 * f))
    bg.save(os.path.join(d, "ic_launcher_background.png"))
    fg.save(os.path.join(d, "ic_launcher_foreground.png"))

anydpi = os.path.join(RES, "mipmap-anydpi-v26")
os.makedirs(anydpi, exist_ok=True)
xml = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
"""
for n in ("ic_launcher.xml", "ic_launcher_round.xml"):
    with open(os.path.join(anydpi, n), "w", encoding="utf-8") as fh:
        fh.write(xml)

# Play Store assets
os.makedirs(STORE, exist_ok=True)
icon = gradient(2048, 2048)
symbols(ImageDraw.Draw(icon), 1024, 1024, 2048 * 0.8)
icon.resize((512, 512), Image.LANCZOS).save(os.path.join(STORE, "icon-512.png"))

W, H = 1024, 500
fg_img = gradient(W * 2, H * 2)
d = ImageDraw.Draw(fg_img)
d.text((W, H * 0.8), "MATH RUSH", font=ImageFont.truetype(FONT, 190), fill="white", anchor="mm")
d.text((W, H * 1.3), "Train your brain. Beat the clock.", font=ImageFont.truetype(FONT, 64), fill=(255, 255, 255), anchor="mm")
d.text((W, H * 1.65), "+   \u2212   \u00d7   \u00f7", font=ImageFont.truetype(FONT, 80), fill=(255, 255, 255), anchor="mm")
fg_img.resize((W, H), Image.LANCZOS).save(os.path.join(STORE, "feature-graphic-1024x500.png"))
print("done")
