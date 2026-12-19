"""Vol.02. Local x = picture right, y = away from torso, z = height above base.
Dimensions in hundredths of the body height, excluding harness and hardware.
"""

from functools import partial
import shape, harness
from shape import (
    V,
    X,
    Y,
    Z,
    CLOTH,
    WEB,
    TRIM,
    CLIP,
    PATCH,
    ACCENT,
    UNDER,
    BLACK,
    EDGING,
    FADE,
    LATCH,
    GROOVE,
    LIGHT,
    HOSE,
    RUBBER,
    ZIP,
    LOOP,
    box,
    disc,
    loft,
    pouch,
    strap,
    tape,
    cord,
    sweep,
    join_rings,
    roundxy,
    arch,
    frontclip,
    cos,
    sin,
    pi,
)

# Name, label in L, camera yaw, elevation, height in studs, crown Z, width, depth,
# relaxed shoulder reach in x and toward chest, crown relative to body.
SPECS = [
    ("Gecko", 10, -24, 7, 1.59, 3.94, 49, 30, 32, 32, 108),
    ("Jackal", 15, -26, 7, 1.66, 3.97, 57, 36, 39, 39, 108),
    ("Hornet", 18, -24, 7, 1.75, 4.00, 54, 37, 34, 34, 107),
    ("Lynx", 22, -27, 7, 1.78, 4.01, 57, 40, 37, 34, 107),
    ("Spectre", 25, -24, 7, 1.81, 4.02, 52, 35, 36, 33, 108),
    ("Coyote", 30, -27, 8, 1.92, 4.06, 55, 44, 34, 29, 103),
    ("Viper", 32, -26, 8, 1.91, 4.05, 56, 39, 39, 34, 104),
    ("Chameleon", 38, -26, 8, 2.03, 4.20, 48, 40, 35, 29, 94),
    ("Ibex", 42, -24, 8, 2.08, 4.27, 49, 40, 34, 29, 87),
    ("Wolverine", 45, -24, 7, 2.01, 4.09, 53, 40, 35, 31, 106),
    ("Rhino", 55, -25, 7, 2.07, 4.13, 54, 41, 35, 32, 106),
    ("Condor", 60, -24, 8, 2.26, 4.38, 45, 36, 32, 25, 86),
    ("Atlas", 70, -27, 8, 1.97, 4.06, 57, 44, 38, 34, 104),
    ("Titan", 85, -23, 8, 2.36, 4.41, 45, 37, 34, 27, 84),
    ("Leviathan", 95, -24, 8, 2.41, 4.47, 45, 39, 34, 27, 83),
]


def registry():
    return {i: (n, l, a, e, partial(build, i)) for i, (n, l, a, e, *_) in enumerate(SPECS, 10)}


def rim(w, z, h, r, base=None):
    """Round-top front silhouette, clockwise from bottom left."""
    a = w / 2
    b = base or r
    return [
        (-a + b, z),
        (-a + 0.29 * b, z + 0.29 * b),
        (-a, z + b),
        (-a, z + h - r),
        (-a + 0.134 * r, z + h - 0.5 * r),
        (-a + 0.5 * r, z + h - 0.134 * r),
        (-a + r, z + h),
        (a - r, z + h),
        (a - 0.5 * r, z + h - 0.134 * r),
        (a - 0.134 * r, z + h - 0.5 * r),
        (a, z + h - r),
        (a, z + b),
        (a - 0.29 * b, z + 0.29 * b),
        (a - b, z),
    ]


def panel(name, y, d, poly, mat=CLOTH, bevel=1, sm=48, x=0):
    cx = sum(u for u, v in poly) / len(poly)
    cz = sum(v for u, v in poly) / len(poly)

    def inset(q, z):
        return [(x + u + (cx - u) * q, y + z, v + (cz - v) * q) for u, v in poly]

    rings = [inset(0, -d)]
    if bevel:
        rings.append(inset(0, -min(d * 0.55, bevel)))
    rings.append(inset(bevel * 0.018, 0))
    return join_rings(name, rings, mat, sm)


def piping(poly, y, diam=1, mat=TRIM, name="Bound edge"):
    cord(name, [(x, y, z) for x, z in poly], diam, mat, Y, 5)


def rail(w, y, z, h, r, t=1.6, mat=ZIP):
    p = rim(w, z - 2, h - z + 2, r, 2)[2:12]
    tape("Crown • track", [(x, y, v) for x, v in p], t, mat, Y, 1.06)


def tab(x, y, z, dx=-2, sz=9, mat=TRIM):
    box("Zip • carriage", (x, y, z), (2.9, 3, 3.2), CLIP, 0.55)
    cord(
        "Zip • pull",
        [(x, y + 1, z), (x + dx * 0.64, y + 2.6, z - sz * 0.46), (x + dx, y + 2.7, z - sz)],
        1.18,
        mat,
        X,
        5,
    )
    box("Zip • stop", (x + dx, y + 2.7, z - sz), (1.77, 1.63, 2.7), mat, 0.38, -dx / sz)


def tag(y, z, w, h):
    box("Loop field • border", (0, y + 0.18, z), (w, 1, h), UNDER, 0.75)
    box("Loop field • pile", (0, y + 0.74, z), (w - 1, 0.6, h - 1), PATCH, 0.5)


def web(y, z, w, num=3, step=11, h=5.7):
    for j in range(num):
        tape(
            "PALS • row %02d" % (j + 1),
            [
                (w * f, y + u, z + j * step)
                for f, u in ((-0.5, -0.68), (-0.39, 0.52), (0.39, 0.52), (0.5, -0.68))
            ],
            h,
            LOOP,
            Z,
            1.16,
        )


