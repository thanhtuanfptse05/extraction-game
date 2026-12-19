"""Master Edition. Run inside Blender. All design coordinates in Classic R15 studs, +Z up."""

import argparse, json, sys
from pathlib import Path
from math import cos, sin, pi
import numpy as np
import bpy, bmesh
from mathutils import Vector

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
from r15 import rig_controls, check_rig

# Keys are the approved reference IDs in increasing protection class.
MODELS = {2: "Defender", 5: "Infantry", 7: "Assault", 10: "Guardian", 13: "Breacher", 18: "Phantom", 21: "Apex"}
# Main plane, bevel, secondary fabric, border, deep rubber, hardware, class trim.
COLORS = [
    "bba680 d6c5a4 a79170 857152 60543e 76634a deae64",
    "555d3d 767d57 484f32 383d2a 24281b 313428 a89b5c",
    "a58760 c2a77f 927652 70583d 4d3f30 675339 cba775",
    "73767b 9a9da0 60636a 44484e 292e35 3b4046 9b9a8e",
    "383a3e 55565a 2e3034 212428 15171a 292b2d b47a4d",
    "3b495a 596676 313c4a 222d3a 151d28 293342 806496",
    "45464b 656569 343539 27262b 181719 292a2f 893c40",
]
TARGETS = {
    "Vest": "UpperTorso",
    "LowerGuard": "LowerTorso",
    "Pauldron_L": "LeftUpperArm",
    "Pauldron_R": "RightUpperArm",
}


def info(j):
    return (f"A{j:02}", list(MODELS).index(j) + 1, MODELS[j], "armor", "armor")


def dirname(j):
    code, t, name, kind, stem = info(j)
    return Path(kind) / f"{code}_C{t}_{name}"


def palette(t, j):
    cols = [np.array(list(bytes.fromhex(x)), float) for x in COLORS[t - 1].split()]
    if j in (2, 5, 18, 21):
        factor = {2: 1.015, 5: 1.03, 18: 1.02, 21: 0.94}[j]
        cols[:4] = [c * factor for c in cols[:4]]
    b, h, f, e, d, m, a = cols
    if j == 18:
        b = np.array([70, 71, 86])
        h = np.array([99, 99, 117])
        cols[:6] = [
            b,
            h,
            np.array([54, 54, 70]),
            np.array([40, 39, 54]),
            np.array([23, 23, 32]),
            np.array([41, 40, 53]),
        ]
    return cols + [
        (b + h) / 2,
        (b + f) / 2,
        (e + f) / 2,
        (m + h) / 2,
        h * 1.13,
        d * 0.72,
        (d + m) / 2,
        (d + a) / 2,
        (b + e) / 2,
    ]


def cut(x, z, w, h, r):
    a = w / 2
    b = h / 2
    r = min(r, 0.87 * a, 0.87 * b)
    return [
        (x + u, z + v)
        for u, v in [
            (-a + r, -b),
            (a - r, -b),
            (a, -b + r),
            (a, b - r),
            (a - r, b),
            (-a + r, b),
            (-a, b - r),
            (-a, -b + r),
        ]
    ]


def mirror(half):
    return [(-x, z) for x, z in half[::-1] if x] + half


def taper(poly, delta):
    # Constant-distance bevel in the local profile plane.
    p = np.array(poly, float)
    edges = np.roll(p, -1, 0) - p
    lengths = np.linalg.norm(edges, axis=1)
    assert min(lengths) > 1e-6
    normals = edges[:, [1, 0]] * np.array([-1.0, 1.0]) / lengths[:, None]
    normals *= np.sign((p[:, 0] * edges[:, 1] - p[:, 1] * edges[:, 0]).sum())
    avg = normals + np.roll(normals, 1, 0)
    return p + delta * avg / np.maximum(0.42, (normals * avg).sum(1))[:, None]


class Part:
    def __init__(self, name):
        self.name = name
        self.v = []
        self.f = []
        self.k = []
        self.groups = {}

    def sweep(self, label, rows, roles, caps=None):
        base = len(self.v)
        n = len(rows[0])
        for row in rows:
            assert len(row) == n
            self.v.extend(row)
        self.groups.setdefault(label, []).extend(range(base, len(self.v)))
        for j, role in enumerate(roles):
            a = base + j * n
            b = base + ((j + 1) % len(rows)) * n
            for u in range(n):
                v = (u + 1) % n
                self.f.append((a + u, a + v, b + v, b + u))
                self.k.append(role[u] if isinstance(role, (tuple, list)) else role)
        if caps is not None:
            self.f.extend([tuple(reversed(range(base, base + n))), tuple(range(len(self.v) - n, len(self.v)))])
            self.k.extend(caps)

    def plate(self, label, poly, depth, thickness, face, bevel=0.018, edge=3, lip=None, warp=None):
        # Coordinates are x, height and signed distance in the direction of view (-Y).
        b = min(bevel, thickness * 0.42)
        inside = taper(poly, b)

        def ring(points, d):
            return [(x, -(d + (warp(x, z) if warp else 0)), z) for x, z in points]

        start = depth - thickness if depth > 0 else depth + thickness
        sign = 1 if depth > 0 else -1
        if lip is None:
            lip = {0: 7, 1: 11, 2: 0, 3: 9, 4: 5, 5: 3, 6: 6, 7: 1, 8: 7, 9: 2}.get(face, face)
        self.sweep(
            label,
            [ring(inside, start), ring(poly, start + sign * b), ring(poly, depth - sign * b), ring(inside, depth)],
            [edge, edge, lip],
            (edge, face),
        )

    def pad(self, label, x, z, w, h, d, thick, c, r=0.035, b=0.014, edge=3, lip=None, tilt=0, warp=None):
        points = cut(x, z, w, h, r)
        if tilt:
            points = [
                (x + (u - x) * cos(tilt) - (v - z) * sin(tilt), z + (v - z) * cos(tilt) + (u - x) * sin(tilt))
                for u, v in points
            ]
        self.plate(label, points, d, thick, c, b, edge, lip, warp)

    def tube(self, label, points, w, h, role, side, vertical=True):
        rows = []
        for i, point in enumerate(points):
            tangent = Vector(points[min(i + 1, len(points) - 1)]) - Vector(points[max(i - 1, 0)])
            tangent.normalize()
            a = Vector((0, 0, 1) if vertical else (1, 0, 0))
            b = tangent.cross(a).normalized()
            a = b.cross(tangent).normalized()
            rows.append([tuple(Vector(point) + a * u + b * v) for u, v in cut(0, 0, w, h, min(w, h) * 0.16)])
        self.sweep(label, rows, [[side, role, role, role, role, role, side, side]] * (len(rows) - 1), (side, side))

    def rivet(self, x, z, d, r=0.026, c=10):
        self.plate(
            "Recessed fastener",
            [(x + r * cos(a * pi / 4), z + r * sin(a * pi / 4)) for a in range(8)],
            d,
            0.019,
            c,
            0.004,
            4,
            5,
        )


