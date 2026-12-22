"""Procedural brush marks, textile patterns and markings on a shared per-asset atlas."""

import random
from math import cos, sin, tau
from pathlib import Path

from catalog import MODELS, TILES
from PIL import Image, ImageColor, ImageDraw, ImageFont


def color(rgb, multiplier=1):
    return tuple(max(0, min(255, round(c * multiplier))) for c in ImageColor.getrgb("#" + rgb))


def stencil(draw, n, style):
    if n == 5:
        gold = "#E9C366"
        if style == "print":
            font = next(
                (
                    Path(p)
                    for p in (
                        "C:/Windows/Fonts/ARIALNB.TTF",
                        "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
                    )
                    if Path(p).is_file()
                ),
                None,
            )
            for text, y, size in [("AMMO", 95, 60), ("5.56×45mm", 156, 35)]:
                f = ImageFont.truetype(str(font), size) if font else ImageFont.load_default(size=size)
                mask = Image.new("L", (256, 96))
                ImageDraw.Draw(mask).text((128, 48), text, fill=255, font=f, anchor="mm")
                draw.bitmap((32, y - 48), mask.resize((192, 96), Image.Resampling.LANCZOS), fill=gold)
        else:
            for x in (90, 128, 166):
                draw.polygon(
                    [
                        (x - 16, 166),
                        (x - 16, 99),
                        (x - 9, 90),
                        (x - 9, 72),
                        (x, 42),
                        (x + 9, 72),
                        (x + 9, 90),
                        (x + 16, 99),
                        (x + 16, 166),
                    ],
                    gold,
                )
                draw.rectangle((x - 16, 172, x + 16, 181), gold)
            draw.rectangle((72, 199, 184, 207), gold)
    if n == 13:
        for j in range(48):
            a = tau * j / 48
            k = 79 if j % 4 == 0 else 93
            draw.line(
                (128 + cos(a) * k, 128 + sin(a) * k, 128 + cos(a) * 112, 128 + sin(a) * 112),
                fill="#222326",
                width=6 if k == 79 else 3,
            )
        draw.ellipse((57, 57, 199, 199), outline="#282A2C", width=6)
    if n == 14:
        for i in range(13, 242, 7):
            for z in [10, 245]:
                draw.line((z, i, z, i + 4), fill="#BB9164", width=2)
                draw.line((i, z, i + 4, z), fill="#BB9164", width=2)
        draw.rounded_rectangle((7, 7, 248, 248), radius=12, outline="#43281B", width=2)


def atlas(n, path, style):
    p = MODELS[n - 1]
    r = random.Random(23683 + n)
    accent = {
        1: "C19D69",
        2: "715F47",
        3: "869080",
        4: "646568",
        6: "C64137",
        7: "D27C3C",
        8: "D4816D",
        9: "5886AA",
        10: "96A4AF",
        11: "CBAB7D",
        14: "CDA361",
        15: "F4CD72",
    }
    palette = {
        "base": p.rgb,
        "trim": p.trim,
        "edge": p.edge,
        "dark": "29272A",
        "iron": "57595A",
        "silver": "929592",
        "black": "17181A",
        "accent": accent.get(n, "C0A15C"),
        "brass": "B79058",
        "mark": "898C8B" if n == 13 else p.rgb,
        "inset": p.rgb,
        "light": "D4D2C9",
        "seam": p.edge,
    }
    sheet = Image.new("RGB", (1024, 1024))
    for mat, (x, y, s) in TILES.items():
        c = palette[mat]
        tile = Image.new("RGB", (s, s), color(c))
        d = ImageDraw.Draw(tile, "RGBA")
        if n == 15 and mat in ("base", "inset"):
            for i in range(105):
                a, b = r.randrange(s), r.randrange(s)
                size = r.uniform(0.05, 0.19) * s
                points = [
                    (
                        a + cos(j * tau / 7) * size * r.uniform(0.6, 1.2),
                        b + sin(j * tau / 7) * size * r.uniform(0.4, 1),
                    )
                    for j in range(7)
                ]
                d.polygon(
                    points, "#" + r.choice(["3D3E34", "636052", "484D40", "767263", "515044", "41453C"])
                )
        for i in range(110):
            a, b = r.uniform(-0.2, 1) * s, r.uniform(0, 1.2) * s
            w = r.uniform(0.035, 0.44) * s
            h = w * r.uniform(0.055, 0.48)
            t = w * r.uniform(0.2, 1.1)
            stroke = [
                (a, b),
                (a + w * 0.18, b - t * 0.30 - h * 0.6),
                (a + w, b - t),
                (a + w * 0.8, b - t * 0.74 + h * 0.12),
                (a + w * 0.92, b - t * 0.77 + h * 0.28),
                (a + w * 0.12, b + h * 0.45),
            ]
            d.polygon(
                stroke, r.choice([(255, 238, 209, r.randrange(3, 11)), (19, 15, 14, r.randrange(4, 14))])
            )
        for i in range(40):
            a, b = r.randrange(s), r.randrange(s)
            if min(a, b, s - a, s - b) > s * 0.18 and i > 5:
                continue
            w = r.uniform(0.008, 0.048) * s
            d.polygon(
                [(a, b), (a + w, b - 0.8 * w), (a + 0.65 * w, b - 0.15 * w), (a + 0.22 * w, b + 0.3 * w)],
                r.choice([(249, 230, 196, 44), (36, 29, 27, 53)]),
            )
        if n == 1 and mat in ("base", "edge", "trim", "inset"):
            for j in range(39):
                a, b = r.randrange(-s, s), r.randrange(s)
                f = r.uniform(0, 6)
                pts = [
                    (a + t * s / 50, b + sin(t * 0.25 + f) * r.uniform(0.8, 1.6) + sin(t * 0.1 + f) * 4)
                    for t in range(51)
                ]
                d.line(pts, fill=r.choice([(77, 43, 26, 65), (249, 203, 143, 54)]), width=r.randint(1, 4))
            for a, b in [(0.26, 0.75), (0.65, 0.28)]:
                for k in (0.035, 0.09, 0.16):
                    d.ellipse(
                        ((a - k) * s, (b - k * 0.44) * s, (a + k) * s, (b + k * 0.44) * s),
                        outline=(59, 32, 18, 74),
                        width=2,
                    )
        if mat == "mark":
            stencil(d, n, style)
        if mat in ("base", "trim", "edge", "inset", "mark", "seam"):
            for k in range(1, 16):
                d.rounded_rectangle(
                    (k, k, s - 1 - k, s - 1 - k),
                    radius=5,
                    outline=(14, 10, 9, round(70 * (1 - k / 16) ** 2)),
                    width=1,
                )
            d.line((6, s - 7, 6, 6, s - 7, 6), fill=(255, 240, 212, 80), width=2)
        sheet.paste(tile, (x, y))
    sheet.save(path)