def buckle(s, a, y, z, w=6):
    box("Compression • socket", (s * (a + 0.75), y, z), (3.15, w * 1.63, w), CLIP)
    for i in [-1, 1]:
        box("Compression • bar", (s * (a + 2.5), y + w * 0.54 * i, z), (1.25, w * 0.23, w * 1.04), LATCH)
    box("Compression • slot", (s * (a + 2.5), y, z), (1.4, 0.56 * w, 0.82 * w), GROOVE)


def cinch(z, tilt=0, clip=True, a=None, d=None, w=6.45):
    a = a or W / 2
    d = d or D
    for s in [-1, 1]:
        pts = [
            (s * (a - 4), 1, z + tilt),
            (s * (a + 0.25), 6, z + 0.8 * tilt),
            (s * (a + 0.63), d - 7, z),
            (s * (a - 1.2), d - 3, z - 1),
            (s * (a - 7), d + 0.66, z - 1.7),
        ]
        tape("Side • compression", pts, w, WEB, Z, 1.28)
        if clip:
            buckle(s, a, d - 6.7, z + 0.13 * tilt, w)


def suspension(i, reach, gap, top, hip):
    shoulder = CLOTH if i in [13, 16, 17, 19, 21, 23, 24] else EDGING
    for s in (-1, 1):
        pouch("Back • spacer", s * W * 0.224, 0, 10, W * 0.36, 6, min(76, top - 17), 2.6, UNDER, 1)
        a = reach * s
        path = [
            (s * W * 0.26, 4, min(94, top - 9)),
            (s * W * 0.30, -gap * 0.05, top - 9),
            (a * 0.56, -gap * 0.26, top - 3.0),
            (a * 0.7, -gap * 0.45, top - 0.45),
            (a * 0.825, -gap * 0.63, top),
            (a * 0.936, -gap * 0.79, top - 1.45),
            (a * 0.99, -gap * 0.91, top - 4.8),
            (a, -gap * 0.985, top - 11),
            (a, -gap, top - 19),
            (a, -gap * 0.97, top - 43),
            (a, -gap * 0.94, top - 57),
        ]
        strap(
            "Shoulder • padded arc",
            path,
            [8, 10, 11.5, 11.5, 11.4, 11.2, 11.1, 11, 10.9, 9.9, 7],
            shoulder,
            4.15,
        )
        strap(
            "Shoulder • reinforcement",
            [
                (x, y + v, z + u)
                for (x, y, z), v, u in zip(
                    path[1:],
                    (1.1, 0.76, 0.4, 0, -0.8, -1.5, -1.9, -2, -2, -2),
                    (1.55, 1.83, 1.92, 2, 1.85, 1.32, 0.54, 0, 0, 0),
                )
            ],
            5.5,
            WEB,
            0.79,
        )
        if i == 16:
            box("Shoulder • slide", (a * 0.56, -gap * 0.26, top - 1.35), (7, 4, 1.4), CLIP)
        k = top - 57
        box("Shoulder • adjuster", (a, -gap * 0.94, k), (8, 5, 5), CLIP, 0.6)
        strap(
            "Shoulder • return",
            [
                (a, -gap * 0.94, k),
                (a * 0.975, -gap * 0.84, k - 8),
                (a * 0.91, -gap * 0.63, k - 17),
                (a * 0.78, -gap * 0.32, 16),
                (s * W * 0.37, -1, 9),
                (s * W * 0.35, 5, 8),
            ],
            4.6,
            UNDER,
            1.36,
        )
        strap(
            "Shoulder • loose end",
            [
                (a, -gap * 0.94, k),
                (a * 0.97, -gap * 0.98, k - 9),
                (a * 0.96, -gap * 1.13, 16),
                (a * 0.99, -gap * 1.18, 2),
            ],
            4,
            UNDER,
            1.1,
        )
        if hip:
            r = reach + 1
            p = [
                (s * x, y, 12)
                for x, y in (
                    (W * 0.29, 3),
                    (r - 5, 0),
                    (r, -5),
                    (r, -gap * 0.75),
                    (r - 3, -gap),
                    (r - 7, -gap - 1),
                )
            ]
            tape("Hip • padded wing", p, [10, 15, 16, 16, 13, 10], shoulder, Z, 6)
            tape(
                "Hip • belt",
                [
                    (s * (r + 2), -gap * 0.35, 12),
                    (s * (r + 3), -gap * 0.74, 12),
                    (s * r, -gap, 12),
                    (s * (r - 5), -gap - 4, 12),
                    (0, -gap - 4, 12),
                ],
                6.2,
                WEB,
                Z,
                1.6,
            )
            if i in (18, 24):
                tape(
                    "Hip • welt",
                    [
                        (s * (r + 2.9), -gap * 0.39, 15),
                        (s * (r + 3), -gap * 0.79, 15),
                        (s * r, -gap, 15),
                    ],
                    2,
                    ACCENT,
                    Z,
                    1,
                )
    if hip:
        box("Hip • buckle", (0, -gap - 4, 12), (13, 4, 8), CLIP, 1.2)
    tape(
        "Sternum • webbing",
        [(-reach, -gap - 1, top - 32), (reach, -gap - 1, top - 32)],
        4,
        UNDER,
        Z,
        1.4,
    )
    box("Sternum • latch", (reach * 0.33, -gap - 2, top - 32), (7, 2.5, 5), CLIP)


def shell(r=13, b=7, y=None, z=0, top=100, w=None, bulk=4):
    """Loft a padded bag, with inset panels at the floor and crown."""
    w = w or W
    d = y or D
    rings = []
    for h, u, v in [
        (z, 1, 1),
        (z + 0.28 * b, 0.32, 0.34),
        (z + b, 0, 0),
        (z + (top - z) * 0.4, -0.045, -0.05),
        (top - r, 0, 0),
        (top - r * 0.5, 0.134, 0.11),
        (top - r * 0.134, 0.50, 0.43),
        (top, 1, 0.84),
    ]:
        k = b if h < z + b else r
        ww = w - 2 * k * u
        dd = d - min(1.45 * k, d * 0.58) * v
        rings.append([(x, d / 2 + t, h) for x, t in roundxy(ww, dd, bulk, 3)])
    join_rings("Body • shaped shell", rings, CLOTH, 58)