def collar(p, j):
    high = j in (18, 21)
    h = 0.52 if high else 0.42
    base = 3.895

    def row(rx, ry, z, dip):
        return [
            (rx * sin(a), -ry * cos(a), z - dip * max(0, cos(a)) ** 4) for a in (k * pi / 12 for k in range(24))
        ]

    rings = [
        row(0.6, 0.57, base - 0.06, 0.04),
        row(0.655, 0.643, base + 0.095, 0.035),
        row(0.667, 0.65, base + h - 0.04, 0.095),
        row(0.638, 0.615, base + h, 0.095),
        row(0.557, 0.553, base + h - 0.002, 0.095),
        row(0.535, 0.534, base + h - 0.046, 0.095),
        row(0.53, 0.53, base - 0.06, 0.04),
    ]
    p.sweep("Standing collar", rings, [3, 2, 7, 0, 3, 4, 3])
    for s in [-1, 1]:
        p.pad(
            "Collar liner",
            s * 0.23,
            base + h / 2,
            0.431,
            h * 0.91,
            -0.55,
            0.075,
            14 if j == 21 else 3,
            0.064,
            0.015,
            4,
        )
    if high:
        p.plate(
            "Gorget",
            mirror([(0, 3.81), (0.37, 3.81), (0.53, 3.98), (0.505, 4.185), (0.415, 4.115), (0, 4.089)]),
            0.715,
            0.154,
            2,
            0.025,
            4,
            0,
        )
        p.pad("Throat inlay", 0, 4.088, 0.775, 0.041, 0.731, 0.027, 14 if j == 21 else 3, 0.012, 0.006, 4)


def sling(p, s, j):
    hard = j in (18, 21)
    w = 0.337 if j not in (2, 5) else 0.388
    path = [
        (s * x, y, z)
        for x, y, z in [
            (0.565, -0.65, 3.59),
            (0.627, -0.668, 3.81),
            (0.697, -0.598, 4.005),
            (0.722, -0.436, 4.128),
            (0.731, -0.28, 4.171),
            (0.739, 0.265, 4.171),
            (0.724, 0.458, 4.12),
            (0.697, 0.59, 4.02),
            (0.61, 0.656, 3.76),
            (0.564, 0.639, 3.60),
        ]
    ]
    p.tube("Shoulder bridge", path, w, 0.104, 3 if hard else 2, 3, False)
    p.tube("Padded strap", path[2:-2], w + 0.046, 0.161, 0, 2, False)
    p.pad("Harness anchor", s * 0.682, 3.986, w, 0.44, 0.728, 0.148, 0, 0.053, 0.024, 3, 7, -s * 0.24)
    if j != 2:
        p.pad(
            "Keeper",
            s * 0.617,
            3.842,
            w + 0.022,
            0.136,
            0.783,
            0.076,
            4 if hard or j == 13 else 2,
            0.034,
            0.014,
            3,
            9,
            -s * 0.24,
        )
        p.pad(
            "Keeper bar",
            s * 0.617,
            3.84,
            w - 0.044,
            0.069,
            0.792,
            0.026,
            10 if hard else 8,
            0.016,
            0.006,
            3,
            0,
            -s * 0.24,
        )
    if j in (13, 18, 21):
        p.pad(
            "Release",
            s * 0.586,
            3.71,
            0.222,
            0.13,
            0.791,
            0.076,
            6 if j in (13, 18) else 5,
            0.023,
            0.014,
            4,
            10,
            -s * 0.25,
        )
        if hard:
            for off in (-0.064, 0.064):
                p.pad(
                    "Buckle rail",
                    s * (0.617 + off * 0.24),
                    3.84 + off,
                    0.259,
                    0.024,
                    0.802,
                    0.033,
                    10,
                    0.005,
                    0.004,
                    4,
                    10,
                    -s * 0.24,
                )
        if j == 21:
            p.pad("Deck stripe", s * 0.697, 4.024, 0.053, 0.274, 0.74, 0.024, 14, 0.011, 0.006, 3, 6, -s * 0.24)


