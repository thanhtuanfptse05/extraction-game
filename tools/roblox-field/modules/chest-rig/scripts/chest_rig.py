"""Six standalone Field chest harnesses. R15 Classic, Z up, -Y facing the viewer."""

import argparse, json, sys
from pathlib import Path
from math import cos, sin, pi
import numpy as np
import bpy, bmesh
from mathutils import Vector

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "armor" / "scripts"))
from master import Part, cut, portable, array
from r15 import rig_controls, check_rig

NAMES = [
    "Lightweight_Basic",
    "Reconnaissance",
    "Standard_Combat",
    "Field_Operator",
    "Vanguard_Assault",
    "Elite_Heavy_Strike",
]
TARGETS = {"ChestRig": "UpperTorso", "UtilityDrop": "LowerTorso"}
# Fabric, edge light, webbing, binding, shadow, lock, class accent, highlight
COLORS = [
    "72715a a29c7e 62634e 414233 23251f 383b32 d1a769 88856c",
    "a88f72 cab598 88735c 594f42 322d25 504c45 d09e66 b29d81",
    "898257 b4ac80 6d6846 4d4a33 2d2e23 46473c b3ca65 9e9769",
    "947955 bda783 746044 534433 322b23 44433c bd4540 ae936b",
    "827c53 b9ab81 68613e 4c4931 2e3023 49463c c6ad6e 9c946d",
    "625747 928269 50483c 38312a 231f1b 403d37 d79a5f 796c57",
]


# graphite, gunmetal, silver, ivory, medic red, brass, map green, low blue
def palette(t, j):
    colors = [
        np.array(list(bytes.fromhex(v)))
        for v in (COLORS[t - 1] + " 1a1e22 363e43 818989 d9d6c3 ad3533 cba260 96ac8e 506b75").split()
    ]
    if t == 6:
        colors[9] = np.array([77, 82, 84])
    return colors


def info(j):
    return f"T{j:02}", j, NAMES[j - 1], "chest rig", "chest_rig"


def dirname(j):
    code, t, name, kind, stem = info(j)
    return Path(kind) / f"{code}_{name}"


class Harness(Part):
    def box(self, key, x, z, w, h, d, t, c, r=0, angle=0):
        pts = cut(0, 0, w, h, r) if r else [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)]
        self.sweep(
            key,
            [
                [(x + u * cos(angle) - v * sin(angle), -k, z + v * cos(angle) + u * sin(angle)) for u, v in pts]
                for k in [d - t, d]
            ],
            [c],
            (c, c),
        )

    def rod(self, key, a, b, r, c, n=7, r2=None):
        u = Vector(a)
        v = Vector(b)
        e = (v - u).normalized()
        h = e.cross(Vector((0, 1, 0)) if abs(e.y) < 0.85 else Vector((0, 0, 1))).normalized()
        k = e.cross(h)
        self.sweep(
            key,
            [
                [tuple(o + rr * (cos(i * 2 * pi / n) * h + sin(i * 2 * pi / n) * k)) for i in range(n)]
                for o, rr in [(u, r), (v, r2 or r)]
            ],
            [c],
            (c, c),
        )

    def wire(self, key, path, r, c):
        rows = []
        for i, pt in enumerate(path):
            e = (Vector(path[min(i + 1, len(path) - 1)]) - Vector(path[max(i - 1, 0)])).normalized()
            h = e.cross(Vector((0, 1, 0))).normalized()
            k = e.cross(h)
            rows.append([tuple(Vector(pt) + r * (cos(j * pi / 3) * h + sin(j * pi / 3) * k)) for j in range(6)])
        self.sweep(key, rows, [c] * (len(rows) - 1), (c, c))

    def soft(self, key, x, z, w, h, d, t, c=0, crown=0.04):
        # Rounded corners and two independent sections of curvature. The lip rolls toward the backing.
        rows = []
        for v, k in [(-1, 0.83), (-0.89, 0.99), (-0.44, 1.01), (0, 1), (0.6, 0.99), (0.90, 0.96), (1, 0.83)]:
            a = w * k / 2
            b = min(0.044, t * 0.21, w * 0.155)
            f = d - 0.048 * abs(v) ** 3
            back = d - t + 0.021 * abs(v) ** 4
            profile = [
                (-a + b, back),
                (a - b, back),
                (a, back + b),
                (a, f - b),
                (a - b, f),
                (0, f + crown * (1 - v * v)),
                (-a + b, f),
                (-a, f - b),
                (-a, back + b),
            ]
            rows.append([(x + u, -y, z + v * h / 2) for u, y in profile])
        self.sweep(key, rows, [3, 2, [3, 2, c, c, c, c, c, c, 2], c, c, 7], (3, 2))

    def flap(self, key, x, z, w, h, d, c=0):
        # Sewn flap wraps from the pouch mouth over the front.
        rows = []
        for v, scale in [(-1, 0.72), (-0.83, 0.91), (-0.178, 0.966), (0.65, 1), (0.91, 0.94), (1, 0.802)]:
            a = w * scale / 2
            front = d - abs(v) ** 3 * 0.022
            rows.append(
                [
                    (x + u, -y, z + v * h / 2)
                    for u, y in [
                        (-a, d - 0.136),
                        (a, d - 0.136),
                        (a, front - 0.036),
                        (0.807 * a, front - 0.009),
                        (0, front + 0.012 * (1 - v * v)),
                        (-0.807 * a, front - 0.009),
                        (-a, front - 0.036),
                    ]
                ]
            )
        self.sweep(key, rows, [2, [3, 2, 7, c, c, 7, 2], [3, 2, 7, c, c, 7, 2], c, 7], (3, c))
        self.box("Hem", x, z - h * 0.5 + 0.051, w * 0.724, 0.012, d + 0.004, 0.039, 2)

    def zip(self, x, z, w, d):
        self.box("Zip channel", x, z, w, 0.036, d, 0.075, 3, 0.012)
        self.box("Zip tape", x, z, w * 0.94, 0.012, d + 0.006, 0.023, 7)
        self.box("Zip slider", x + w * 0.42, z - 0.014, 0.048, 0.056, d + 0.021, 0.042, 9, 0.009)
        self.box("Zip pull", x + w * 0.42 + 0.017, z - 0.077, 0.024, 0.096, d + 0.026, 0.026, 3, 0.008, 0.19)

    def web(self, x, z, w, h, d, c=2, n=4):
        self.box("Webbing", x, z, w, h, d, 0.055, c, 0.009)
        for j in range(1, n):
            self.box("Bartack", x - w / 2 + j * w / n, z, 0.014, h * 0.91, d + 0.006, 0.014, 3)


