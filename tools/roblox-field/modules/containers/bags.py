"""Soft sewn bags. Straps follow the same deformed sections as the side panels."""

import itertools
from math import copysign, cos, exp, pi, sin, tau

from forms import rotation
from mathutils import Vector


def signed(v, p):
    return copysign(abs(v) ** p, v)


def soft(m):
    cache = m.n == 15
    w, d, h = m.p.w, m.p.d, m.p.h
    W = w / 2
    D = d / 2
    strap = 0.44 if cache else 0.41

    def point(u, a, extra=0):
        power = 0.52 if cache else 0.72
        v = signed(cos(a), power)
        t = signed(sin(a), power)
        squeeze = exp(-(((abs(u) - strap) / 0.072) ** 2))
        end = abs(u) ** 10
        g = max(0, 1 - u * u)
        amp = 1.65 if cache else 0.82
        wrinkle = (
            amp
            * (sin(17 * u + t * 6) + 0.51 * sin(30 * u - t * 8))
            * (0.36 + 0.64 * abs(t))
            * (1 - 0.85 * squeeze)
        )
        drape = (3.4 if cache else 2.1) * sin(t * 9 + sin(u * 9) + u * 3) * (1 - squeeze) * abs(v) ** 3
        x = W * u + copysign(2.1 * (1 - t * t) * (1 - v * v) * end, u)
        y = v * (D - 5 + 5 * g - 7 * end - 2.8 * squeeze + wrinkle + drape + extra)
        z = h * 0.5 + t * (h * 0.5 - 2.5 + 2.5 * g - 7 * end - 2 * squeeze + extra)
        z += max(0, t) * wrinkle * 1.25
        z += 2 * sin(v * 6 + 4 * u) * t * t * max(0, t)
        return x, y, z

    # Rounded compressed ends with a sewn cap, plus the long centre panel.
    us = sorted(
        [i / 15 for i in range(-15, 16) if abs(abs(i / 15) - strap) > 0.035] + [-0.97, 0.97, -strap, strap]
    )
    N = 28
    rows = [[point(u, i * tau / N) for i in range(N)] for u in us]
    for s in (-1, 1):
        row = [(x + s * 2.4, y * 0.82, h / 2 + (z - h / 2) * 0.80) for x, y, z in rows[0 if s < 0 else -1]]
        if s < 0:
            rows.insert(0, row)
        else:
            rows.append(row)
    m.loft(rows, "base")
    # Cut the bottom panel as a second shell. The binding dips under each webbing loop.
    edge = pi + 0.36 if not cache else pi + 0.28
    bottom = [
        [point(u, edge + i * (3 * pi - 2 * edge) / 14, 1.2) for i in range(15)]
        + [point(u, edge + i * (3 * pi - 2 * edge) / 14, -2.5) for i in reversed(range(15))]
        for u in us
    ]
    m.loft(bottom, "edge" if not cache else "trim")
    for s in (-1, 1):
        # The kick plate wraps up the short side below the zipper end.
        cap = [
            (-D * 0.68, h * 0.32),
            (-D * 0.55, h * 0.13),
            (-D * 0.36, h * 0.08),
            (D * 0.36, h * 0.08),
            (D * 0.55, h * 0.13),
            (D * 0.68, h * 0.32),
        ]
        panel = [(y, z + (h * 0.067 if cache else h * 0.025)) for y, z in cap]
        m.loft([[(s * (W + x), y, z) for y, z in panel] for x in (-3, 2.8)], "trim" if cache else "edge")
    for a in (edge, 3 * pi - edge):
        m.path([point(u, a, 1.9) for u in us], (0, 0, 1), 1.7, 1.7, "edge", 6)
    for s in (-1, 1):
        u = strap * s
        # Stop webbing at the bottom rather than laying duplicate seam caps on top.
        band = [point(u, -pi / 2 + 0.015 + i * (tau - 0.03) / N, 2.6) for i in range(N + 1)]
        m.path(band, (1, 0, 0), 12, 3.4, "dark" if cache else "edge")
        m.path(
            [point(u, -pi / 2 + 0.03 + i * (tau - 0.06) / N, 4.25) for i in range(N + 1)],
            (1, 0, 0),
            9.6,
            1.1,
            "trim",
        )
        if not cache:
            m.path(
                [point(s * 0.976, -pi / 2 + 0.05 + (tau - 0.1) * i / N, 1.2) for i in range(N + 1)],
                (1, 0, 0),
                2.2,
                2.4,
                "edge",
                6,
            )
        if cache:
            x, y, z = point(u, pi - 0.14, 5)
            m.box((x, y - 1, z), (16, 4, 16), "black", 1)
            m.box((x, y - 3, z), (14, 3, 14), "iron", 0.65)
            m.box((x, y - 4.6, z), (10, 1.4, 10), "dark", 0.3)
            m.box((x, y - 5.7, z + 1), (9, 1.5, 8), "trim", 0.45)
            m.box((x, y - 6.2, z - 2), (14, 2, 2), "iron", 0.45)
            m.box((x - 1, y - 3, z - 12), (9, 3, 11), "trim", 0.6, rot=rotation("Y", 0.21))
        else:
            # Two straps spring away from the bag and meet over the zipper.
            pts = [point(u, (pi - 0.24 if t < 0 else 0.24), 4.2) for t in (-1, 1)]
            for t, (x, y, z) in zip((-1, 1), pts):
                m.path(
                    [
                        (x, y, z),
                        (x, y * 0.94, 69),
                        (x * 0.93, t * 29, 86),
                        (x * 0.77, t * 15, 101),
                        (x * 0.59, t * 6, 112),
                        (x * 0.42, t * 2, 115),
                    ],
                    (1, 0, 0),
                    11,
                    3.5,
                    "edge",
                    1,
                )
                m.path(
                    [
                        (x, y * 1.03, z),
                        (x, y * 0.98, 69),
                        (x * 0.93, t * 31, 86),
                        (x * 0.77, t * 17, 101),
                        (x * 0.59, t * 8, 112),
                        (x * 0.42, t * 4, 115),
                    ],
                    (1, 0, 0),
                    8.8,
                    1.5,
                    "trim",
                )
    if cache:
        m.grip(0, 0, h - 2, 43, 13, "edge", 14, 4, pad="trim")
    else:
        m.box((0, 0, 115), (36, 14, 10), "edge", 2.8)
        m.box((0, 0, 116), (31, 15, 10), "trim", 2.4)
        for s in (-1, 1):
            m.rod((s * 15, 0, 115), (s * 17, 0, 115), 7, "edge", 10)
        front = [point(u, pi - 0.24, 1.5) for u in us if abs(u) < strap]
        m.path(front, (0, 0, 1), 5, 1.8, "edge")
        m.path([(x, y - 0.9, z) for x, y, z in front], (0, 0, 1), 1.7, 1.2, "brass")
        x, y, z = front[1]
        m.box((x, y - 2, z - 5), (3.6, 2, 12), "dark", 0.5, rot=rotation("Y", -0.14))
        m.box((x, y - 3, z - 7), (1.3, 1, 4), "brass", 0.15)
    m.group("Zipper", (0, 0, h))
    track = [(-W - 3.6, 0, h * 0.58), (-W - 4, 0, h * 0.73), (-W - 1, 0, h * 0.83)]
    top = [Vector(point(u, pi / 2, 2)) for u in us if abs(u) < 0.99]
    for j, v in enumerate(top):
        if 0 < j < len(top) - 1:
            track.append(tuple((top[j - 1] + 2 * v + top[j + 1]) * 0.25))
        else:
            track.append(tuple(v))
    track += [(W + 1, 0, h * 0.83), (W + 4, 0, h * 0.73), (W + 3.6, 0, h * 0.58)]
    # Stitch the smooth track into its uneven cloth bed. The tape extends into each fold.
    m.loft(
        [[(x, -2.8, z - 5), (x, 2.8, z - 5), (x, 2.8, z), (x, -2.8, z)] for x, y, z in track[3:-3]], "edge"
    )
    m.path(track, (0, 1, 0), 6, 2.6, "dark", 1)
    m.path([(x, 0, z + 0.9) for x, y, z in track], (0, 1, 0), 2.2, 1.5, "iron")
    for a, b in itertools.pairwise(track[3:-3]):
        for f in (0.25, 0.75):
            x, y, z = Vector(a).lerp(Vector(b), f)
            m.box((x, 0, z + 1.8), (1.05, 2.8, 1), "silver")
    if cache:
        m.box((1, 0, h + 3), (10, 6, 5), "iron", 1)
        m.path(
            [(1, 0, h + 3), (1, -16, h + 5), (3, -34, h), (5, -47, h - 12), (7, -51, h - 21)],
            (1, 0, 0),
            1.8,
            2,
            "dark",
            6,
        )
        ang = rotation("Y", -0.27)
        m.box((10, -52, h - 29), (17, 3, 26), "accent", 0.8, rot=ang)
        m.rod((7.5, -53, h - 20), (7.5, -54.5, h - 20), 2, "dark", 8)
        for j in range(4):
            m.box((8 + j * 2, -53.6, h - 33 + j * 0.55), (0.7, 0.6, 8 - j % 2 * 2), "brass", rot=ang)
    else:
        m.rod((-W - 6, 0, h * 0.58), (-W - 2, 0, h * 0.58), 4, "iron", 10)
        m.box((-W - 5, 0, h * 0.50), (3, 5, 14), "brass", 0.8)