def handle(z=99, w=20, y=10):
    tape("Carry • loop", arch(0, y, z - 4, z + 9, w, w * 0.41), 4.6, WEB, Y, 1.7)


def daypack(r=13, b=7, tracks=2, zipper=True):
    shell(r, b, bulk=7)
    handle()
    for j in range(tracks):
        y = D - 8 - j * 7
        rail(W + 0.75, y, b, 100.41, r, 1.95 if not j else 1.36, ZIP if not j else TRIM)
    if zipper:
        for s in [-1, 1]:
            box("Zip • bridge", (s * 4, D - 6, 100), (2.6, 6, 2.3), CLIP, 0.55)
            cord(
                "Zip • top pull",
                [
                    (s * 4, D - 6, 101),
                    (s * 4 - 1, D + 1.6, 99.5),
                    (s * 4 - 2, D + 4.3, 95),
                    (s * 4 - 2.5, D + 4.6, 90),
                ],
                1.37,
                TRIM,
                X,
                5,
            )
            box("Zip • toggle", (s * 4 - 2.5, D + 4.6, 90), (2, 1.8, 2.6), CLIP, 0.45)


def pocket(z, h, w, d, r=6, depth=None, trim=True):
    y = depth or D
    outline = rim(w, z, h, r, r * 0.82)
    panel("Pocket • bellows", y + d, d + 3, outline, CLOTH, 2.35, 54)
    if trim:
        piping(outline, y + d - 1, 1.22, TRIM)
        rail(w + 0.4, y + d * 0.52, z + r, z + h + 0.2, r, 1.6)
    return y + d


def cross_zip(y, left, right, w=41, mat=TRIM):
    p = [
        (-w / 2, y - 0.6, left),
        (-w * 0.39, y + 0.33, left + 0.14 * (right - left)),
        (w * 0.38, y + 0.33, right - 0.11 * (right - left)),
        (w / 2, y - 0.6, right),
    ]
    tape("Slash pocket • welt", p, 4.45, WEB, Z, 1.27)
    tape("Slash pocket • teeth", [(x, t + 0.75, z) for x, t, z in p], 1.8, ZIP, Z, 0.83)
    tab(w * 0.35, y + 1, right - 2, 1.1, 11, mat)


def bellows(z, h, w, d, depth, mat=CLOTH):
    for s in (-1, 1):
        x = s * (W / 2 + w * 0.22)
        rings = []
        for l, k, j in [
            (0, 0.44, 0.7),
            (0.1, 0.88, 0.92),
            (0.34, 1, 1),
            (0.74, 0.96, 0.95),
            (0.96, 0.78, 0.94),
            (1, 0.75, 0.94),
        ]:
            rings.append(
                [
                    (x + u, depth + v, z + l * h + v * 0.09 * l)
                    for u, v in roundxy(w * k, d * j, w * 0.32, 2)
                ]
            )
        join_rings("Side • gathered sleeve", rings, mat, 55)
        a = W / 2 + w * 0.59
        tape(
            "Side • elastic",
            [
                (s * (a - 5), depth - d * 0.44, z + h - 2.5),
                (s * a, depth - d * 0.28, z + h - 1.94),
                (s * a, depth + d * 0.27, z + h - 0.46),
                (s * (a - 4.4), depth + d * 0.46, z + h + 0.1),
            ],
            2.45,
            WEB,
            Z,
            1,
        )


def side_boxes(z, h, w, d, depth, levels=(), flap=False):
    for s in [-1, 1]:
        x = s * (W / 2 + w * 0.39)
        a = W / 2 + w * 0.89
        pouch("Side • utility pouch", x, depth, z, w, d, h, 4, CLOTH, 2, 1.65)
        t = depth + 2.4
        if flap:
            tape(
                "Side • flap",
                [
                    (x, depth - d * 0.36, z + h - 3),
                    (x, depth - 2, z + h + 0.35),
                    (x, depth + d * 0.24, z + h + 0.25),
                    (x, depth + d / 2, z + h - 2),
                    (x, depth + d / 2 + 0.5, z + h * 0.52),
                ],
                w * 0.91,
                EDGING,
                X,
                1.46,
            )
            box("Side • keeper", (x, depth + d / 2 + 1, z + h * 0.6), (4, 2, h * 0.32), WEB, 0.6)
        else:
            tape(
                "Side • zipper",
                [
                    (s * (a - 2), depth - d / 2, z + 4),
                    (s * (a + 0.26), depth - d * 0.29, z + 4),
                    (s * (a + 0.34), depth - d * 0.29, z + h - 4),
                    (s * (a - 1), depth - d * 0.28, z + h - 1.55),
                    (x, depth - d * 0.28, z + h),
                ],
                1.35,
                TRIM,
                Y,
                0.99,
            )
        for level in levels:
            tape(
                "Wing • band",
                [
                    (s * (a - 5), depth - d * 0.5, level),
                    (s * (a - 0.9), depth - d * 0.46, level),
                    (s * (a + 0.4), depth - d * 0.28, level),
                    (s * (a + 0.4), depth + d * 0.29, level),
                    (s * (a - 1), depth + d * 0.46, level),
                    (s * (a - 5), depth + d * 0.5, level),
                ],
                5,
                LOOP,
                Z,
                1.3,
            )