def harness(p, t, z):
    heavy = t >= 5
    w = [1.69, 1.80, 1.88, 1.89, 1.93, 1.98][t - 1]
    top = z + 0.93
    p.pad("Carrier", 0, z + 0.46, w, 0.96, 0.683, 0.134, 2, 0.072, 0.027, 3, 7)
    p.pad("Lining", 0, z + 0.46, w - 0.06, 0.882, 0.56, 0.054, 2, 0.055, 0.015, 3, 0)
    for level in [z + 0.14, z + 0.795]:
        # Independent encircling lower and upper belts. Front ends bury into the carrier.
        path = [
            (0.71, -0.60),
            (0.937, -0.586),
            (1.058, -0.454),
            (1.072, -0.214),
            (1.072, 0.295),
            (0.99, 0.535),
            (0.773, 0.605),
        ]
        sides = [(u, v, level) for u, v in path]
        path3 = sides + [(-u, v, h) for u, v, h in reversed(sides)]
        p.tube("Waist belt", path3, 0.151 if t < 6 else 0.18, 0.065, 2, 3)
        for sign in [-1, 1]:
            p.box("Belt lock", sign * 1.067, level, 0.107, 0.186, -0.01, 0.229, 4, 0.018)
            p.box("Belt clasp", sign * 1.074, level, 0.121, 0.113, -0.066, 0.113, 5, 0.018)
            p.box("Belt keeper", sign * 1.069, level, 0.088, 0.18, 0.176, 0.073, 3, 0.014)
    if t == 6:
        p.tube(
            "Rear panel",
            [
                (-0.824, 0.588, z + 0.46),
                (-0.66, 0.606, z + 0.46),
                (0.66, 0.606, z + 0.46),
                (0.824, 0.588, z + 0.46),
            ],
            0.68,
            0.089,
            0,
            3,
        )
        for zz in [z + 0.32, z + 0.563]:
            p.box("Rear row", 0, zz, 1.38, 0.125, -0.617, 0.068, 2, 0.015)
    p.pad("Rear tag", 0, z + 0.794, 0.38, 0.146, -0.683, 0.075, 4, 0.024, 0.011, 3, 3)
    for x, b in [(-0.047, 0.061), (0.037, 0.082)]:
        p.pad("Field slash", x, z + 0.794, b, 0.097, -0.695, 0.019, 6, 0.008, 0.002, 3, 6, 0.38)
    sw = [0.186, 0.261, 0.305, 0.306, 0.348, 0.367][t - 1]
    for s in (-1, 1):
        # Padded shoulder bridge with straight grain, narrow adjustment straps and movable buckles.
        path = [
            (0.577, -0.64, top - 0.091),
            (0.577, -0.653, top + 0.134),
            (0.599, -0.624, 3.604),
            (0.632, -0.609, 3.805),
            (0.672, -0.549, 4.014),
            (0.709, -0.38, 4.185),
            (0.721, -0.169, 4.257),
            (0.705, 0.055, 4.276),
            (0.669, 0.301, 4.192),
            (0.552, 0.525, 3.983),
            (0.429, 0.603, 3.813),
        ]
        if top > 3.21:
            path.pop(1)
        pts = [(x * s, y, h) for x, y, h in path]
        p.tube("Suspender", pts, 0.125 if t <= 2 else 0.157, 0.049, 2, 3, False)
        p.tube("Shoulder cushion", pts[-9:], sw, 0.056 if t <= 2 else 0.084 if not heavy else 0.121, 0, 3, False)
        for i in [0, 1, 2] if t >= 2 else [0, 1]:
            p.pad(
                "Shoulder ladder",
                s * (0.618 + i * 0.016),
                3.72 + i * 0.112,
                sw + 0.012,
                0.074,
                [0.696, 0.681, 0.651][i] + (0.018 if heavy else 0),
                0.099,
                2,
                0.014,
                0.008,
                3,
                7,
                -s * 0.058,
            )
        if heavy:
            p.tube("Rear shoulder reinforcement", pts[-6:], sw + 0.044, 0.16, 2, 3, False)
        for i, h in enumerate([top + 0.036, (top + 3.611) / 2]):
            p.pad(
                "Harness slider",
                s * (0.574 + i * 0.012),
                h,
                0.203,
                0.119,
                0.714,
                0.094,
                5 if t != 6 else 9,
                0.02,
                0.012,
                4,
                2,
                -s * 0.046,
            )
            p.box("Slider loop", s * (0.574 + i * 0.012), h, 0.124, 0.05, 0.724, 0.024, 2)
        if t in (4, 5) and s == 1:
            p.pad("Shoulder lock", s * 0.626, 3.797, 0.215, 0.235, 0.748, 0.157, 9, 0.044, 0.014, 8, 10, -0.16)
            p.box("Release switch", 0.63, 3.81, 0.109, 0.073, 0.763, 0.046, 10, 0.015, -0.16)
        if t == 1:
            back = [
                (s * 0.399, 0.587, 3.852),
                (s * 0.46, 0.612, 3.709),
                (s * 0.654, 0.622, 3.407),
                (s * 0.91, 0.563, top - 0.12),
            ]
        else:
            back = [
                (s * 0.47, 0.605, 3.856),
                (s * 0.19, 0.624, 3.674),
                (-s * 0.253, 0.638, 3.48),
                (-s * 0.866, 0.591, top - 0.12),
            ]
        p.tube("Back diagonal", back, 0.155 if t < 5 else 0.227, 0.052 if t < 5 else 0.076, 2, 3)
    p.pad(
        "Back yoke",
        0,
        3.751 if t == 1 else 3.592,
        0.839 if t == 1 else 0.46,
        0.17 if t == 1 else 0.209,
        -0.684,
        0.12,
        0,
        0.034,
        0.01,
        3,
        2,
    )
    if t == 6:
        p.pad("Rear bib", 0, 3.576, 1.292, 0.442, -0.703, 0.132, 0, 0.088, 0.024, 3, 7)
        p.pad("Rear yoke edge", 0, 3.59, 1.19, 0.225, -0.738, 0.067, 2, 0.057, 0.014, 3, 7)
        for i in [-1, 1]:
            p.pad("Rear yoke keeper", i * 0.416, 3.59, 0.097, 0.249, -0.753, 0.073, 3, 0.015, 0.009, 4, 2)
    if t in (5, 6):
        p.pad("High bib", 0, 3.432, 1.189, 0.657, 0.67, 0.148, 0, 0.105, 0.021, 3, 7)
        p.web(0, 3.516, 0.966, 0.109, 0.699)
        p.web(0, 3.316, 0.966, 0.109, 0.699)