def torso(p, j):
    hard = j in (18, 21)
    width = 0.902 if j in (7, 10, 13) else 1.013
    bottom = 2.025
    if j == 2:
        pts = [
            (0, 2.004),
            (0.86, 2.004),
            (1.01, 2.09),
            (1.02, 2.88),
            (0.918, 3.034),
            (0.861, 3.29),
            (0.848, 3.953),
            (0.733, 4.066),
            (0.515, 4.062),
            (0.421, 3.92),
            (0.265, 3.832),
            (0, 3.795),
        ]
    else:
        neck = 3.786 if j == 7 else 3.86
        pts = [
            (0, bottom),
            (width - 0.13, bottom),
            (width, bottom + 0.082),
            (width, 2.958),
            (0.831, 3.129),
            (0.786, 3.335),
            (0.865, 3.944),
            (0.755, 4.037),
            (0.51, 4.018),
            (0.414, neck),
            (0, neck - 0.018),
        ]
    # Lined shell, front and rear
    outline = mirror(pts)
    p.plate("Carrier", outline, 0.663, 0.147, 2 if hard else 0, 0.032, 3, 8)
    back = mirror(
        [
            (0, 2.09),
            (0.91, 2.09),
            (1.01, 2.192),
            (1.01, 2.971),
            (0.857, 3.24),
            (0.832, 3.9),
            (0.68, 4.035),
            (0.47, 4.03),
            (0.385, 3.925),
            (0.222, 3.892),
            (0, 3.87),
        ]
    )
    p.plate("Rear carrier", back, -0.659, 0.14, 2, 0.036, 3, 0)
    p.plate(
        "Back pad",
        mirror([(0, 2.28), (0.677, 2.28), (0.802, 2.4), (0.802, 3.447), (0.552, 3.817), (0, 3.817)]),
        -0.727,
        0.084,
        0,
        0.026,
        3,
        7,
    )
    p.pad("Rear ID", 0, 3.53, 0.528, 0.212, -0.757, 0.041, 4, 0.039, 0.009, 3, 9)
    for x, w in [(-0.055, 0.068), (0.046, 0.108)]:
        p.pad("Field slash", x, 3.53, w, 0.133, -0.766, 0.015, 6, 0.009, 0.003, 3, 6, 0.409)
    for z in (2.49, 2.70, 2.91):
        p.pad("Rear webbing", 0, z, 1.51, 0.131, -0.755, 0.047, 8, 0.021, 0.008, 2, 0)
        for x in (-0.53, -0.254, 0, 0.254, 0.53):
            p.pad("Bar tack", x, z, 0.017, 0.12, -0.762, 0.011, 2, 0.004, 0.002, 2)
    for s in (-1, 1):
        sling(p, s, j)
        w = 1.185 if j in (2, 5, 7, 10, 13) else 1.127
        path = [
            (s * x, y, 2.553)
            for x, y in [
                (0.776, -0.599),
                (0.967, -0.572),
                (w - 0.044, -0.45),
                (w, -0.226),
                (w, 0.29),
                (w - 0.064, 0.484),
                (0.955, 0.601),
                (0.823, 0.601),
            ]
        ]
        p.tube("Side support", path, 0.886, 0.136, 2, 3)
        if j == 2:
            for z in (2.31, 2.709):
                p.tube("Side belt", [(x + s * 0.051, y, z) for x, y, h in path], 0.277, 0.161, 8, 3)
                p.pad("Side fastening", s * 0.857, z, 0.559, 0.307, 0.711, 0.18, 8, 0.059, 0.022, 3, 0)
        else:
            for z in (2.271, 2.553, 2.835):
                p.tube(
                    "Side channel",
                    [(x + s * 0.046, y - 0.021, z) for x, y, h in path],
                    0.202,
                    0.115,
                    0 if hard else 8,
                    3,
                )
    if j in (5, 18, 21):
        collar(p, j)


def web(p, label, z, width, count, d=0.72, h=0.127, role=8):
    p.pad(label, 0, z, width, h, d, 0.049, role, 0.012, 0.006, 2, 7)
    for x in np.linspace(-width / 2, width / 2, count + 1)[1:-1]:
        p.pad("Vertical stitches", x, z, 0.019, h * 0.954, d + 0.005, 0.012, 2, 0.004, 0.003, 9, 9)