def urban(i):
    daypack(14 if i != 11 else 16, 9, 2, i != 12)
    if i == 11:
        # Front upper panel, lower cargo and offset zip toggle.
        panel("Upper face", D + 2.8, 6, rim(52, 46, 49, 13, 5), CLOTH, 2)
        rail(52, D + 1, 50, 95, 13, 1.2, TRIM)
        tag(D + 2.8, 75, 24, 14)
        y = pocket(3, 53, 53, 10, 7)
        web(y, 14, 49, 3, 11.2, 6.3)
        for z in (29, 64):
            cinch(z)
        for z in [27, 41]:
            tab(-26, D + 6, z, -1.8, 7)
    elif i in (10, 13):
        w = 46 if i == 10 else 52
        outline = rim(w, 6 if i == 10 else 9, 90 if i == 10 else 86, 13, 7)
        y = D + 2.4
        panel("Face • laser cut", y, 6, outline, CLOTH, 1.38)
        piping(outline, y - 0.35, 1.12)
        if i == 10:
            cross_zip(y, 62, 82, 41)
            panel(
                "Heel • scuff guard",
                y + 0.6,
                1.2,
                [(-11, 6), (-7, 14), (7, 14), (11, 6)],
                UNDER,
                0.45,
                0,
            )
            for s in [-1, 1]:
                tape(
                    "Flank • binding",
                    [(s * 21, D - 2, 44), (s * 24.7, D - 7, 45), (s * 24.7, 6, 45), (s * 21, 3, 44)],
                    2,
                    EDGING,
                    Z,
                    1,
                )
        else:
            tag(y, 78, 32, 14)
            cinch(26)
            cinch(66, 7)
            for s in [-1, 1]:
                piping([(s * 17, 9), (s * 22, 6), (s * 24, 4)], D - 1, 1)
                piping([(s * 22, 63), (s * 25, 68), (s * 26, 70)], D + 0.8, 1)
        n = 4 if i == 10 else 5
        for row in range(7):
            for j in range(n):
                x = (j - (n - 1) / 2) * (9.12 if n == 4 else 8.3)
                box(
                    "Laser • slot",
                    (x, y - 0.35, (18 if n == 4 else 21) + row * 6.2),
                    (6.8 if n == 4 else 6.12, 1.36, 1.04),
                    GROOVE,
                )
    else:
        y = D + 2
        outline = rim(50, 7, 87, 14, 10)
        panel("Face • elastic field", y, 7, outline, CLOTH, 1.8)
        piping(outline, y - 1)
        tag(y, 79, 23, 12)
        for s in (-1, 1):
            box("Crown • pull", (s * 2, D - 8, 100.5), (2, 5, 1.8), ACCENT, 0.45)
            for h in [19, 41, 64]:
                box("Shock cord • loop", (s * 20, y + 0.6, h), (2.3, 3.2, 6), UNDER, 0.5)
            path = [
                (0, y + 1, 66),
                (s * 17, y + 1.4, 66),
                (s * 20, y + 1.3, 64),
                (s * 20, y + 1.3, 61),
                (-s * 19, y + 2.2 + s * 0.69, 46),
                (-s * 20, y + 1.3, 42),
                (-s * 19, y + 1.3, 40),
                (s * 19, y + 2.2 + s * 0.69, 24),
                (s * 20, y + 1.5, 20),
                (s * 18, y + 1.5, 17),
                (0, y + 1, 11),
            ]
            cord("Shock cord • lace", path, 1.14, ACCENT, Y, 6)
            cord(
                "Shock cord • tail",
                [(s * 0.7, y + 1, 12), (s * 0.8, y + 1.5, 5), (s * 0.6 - 4, y + 2, -0.7)],
                1,
                ACCENT,
                Y,
                5,
            )
        for z in (66, 11):
            box("Shock cord • lock", (0, y + 1, z), (4.1, 3.5, 4), CLIP, 0.6)
        tab(0, y + 2, 65, -1, 17, ACCENT)
        bellows(6, 40, 10, 29, 17)
        cinch(56, 9)
        cinch(43, -3, False, a=W / 2 + 5, w=2.4)


def stacked(i):
    daypack(12, 7, 2, i == 14)
    w = 46 if i == 14 else 50
    for z, h in [(4, 52), (59, 27)]:
        y = pocket(z, h, w, 12 if z == 4 else 11, 6)
        if z == 4:
            web(y, 15, w - 2, 3, 11, 6.1)
            for s in [-1, 1]:
                tab(s * 4, y - 0.6, 56, -2.1, 7)
        elif i == 14:
            tag(y, 72, 28, 13)
        else:
            tag(y, 70, 44, 16)
            tape(
                "Admin • zip",
                [(-23, y - 0.37, 78), (0, y + 0.4, 78), (23, y - 0.37, 78)],
                2,
                ZIP,
                Z,
                1.24,
            )
            tab(-22, y, 78, -3, 10)
    if i == 14:
        side_boxes(8, 38, 13, 19, 19, flap=True)
        x = W / 2 + 4
        pouch("Radio • housing", x, 21, 54, 11, 12, 24, 2.5, RUBBER, 1)
        tape(
            "Radio • holster",
            [(x - 5, 28, 63), (x + 5, 27, 63), (x + 6, 25, 63), (x + 6, 15, 63), (x - 5, 15, 63)],
            12,
            UNDER,
            Z,
            1.8,
        )
        box("Radio • keeper", (x + 6.9, 20, 65), (2, 5, 13), WEB)
        for j in (0, 1):
            box("Radio • dial", (x + 2, 19 + j * 4, 79), (3, 2.4, 4), ACCENT, 0.65)
        cord("Radio • antenna", [(x - 2, 20, 76), (x - 2, 20, 132)], 2, BLACK, X, 8)
        cord("Radio • socket", [(x - 2, 20, 76), (x - 2, 20, 84)], 3.3, TRIM, X, 7)
    else:
        for z in [24, 69]:
            cinch(z)
        for z in (38, 47, 56):
            cinch(z, 0, False, w=5)