def mag(p, x, z, w=0.32, h=0.493, d=0.85, tilt=0):
    p.pad("Magazine", x, z, w, h, d, 0.195, 9, 0.019, 0.013, 8, 9, tilt)
    p.box("Rim glint", x - h * 0.378 * sin(tilt), z + h * 0.344, w * 0.93, 0.018, d + 0.016, 0.045, 5, 0.004, tilt)
    p.box(
        "Magazine lip", x - h * 0.40 * sin(tilt), z + h * 0.4, w + 0.021, 0.065, d + 0.011, 0.209, 8, 0.009, tilt
    )
    for s in (-1, 1):
        p.box("Magazine flute", x + s * w * 0.26, z + 0.012, 0.025, h * 0.56, d + 0.006, 0.024, 8, 0.008, tilt)


def bungee(p, x, z, w, d):
    for s in [-1, 1]:
        p.rod("Elastic", (x + s * w * 0.318, -d, z - 0.211), (x + s * 0.021, -d + 0.119, z + 0.185), 0.012, 7, 6)
    p.rod("Toggle", (x - 0.048, -d + 0.12, z + 0.176), (x + 0.048, -d + 0.12, z + 0.176), 0.025, 3)


def radio(p, x, z, height=0.64, antenna=0.55, d=1.026):
    p.soft("Radio sleeve", x, z, 0.353, height, d, 0.397, 2, 0.029)
    p.pad("Radio body", x, z + 0.28, 0.299, 0.453, d - 0.045, 0.23, 9, 0.046, 0.016, 8, 5)
    p.box("Radio fascia", x, z + 0.417, 0.216, 0.129, d - 0.034, 0.044, 8, 0.021)
    for i in range(3):
        p.box("Speaker vent", x, z + 0.378 + 0.033 * i, 0.156, 0.013, d - 0.021, 0.017, 5)
    p.box("Status", x - 0.087, z + 0.427, 0.045, 0.029, d - 0.008, 0.05, 10, 0.006)
    p.box("Radio band", x, z + 0.17, 0.362, 0.109, d + 0.038, 0.202, 0, 0.019)
    p.box("Radio strap", x + 0.02, z + 0.228, 0.088, 0.411, d + 0.049, 0.147, 2, 0.018)
    p.rod("Knob", (x - 0.075, -d + 0.159, z + 0.47), (x - 0.075, -d + 0.159, z + 0.555), 0.043, 8)
    p.rod("Aerial socket", (x + 0.076, -d + 0.164, z + 0.462), (x + 0.076, -d + 0.164, z + 0.572), 0.041, 8)
    p.rod(
        "Aerial",
        (x + 0.076, -d + 0.164, z + 0.551),
        (x + 0.094, -d + 0.178, z + 0.551 + antenna),
        0.019,
        8,
        7,
        0.014,
    )
    p.rod(
        "Aerial cap",
        (x + 0.094, -d + 0.178, z + 0.533 + antenna),
        (x + 0.094, -d + 0.178, z + 0.565 + antenna),
        0.022,
        9,
    )


