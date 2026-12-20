"""Upright cases. The mechanisms face -Y, in front of the shell."""

from math import pi

from forms import rotation


def lining(m, w, h, start, end, z, mat, leather=False):
    # Inset half-shell with a closed rim, local Z points toward the opening.
    M = rotation("X", pi / 2 if end < start else -pi / 2)
    r = 7 if leather else 13
    depth = abs(start - end)
    b = 2 if leather else 3.8
    m.shape(
        (0, start, z),
        [
            (0, w - 2 * b, h - 2 * b, r - b),
            (b, w, h, r),
            (depth - 0.7, w, h, r),
            (depth, w - 1.4, h - 1.4, r - 0.7),
            (depth, w - 6, h - 6, r - 3),
            (3, w - 6, h - 6, r - 3),
        ],
        mat,
        3,
        M,
    )


def suitcase(m):
    w, d, h = m.p.w, m.p.d, m.p.h
    z = h / 2 + 10
    M = rotation("X", pi / 2)
    for s in (-1, 1):
        for t in (-1, 1):
            if t < 0:
                m.group("Front", (w / 2, 4, z))
            else:
                m.group("Body")
            x, y = s * (w / 2 - 9), t * (d / 2 - 9)
            m.box((x, y, 11), (8, 9, 9), "edge", 1.7)
            m.rod((x - 4, y, 7), (x + 4, y, 7), 7, "black", 12, 1.4)
            m.rod((x - 4.4, y, 7), (x + 4.4, y, 7), 4.6, "iron", 10, 0.6)
            m.rod((x - 4.7, y, 7), (x + 4.7, y, 7), 2, "dark", 8, 0.4)
        x = s * 17
        m.rod((x, 10, h + 5), (x, 10, h + 35), 2.7, "silver", 8, 0.4)
        m.rod((x, 10, h + 4), (x, 10, h + 12), 4, "dark", 8, 0.5)
    lining(m, w, h, 22, 4, z, "edge")
    profile = [
        (0, w, h, 13),
        (0.8, w + 1.4, h + 1.4, 13),
        (4, w + 1.4, h + 1.4, 13),
        (5, w, h, 13),
        (5, w - 5, h - 5, 10),
        (0.2, w - 5, h - 5, 10),
    ]
    # Narrow gasket ring around the perimeter, leaving the centre open.
    strips = [[(x, 4 + dz, z + zz) for x, zz in m.rect(a, b, r, 3)] for dz, a, b, r in profile]
    # Share all perimeter vertices so the tube has no interior end caps.
    points = [v for strip in strips for v in strip]
    faces = []
    for i in range(len(strips)):
        a, b = 16 * i, 16 * ((i + 1) % len(strips))
        for k in range(16):
            j = (k + 1) % 16
            faces.append((a + k, a + j, b + j, b + k))
    m.active.append((points, faces, "dark", {}, None))
    for s in (-1, 1):
        m.bar((-s * 32, 16, z - 47), (s * 32, 16, z + 47), 7, 2, "iron")
    m.box((0, 14, z), (15, 4, 11), "silver", 1.4)
    m.box((0, 10, h + 36), (42, 9, 9), "edge", 2.3)
    m.box((0, 10, h + 35), (29, 9.7, 5), "dark", 1.4)
    m.group("Front", (w / 2, 4, z))
    lining(m, w, h, -21, 3.94, z, "base")
    m.box((0, -20, z), (w - 6, h - 7, 5), "base", 1.5, 11, 4, M)
    for s in (-1, 1):
        for t in (-1, 1):
            m.box((s * (w / 2 - 8), -18, z + t * (h / 2 - 9)), (15, 15, 11), "edge", 2.2, 6, 3, M)
        for x in (17, 24):
            m.box((s * x, -22.6, z - 4), (2.7, h - 37, 2.5), "edge", 0.6, 1.3, 2, M)
            m.box((s * x - 0.6, -23.45, z - 4), (1.4, h - 38, 1.8), "trim", 0.42, 0.68, 1, M)
    m.box((0, -23, z + 29), (16, 2, 7), "dark", 0.6)
    m.box((0, -24, z + 29), (14, 1.5, 5), "silver", 0.45)
    m.box((0, -7, h + 10), (35, 10, 4), "edge", 1.4)


def folio(m):
    w, d, h = m.p.w, m.p.d, m.p.h
    M = rotation("X", pi / 2)
    lining(m, w, h, d / 2, 0, h / 2, "base", True)
    m.box((0, 12, 36), (w - 12, 4, 55), "edge", 1)
    m.box((0, 9, 61), (w - 13, 3, 4), "trim", 0.7)
    for side in (-1, 1):
        m.box((side * (w / 2 - 1), 0, h / 2), (3, 3, h - 11), "edge", 0.6)
    for level in (1, h - 1):
        m.box((0, 0, level), (w - 10, 3, 3), "edge", 0.6)
    for s in (-1, 1):
        m.box((s * 20, 1, h + 2), (11, 12, 4), "brass", 1)
        m.box((s * 20, 1, h + 4), (7, 9, 3), "edge", 0.7)
        m.box((s * 48, 4.55, h + 1), (19, 9, 4), "brass", 1)
    m.grip(0, 1, h + 3, 39, 14, "edge", 9, 7, pad="base")
    m.group("Front", (0, 0, 0))
    lining(m, w, h, -d / 2, -0.06, h / 2, "base", True)
    m.box((0, -d / 2, h / 2), (w - 5, h - 5, 2), "base", 0.7, 5, 2, M, {"top": "mark"})
    for s in (-1, 1):
        m.group("Front")
        m.box((s * 48, -5.6, h + 1), (19, 11, 4), "brass", 1)
        m.box((s * 48, -5, h + 3), (11, 9.5, 2), "accent", 0.65)
        m.box((s * 48, -5, h + 4), (5, 2, 1), "edge", 0.22)
        for a in (-1, 1):
            for b in (-1, 1):
                x = s * (w / 2 - 6)
                z = h / 2 + a * (h / 2 - 6)
                if b > 0:
                    m.group("Body")
                else:
                    m.group("Front")
                m.box((x, b * (d / 2 - 4), z), (15, 15, 12), "brass", 1, 4, 2, M)
                if b < 0:
                    m.rivet(x, -d / 2 - 2, z, 1.4, "accent")
    m.group("Body")