def chest(p, j):
    if j == 2:
        # Stitched reinforced neckline follows the scoop.
        for side in (-1, 1):
            p.tube(
                "Neck binding",
                [(x * side, -0.666, z) for x, z in [(0, 3.767), (0.26, 3.803), (0.41, 3.89), (0.53, 4.037)]],
                0.045,
                0.032,
                8,
                2,
                False,
            )
        p.pad("Name field", 0, 3.365, 1.38, 0.316, 0.715, 0.071, 8, 0.04, 0.021, 2, 7)
        for z in (2.309, 2.708):
            p.pad("Wrap", 0, z, 1.67, 0.27, 0.682, 0.046, 8, 0.034, 0.011, 2, 0)
        return
    if j in (5, 7, 10, 13):
        dark = j >= 13
        bot = 2.087
        p.plate(
            "Front yoke",
            mirror([(0, bot), (0.745, bot), (0.83, bot + 0.082), (0.83, 3.21), (0.547, 3.719), (0, 3.719)]),
            0.683,
            0.048,
            8,
            0.016,
            2,
            0,
        )
        if j == 10:
            # Four inset facets expose an X-shaped reinforcing rib.
            p.pad("Cross support", 0, 3.341, 1.531, 0.731, 0.735, 0.085, 2, 0.086, 0.021, 3, 7)
            for s in (-1, 1):
                p.plate(
                    "Cross wing",
                    [(s * 0.682, 3.629), (s * 0.682, 3.076), (s * 0.105, 3.352)],
                    0.754,
                    0.043,
                    0,
                    0.014,
                    3,
                    7,
                )
            for sign in (-1, 1):
                p.plate(
                    "Cross vertical",
                    [(-0.591, 3.352 + 0.303 * sign), (0.591, 3.352 + 0.303 * sign), (0, 3.352 + 0.05 * sign)],
                    0.754,
                    0.043,
                    0,
                    0.014,
                    3,
                    7,
                )
            for s in (-1, 1):
                p.pad(
                    "Cross reinforcement",
                    0,
                    3.352,
                    1.5,
                    0.064,
                    0.757 + 0.002 * s,
                    0.035,
                    8,
                    0.012,
                    0.008,
                    2,
                    7,
                    s * 0.454,
                )
            for s in (-1, 1):
                for z in (2.298, 2.722):
                    p.pad("Flank cinch", s * 0.916, z, 0.266, 0.296, 0.71, 0.139, 2, 0.038, 0.017, 3, 8)
                    p.pad("Flank clasp", s * 0.922, z, 0.09, 0.23, 0.735, 0.04, 3, 0.015, 0.011, 4, 10)
        else:
            p.pad(
                "Loop field",
                0,
                3.335,
                0.978 if j != 5 else 1.401,
                0.443,
                0.71,
                0.054,
                9 if not dark else 13,
                0.026,
                0.012,
                3,
                8,
            )
            if j != 5:
                for z in (3.225, 3.452):
                    p.pad("Hook tape", 0, z, 0.935, 0.18, 0.721, 0.021, 2 if not dark else 5, 0.011, 0.006, 9, 9)
                for s in (-1, 1):
                    p.pad("Web tab", s * 0.588, 3.176, 0.178, 0.135, 0.719, 0.055, 2, 0.012, 0.006, 3)
        n = 3 if j in (5, 10) else 4
        for z in np.linspace(2.214, 2.836 if j == 10 else 2.904 if n == 3 else 2.984, n):
            web(
                p,
                "MOLLE",
                z,
                1.48 if j != 5 else 1.602,
                6 if j != 7 else 5,
                0.712,
                0.132 if j != 10 else 0.143,
                8 if not dark else 0,
            )
        if j in (5, 7):
            p.pad(
                "Pull tab",
                0,
                1.971 if j == 7 else 2.016,
                0.158,
                0.295,
                0.759 if j == 7 else 0.701,
                0.109,
                2,
                0.014,
                0.008,
                3,
            )
        return
    # Composite cuirass with a stepped chest and floating abdominal lames.
    heavy = j == 21
    p.plate(
        "Flexible chassis",
        mirror(
            [
                (0, 2.012),
                (0.51, 2.012),
                (0.673, 2.249),
                (0.806, 3.0),
                (0.971, 3.141),
                (0.883, 3.623),
                (0.507, 3.888),
                (0, 3.852),
            ]
        ),
        0.711,
        0.079,
        3,
        0.024,
        4,
        5,
    )
    for s in (-1, 1):
        p.pad("Side splint", s * 0.819, 2.615, 0.304, 0.662, 0.702, 0.141, 2, 0.066, 0.018, 4, 0, -s * 0.123)
        if heavy:
            p.pad("Rib housing", s * 0.913, 2.57, 0.285, 0.519, 0.744, 0.164, 2, 0.065, 0.023, 4, 7, s * 0.081)
            p.pad("Rib rib", s * 0.915, 2.57, 0.133, 0.439, 0.764, 0.04, 3, 0.027, 0.012, 4, 5, s * 0.081)
        p.plate(
            "Rib frame",
            [
                (s * x, z)
                for x, z in [(0.488, 2.081), (0.605, 2.149), (0.774, 2.87), (0.641, 3.048), (0.537, 2.892)]
            ],
            0.753,
            0.082,
            14,
            0.016,
            4,
            6,
        )
    for i in range(3):
        z = 2.071 + i * (0.272 if not heavy else 0.254)
        w = (0.437 + i * 0.061) if j == 21 else 0.521 + i * 0.044
        outline = mirror(
            [
                (0, z + 0.055),
                (0.244, z + 0.055),
                (0.329, z + 0.01),
                (w - 0.055, z + 0.01),
                (w, z + 0.091),
                (w + 0.023, z + 0.326),
                (0.386, z + 0.341),
                (0.238, z + 0.389),
                (0, z + 0.389),
            ]
        )
        if i == 0:
            outline = mirror(
                [
                    (0, z - 0.038),
                    (0.402, z - 0.038),
                    (w, z + 0.06),
                    (w + 0.022, z + 0.329),
                    (0.374, z + 0.329),
                    (0.224, z + 0.39),
                    (0, z + 0.39),
                ]
            )
        d = 0.751 + 0.025 * i
        p.plate("Abdominal segment " + str(i + 1), outline, d, 0.076, 0 if i != 1 else 8, 0.026, 4, 7)
        if j == 21:
            p.plate(
                "Spine facet",
                mirror(
                    [(0, z + 0.029), (0.172, z + 0.071), (0.344, z + 0.211), (0.214, z + 0.264), (0, z + 0.219)]
                ),
                d + 0.049,
                0.068,
                7 if i != 1 else 10,
                0.018,
                4,
                1,
                lambda x, z: -0.083 * abs(x),
            )
        for s in [-1, 1]:
            p.plate(
                "Segment facet",
                [
                    (s * x, z + dz)
                    for x, dz in [
                        (0.327, 0.086),
                        (w - 0.04, 0.096),
                        (w - 0.009, 0.265),
                        (0.402, 0.284),
                        (0.26, 0.217),
                    ]
                ],
                d + 0.008,
                0.022,
                8,
                0.007,
                2,
                0,
            )
    # Dihedral chest planes slope away from the sternum.
    for s in (-1, 1):
        flank = 0.934 if not heavy else 0.984
        curve = lambda x, z: -0.115 * abs(x)
        poly = [
            (s * x, z)
            for x, z in [
                (0.0, 3.11),
                (0.25, 3.1),
                (0.641, 2.984),
                (0.831, 3.059),
                (flank, 3.241),
                (0.826, 3.602),
                (0.687, 3.753),
                (0.421, 3.825),
                (0.339, 3.744),
                (0, 3.744),
            ]
        ]
        p.plate("Pectoral plate", poly, 0.846, 0.174, 0, 0.041, 3, 7, curve)
        shape = [
            (0.021, 3.14),
            (0.241, 3.123),
            (0.602, 3.017),
            (0.765, 3.115),
            (0.636, 3.261),
            (0.418, 3.412),
            (0.21, 3.635),
            (0.022, 3.642),
        ]
        p.plate("Sternum bevel", [(s * x, z) for x, z in shape], 0.863, 0.028, 8, 0.011, 2, 7, curve)
        p.plate(
            "Armpit line",
            [(s * x, z) for x, z in [(0.704, 3.047), (0.76, 3.04), (0.961, 3.216), (0.939, 3.271)]],
            0.872,
            0.059,
            6,
            0.009,
            4,
            14,
            curve,
        )
        if j == 21:
            p.plate(
                "Oblique plackart",
                [
                    (s * x, z)
                    for x, z in [(0.165, 2.217), (0.38, 2.344), (0.516, 2.46), (0.531, 2.667), (0.331, 2.513)]
                ],
                0.792,
                0.088,
                10,
                0.014,
                4,
                7,
                lambda x, z: -0.092 * abs(x),
            )
            p.plate(
                "Scarlet inlay",
                [
                    (s * x, z)
                    for x, z in [
                        (0, 3.368),
                        (0.045, 3.368),
                        (0.06, 3.558),
                        (0.312, 3.736),
                        (0.243, 3.742),
                        (0, 3.586),
                    ]
                ],
                0.879,
                0.057,
                6,
                0.009,
                4,
                6,
                curve,
            )
    if j == 18:
        for s in (-1, 1):
            p.plate(
                "Amethyst insert",
                [(s * x, z) for x, z in [(0.581, 2.826), (0.728, 2.989), (0.897, 2.798), (0.844, 2.653)]],
                0.793,
                0.112,
                6,
                0.018,
                4,
                14,
            )
    if not heavy:
        p.plate(
            "Upper clasp",
            mirror([(0, 3.532), (0.172, 3.532), (0.321, 3.746), (0, 3.746)]),
            0.869,
            0.065,
            6,
            0.016,
            3,
            0,
        )
    else:
        p.plate(
            "Center lock",
            mirror([(0, 2.932), (0.09, 2.932), (0.171, 3.002), (0.1, 3.064), (0, 3.064)]),
            0.835,
            0.144,
            14,
            0.011,
            4,
            3,
        )


