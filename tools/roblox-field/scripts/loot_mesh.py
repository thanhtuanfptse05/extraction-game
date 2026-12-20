"""Low-poly closed solids. Coordinates in local design units until the export pass."""

from math import pi, cos, sin, radians, sqrt, atan2
import math
from mathutils import Vector as V, Matrix as Mat, Euler
from contextlib import contextmanager
from loot_colors import *

tau = 2 * pi
X, Y, Z = V((1, 0, 0)), V((0, 1, 0)), V((0, 0, 1))
O = (0, 0, 0)
parts = {}
frame = Mat.Identity(4)
group = "Body"


def rotation(angles):
    return Euler(tuple(radians(i) for i in angles)).to_matrix().to_4x4()


@contextmanager
def at(pos=O, rot=O, name=None):
    global frame, group
    prev = frame, group
    frame = frame @ Mat.Translation(pos) @ (rotation(rot) if not isinstance(rot, Mat) else rot)
    if name:
        group = name
    try:
        yield
    finally:
        frame, group = prev


def mesh(v, f, cols, uv=None):
    vs, fs, cs, us = parts.setdefault(group, ([], [], [], []))
    offset = len(vs)
    vs.extend(frame @ V(p) for p in v)
    for i, face in enumerate(f):
        fs.append(tuple(j + offset for j in face))
        cs.append(cols[i] if isinstance(cols, list) else cols)
        us.append(None if uv is None else uv[i])


def rounded(w, d, r, n=3):
    if not r:
        return [(-w / 2, -d / 2), (w / 2, -d / 2), (w / 2, d / 2), (-w / 2, d / 2)]
    r = min(r, 0.499 * min(w, d))
    return [
        (x * (w / 2 - r) + r * cos((i + j / n) * pi / 2), y * (d / 2 - r) + r * sin((i + j / n) * pi / 2))
        for i, (x, y) in enumerate([(1, 1), (-1, 1), (-1, -1), (1, -1)])
        for j in range(n + 1)
    ]


def bands(layers, col, top=None, bottom=None, closed=False, pattern=False):
    n = len(layers[0])
    m = len(layers)
    v = sum(layers, [])
    f = []
    cs = []
    us = []
    for j in range(m if closed else m - 1):
        c = col[j] if isinstance(col, list) else col
        for i in range(n):
            a = j * n
            b = ((j + 1) % m) * n
            k = (i + 1) % n
            f.append((a + i, a + k, b + k, b + i))
            cs.append(c[i] if isinstance(c, list) else c)
            if pattern and c == ART:
                z0 = layers[j][i][2]
                z1 = layers[j + 1][i][2]
                us.append([(i / n, z0), ((i + 1) / n, z0), ((i + 1) / n, z1), (i / n, z1)])
            else:
                us.append(None)
    if not closed:
        for j, c, idx in [(0, bottom, range(n - 1, -1, -1)), (m - 1, top, range(n))]:
            f.append([j * n + i for i in idx])
            cs.append(c if c is not None else (col[0] if isinstance(col, list) else col))
            q = layers[j]
            x, y, _ = zip(*q)
            us.append(
                [((x[i] - min(x)) / (max(x) - min(x)), (y[i] - min(y)) / (max(y) - min(y))) for i in idx]
                if c == ART
                else None
            )
    mesh(v, f, cs, us)


def block(pos, size, c, b=0, edge=None, top=None, r=0, rot=O, n=3):
    w, d, h = size
    b = min(b, 0.46 * min(size))
    e = c if edge is None else edge
    stages = [(b, -h / 2), (0, -h / 2 + b), (0, h / 2 - b), (b, h / 2)] if b else [(0, -h / 2), (0, h / 2)]
    with at(pos, rot):
        bands(
            [
                [(x, y, z) for x, y in rounded(w - 2 * o, d - 2 * o, max(0.001, r - o) if r else 0, n)]
                for o, z in stages
            ],
            [e, c, e] if b else c,
            top if top != None else c,
            c,
        )


def flat(pts, z, h, c, top=None):
    bands([[(x, y, z + s * h / 2) for x, y in pts] for s in [-1, 1]], c, top)


def ringpts(r, z, n, off=0):
    return [(r * cos(i * tau / n + off), r * sin(i * tau / n + off), z) for i in range(n)]


def lathe(profile, c, n=32, closed=False, top=None, bottom=None, pattern=False, off=0):
    bands([ringpts(r, z, n, off) for r, z in profile], c, top, bottom, closed, pattern)