def desert():
    shell(17, 10, bulk=10)
    handle(98, 18, 10)
    tag(D, 79, 16, 8)
    bellows(3, 37, 12, 28, 19)
    cinch(51, 0, True, w=6)
    for s in (-1, 1):
        p = [
            (s * 23, 6, 90),
            (s * 27, 14, 87),
            (s * 27, 32, 82),
            (s * 25, 41, 77),
            (s * 18, 44.4, 75),
            (0, 44.5, 66),
        ]
        tape("Tri-zip • welt", p, 4.55, WEB, Z, 1.52)
        tape("Tri-zip • teeth", [(x + s * 0.43, y + 0.51, z) for x, y, z in p], 1.91, ZIP, Z, 1.09)
        tab(s * 3, 46.2, 66, s * 0.9, 13)
        piping([(s * 20, 7), (s * 20, 40), (s * 20, 75)], D + 0.1, 1.35)
    p = [(0, 44.57, 66), (0, 44.83, 35), (0, 44.51, 10), (0, 43, 4), (0, 39, 1), (0, 30, -0.24)]
    strap("Tri-zip • stem", p, 5.6, WEB, 1.4)
    strap("Tri-zip • chain", [(x, y + 0.7, z - 0.38) for x, y, z in p], 2.25, ZIP, 1.04)
    box("Tri-zip • foot", (0, 42, 0.45), (5, 6, 1.7), WEB)


def viper():
    daypack(13, 6, 2, False)
    y = D + 2
    outline = rim(51, 5, 90, 12, 6)
    panel("Face • slant", y, 6, outline, CLOTH, 1.5)
    piping(outline, y - 0.65)
    tag(y, 80, 22, 11)
    cross_zip(y, 47, 69, 48, ACCENT)
    web(y, 15, 38, 3, 10.6, 5.2)
    for s in [-1, 1]:
        tab(22 * s, y, 34, 0.7, 8, ACCENT)
    cinch(62, 4)
    side_boxes(7, 43, 14, 23, 19, [19])
    for s in [-1, 1]:
        x = (W / 2 + 12.5) * s
        for h in [29, 34]:
            box("Side • pull", (x, 20, h), (2.8, 5, 3.6), ACCENT, 0.64)


def build(i):
    global W, D
    _, _, _, _, height, crown, W, D, reach, gap, rise = SPECS[i - 10]
    k = height / 100
    hip = i in (18, 21, 22, 23, 24)
    shape.project = lambda x, y, z: (x * k, 0.61 + y * k, crown + (z - 100) * k)
    try:
        if i <= 13:
            urban(i)
        elif i in (14, 19):
            stacked(i)
        elif i == 15:
            desert()
        elif i == 16:
            viper()
        elif i == 20:
            rhino()
        elif i == 22:
            atlas()
        else:
            expedition(i)
        if not harness.WORN:
            suspension(i, reach, gap, rise, hip)
        tailor(i, k, crown - height)
    finally:
        shape.project = None
    if harness.WORN:
        harness.harness(i, min(crown, 4.037), crown - height, k * W, hip)
    for ob in shape.LOW.objects:
        finish(ob.data)


def finish(me):
    """Use explicit triangles for bent n-gons and reproject any collapsed UVs."""
    import bmesh

    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4], ngon_method="BEAUTY")
    bm.to_mesh(me)
    bm.free()
    me.update()
    me.calc_loop_triangles()
    uv = me.uv_layers.active.data
    from itertools import combinations

    for f in me.polygons:
        # FBX can select either diagonal on a slightly twisted quad.
        corners = [uv[j].uv.copy() for j in f.loop_indices]
        if all(abs((b - a).cross(c - a)) > 1e-10 for a, b, c in combinations(corners, 3)):
            continue
        # Keep all corners within the same coloured swatch.
        u, v = sum(corners, corners[0].copy() * 0) / len(corners)
        for n, j in enumerate(f.loop_indices):
            t = n * 2 * pi / len(f.loop_indices)
            uv[j].uv = (
                max(0.003, min(0.997, u)) + 0.002 * cos(t),
                max(0.002, min(0.998, v)) + 0.001 * sin(t),
            )


def facet(name, outline, y, depth, mat, edge=RUBBER, inset=0.87, bevel=1):
    """Beveled metal panels with separate edge colour, one watertight mesh."""
    cx = sum(x for x, z in outline) / len(outline)
    cz = sum(z for x, z in outline) / len(outline)

    def ring(t, d):
        return [(cx + (x - cx) * t, d, cz + (z - cz) * t) for x, z in outline]

    n = len(outline)
    join_rings(
        name,
        [ring(1, y - depth), ring(1, y - bevel), ring(inset, y)],
        [TRIM] * n + [edge] * n + [TRIM, mat],
        0,
    )