def guard(j):
    p = Part("LowerGuard")
    w = 0.592 if j != 21 else 0.551
    top = 2.113
    low = 1.233 if j in (7, 10, 13) else 1.19
    for s in (-1, 1):
        p.pad("Guard suspension", s * 0.345, 2.058, 0.167, 0.315, 0.651, 0.129, 3, 0.026, 0.011, 4, 2)
    outline = mirror(
        [(0, low), (0.231, low), (0.312, low + 0.077), (w, 1.694), (w, top - 0.08), (w - 0.068, top), (0, top)]
    )
    p.plate("Lower shield", outline, 0.685, 0.153, 2, 0.027, 4, 0)
    poly = taper(outline, 0.056)
    p.plate("Shield insert", poly, 0.701, 0.047, 8 if j <= 10 else 2, 0.016, 3, 0)
    if j in (13, 21):
        for s in (-1, 1):
            p.pad("Guard catch", s * 0.387, 1.887, 0.145, 0.229, 0.728, 0.047, 6, 0.015, 0.007, 3, 6)
    if j >= 16:
        p.plate(
            "Pelvic cover",
            mirror([(0, low + 0.045), (0.215, low + 0.045), (0.299, 1.569), (0.279, 1.838), (0, 1.906)]),
            0.735,
            0.068,
            0,
            0.028,
            3,
            7,
        )
        if j in (18, 21):
            for s in (-1, 1):
                p.plate(
                    "Thigh line",
                    [
                        (s * x, z)
                        for x, z in [(0.249, 1.248), (0.499, 1.727), (0.483, 1.92), (0.373, 1.936), (0.308, 1.634)]
                    ],
                    0.746,
                    0.058,
                    6 if j == 18 else 14,
                    0.012,
                    4,
                    6,
                )
    if j >= 19:
        for s in (-1, 1):
            p.tube(
                "Hip belt",
                [
                    (s * x, y, 2.079)
                    for x, y in [(0.415, -0.584), (0.89, -0.533), (1.044, -0.423), (1.077, 0.245), (0.91, 0.526)]
                ],
                0.197,
                0.142,
                2,
                4,
            )
            pts = [
                (0.749, 2.049),
                (1.092, 2.132),
                (1.23, 1.932),
                (1.398, 1.327),
                (1.251, 1.246),
                (0.932, 1.481),
                (0.812, 1.728),
            ]
            poly = [(s * x, z) for x, z in pts]
            p.plate("Hip shield", poly, 0.639, 0.284, 2, 0.039, 4, 0)
            p.plate("Hip plate", taper(poly, 0.058), 0.657, 0.052, 8, 0.021, 3, 7)
            p.pad("Hip latch", s * 1.127, 1.931, 0.093, 0.243, 0.677, 0.07, 14, 0.013, 0.007, 4, 6, s * 0.242)
    return p