def cabinet(m):
    safe = m.n == 13
    w, d, h = m.p.w, m.p.d, m.p.h
    lift = 6 if safe else 10
    top = h + lift
    z = lift + h / 2
    y = -d / 2
    t = 7 if safe else 4.5
    b = 2 if safe else 1
    for s in (-1, 1):
        for a in (-1, 1):
            m.box(
                (s * (w / 2 - t - 4), a * (d / 2 - t - 4), lift * 0.55),
                (18 if safe else 8, 16 if safe else 9, lift * 1.1),
                "edge",
                1,
            )
    # Contiguous recessed shell, opening rotated toward -Y.
    M = rotation("X", pi / 2)
    m.shape(
        (0, 0, z),
        [
            (-d / 2, w - 2 * b, h - 2 * b, 2),
            (-d / 2 + b, w, h, 3),
            (d / 2 - b, w, h, 3),
            (d / 2, w - 2 * b, h - 2 * b, 2),
            (d / 2, w - 2 * t, h - 2 * t, 1),
            (-d / 2 + t, w - 2 * t, h - 2 * t, 1),
        ],
        "base",
        2,
        M,
    )
    for a in (0.33, 0.67) if not safe else (0.49,):
        m.box((0, 4, lift + h * a), (w - t * 2, d - 2 * t - 9, 2), "edge", 0.6)
    m.group("Door", (w / 2 - t * 0.55, y - 2, z))
    m.box((0, y + 1, z), (w - 2 * t + 2, h - 2 * t + 2, 4), "black", 0.7, 2, 2, M)
    m.box(
        (0, y - 1, z),
        (w - 2 * t - 2, h - 2 * t - 2, 5 if safe else 3),
        "trim" if not safe else "base",
        0.8,
        2,
        2,
        M,
    )
    for a in (-1, 1):
        zh = z + h * 0.248 * a
        x = w / 2 - t * 0.55
        m.rod((x, y - 2, zh - 7), (x, y - 2, zh + 7), 3 if safe else 1.9, "iron", 8, 0.55)
        if not safe:
            m.box((x - 1.7, y - 1.6, zh), (4.8, 2.8, 10), "iron", 0.5)
        if safe:
            m.box((x - 8, y - 4, zh), (16, 9, 11), "edge", 1.35)
            m.box((x - 8, y - 8, zh), (13, 2, 9), "iron", 0.65)
    if safe:

        def dial(x, z, profile):
            pos = y - 3
            for r, depth, mat in profile:
                # Cylinders extend toward the viewer. The last cap receives the dial.
                m.rod(
                    (x, pos, z),
                    (x, pos - depth, z),
                    r,
                    mat,
                    32 if r >= 10 else 16,
                    min(0.7, depth * 0.23),
                    {"top": "mark"} if mat == "silver" and r == 13 else None,
                )
                pos -= depth

        dial(
            4,
            z + 17,
            [(15, 2, "dark"), (13, 4, "silver"), (8.7, 1, "dark"), (7.6, 4, "iron"), (6, 1, "edge")],
        )
        dial(-22, z - 9, [(8, 2, "dark"), (7, 3, "silver"), (5, 4, "iron")])
        m.box((-22, y - 11, z - 23), (6, 6, 29), "silver", 1.3)
        m.box((-22, y - 11, z - 36), (6.3, 6.3, 3), "iron", 0.8)
        dial(6, z - 16, [(7, 2, "edge"), (6, 3, "silver"), (4, 1, "iron")])
        m.box((6, y - 9, z - 16), (1, 1.7, 5), "dark", 0.25)
    else:
        for a in (-1, 1):
            for j in range(4):
                zh = z + 42 * a + 5.1 * (j - 1.5)
                m.box((0, y - 2.6, zh), (26, 2.5, 2.8), "edge", 0.45)
                m.box((0, y - 3.8, zh + 1), (26, 3, 1.9), "trim", 0.55, rot=rotation("X", -0.35))
        m.box((0, y - 3, top - 15), (15, 1.3, 6), "edge", 0.4)
        m.box((0, y - 3.6, top - 15), (13, 1, 4.6), "light", 0.35)
        m.box((-14, y - 3.1, z), (13, 2, 23), "silver", 0.7)
        m.box((-14, y - 4, z), (11, 1.5, 21), "edge", 0.45)
        m.box((-13, y - 5, z), (3.4, 3.4, 16), "iron", 0.7)
        m.rivet(-13, y - 6.65, z + 5, 1.7, "dark")


def upright(m):
    {10: suitcase, 12: cabinet, 13: cabinet, 14: folio}[m.n](m)