def rhino():
    daypack(14, 10, 2, False)
    outline = rim(51, 5, 90, 12, 10)
    y = D + 5
    panel("Shield • backing", y, 10, outline, GROOVE, 2, 42)
    piping(outline, y - 0.71, 1.4, TRIM)
    facet(
        "Shield • crown",
        [
            (-24, 72),
            (-22, 85),
            (-18, 91),
            (-13, 93),
            (13, 93),
            (18, 91),
            (22, 85),
            (24, 72),
            (12, 66),
            (-12, 66),
        ],
        y + 3.5,
        4.6,
        RUBBER,
        HOSE,
        0.87,
        2,
    )
    facet(
        "Shield • brow",
        [(-16, 91), (-11, 91), (-7, 85), (7, 85), (11, 91), (16, 91), (12, 82), (-12, 82)],
        y + 4.15,
        2,
        HOSE,
        HOSE,
        0.93,
        0.4,
    )
    facet(
        "Shield • nose",
        [(-11, 82), (11, 82), (14, 68), (-14, 68)],
        y + 5.1,
        2.1,
        RUBBER,
        RUBBER,
        0.91,
        1,
    )
    for s in [-1, 1]:
        disc("Brow • fastener", s * 12.9, y + 4.13, 89, 1, 1.26, CLIP, 8)
        box("Cheek • slot", (s * 19, y + 3.53, 76), (3.6, 1.22, 3.2), TRIM, 0.6, -s * 0.47)
        box("Cheek • detail", (s * 19, y + 4.04, 76), (2.2, 0.81, 1.1), CLIP, 0, -s * 0.47)
        strap(
            "Heel • tie",
            [(s * 15, D - 10, 0.4), (s * 15, D - 3, 1.1), (s * 15, D + 2, 6), (s * 15, D + 4, 10)],
            5,
            WEB,
            1.2,
        )
        frontclip(s * 15, D + 3, 5, 4.8)
    for j in range(4):
        h = 64 - j * 13.4
        b = h - 12.3
        u = 1.6 if j == 3 else 0
        facet(
            "Shield • vertebra",
            [(-11 + u, h), (11 - u, h), (15 - u, h - 5), (11 - u, b), (-11 + u, b), (-15 + u, h - 5)],
            y + 4,
            5,
            EDGING,
            RUBBER,
            0.88,
            1.5,
        )
        for s in [-1, 1]:
            facet(
                "Shield • side segment",
                [
                    (s * x, z)
                    for x, z in [
                        (12 - u, h),
                        (23 - u, h + 4),
                        (22 - u, b + 2),
                        (12 - u, b),
                        (16 - u, h - 5),
                    ]
                ],
                y + 2.5,
                3.7,
                EDGING,
                RUBBER,
                0.8,
                1.1,
            )
    for z in [28, 72]:
        cinch(z)
    for z in [36, 43, 50, 57, 64]:
        cinch(z, 0, False, w=5)


def atlas():
    shell(6, 6, bulk=5)
    handle(98, 19, 7)
    y = pocket(4, 91, 53, 5, 7)
    web(y, 42, 49, 2, 12, 6)
    # A bent open tube follows both uprights and wraps under the floor.
    # R15 needs the crossbar behind the lower back of the head.
    rail_y = 4.2 if harness.WORN else -3
    pts = [(x, rail_y, z) for x, _, z in arch(0, rail_y, -8, 119, 62, 7)]
    cord("Frame • upright", pts, 3.35, RUBBER, Y, 9)
    cord("Frame • crown grip", [(-16, rail_y, 119), (16, rail_y, 119)], 3.69, HOSE, Z, 9)
    p = [(x, y, -6) for x, _, y in arch(0, 0, rail_y, 40, 62, 7)]
    cord("Frame • skid", p, 3.16, RUBBER, Z, 9)
    cord("Frame • lower grip", [(-13, 40, -6), (13, 40, -6)], 3.66, HOSE, Z, 9)
    for s in [-1, 1]:
        for h in (6, 43, 91):
            box("Frame • stay", (s * 28, rail_y + 2.3, h), (9, 9, 5), TRIM, 1)
        for h in (19, 65):
            cord(
                "Frame • ferrule",
                [(s * 31, rail_y, h - 1.5), (s * 31, rail_y, h + 1.5)],
                3.76,
                TRIM,
                X,
                8,
            )
    for h in (30, 73):
        p = [
            (x, t, h)
            for x, t in [
                (-31, rail_y),
                (-29, 6),
                (-29, 42),
                (-26, 49),
                (-19, 50),
                (19, 50),
                (26, 49),
                (29, 42),
                (29, 6),
                (31, rail_y),
            ]
        ]
        tape("Frame • lash strap", p, 7.3, WEB, Z, 1.42)
        for s in [-1, 1]:
            for x in [12, 28]:
                yy = 50.7 if x == 12 else 27
                box(
                    "Frame • tensioner",
                    (x * s, yy, h),
                    ((10, 2.3, 8) if x == 12 else (4.6, 9, 7.8)),
                    CLIP,
                    0.75,
                )
                if x == 12:
                    for dx in [-3, 3]:
                        box("Frame • bar", (x * s + dx, yy + 1.3, h), (1.8, 1.21, 7), LATCH, 0.24)
    tape("Flap • lip", [(-26, 40, 95), (-19, 48, 95), (19, 48, 95), (26, 40, 95)], 4.4, EDGING, Y, 1.52)


def hood(i):
    w = W + 2
    d = D + 4
    # Hem sweeps upwards in the centre, lower at the outer corners.
    rings = []
    for h, u, v in [
        (69, 0, 1),
        (71, 0, 0.94),
        (83, 0.6, 0.33),
        (91, 1.9, 0.1),
        (96, 4, 0),
        (99, 8.6, 0),
        (100, 13, 0),
    ]:
        rings.append(
            [
                (x, D / 2 + y, h + v * (6.8 * (1 - (x / (w / 2)) ** 2) + 1.7 * (1 - y / (d / 2))))
                for x, y in roundxy(w - u * 2, d - u * 1.6, 7, 3)
            ]
        )
    # Additional samples along the front and both sides give the lid its scallop.
    for j, r in enumerate(rings):
        k = [1, 0.94, 0.33, 0.1, 0, 0, 0][j]
        for a in (15, 11, 7, 3):
            x, y, z = r[a]
            u, v, t = r[(a + 1) % 16]
            r.insert(a + 1, ((x + u) / 2, (y + v) / 2, (z + t) / 2 + (4.9 if a == 3 else 2.8) * k))
    join_rings("Lid • draped hood", rings, CLOTH, 60)
    piping([(x, z) for x, _, z in rings[0][3:7]], D + 2, 1.29)
    for s in (-1, 1):
        cord(
            "Lid • hem",
            [
                (s * (w / 2 - 7), D + 2, 72.5),
                (s * (w / 2 - 2), D, 70.5),
                (s * w / 2, D - 5, 70),
                (s * w / 2, D * 0.5, 73.5),
                (s * w / 2, 6, 72),
            ],
            1.08,
            TRIM,
            (1, s, 0),
            5,
        )
        strap(
            "Lid • side seam",
            [
                (s * w * 0.497, 2, 80),
                (s * w * 0.49, D * 0.46, 84),
                (s * (w * 0.5 - 2), D - 3, 81),
                (s * (w * 0.5 - 5), D + 1, 81),
            ],
            1.1,
            EDGING,
            0.88,
        )
    tape(
        "Lid • binding",
        [
            (-w * 0.42, D + 0.7, 86),
            (-w * 0.34, D + 1.61, 87),
            (w * 0.34, D + 1.61, 87),
            (w * 0.42, D + 0.7, 86),
        ],
        1,
        EDGING,
        Z,
        1.07,
    )
    if i != 17:
        tag(D + 1.42, 83, 14 if i == 18 else 16, 6.5)
    if i in (18, 24):
        for s in (-1, 1):
            for y, z in (((D - 5, 96), (7, 99)) if i == 24 else ((D - 8, 98),)):
                box(
                    "Lid • lash point",
                    (s * (17 if i == 18 else 13), y - 0.45, z - 0.4),
                    (6, 6.9, 2.2),
                    ACCENT,
                    0.6,
                    -0.18 * s,
                )