def shoulder(j, s):
    p = Part("Pauldron_" + ("L" if s == 1 else "R"))
    hp = j in (18, 21)

    # Flared arm cuff, open on the inside and tapered away from the torso.
    def ring(z, scale):
        return [
            (
                s * (1.498 + (3.55 - z) * 0.105 + scale * 0.516 * sin(a)),
                -scale * 0.552 * cos(a),
                z + 0.267 * sin(a),
            )
            for a in (i * pi / 8 for i in range(16))
        ]

    def cuff(z, l, r, cover, edge):
        p.sweep(
            "Upper-arm band",
            [
                ring(z - l * 0.5, r - 0.087),
                ring(z - l * 0.5, r - 0.017),
                ring(z - l * 0.5 + 0.022, r),
                ring(z + l * 0.5 - 0.021, r),
                ring(z + l * 0.5, r - 0.016),
                ring(z + l * 0.5, r - 0.087),
            ],
            [4, edge, cover, 0, edge, 4],
        )

    if hp:
        cuff(3.41, 0.478, 1.023, 2, 3)
        cuff(3.226, 0.184, 1.068, 3 if j >= 19 else 8, 3)
    else:
        cuff(3.539, 0.239, 1.006, 3, 4)
    arch = []
    for x, z, ry, dx, dz in [
        (1.036, 4.027, 0.265, -0.028, 0.128),
        (1.278, 4.094, 0.453, 0.027, 0.123),
        (1.59, 3.979, 0.552, 0.064, 0.094),
        (1.786, 3.779, 0.569, 0.099, 0.054),
        (1.941, 3.479, 0.462, 0.108, 0.044),
    ]:
        arch.append(
            [
                (s * (x + dx * k), y * ry, z + dz * k)
                for y, k in [
                    (-0.89, 0),
                    (0.89, 0),
                    (1, 0.22),
                    (1, 0.78),
                    (0.88, 1),
                    (-0.88, 1),
                    (-1, 0.78),
                    (-1, 0.22),
                ]
            ]
        )
    p.sweep("Shoulder canopy", arch, [[3, 3, 2, 7, 0, 7, 2, 3]] * 4, (2, 2))
    shape = [
        (1.116, 3.923),
        (1.223, 4.126),
        (1.547, 4.012),
        (1.758, 3.847),
        (1.992, 3.488),
        (1.809, 3.387),
        (1.54, 3.41),
        (1.293, 3.59),
    ]
    if hp:
        shape = [
            (1.101, 3.765),
            (1.24, 4.1),
            (1.58, 3.994),
            (1.789, 3.774),
            (1.904, 3.507),
            (1.75, 3.439),
            (1.461, 3.476),
            (1.188, 3.625),
        ]
    for front in [1, -1]:
        poly = [(s * x, z) for x, z in shape]
        p.plate("Shoulder shell", poly, front * 0.597, 0.286, 2, 0.041, 3, 0)
        p.plate("Cap facing", taper(poly, 0.055), front * 0.639, 0.089, 0, 0.027, 2, 7)
    p.rivet(1.376 * s, 3.726, 0.653, 0.028, 5)
    if hp:
        p.rivet(1.731 * s, 3.62, 0.652, 0.021, 5)
    if j in (18, 21):
        p.plate(
            "Cap insert",
            [(x * s, z) for x, z in [(1.244, 3.996), (1.309, 4.003), (1.44, 3.718), (1.358, 3.685)]],
            0.645,
            0.038,
            6,
            0.01,
            3,
            14,
        )
    if hp:
        p.plate(
            "Lower lamella",
            [
                (s * x, z)
                for x, z in [
                    (1.295, 3.376),
                    (1.598, 3.093),
                    (1.955, 3.153),
                    (2.012, 3.353),
                    (1.812, 3.562),
                    (1.473, 3.599),
                ]
            ],
            0.614,
            0.186,
            2,
            0.025,
            4,
            0,
        )
    p.tube(
        "Shoulder joint",
        [(s * 0.782, -0.19, 4.051), (s * 0.97, -0.12, 4.067), (s * 1.124, 0, 4.062), (s * 1.32, 0, 4.10)],
        0.097,
        0.22,
        2,
        4,
    )
    if hp:
        p.pad("Cap hinge", s * 1.488, 3.872, 0.157, 0.102, 0.648, 0.045, 3, 0.025, 0.008, 4, 10, -s * 0.48)
    if j == 21:
        p.pad("Arm stripe", s * 1.787, 3.171, 0.342, 0.057, 0.637, 0.126, 14, 0.014, 0.007, 4, 6, s * 0.201)
    return p


def design(j):
    p = Part("Vest")
    torso(p, j)
    chest(p, j)
    parts = [p]
    if j in (7, 10, 13, 18, 21):
        parts.append(guard(j))
    if j in (13, 18, 21):
        parts.extend(shoulder(j, s) for s in (-1, 1))
    return parts