def sidebag(p, s, z, w=0.32):
    x = s * 1.051
    p.soft("Side bag", x, z, w, 0.621, 0.719, 0.552, 0, 0.036)
    p.flap("Side lid", x, z + 0.126, w + 0.012, 0.342, 0.776)
    p.box("Side fastening", x, z - 0.055, 0.088, 0.212, 0.795, 0.108, 3, 0.014)
    p.box("Side snap", x, z - 0.095, 0.063, 0.063, 0.802, 0.028, 5, 0.012)


def bundle(p, x, z, red=False):
    for j in (-1, 0, 1):
        x1 = x + j * 0.046
        p.rod("Roll", (x1, -0.797, z - 0.327), (x1, -0.797, z + 0.324), 0.041, 12 if red else 8)
    for u in [-0.188, 0.144]:
        p.box("Roll cuff", x, z + u, 0.19, 0.111, 0.873, 0.209, 2 if u < 0 else 11, 0.018)
    p.rod("Roll strap", (x, -0.828, z - 0.334), (x, -0.828, z + 0.339), 0.02, 8)


def utility(p, x, z, w, h, d, t=0.307, c=0):
    p.soft("Utility bag", x, z, w, h, d, t, c, 0.044)
    p.pad("Raised seam", x, z, w * 0.925, h * 0.831, d + 0.061, 0.091, 3, 0.083, 0.013, 3, 2)
    p.pad("Padded front", x, z - 0.011, w * 0.883, h * 0.722, d + 0.082, 0.052, c, 0.07, 0.017, 2, 7)
    p.zip(x, z + h * 0.177, w * 0.776, d + 0.095)
    p.pad("Hook patch", x, z - h * 0.109, w * 0.681, h * 0.355, d + 0.102, 0.033, 2, 0.033, 0.009, 3, 7)