def hanging(y, z, x=0, h=18, mat=WEB):
    strap(
        "Lid • tail",
        [(x, y - 2, z + 4), (x, y + 1, z), (x, y + 1.67, z - 5), (x + 0.68, y + 2.3, z - h)],
        3.5,
        mat,
        1.02,
    )
    frontclip(x, y + 1, z, 4.3)


def loop(x, y, z, s, mat):
    cord(
        "Base • loop",
        [
            (x + s, y - 2, z + 1),
            (x + s * 3, y + 2, z - 4),
            (x + s * 5, y + 4, z - 11),
            (x + s * 4, y + 4, z - 13),
            (x + s * 2, y + 4, z - 13),
            (x + s * 0.4, y + 3, z - 10),
            (x - s, y - 2, z + 1),
        ],
        1.46,
        mat,
        Y,
        6,
    )


def basebag(i):
    y = D + 9
    w = W + 3
    pouch("Base • rounded compartment", 0, D * 0.5 + 4, 0, w, D + 10, 29, 9, CLOTH, 3, 2.9)
    rail(w + 0.65, D + 1, 5, 29.2, 11, 1.54, TRIM)
    for s in (-1, 1):
        x = 14 * s
        strap(
            "Base • tension strap",
            [
                (x, D - 10, 28),
                (x, y - 5, 28.5),
                (x, y - 0.68, 24),
                (x, y + 0.64, 18),
                (x, y + 0.6, 7),
                (x, y - 2.41, 2),
                (x, y - 8, -0.23),
                (x, D - 13, -0.25),
            ],
            4.45,
            WEB,
            1.2,
        )
        frontclip(x, y + 0.66, 19, 4.69)
    if i == 24:
        box("Base • red welt", (0, y - 0.26, 23), (20, 1.66, 1.72), ACCENT, 0.6)


def leviathan():
    y = D + 7
    panel("Shield • carrier", y, 10, rim(37, 29, 43, 12, 6), GROOVE, 1.83)
    facet(
        "Shield • shoulder",
        [(-17, 60), (-13, 70), (-8, 72), (8, 72), (13, 70), (17, 60), (8, 54), (-8, 54)],
        y + 3,
        4.3,
        RUBBER,
        HOSE,
        0.85,
        1.7,
    )
    facet(
        "Shield • silver gorget",
        [(-13, 69), (-9, 71), (-6, 66), (6, 66), (9, 71), (13, 69), (8, 56), (-8, 56)],
        y + 4.8,
        3.3,
        HOSE,
        RUBBER,
        0.9,
        1,
    )
    facet(
        "Shield • chest", [(-8, 54), (8, 54), (6, 30), (-6, 30)], y + 4.1, 5.5, EDGING, RUBBER, 0.92, 1.2
    )
    for s in (-1, 1):
        facet(
            "Shield • flank",
            [(s * x, z) for x, z in [(8, 54), (18, 60), (17, 51), (12, 32), (6, 30)]],
            y + 2.6,
            4,
            RUBBER,
            EDGING,
            0.78,
            1.75,
        )
        for j in range(3):
            a = 13.9 - j
            z = 49 - j * 5.65
            facet(
                "Shield • vent",
                [(s * x, t) for x, t in [(a, z), (a + 4, z + 3), (a + 3, z - 2), (a - 0.6, z - 5)]],
                y + 2.82,
                4.2,
                ACCENT,
                TRIM,
                0.76,
                0.43,
            )
    strap("Shield • top tab", [(0, D, 78), (0, y + 1, 73), (0, y + 4, 69)], 6, WEB, 1.64)
    frontclip(0, y + 3.6, 70, 4.3)