def make_material(folder, t, j):
    colors = palette(t, j)
    rgba = np.ones((1024, 1024, 4), np.float32)
    for k, col in enumerate(colors):
        x = 256 * (k % 4)
        y = 256 * (k // 4)
        rgba[y : y + 256, x : x + 256, :3] = np.clip(np.rint(col), 0, 255) / 255
    path = folder / "palette.png"
    tmp = bpy.data.images.new("Flat swatches", 1024, 1024, alpha=False)
    tmp.pixels.foreach_set(rgba.ravel())
    tmp.file_format = "PNG"
    tmp.filepath_raw = str(path)
    tmp.save()
    bpy.data.images.remove(tmp)
    img = bpy.data.images.load(str(path))
    img.pack()
    mat = bpy.data.materials.new("Field | C%d solid" % t)
    mat.use_nodes = True
    mat.use_backface_culling = True
    nodes = mat.node_tree.nodes
    bsdf = nodes.get("Principled BSDF")
    tex = nodes.new("ShaderNodeTexImage")
    tex.image = img
    tex.location = (-455, 275)
    nodes.active = tex
    mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.79 if t < 6 else 0.61
    bsdf.inputs["Metallic"].default_value = 0.07 if t < 6 else 0.22
    bsdf.inputs["Specular IOR Level"].default_value = 0.246
    return mat, img


def make_object(part, mat, number):
    name = part.name
    data = bpy.data.meshes.new(name + " | " + TARGETS[name])
    loc = Vector((1.5 if name == "Pauldron_L" else -1.5 if name == "Pauldron_R" else 0, 0, 3))

    # Grade the vest length without moving the R15 bind pivots.
    def grade(x, y, z):
        if name.startswith("Pauldron"):
            # Keep the inner hinge at the strap. Flare the shell down the upper arm.
            offset = abs(x)
            weight = max(0, min(1, (offset - 0.86) / 0.19))
            if offset > 0.94:
                x = np.sign(x) * (
                    offset
                    + weight
                    * (
                        0.127
                        - 0.104 * (offset - 1)
                        + 0.13 * max(0, min(1, (3.49 - z) / 0.32)) * max(0, min(1, (1.56 - offset) / 0.43))
                    )
                )
            z = 3.36 + (z - 3.36) * 1.068 - weight * (0.081 + 0.232 * max(0, offset - 1.14))
        else:
            z = 3.44 + (z - 3.44) * 1.131
            if abs(x) > 1.003 and name == "Vest" and number not in (13, 18, 21):
                x = np.sign(x) * (1.003 + (abs(x) - 1.003) * 0.723)
        return Vector((x, y, z)) - loc

    data.from_pydata([grade(*v) for v in part.v], [], part.f)
    data.update()
    obj = bpy.data.objects.new(name, data)
    bpy.context.scene.collection.objects.link(obj)
    obj.location = loc
    obj["RigType"] = "R15"
    obj["R15 body part"] = TARGETS[name]
    for key, ids in part.groups.items():
        obj.vertex_groups.new(name=key).add(ids, 1.0, "REPLACE")
    attr = data.attributes.new("FieldSlot", "INT", "FACE")
    attr.data.foreach_set("value", np.array(part.k, np.int32))
    bm = bmesh.new()
    bm.from_mesh(data)
    bmesh.ops.triangulate(bm, faces=list(bm.faces), quad_method="BEAUTY", ngon_method="BEAUTY")
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    assert not any(not e.is_contiguous or not e.is_manifold for e in bm.edges), name
    if any(f.calc_area() < 1.0e-10 for f in bm.faces):
        raise ValueError(
            f"Degenerate faces in {name}: "
            + str([tuple(v.co) for f in bm.faces if f.calc_area() < 1.0e-10 for v in f.verts][:6])
        )
    bm.to_mesh(data)
    bm.free()
    data.update()
    data.materials.append(mat)
    uv = data.uv_layers.new(name="UVMap")
    slot = np.empty(len(data.polygons), np.int32)
    data.attributes["FieldSlot"].data.foreach_get("value", slot)
    chart = np.stack([slot % 4, slot // 4], 1)[:, None] + np.array([[[0.22, 0.19], [0.80, 0.23], [0.51, 0.81]]])
    uv.data.foreach_set("uv", (chart * 0.25).astype("f").ravel())
    data.attributes.remove(data.attributes["FieldSlot"])
    data.polygons.foreach_set("use_smooth", np.zeros(len(data.polygons), bool))
    data.update()
    return obj


def portable(file):
    from io_scene_fbx import data_types, encode_bin, parse_fbx

    source, version = parse_fbx.parse(str(file))
    writers = {v: "add_" + k.lower() for k, v in vars(data_types).items() if k.isupper() and type(v) is int}

    def walk(node):
        out = encode_bin.FBXElem(node.id)
        for code, value in zip(node.props_type, node.props):
            if code == data_types.STRING and value.lower().endswith((b".png", b".blend")):
                value = Path(value.decode("utf8")).name.encode("utf8")
            getattr(out, writers[code])(value)
        out.elems.extend(walk(child) for child in node.elems)
        return out

    encode_bin.write(str(file), walk(source), version)
    assert str(file.parent).encode() not in file.read_bytes()


def build(j, root):
    code, t, title, kind, stem = info(j)
    folder = root / dirname(j)
    if folder.exists() and any(folder.iterdir()):
        raise ValueError("Use a fresh output folder: " + str(folder))
    folder.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0
    sc = bpy.context.scene
    sc.unit_settings.system = "NONE"
    sc["RigType"] = "R15"
    sc["Style"] = "Stylized Low Poly | Flat Shading | Volumetric Forms"
    sc["Field design"] = json.dumps(
        dict(version="Master 1", code=code, tier=t, title=title, kind=kind, integratedPouches=False)
    )
    mat, img = make_material(folder, t, j)
    obs = [make_object(p, mat, j) for p in design(j)]
    bpy.context.view_layer.update()
    rig = rig_controls(sc.collection, obs)
    check_rig(rig)
    sc.view_settings.view_transform = "Standard"
    sc.display.shading.light = "STUDIO"
    sc.display.shading.color_type = "TEXTURE"
    for scr in bpy.data.screens:
        for area in scr.areas:
            if area.type != "VIEW_3D":
                continue
            sp = area.spaces.active
            sp.overlay.show_overlays = False
            sp.shading.type = "SOLID"
            sp.shading.color_type = "TEXTURE"
            sp.shading.light = "STUDIO"
            sp.shading.studio_light = "paint.sl"
            sp.shading.show_cavity = True
            sp.shading.cavity_type = "BOTH"
            region = sp.region_3d
            region.view_distance = 5.7
            region.view_location = Vector((0, 0, 2.93))
            region.view_rotation = Vector((-0.28, 1, -0.14)).to_track_quat("-Z", "Y")
            region.view_perspective = "ORTHO"
    img.filepath_raw = "//palette.png"
    for pf in img.packed_files:
        pf.filepath = "//palette.png"
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = obs[0]
    bpy.ops.wm.save_as_mainfile(filepath=str(folder / (stem + ".blend")), compress=True, relative_remap=False)
    for ob in obs:
        world = ob.matrix_world.copy()
        ob.parent = None
        ob.matrix_world = world
        ob.select_set(True)
    bpy.context.view_layer.update()
    img.filepath = str(folder / "palette.png")
    from io_scene_fbx import export_fbx_bin

    export_fbx_bin._gen_vid_path = lambda *_: ("palette.png", "palette.png")
    file = folder / (stem + ".fbx")
    bpy.ops.export_scene.fbx(
        filepath=str(file),
        use_selection=True,
        object_types={"MESH"},
        use_mesh_modifiers=False,
        mesh_smooth_type="FACE",
        use_custom_props=True,
        add_leaf_bones=False,
        bake_anim=False,
        axis_forward="Z",
        axis_up="Y",
        global_scale=0.28,
        apply_unit_scale=True,
        apply_scale_options="FBX_SCALE_UNITS",
        path_mode="COPY",
        embed_textures=True,
    )
    portable(file)


def array(collection, key, k, kind="f"):
    a = np.empty(len(collection) * k, dtype=kind)
    collection.foreach_get(key, a)
    return a.reshape((-1, k))


def verify(j, root, cache=None):
    code, t, title, kind, stem = info(j)
    out = root / dirname(j)
    pal = (out / "palette.png").read_bytes()
    bpy.ops.wm.open_mainfile(filepath=str(out / (stem + ".blend")), load_ui=False, use_scripts=False)
    sc = bpy.context.scene
    check_rig(next(o for o in sc.objects if o.type == "ARMATURE"))
    assert json.loads(sc["Field design"])["code"] == code
    expected = {o.name for o in design(j)}
    ref = {}
    info_nodes = {}

    def geometry(o):
        m = o.data
        assert len(m.materials) == 1 and len(m.uv_layers) == 1
        tex = next(n.image for n in m.materials[0].node_tree.nodes if n.type == "TEX_IMAGE")
        assert tex.packed_file and bytes(tex.packed_file.data) == pal
        assert list(tex.size) == [1024, 1024]
        bm = bmesh.new()
        bm.from_mesh(m)
        assert all(e.is_manifold and e.is_contiguous for e in bm.edges)
        assert bm.calc_volume(signed=True) > 0
        bm.free()
        T = np.array(o.matrix_world)
        p = array(m.vertices, "co", 3) @ T[:3, :3].T + T[:3, 3]
        tri = array(m.loop_triangles, "vertices", 3, "i")
        L = array(m.loop_triangles, "loops", 3, "i")
        xyz = p[tri]
        norm = np.cross(xyz[:, 1] - xyz[:, 0], xyz[:, 2] - xyz[:, 0])
        size = np.linalg.norm(norm, axis=1)
        assert size.min() > 1e-10
        norm /= size[:, None]
        actual = array(m.corner_normals, "vector", 3)[L] @ T[:3, :3].T
        actual /= np.maximum(np.linalg.norm(actual, axis=2, keepdims=True), 1.0e-14)
        assert np.min((norm[:, None, :] * actual).sum(2)) > 0.9999
        uv = array(m.uv_layers.active.data, "uv", 2)[L]
        a, b, c = uv.transpose(1, 0, 2)
        assert (
            0 <= uv.min()
            and uv.max() <= 1
            and np.min(abs((b[:, 0] - a[:, 0]) * (c[:, 1] - a[:, 1]) - (b[:, 1] - a[:, 1]) * (c[:, 0] - a[:, 0])))
            > 0.001
        )
        assert o["R15 body part"] == TARGETS[o.name] and o["RigType"] == "R15"
        pivot = Vector(({"Pauldron_L": 1.5, "Pauldron_R": -1.5}.get(o.name, 0), 0, 3))
        assert (o.matrix_world.translation - pivot).length < 2e-5
        return xyz, actual, uv

    meshes = [o for o in sc.objects if o.type == "MESH"]
    assert {o.name for o in meshes} == expected
    for o in meshes:
        assert o.parent_type == "BONE" and o.parent_bone == TARGETS[o.name]
        assert not any("pouch" in g.name.lower() or "pocket" in g.name.lower() for g in o.vertex_groups)
        ref[o.name] = geometry(o)
    fbx = out / (stem + ".fbx")
    assert pal in fbx.read_bytes()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(fbx), global_scale=1 / 0.28, use_image_search=False)
    assert set(bpy.context.scene.objects.keys()) == expected
    full = []
    delta = 0.0
    for o in bpy.context.scene.objects:
        p, n, uv = geometry(o)
        xyz, _, st = ref[o.name]
        delta = max(delta, float(np.max(abs(p - xyz))))
        assert delta < 2e-5 and np.allclose(uv, st, atol=2.0e-6)
        full.append((p, n, uv))
        info_nodes[o.name] = len(p)
    tris = sum(info_nodes.values())
    assert tris <= 10000
    if cache:
        cache.mkdir(exist_ok=True, parents=True)
        p, n, uv = [np.concatenate(x).astype("f") for x in zip(*full)]
        np.savez(cache / (code + ".npz"), pos=p, uv=uv, nrm=n)
        record = dict(
            code=code,
            tier=t,
            name=title,
            path=dirname(j).as_posix(),
            stem=stem,
            nodes=info_nodes,
            bounds=[p.min((0, 1)).tolist(), p.max((0, 1)).tolist()],
            maxError=delta,
            triangles=tris,
        )
        (cache / (code + ".json")).write_text(json.dumps(record, indent=2))
    print("VERIFIED", code, title, tris, info_nodes, round(delta, 8), flush=True)


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--models", default="all")
    ap.add_argument("--cache", type=Path)
    ap.add_argument("--verify-only", action="store_true")
    args = ap.parse_args(sys.argv[sys.argv.index("--") + 1 :])
    items = list(MODELS)
    if args.models != "all":
        table = {info(j)[0]: j for j in items}
        items = [table[k.upper()] for k in args.models.split(",")]
    for j in items:
        if not args.verify_only:
            build(j, args.out.resolve())
        verify(j, args.out.resolve(), args.cache)
