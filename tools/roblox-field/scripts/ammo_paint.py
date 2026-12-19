"""Draw the Field print and pictogram UV atlases from editable shapes and type."""

from PIL import Image, ImageDraw, ImageFont, ImageColor
from functools import lru_cache
import random
from ammo_catalog import TILES, COLORS


@lru_cache(None)
def font(size):
    for f in ["ARIALNB.TTF", "DejaVuSansCondensed-Bold.ttf", "DejaVuSans-Bold.ttf"]:
        try:
            return ImageFont.truetype(f, size)
        except OSError:
            pass
    raise RuntimeError("Install Arial Narrow Bold or DejaVu Sans Bold for the print style")


def panel(p, side, style):
    metal = p.n == 13
    pale = p.n in (6, 10)
    bg = "#62634b" if metal else "#e4d8be" if pale else "#d9b98d" if p.n != 9 else "#d1b085"
    ink = "#f5e5b7" if metal else "#34291e"
    dim = "#a7a47a" if metal else "#856b4d"
    hi = "#8b8a65" if metal else "#efdaae"
    stripe = "#ad4333" if p.n == 3 else "#493d2d"
    light = "#f6dfb2"
    labeled = style == "print"
    im = Image.new("RGB", (600, 400), bg)
    dr = ImageDraw.Draw(im)

    def line(points, fill=ink, w=3):
        dr.line(points, fill, width=w, joint="curve")

    def rect(x, y, r, b, fill=None, stroke=None, w=2):
        dr.rectangle((x, y, r, b), fill, stroke, width=w)

    def text(t, x, y, w, h, color=ink):
        if not labeled or not t:
            return
        size = round(h * 1.39)
        while size > 6:
            ft = font(size)
            l, u, r, b = ft.getbbox(t)
            if r - l <= w and b - u <= h:
                break
            size -= 1
        dr.text((round(x - (r + l) / 2), round(y - (b + u) / 2)), t, font=ft, fill=color)

    def glyph(x, y, h, col):
        pts = {
            "point": [
                (0, 0),
                (6, 14),
                (7, 29),
                (11, 37),
                (11, 92),
                (-11, 92),
                (-11, 37),
                (-7, 29),
                (-6, 14),
            ],
            "dome": [(-16, 92), (-16, 18), (-13, 9), (-8, 3), (0, 0), (8, 3), (13, 9), (16, 18), (16, 92)],
            "shell": [(-18, 92), (-18, 0), (18, 0), (18, 92)],
            "flat": [(-12, 92), (-12, 14), (-8, 0), (8, 0), (12, 14), (12, 92)],
            "wide": [(-16, 92), (-16, 13), (-10, 0), (10, 0), (16, 13), (16, 92)],
        }[p.kind]
        trans = lambda a, b: (x + a * h / 100, y + b * h / 100)
        dr.polygon([trans(a, b) for a, b in pts], col)
        wid = max(a for a, b in pts) + 1
        line([trans(-wid, 98), trans(wid, 98)], col, max(2, int(h * 0.05)))
        v = 74 if p.kind == "shell" else 24
        line([trans(-wid, v), trans(wid, v)], bg, max(2, int(h * 0.038)))

    def marking(x, y, scale=1, col=ink):
        for i in range(4):
            xx = x + i * 44 * scale
            rect(xx, y, xx + 30 * scale, y + 26 * scale, col if p.n & (8 >> i) else None, col, 3)

    def bars(x, y, w, h):
        rng = random.Random(p.n)
        for _ in range(70):
            end = x + rng.randint(2, 9)
            if end >= w:
                break
            rect(x, y, end, y + h, dim)
            x = end + rng.randint(3, 9)

    if side == "front":
        if p.n == 9:
            rect(10, 9, 589, 390, None, ink, 6)
            rect(24, 23, 575, 376, None, dim, 3)
            line([(30, 282), (570, 282)], dim, 4)
            line([(156, 282), (156, 373)], dim, 3)
            if labeled:
                text("20", 94, 326, 90, 56)
                text("ROUNDS   /   MAUSER", 364, 317, 358, 22)
            else:
                marking(230, 314, 1.3)
            line([(184, 351), (536, 351)], dim, 4)
        elif p.n == 6:
            line([(20, 261), (580, 261)], dim, 5)
            line([(321, 267), (321, 390)], dim, 3)
            if labeled:
                text("FIELD SERIES", 155, 300, 238, 25)
                text("CARTRIDGES", 155, 345, 221, 23)
                text("20 ROUNDS", 451, 318, 195, 32)
            else:
                marking(52, 308, 1.25)
                bars(365, 295, 548, 58)
        elif not metal:
            y = 302 if p.n != 3 else 292
            rect(0, y, 600, 388, stripe)
            line([(0, y - 6), (600, y - 6)], dim, 2)
            if p.n == 3 and labeled:
                text("25", 96, 338, 135, 70, light)
                text("FIELD LOAD", 400, 339, 274, 32, light)
            elif labeled:
                marking(26, y + 29, 0.72, dim)
                text(str(p.count) + " rounds", 410, 343, 292, 44, light)
            else:
                marking(55, 330, 1.25, light)
                for i in range(2):
                    left = 455 + 42 * i
                    dr.polygon([(left, 363), (left + 23, 323), (left + 47, 323), (left + 24, 363)], light)
            if p.n != 3:
                dr.ellipse((561, 140, 636, 261), fill=dim, outline=ink, width=5)
                dr.ellipse((572, 143, 638, 257), fill="#9e825e")
        if not labeled:
            count = 2 if p.kind in ("wide", "flat", "shell") else 3
            for j in range(count):
                glyph(300 + (j - (count - 1) / 2) * 104, 74 if metal else 44, 208 if metal else 187, ink)
            if metal:
                marking(204, 306, 1.15, ink)
        elif p.n == 11:
            text(".50", 167, 155, 258, 163)
            text("ACTION", 412, 122, 196, 57)
            text("EXPRESS", 412, 194, 208, 57)
        elif p.n == 13:
            text(p.face, 300, 147, 497, 102)
            text(p.sub, 300, 262, 397, 58)
        elif p.sub:
            text(p.face, 287, 114, 499, 94)
            text(p.sub, 287, 220, 469, 62)
        else:
            text(p.face, 286, 151 if p.n != 6 else 127, 507, 105)
    elif side == "side":
        line([(7, 3), (592, 3), (592, 397), (7, 397), (7, 3)], dim, 7)
        if p.n in (6, 9) or metal:
            line([(2, 1), (298, 90), (598, 1)], dim, 7)
            line([(2, 399), (298, 310), (599, 399)], dim, 7)
            if p.n == 9:
                rect(50, 34, 550, 367, None, dim, 6)
                bars(171, 116, 430, 168)
        else:
            line([(7, 13), (86, 67), (86, 339), (7, 392)], dim, 5)
            if labeled:
                # End stamp is vertical on the assembled carton.
                end = Image.new("RGB", (400, 600), bg)
                d2 = ImageDraw.Draw(end)
                for j, t in enumerate([p.face, p.sub]):
                    if not t:
                        continue
                    f = font(38 if p.n == 3 else (48 if len(t) < 11 else 35))
                    d2.text((232 if p.n == 3 else 200, 240 + j * 92), t, fill=ink, font=f, anchor="mm")
                im.paste(end.transpose(Image.Transpose.ROTATE_90).crop((140, 16, 566, 382)), (140, 16))
            else:
                glyph(314, 77, 181, ink)
                marking(199, 301, 1.45)
            if p.n == 3:
                rect(0, 292, 600, 388, stripe)
                if labeled:
                    text("25", 310, 340, 178, 61, light)
    else:
        rect(15, 17, 585, 383, None, dim, 3)
        if not metal:
            if side == "top":
                if labeled:
                    text(p.face, 291, 119, 440, 115)
                else:
                    marking(175, 76, 1.52)
                bars(73, 212, 524, 90)
                if p.n == 3:
                    rect(0, 285, 600, 392, stripe)
                    if labeled:
                        text("FIELD  /  12 GAUGE", 300, 340, 450, 62, light)
            else:
                glyph(128, 67, 231, ink)
                for j, w in enumerate([304, 260, 292, 315, 188, 283]):
                    rect(219, 81 + 25 * j, 219 + w, 86 + 25 * j, dim)
                marking(246, 279, 1.33)
        else:
            for i in [86, 477]:
                rect(i, 54, i + 33, 338, None, dim, 5)
    # Sparse fibres on the original procedural print. No photograph is sampled.
    rng = random.Random(351 + p.n)
    grain = ImageDraw.Draw(im, "RGBA")
    for i in range(8200 if not metal else 2100):
        x, y = rng.randrange(600), rng.randrange(400)
        grain.line(
            (x, y, x + rng.randrange(2, 8), y + rng.choice([-1, 0, 0, 1])),
            fill=(*ImageColor.getrgb(hi if i % 2 else dim), rng.randrange(13, 60)),
            width=rng.choice([1, 1, 2]),
        )
    return im


def atlas(p, style, path):
    im = Image.new("RGB", (1024, 1024), "#c6a475")
    for key, (x, y, r, b) in TILES.items():
        if key in COLORS:
            ImageDraw.Draw(im).rectangle((x - 6, y - 6, r + 6, b + 6), COLORS[key])
        else:
            tile = panel(p, key, style).resize((r - x, b - y), Image.Resampling.LANCZOS)
            im.paste(tile, (x, y))
            for i in range(1, 6):
                im.paste(tile.crop((0, 0, 1, b - y)), (x - i, y))
                im.paste(tile.crop((r - x - 1, 0, r - x, b - y)), (r + i - 1, y))
                im.paste(tile.crop((0, 0, r - x, 1)), (x, y - i))
                im.paste(tile.crop((0, b - y - 1, r - x, b - y)), (x, b + i - 1))
    im.save(path)