def closed(p, x, z, w, h, d=1.025):
    p.soft("Closed pocket", x, z, w, h, d, d - 0.639, 0, 0.034)
    p.flap("Long flap", x, z + h * 0.168, w * 0.996, h * 0.636, d + 0.074)
    p.box("Lid pull", x, z - h * 0.21, w * 0.328, h * 0.23, d + 0.062, 0.099, 2, 0.018)
    p.box("Fastener", x, z - h * 0.172, w * 0.326, 0.054, d + 0.079, 0.064, 3, 0.008)


def drop(t, z):
    p = Harness("UtilityDrop")
    x = -0.039
    h = 0.528 if t in (4, 5, 6) else 0.438
    pos = z - h / 2 - 0.041
    p.pad("Hanger", x, z - 0.023, 0.691, 0.294, 0.739, 0.163, 3, 0.047, 0.021, 4, 2)
    for s in (-1, 1):
        p.box("Hang loop", x + s * 0.298, z - 0.05, 0.096, 0.264, 0.782, 0.151, 2, 0.02)
    w = 0.934 if t == 4 else 1.177
    if t in (3, 5):
        utility(p, x, pos, w, h, 0.95, 0.346)
    else:
        p.soft("Lower bag", x, pos, w, h, 0.967, 0.362, 0, 0.033)
        p.pad("Lower face", x, pos, w * 0.92, h * 0.745, 1.01, 0.126, 2, 0.071, 0.014, 3, 0)
        p.zip(x, pos + 0.124, w * 0.77, 1.031)
        if t == 4:
            p.pad("First aid badge", 0.168, pos - 0.038, 0.245, 0.222, 1.042, 0.055, 4, 0.04, 0.012, 8, 2)
            p.box("Medic", 0.168, pos - 0.038, 0.179, 0.065, 1.069, 0.039, 12, 0.009)
            p.box("Medic", 0.168, pos - 0.038, 0.066, 0.176, 1.07, 0.042, 12, 0.009)
            p.web(-0.238, pos - 0.073, 0.373, 0.103, 1.037, n=2)
        else:
            for v in [-0.112, 0.012]:
                p.web(x, pos + v, w * 0.805, 0.095, 1.031, n=5)
    return p


def display(p, t):
    # The device is held in a separate horizontal protective cradle.
    h = 3.642 if t == 4 else 3.573
    x = -0.069
    p.pad("Device bridge", 0, h - 0.02, 1.18, 0.209, 0.727, 0.133, 3, 0.043, 0.015, 4, 2)
    p.pad("Shock frame", x, h, 0.929, 0.492, 0.838, 0.166, 8, 0.061, 0.018, 4, 9)
    p.pad("Display rim", x, h, 0.867, 0.421, 0.857, 0.048, 11 if t == 4 else 5, 0.047, 0.012, 8, 10)
    p.pad("Glass", x - 0.058, h, 0.686, 0.346, 0.876, 0.043, 14 if t == 5 else 2, 0.021, 0.007, 9, 8)
    if t == 5:
        for u, v, a in [(-0.23, 0.032, 0.63), (-0.093, 0.041, -0.46), (0.059, 0.013, 0.04)]:
            p.box("Map trail", x + u, h + v, 0.184, 0.015, 0.881, 0.011, 11, 0.004, a)
        for u, v in [(-0.303, -0.062), (0.171, 0.087), (-0.247, 0.099), (-0.141, -0.108)]:
            p.box("Map area", x + u, h + v, 0.102, 0.068, 0.879, 0.009, 7, 0.017, 0.24)
        p.box("Water", x + 0.068, h + 0.003, 0.043, 0.298, 0.88, 0.012, 15, 0.013, -0.265)
        p.box("Waypoint", x - 0.136, h + 0.071, 0.051, 0.051, 0.888, 0.02, 12, 0.008, 0.785)
        p.box("Waypoint pin", x - 0.136, h + 0.071, 0.018, 0.018, 0.891, 0.01, 11)
        p.box("Sun shade", x, h + 0.211, 0.63, 0.049, 0.891, 0.159, 3, 0.014)
        for j in range(3):
            p.box("Function key", x + 0.301, h + 0.107 - j * 0.097, 0.057, 0.051, 0.898, 0.049, 10, 0.014)
    else:
        p.box("Mount inset", x - 0.061, h, 0.572, 0.267, 0.897, 0.04, 0, 0.023)
        for s in [-1, 1]:
            p.box("Device retainer", x - 0.063, h + s * 0.156, 0.417, 0.048, 0.904, 0.064, 7, 0.012)
        p.rod("Sensor ring", (x + 0.335, -0.841, h + 0.044), (x + 0.335, -0.887, h + 0.044), 0.089, 8, 10)
        p.rod("Lens", (x + 0.335, -0.883, h + 0.044), (x + 0.335, -0.897, h + 0.044), 0.061, 10, 10)
        p.rod("Glass", (x + 0.335, -0.893, h + 0.044), (x + 0.335, -0.902, h + 0.044), 0.042, 15, 9)
        p.box("Side key", x + 0.33, h - 0.103, 0.093, 0.069, 0.886, 0.035, 11, 0.016)