def cyl(p, r, h, c, n=24, b=0, edge=None, top=None, rot=O):
    e = c if edge is None else edge
    b = min(b, r * 0.75, h * 0.45)
    with at(p, rot):
        if b:
            lathe(
                [(r - b, -h / 2), (r, -h / 2 + b), (r, h / 2 - b), (r - b, h / 2)],
                [e, c, e],
                n,
                False,
                c if top is None else top,
                c,
            )
        else:
            lathe([(r, -h / 2), (r, h / 2)], c, n, False, top, c)


def ring(p, r, ri, h, c, n=32, b=0, e=None, inside=None, rot=O):
    z = h / 2
    b = min(b, 0.45 * h, 0.4 * (r - ri))
    e = e if e != None else c
    inner = inside if inside != None else c
    with at(p, rot):
        if b:
            lathe(
                [
                    (r - b, -z),
                    (r, b - z),
                    (r, z - b),
                    (r - b, z),
                    (ri + b, z),
                    (ri, z - b),
                    (ri, b - z),
                    (ri + b, -z),
                ],
                [e, c, e, c, e, inner, e, c],
                n,
                True,
            )
        else:
            lathe([(r, -z), (r, z), (ri, z), (ri, -z)], [c, c, inner, c], n, True)


def ball(p, size, c, n=12, m=7, rot=O):
    if isinstance(size, (int, float)):
        size = (size,) * 3
    with at(p, rot):
        layers = []
        for j in range(m + 1):
            a = (j / m - 0.5) * pi * 0.92
            layers.append([(x * size[0], y * size[1], z * size[2]) for x, y, z in ringpts(cos(a), sin(a), n)])
        bands(layers, c)


def rod(a, b, r, c, n=10, bevel=0):
    d = V(b) - V(a)
    cyl(
        (V(a) + V(b)) / 2,
        r,
        d.length,
        c,
        n,
        bevel,
        rot=Z.rotation_difference(d.normalized()).to_matrix().to_4x4(),
    )


def wire(pts, r, c, n=8, loop=False, axis=Z):
    pts = list(map(V, pts))
    rings = []
    for i, p in enumerate(pts):
        direction = (
            (pts[(i + 1) % len(pts)] - pts[i - 1]).normalized()
            if loop or (0 < i < len(pts) - 1)
            else (pts[1] - pts[0] if i == 0 else pts[-1] - pts[-2]).normalized()
        )
        u = direction.cross(axis)
        if u.length < 0.01:
            u = direction.cross(Y if abs(direction.y) < 0.8 else X)
        u.normalize()
        v = direction.cross(u).normalized()
        a = r[i] if isinstance(r, list) else r
        rings.append([p + a * (u * cos(j * tau / n) + v * sin(j * tau / n)) for j in range(n)])
    bands(rings, c, closed=loop)


def oval(p, w, d, r, c, N=20, n=7, rot=O):
    with at(p, rot):
        wire([(w * cos(i * tau / N), d * sin(i * tau / N), 0) for i in range(N)], r, c, n, True)


def pathbox(points, width, thick, c, axis=X, loop=False, trim=None):
    pts = list(map(V, points))
    layers = []
    for i, p in enumerate(pts):
        t = (
            pts[(i + 1) % len(pts)] - pts[i - 1]
            if loop or 0 < i < len(pts) - 1
            else (pts[1] - pts[0] if i == 0 else pts[-1] - pts[-2])
        )
        u = axis.cross(t).normalized()
        layers.append(
            [
                p + axis * (a * width * 0.5) + u * (b * thick * 0.5)
                for a, b in [(1, 1), (-1, 1), (-1, -1), (1, -1)]
            ]
        )
    if trim != None:
        bands(layers, [[c, trim, c, trim] for j in range(len(pts))], c, c, closed=loop)
    else:
        bands(layers, c, closed=loop)


def screw(x, y, z, r=0.035):
    cyl((x, y, z), r, 0.015, coal, 12)
    cyl((x, y, z + 0.008), r * 0.81, 0.012, steel, 12, 0.003, silver)
    block((x, y, z + 0.015), (1.14 * r, 0.28 * r, 0.005), coal, rot=(0, 0, 42))


def uvmap(c, u, v):
    if c == ART:
        return (0.004 + 0.742 * u, 0.004 + 0.992 * v)
    return ((768 + c % 4 * 64 + 3 + 58 * u) / 1024, (1024 - (c // 4 + 1) * 64 + 3 + 58 * v) / 1024)