def expedition(i):
    large = i >= 21
    shell(10, 10, z=4 if large else 0, top=92, bulk=8)
    hood(i)
    if i == 17:
        bellows(4, 36, 11, 26, 17)
        cinch(57, 7)
        # Stretch mesh with a lowered centre and a curved hem.
        y = D + 5
        p = [(-18, 18), (-20, 54), (0, 52), (20, 54), (18, 18), (11, 15), (0, 14), (-11, 15)]
        panel("Stretch • mesh", y, 7, p, PATCH, 1.3)
        piping(p[1:4], y - 0.34, 2.2, WEB)
        piping(p[4:] + p[:1], y - 0.3, 1.85, WEB)
        for s in [-1, 1]:
            loop(s * 17, D + 2, 14, s, FADE)
            piping([(s * 18, 55), (s * 7, 62), (0, 69)], D + 0.32, 1, TRIM)
        hanging(D + 2.6, 73, 0, 21)
    elif i == 18:
        cinch(26)
        cinch(55, 3)
        y = D + 5
        poly = [(-18, 16), (-18, 59), (0, 70), (18, 59), (18, 16), (13, 12), (-13, 12)]
        panel("Front • storm pocket", y, 7, poly, CLOTH, 1.48)
        piping(poly, y - 1, 1.06, TRIM)
        hanging(D + 3, 73, 0, 13)
        for s in [-1, 1]:
            strap(
                "Front • slant zipper",
                [(s * 13, y + 0.3, 20), (s * 15, y + 0.32, 41), (s * 17, y + 0.25, 60)],
                2.13,
                ZIP,
                0.94,
            )
            tab(16 * s, y + 0.5, 57, -s * 1.4, 11, ACCENT)
            loop(s * 16, y, 15, s, ACCENT)
        box("Front • reinforcement", (0, y + 0.18, 17), (5, 1, 10), WEB, 0.55)
        box("Front • keeper", (0, y + 0.65, 17), (4.2, 1.01, 2.5), FADE, 0.28)
    else:
        basebag(i)
        if i == 21:
            bellows(8, 31, 10, 28, 17)
            cinch(42)
            cinch(62, 2)
            y = pocket(29, 39, 35, 6, 6, trim=False)
            hanging(D + 3.6, 74, 0, 19)
            for s in [-1, 1]:
                tape(
                    "Cargo • X strap",
                    [
                        (s * 17, y - 2, 60),
                        (s * 13, y + 0.68, 57),
                        (0, y + 1.46 + s * 0.68, 49),
                        (-s * 14, y + 0.68, 40),
                        (-s * 17, y - 2, 38),
                    ],
                    4.45,
                    WEB,
                    Z,
                    1.2,
                )
        else:
            side_boxes(30, 40, 15, 25, 18, [40, 58])
            if i == 23:
                pocket(53, 18, 35, 10, 5)
                y = pocket(30, 21, 36, 10, 5)
                web(y, 34, 33, 3, 5.8, 3.33)
            else:
                leviathan()
    for s in [-1, 1]:
        x = s * (20 if i in [17, 18] else 19.7)
        z = 31 if large else (42 if i == 18 else 12)
        d = D + 1.64
        strap(
            "Front • cinch",
            [(x, D - 1, 78), (x, d, 71), (x, d + 0.77, 64), (x, d + 0.6, z + 6), (x, d - 1, z)],
            4,
            WEB,
            1.4,
        )
        frontclip(x, d + 0.85, 66, 4.56)
        if i != 18:
            box("Front • keeper", (x, d + 1, 42), (4.65, 1.48, 2.6), UNDER, 0.37)
        else:
            strap(
                "Front • loose end",
                [(x, d, 65), (x, d + 3, 53), (x + s * 1.7, d + 6, 36)],
                3.44,
                FADE,
                1.04,
            )


def tailor(i, k, base):
    """Bend long front panels and their trim together. Never subdivide the hardware."""
    import bmesh

    for ob in shape.LOW.objects:
        m = ob.data
        xs = [v.co.x for v in m.vertices]
        if (
            not shape.VOLUME and i in (10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 23)
            and min(xs) < -k * 12
            and max(xs) > k * 12
            and not ob.name.startswith(
                (
                    "Frame • upright",
                    "Frame • skid",
                    "Frame • crown",
                    "Frame • lower",
                    "Hip",
                    "Sternum",
                    "Base",
                    "Lid",
                )
            )
        ):
            bm = bmesh.new()
            bm.from_mesh(m)
            for f in ([-0.213, 0, 0.213] if i != 23 else [0]):
                bmesh.ops.bisect_plane(
                    bm,
                    geom=list(bm.verts) + list(bm.edges) + list(bm.faces),
                    dist=0.00015,
                    plane_co=(W * f * k, 0, 0),
                    plane_no=(1, 0, 0),
                )
            if i != 23 and ob.name.startswith(("Face", "Upper", "Pocket", "Front • storm", "Stretch")):
                zs = [v.co.z for v in bm.verts]
                bmesh.ops.bisect_plane(
                    bm,
                    geom=list(bm.verts) + list(bm.edges) + list(bm.faces),
                    dist=0.00015,
                    plane_co=(0, 0, (min(zs) + max(zs)) * 0.5),
                    plane_no=(0, 0, 1),
                )
            bm.to_mesh(m)
            bm.free()
        for v in m.vertices:
            x, y, z = v.co
            u = x / (W * 0.5 * k)
            t = (y - 0.61) / k
            h = (z - base) / k
            # Preserve the historic rail shape and pose beneath the Atlas shell.
            fixed_rail = i == 22 and ob.name.startswith(("Frame • skid", "Frame • lower"))
            if (not shape.VOLUME or fixed_rail) and i not in (20, 24):
                swell = max(0, 1 - u * u) * max(0, min(1, (t - D * 0.42) / (D * 0.51)))
                amp = 3.4 if i in [15, 17, 18, 21] else (1.3 if i == 23 else 2.6)
                v.co.y += k * swell * amp * (0.84 + 0.16 * sin(pi * h / 100))
            if i not in (20, 22, 24) and t > 0:
                v.co.x *= 1 + 0.018 * cos(0.087 * h) - 0.022 * h / 100
            v.co.x *= {
                10: 0.995,
                11: 1.02,
                12: 0.993,
                13: 1.032,
                14: 1.04,
                15: 1.02,
                16: 1.052,
                17: 1.055,
                18: 0.966,
                19: 1.078,
                20: 1.058,
                21: 1.0,
                22: 1.271,
                23: 0.985,
                24: 1.008,
            }[i]
            if i == 22 and h < 0:
                v.co.z += h * 0.37 * k
        m.update()