def design(t):
    p = Harness("ChestRig")
    z = [2.027, 2.082, 2.26, 2.229, 2.25, 2.274][t - 1]
    harness(p, t, z)
    if t == 1:
        for i in range(4):
            p.web(0, z + 0.147 + i * 0.215, 1.586, 0.14, 0.716, n=5)
        closed(p, 0.153, z + 0.477, 0.373, 0.875, 0.94)
        closed(p, 0.625, z + 0.477, 0.365, 0.875, 0.94)
        closed(p, -0.877, z + 0.341, 0.305, 0.639, 0.896)
    if t == 2:
        bundle(p, -0.896, z + 0.431)
        for i in range(3):
            x = -0.548 + i * 0.422
            mag(p, x, z + 0.738, 0.355, 0.433, 0.896, 0.104 - 0.026 * i)
            p.soft("Open magazine pocket", x, z + 0.327, 0.41, 0.671, 0.98, 0.33)
            p.box("Web belt", x, z + 0.367, 0.419, 0.077, 1.016, 0.138, 2, 0.013)
            p.pad("Front web", x, z + 0.469, 0.266, 0.301, 1.046, 0.078, 0, 0.021, 0.01, 3, 7)
            p.box("Rim", x, z + 0.639, 0.416, 0.068, 1.008, 0.178, 3, 0.011)
        radio(p, 0.804, z + 0.356, 0.691, 0.532, 0.991)
    if t == 3:
        for i in range(3):
            x = -0.54 + i * 0.396
            mag(p, x, z + 0.74, 0.344, 0.464, 0.86, 0.101)
            bungee(p, x, z + 0.81, 0.323, 0.954)
        utility(p, -0.336, z + 0.365, 0.872, 0.639, 1.057, 0.406)
        bundle(p, -0.903, z + 0.338, True)
        p.soft("Marker sleeve", 0.373, z + 0.337, 0.445, 0.642, 0.961, 0.307, 2, 0.023)
        for s in (-1, 1):
            x = 0.371 + s * 0.091
            p.rod("Chem light", (x, -1.003, z + 0.065), (x, -1.003, z + 0.681), 0.056, 11, 8)
            p.rod("Marker", (x, -1.003, z + 0.141), (x, -1.003, z + 0.603), 0.062, 6, 8)
            p.rod("Tab", (x, -1.003, z + 0.642), (x, -1.003, z + 0.728), 0.034, 11, 7)
        for k in (0.264, 0.424):
            p.box("Elastic loop", 0.37, z + k, 0.433, 0.079, 1.079, 0.131, 2, 0.013)
        radio(p, 0.806, z + 0.347, 0.662, 0.532, 1.01)
    if t == 4:
        display(p, t)
        for i in range(3):
            x = -0.57 + i * 0.404
            mag(p, x, z + 0.731, 0.305, 0.492, 0.844, 0.105)
            bungee(p, x, z + 0.762, 0.336, 0.944)
        p.soft("Main compartment", -0.141, z + 0.345, 1.307, 0.725, 0.963, 0.31, 0, 0.032)
        for i in range(3):
            p.web(-0.113, z + 0.158 + 0.193 * i, 1.244, 0.111, 1.005, 2, 5)
        p.box("Shell hanger", -0.683, z + 0.359, 0.302, 0.653, 1.046, 0.233, 3, 0.032)
        for i in range(5):
            h = z + 0.121 + i * 0.107
            p.rod("Shell", (-0.858, -1.034, h), (-0.535, -1.034, h), 0.049, 13, 8)
            p.rod("Shell tip", (-0.896, -1.034, h), (-0.816, -1.034, h), 0.051, 12, 8, 0.047)
        p.box("Shell loops", -0.711, z + 0.345, 0.095, 0.548, 1.095, 0.099, 2, 0.014)
        for x in [0.137, 0.367]:
            p.rod("Tool roll", (x, -1.019, z + 0.091), (x, -1.019, z + 0.638), 0.096, 8, 8)
            for k in [0.13, 0.457]:
                p.rod("Ring", (x, -1.019, z + k), (x, -1.019, z + k + 0.06), 0.107, 5, 8)
            for i in range(4):
                p.box(
                    "Braided cord", x, z + 0.216 + 0.048 * i, 0.136, 0.026, 1.127, 0.05, 7, 0.009, 0.31 * (-1) ** i
                )
        radio(p, 0.762, z + 0.329, 0.634, 0.395, 0.911)
        sidebag(p, 1, z + 0.351, 0.27)
        p.rod("Canteen", (1.092, -0.389, z + 0.505), (1.092, -0.389, z + 0.732), 0.151, 3, 10, 0.144)
        p.rod("Bottle neck", (1.092, -0.389, z + 0.716), (1.092, -0.389, z + 0.787), 0.112, 8, 10)
        p.rod("Bottle cap", (1.092, -0.389, z + 0.766), (1.092, -0.389, z + 0.831), 0.138, 9, 10, 0.12)
        p.rod("Cap highlight", (1.092, -0.389, z + 0.829), (1.092, -0.389, z + 0.842), 0.103, 10, 10, 0.084)
    if t == 5:
        display(p, t)
        for i in range(2):
            x = -0.757 + i * 0.14
            ring = []
            for k in range(12):
                a = k * pi / 6
                ring.append(
                    [
                        (
                            x - (0.048 + 0.015 * cos(b)) * cos(a),
                            -0.705 + 0.015 * sin(b),
                            3.604 + (0.072 + 0.015 * cos(b)) * sin(a),
                        )
                        for b in (j * pi / 3 for j in range(6))
                    ]
                )
            p.sweep("Shears", ring, [9] * 12)
            p.rod("Shear grip", (x, -0.702, 3.544), (-0.606, -0.686, 3.299), 0.018, 9)
        for i in range(3):
            x = -0.617 + i * 0.426
            mag(p, x, z + 0.719, 0.353, 0.484, 0.891, 0.09)
        for i in range(2):
            closed(p, -0.613 + i * 0.429, z + 0.326, 0.411, 0.686)
        for i in range(2):
            x = 0.164 + 0.238 * i
            p.soft("Tool pocket", x, z + 0.251, 0.23, 0.512, 1.002, 0.353, 0, 0.028)
            p.box("Tool handle", x, z + 0.51, 0.183, 0.218, 0.973, 0.222, 9, 0.012)
            p.box("Tape", x, z + 0.269, 0.24, 0.075, 1.037, 0.091, 2, 0.014)
        radio(p, 0.793, z + 0.334, 0.651, 0.379, 1.007)
        for s in [-1, 1]:
            sidebag(p, s, z + 0.346, 0.335)
    if t == 6:
        p.pad("Admin wallet", -0.022, 3.508, 0.932, 0.455, 0.797, 0.184, 0, 0.077, 0.02, 3, 7)
        p.flap("Envelope flap", -0.026, 3.558, 0.905, 0.288, 0.848)
        for angle in [0.329, -0.329]:
            p.box("X stitch", -0.04, 3.553, 0.61, 0.019, 0.86 if angle > 0 else 0.862, 0.027, 3, 0.006, angle)
        for s in (-1, 1):
            p.box("Wallet strap", s * 0.325, 3.387, 0.088, 0.262, 0.864, 0.129, 3, 0.012)
            p.box("Wallet catch", s * 0.325, 3.34, 0.106, 0.079, 0.875, 0.05, 5, 0.01)
        p.wire(
            "PTT cord",
            [
                (0.301, -0.89, 3.619),
                (0.436, -0.878, 3.68),
                (0.521, -0.823, 3.759),
                (0.601, -0.754, 3.887),
                (0.666, -0.707, 3.962),
                (0.698, -0.636, 4.076),
                (0.731, -0.43, 4.277),
                (0.742, -0.177, 4.369),
                (0.717, 0.074, 4.388),
                (0.67, 0.343, 4.293),
                (0.588, 0.552, 4.09),
                (0.533, 0.632, 3.924),
                (0.479, 0.661, 3.743),
            ],
            0.021,
            9,
        )
        p.pad("Cord tie", 0.629, 3.938, 0.118, 0.064, 0.76, 0.193, 3, 0.012, 0.006, 4, 7, -0.063)
        p.pad("Cord clip", 0.48, 3.861, 0.133, 0.089, -0.684, 0.197, 3, 0.022, 0.011, 4, 5, 0.16)
        p.pad("PTT", 0.272, 3.552, 0.186, 0.225, 0.944, 0.123, 9, 0.039, 0.017, 8, 5)
        for i in [-1, 0, 1]:
            p.box("PTT grill", 0.27, 3.557 + i * 0.041, 0.117, 0.018, 0.95, 0.019, 10 if i == 1 else 8)
        for i in range(3):
            x = -0.554 + 0.388 * i
            mag(p, x, z + 0.681, 0.356, 0.436, 0.906, 0.06)
            bungee(p, x, z + 0.713, 0.34, 0.991)
            p.soft("Mag sleeve", x, z + 0.318, 0.369, 0.603, 0.995, 0.36, 2, 0.026)
            for k in [0.228, 0.402]:
                p.web(x, z + k, 0.371, 0.109, 1.032, 0, 2)
            p.box("Rim", x, z + 0.567, 0.375, 0.087, 1.013, 0.189, 8, 0.012)
        closed(p, -0.569, z + 0.291, 0.334, 0.561, 1.166)
        for x in [-0.264, -0.082]:
            p.box("Spare tool", x, z + 0.362, 0.147, 0.421, 1.126, 0.192, 9, 0.013)
            p.box("Elastic retainer", x, z + 0.303, 0.173, 0.256, 1.161, 0.116, 0, 0.021)
            p.box("Tab", x, z + 0.299, 0.157, 0.068, 1.172, 0.056, 3, 0.012)
        radio(p, -0.905, z + 0.355, 0.687, 0.481, 0.92)
        radio(p, 0.809, z + 0.338, 0.641, 0.656, 0.992)
        sidebag(p, 1, z + 0.298, 0.297)
        p.rod("Pen", (0.515, -0.904, z + 0.13), (0.515, -0.904, z + 0.643), 0.036, 12, 7)
        p.box("Pen clip", 0.505, z + 0.459, 0.082, 0.214, 0.945, 0.301, 8, 0.009)
        p.box("Spare strap", 0.839, z + 0.071, 0.092, 0.516, 1.069, 0.067, 4, 0.018)
        for i in range(4):
            p.box("Web tuck", 0.834, z + 0.022 + i * 0.109, 0.14, 0.061, 1.083, 0.057, 2, 0.011)
    return [p] + ([drop(t, z)] if t >= 3 else [])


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
    mat = bpy.data.materials.new("Field | T%02d" % t)
    mat.use_nodes = True
    mat.use_backface_culling = True
    nodes = mat.node_tree.nodes
    bsdf = nodes.get("Principled BSDF")
    tex = nodes.new("ShaderNodeTexImage")
    tex.image = img
    tex.location = (-455, 275)
    nodes.active = tex
    mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.82
    bsdf.inputs["Metallic"].default_value = 0.035
    bsdf.inputs["Specular IOR Level"].default_value = 0.246
    return mat, img


def make_object(part, mat):
    name = part.name
    data = bpy.data.meshes.new(name + " | " + TARGETS[name])

    loc = Vector((0, 0, 3))
    data.from_pydata([Vector(v) - loc for v in part.v], [], part.f)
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
        dict(version="Chest harness 1", code=code, tier=t, title=title, kind=kind, standalone=True)
    )
    mat, img = make_material(folder, t, j)
    obs = [make_object(p, mat) for p in design(j)]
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
            region.view_distance = 5.0
            region.view_location = Vector((0, -0.25, 3.02))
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
        pivot = Vector((0, 0, 3))
        assert (o.matrix_world.translation - pivot).length < 2e-5
        return xyz, actual, uv

    meshes = [o for o in sc.objects if o.type == "MESH"]
    assert {o.name for o in meshes} == expected
    for o in meshes:
        assert o.parent_type == "BONE" and o.parent_bone == TARGETS[o.name]
        assert o.name in TARGETS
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
    items = list(range(1, 7))
    if args.models != "all":
        table = {info(j)[0]: j for j in items}
        items = [table[k.upper()] for k in args.models.split(",")]
    for j in items:
        if not args.verify_only:
            build(j, args.out.resolve())
        verify(j, args.out.resolve(), args.cache)
