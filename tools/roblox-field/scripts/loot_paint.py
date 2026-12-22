"""Procedural surface maps for Field inventory. No reference bitmaps required."""

import math, random
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path


def paint(item, path, style):
    from math import pi, cos, sin
    import numpy as np

    k = item.code
    R = random.Random(37)
    n = 1024
    a = Image.new("RGB", (n, n), "#9B9994")
    d = ImageDraw.Draw(a)
    rect = d.rectangle
    line = d.line
    oval = d.ellipse
    poly = d.polygon

    def font(s, serif=False):
        for f in (["times.ttf", "DejaVuSerif.ttf"] if serif else ["arialbd.ttf", "DejaVuSans-Bold.ttf"]):
            try:
                return ImageFont.truetype(f, s)
            except OSError:
                pass
        return ImageFont.load_default(size=s)

    def gradient(top, bot):
        for y in range(n):
            t = y / n
            line((0, y, n, y), tuple(int(x + (z - x) * t) for x, z in zip(top, bot)))

    if k in ("V01", "V02"):
        old = k == "V01"
        ink = "#413428" if old else "#F8D379"
        gradient((255, 243, 210) if old else (76, 69, 57), (217, 196, 157) if old else (25, 24, 26))

        def radial(c, r, t):
            return c[0] + r * sin(t), c[1] - r * cos(t)

        for r in [478, 466, 394 if old else 348]:
            oval((512 - r, 512 - r, 512 + r, 512 + r), outline=ink, width=3)
        for j in range(60):
            t = j * pi / 30
            line(
                [radial((512, 512), 411 if j % 5 == 0 else 435, t), radial((512, 512), 460, t)],
                ink,
                9 if j % 5 == 0 else 3,
            )
            if j % 5 == 0 and old and j != 30 and style == "print":
                d.text(
                    radial((512, 512), 323, t), str(j // 5 or 12), font=font(110, True), fill=ink, anchor="mm"
                )
        if old:
            oval((386, 640, 638, 892), outline=ink, width=6)
            for j in range(30):
                line([radial((512, 766), 95, j * pi / 15), radial((512, 766), 116, j * pi / 15)], ink, 4)
            line([512, 766, 583, 710], ink, 9)
        poly([(472, 318), (510, 284), (548, 318), (510, 347)], ink)
    elif k == "V05":
        gradient((249, 196, 82), (255, 221, 131))
        poly([(35, 1005), (546, 0), (890, 0), (210, 1005)], "#FFE49A")
        poly([(34, 730), (698, 1001), (90, 997)], "#FFCF6A")
        if style == "print":
            for y, txt in [(166, "999.9"), (291, "GOLD")]:
                for off, color in [(6, "#FFE5A5"), (0, "#9D5D17")]:
                    d.text((512, y + off), txt, font=font(155), fill=color, anchor="mm")
        else:
            for x in [426, 512, 598]:
                poly([(x - 30, 250), (x + 12, 154), (x + 65, 154), (x + 22, 250)], "#BC7929")
    elif k in ["V07", "V08", "V09"]:
        gradient((56, 67, 79), (22, 26, 34))
        poly([(0, 0), (919, 0), (0, 824)], "#465461")
        poly([(0, 0), (381, 0), (60, 760), (0, 815)], "#515F6D")
        poly([(1024, 267), (1024, 960), (687, 1024)], "#242C34")
    elif k == "V10":
        rect((0, 0, n, n), "#E7E8E3")
        for x, y, w, h in [
            (64, 61, 335, 71),
            (63, 202, 650, 12),
            (65, 246, 520, 11),
            (65, 302, 420, 11),
            (640, 481, 247, 60),
            (64, 488, 504, 9),
            (65, 529, 457, 9),
            (63, 621, 322, 14),
            (617, 778, 311, 12),
            (615, 817, 312, 12),
            (613, 858, 232, 12),
        ]:
            rect((x, y, x + w, y + h), "#777E80")
        for i in range(2):
            x = 60
            while x < 450:
                w = R.randint(2, 11)
                rect((x, 723 + i * 90, x + w, 788 + i * 90), "#4D5555")
                x += w + R.randint(2, 8)
        for j in range(3):
            oval((685 + 96 * j, 60, 754 + 96 * j, 129), outline="#727877", width=12)
    elif k == "V13":
        rect((0, 0, n, n), "#F1E6CB")
        blue = "#254671"
        mid = "#496B97"
        dark = "#173860"
        iv = "#FCF3DD"
        for y, w in [
            (28, 15),
            (62, 7),
            (198, 14),
            (226, 5),
            (337, 10),
            (358, 4),
            (765, 6),
            (788, 10),
            (942, 18),
            (983, 10),
        ]:
            line((0, y, n, y), blue, w)

        def leaf(x, y, t, l, b, col):
            def pt(u, v):
                return (x + l * u * cos(t) - b * v * sin(t), y + l * u * sin(t) + b * v * cos(t))

            poly(
                [
                    pt(0, 0),
                    pt(0.26, -0.65),
                    pt(0.57, -1),
                    pt(0.82, -0.66),
                    pt(1.0, 0),
                    pt(0.82, 0.66),
                    pt(0.57, 1),
                    pt(0.26, 0.65),
                ],
                col,
            )
            line([pt(0.04, 0), pt(0.58, 0.25), pt(0.87, 0)], iv, 3)

        for i in range(16):
            x = i * 64 + 32
            leaf(x, 193, -pi / 2, 111, 28, blue)
            leaf(x, 935, -pi / 2, 129, 31, mid)
            if i % 2 == 0:
                leaf(x, 930, -pi / 2, 92, 17, blue)
        for i in range(8):
            x = 64 + i * 128
            line([(x + r * cos(r * 0.12), 282 + r * 0.76 * sin(r * 0.12)) for r in range(1, 65)], blue, 8)
        for i in range(4):
            x = i * 256 + 128
            for yy, h in [(407, 1), (719, -1)]:
                for sign in [-1, 1]:
                    line([(x + sign * j, yy + h * (28 - 30 * cos(j * 0.041))) for j in range(128)], mid, 7)
                    leaf(x + sign * 54, yy + 47 * h, -h * pi / 2 + sign * 0.73, 62, 17, blue)
                    leaf(x + sign * 96, yy + 42 * h, h * pi / 2 + sign * 0.63, 70, 20, blue)
                leaf(x, yy + 60 * h, -h * pi / 2, 80, 20, blue)
            for j in range(10):
                angle = 2 * pi * j / 10
                leaf(x, 566, angle, 115 if j % 5 else 120, 30, blue if j % 2 else mid)
                leaf(x, 566, angle + pi / 10, 65, 15, dark)
            oval((x - 26, 540, x + 26, 592), iv, blue, 7)
            oval((x - 10, 556, x + 10, 576), blue)
    elif k == "V15":
        ink = "#525D43"
        pale = "#D6D4A7"
        rect((0, 0, n, n), "#EAE4BB")
        for q in [30, 37, 51, 67, 87]:
            rect((q, q, n - q, n - q), outline=ink, width=8 if q == 51 else 3)
        for x in [130, 894]:
            for y in range(95, 926, 16):
                oval((x - 29, y - 8, x + 29, y + 7), outline=ink, width=2)
        for x, y, r in [(510, 512, 200), (512, 205, 84), (512, 829, 89)]:
            for j in range(32):
                t = j * pi / 16
                oval(
                    (
                        x + 0.49 * r * cos(t) - r * 0.53,
                        y + 0.24 * r * sin(t) - r * 0.27,
                        x + 0.49 * r * cos(t) + r * 0.53,
                        y + 0.24 * r * sin(t) + r * 0.27,
                    ),
                    outline=ink,
                    width=3,
                )
            oval((x - r * 0.54, y - r * 0.3, x + r * 0.54, y + r * 0.3), ink)
            poly([(x - r * 0.37, y), (x, y - r * 0.23), (x + r * 0.37, y), (x, y + r * 0.23)], pale)
        for x in [250, 774]:
            for y in [140, 884]:
                if style == "print":
                    d.text((x, y), "100", ink, font(76, True), anchor="mm")
                else:
                    oval((x - 52, y - 30, x + 52, y + 30), ink, pale, 6)
        for i in range(34):
            x = 245 + i * 16
            h = R.randint(4, 27)
            for y in (312, 710):
                rect((x, y, x + 10, y + h), ink)
    elif k == "M01":
        rect((0, 0, n, n), "#96999C")
        for j in range(70):
            x = R.randrange(n)
            y = R.randrange(n)
            r = R.randrange(10, 167)
            col = R.choice(["#947159", "#89644A", "#A77857", "#8F8980", "#797C80", "#A6AAAE"])
            poly(
                [
                    (x + cos(t * 0.4) * r * R.uniform(0.5, 1.1), y + sin(t * 0.4) * r * R.uniform(0.5, 1.1))
                    for t in range(16)
                ],
                col,
            )
    elif k == "M07":
        rect((0, 0, n, n), "#28643E")
        for i in range(30):
            x = 120 + i * 26
            y = 925
            X = 512 + (x - 512) * 0.46
            Y = 560
            line([(x, 990), (x, 810), (X, 810 - abs(x - X)), (X, Y)], "#A3B771", 6)
        for i in range(21):
            for side in [1, -1]:
                x = 512 + side * (80 + 14 * i)
                y = 80 + (i % 12) * 34
                line([(x, 442), (x, y + 68), (x + side * 65, y), (512 + 470 * side, y)], "#81AB66", 5)
        for i in range(85):
            x = R.randrange(32, 990)
            y = R.randrange(32, 950)
            oval((x - 6, y - 6, x + 6, y + 6), "#D9C184")
    elif k == "M17":
        rect((0, 0, n, n), "#283441")
        poly([(0, 215), (855, 215), (1024, 580), (675, 649), (168, 857), (0, 861)], "#C1BDA8")
        rect((88, 67, 324, 141), "#E4AF43")
        for i in range(5):
            rect((104, 302 + i * 60, 764 - 40 * i, 326 + i * 60), "#454D53")
        rect((526, 866, 928, 889), "#DDAD45")
        rect((526, 907, 928, 917), "#DDAD45")
        poly([(51, 752), (356, 643), (302, 734), (51, 800)], "#B69241")
    else:
        gradient((191, 194, 191), (116, 120, 127))
        for j in range(9):
            x = R.randrange(-650, 990)
            poly([(x, 1024), (x + 516, 0), (x + 596, 0), (x + 80, 1024)], "#B3BEC8")
    # Main print on the left, 64 material tiles on the right.
    img = Image.new("RGB", (n, n), "#454545")
    img.paste(a.resize((768, n), Image.Resampling.LANCZOS))
    px = np.array(img).astype(float)
    rng = np.random.default_rng(412)
    px[:, :768] += rng.normal(0, 2.3 if k != "M01" else 6, (n, 768, 1))
    from loot_colors import COLORS

    v, u = np.mgrid[0:64, 0:64] / 63
    for j, col in enumerate(COLORS):
        base = np.array(list(bytes.fromhex(col)))
        x, y = 768 + (j % 4) * 64, j // 4 * 64
        vignet = 1.0 - 0.14 * (2 * u - 1) ** 4 - 0.08 * (2 * v - 1) ** 6 + 0.08 * (0.5 - v)
        grain = rng.normal(0, 0.013, (64, 64))
        if k in ("M14", "M18"):
            grain += 0.038 * np.cos(2.1 * u * 63) * np.cos(2.1 * v * 63)
        if k in ("M15", "V01", "M13", "V12"):
            grain += 0.033 * np.sin(18 * u + np.sin(v * 8))
        px[y : y + 64, x : x + 64] = base * (vignet + grain)[:, :, None]
    Image.fromarray(px.clip(0, 255).astype("uint8")).save(path)
