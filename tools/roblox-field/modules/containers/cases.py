"""Hard-sided cargo, field and utility cases."""

from math import cos, pi, sin

from forms import rotation


def wooden(m):
    w, d, h = m.p.w, m.p.d, m.p.h
    m.tub(1, h - 10, w - 9, d - 9, 3, "edge", 3, 1)
    for s in (-1, 1):
        for i in range(4):
            z = 10 + (i + 0.5) * (h - 20) / 4
            wood = ("base", "inset", "base", "trim")[i]
            m.box((0, s * (d / 2 - 3), z), (w - 18, 4, (h - 20) / 4 - 0.7), wood, 0.7)
            m.box(
                (s * (w / 2 - 3), 0, z),
                (d - 18, 4, (h - 20) / 4 - 0.7),
                wood,
                0.7,
                rot=rotation("Z", pi / 2),
            )
        for t in (-1, 1):
            m.box((s * (w / 2 - 5), t * (d / 2 - 5), h / 2), (11, 11, h - 18), "base", 0.9)
        for z in (5, h - 5):
            m.group("Lid", (0, d / 2, h - 10)) if z > 10 else m.group("Body")
            m.box((0, s * (d / 2 - 5), z), (w, 11, 10), "trim", 0.8)
            m.box((s * (w / 2 - 5), 0, z), (d - 21, 11, 10), "base", 0.8, rot=rotation("Z", pi / 2))
            for t in (-1, 1):
                x, y = s * (w / 2 - 6), t * (d / 2 - 6)
                m.box((x, y, z), (17, 17, 14), "iron", 1.5, 3)
                if t < 0:
                    m.rivet(x, y - 8.5, z, 1.3, "dark")
                m.rod((x, y, z + 6.7), (x, y, z + 7.6), 1.6, "dark", 8)
        m.group("Body")
        m.bar((-w / 2 + 13, s * (d / 2 + 1), 14), (w / 2 - 13, s * (d / 2 + 1), h - 14), 11, 4, "trim", 0.7)
        for y in (-21, 21):
            m.rod((s * (w / 2 - 3), y, 56), (s * (w / 2 + 3), y, 56), 4, "dark")
            m.rod((s * (w / 2 + 2), y, 56), (s * (w / 2 + 5), y, 56), 2.7, "brass")
        pts = [
            (s * (w / 2 + 4 + 5 * sin(i * pi / 16)), 21 * cos(i * pi / 16), 56 - 21 * sin(i * pi / 16))
            for i in range(17)
        ]
        m.path(pts, (1, 0, 0), 4.5, 4.5, "accent", 7)
        for i, (x, y, z) in enumerate(pts[1:-1], 1):
            f = i * pi / 16
            m.rod(
                (x + s * 1.86, y + 1.55 * cos(f), z - 1.55 * sin(f)),
                (x + s * 1.86, y - 1.55 * cos(f) - sin(f), z + 1.55 * sin(f) - cos(f)),
                0.68,
                "edge",
                5,
            )
    m.group("Lid")
    for i in range(5):
        m.box(
            (0, ((i + 0.5) / 5 - 0.5) * (d - 21), h - 5.8),
            (w - 20, (d - 21) / 5 - 0.5, 5),
            ["base", "trim", "inset"][i % 3],
            0.65,
        )
    m.bar(
        (-w / 2 + 13, -d / 2 + 13, h - 1.5),
        (w / 2 - 13, d / 2 - 13, h - 1.5),
        11,
        5,
        "trim",
        0.7,
        (0, 0, 1),
    )
    m.hinge(w, d, h - 10)


def latch(m, x, y, z, width, height, mat):
    b = width
    m.box((x, y, z - 1), (b + 2, 4, height + 2), "dark", 1)
    m.box((x, y - 2, z), (b, 4, height), mat, 1)
    m.box((x, y - 4.1, z - height * 0.16), (b * 0.58, 1.4, height * 0.29), "edge", 0.4)
    m.box((x, y - 4.9, z - height * 0.15), (b * 0.38, 1, height * 0.13), mat, 0.26)
    m.rod(
        (x - b * 0.55, y - 3, z + height * 0.28),
        (x + b * 0.55, y - 3, z + height * 0.28),
        min(2, width * 0.16),
        mat,
        8,
        0.3,
    )


def field_case(m):
    n = m.n
    w, d, h = m.p.w, m.p.d, m.p.h
    slim = n == 4
    army = n == 3
    med = n == 6
    black = n == 7
    r = 5 if army else (10 if slim else 13)
    z = h * (0.48 if slim else 0.69)
    accent = "accent" if med or black else ("silver" if army else ("iron" if slim else "trim"))
    rail = "edge" if black or slim else "trim"
    xrails = [-w * 0.38, -w * 0.17, w * 0.17, w * 0.38] if slim else [-w * 0.284, w * 0.284]
    bw = 10 if army or slim else 16
    m.tub(0, z - 1, w, d, r, "base", 3, 2, 0 if army else 3)
    m.box((0, 0, 2), (w - 4, d - 4, 4), "edge", 1, r, 2)
    # Stiffeners finish at the lid seam.
    for x in xrails:
        for s in (-1, 1):
            m.box((x, s * (d / 2 - 1.3), z * 0.5), (bw + 4, 6, z - 2), "edge", 1.1)
            m.box((x, s * (d / 2 + 0.5), z * 0.5), (bw, 6, z - 1), rail, 1.4)
    for s in (-1, 1):
        if army:
            for a in (-1, 1):
                m.box((a * w * 0.182, s * (d / 2 + 0.85), z * 0.48), (5, 3, z * 0.9), "edge", 0.65)
                m.box((a * w * 0.18, s * (d / 2 + 2), z * 0.48), (3, 2, z * 0.9), "trim", 0.45)
            for zz in [5, z - 7]:
                m.box((0, s * (d / 2 + 1), zz), (w * 0.38, 3, 5), "edge", 0.5)
                m.box((0, s * (d / 2 + 2), zz + 1), (w * 0.38, 2, 3), "trim", 0.45)
        if not slim and not med:
            x = s * (w / 2 + 0.5)
            m.box((x, 0, z * 0.60), (5, 43, 26), "edge", 1.2)
            m.box((x + s * 2.5, 0, z * 0.60), (2, 37, 19), "dark", 0.7)
            m.grip(
                x + s * 4,
                0,
                z * 0.7,
                31,
                14,
                "silver" if army else "dark",
                4,
                4,
                False,
                True,
                "accent" if black else None,
            )
            for t in (-1, 1):
                m.rod((x, t * 15, z * 0.7), (x + s * 7, t * 15, z * 0.7), 3, "iron", 8)
        if slim:
            m.box((s * w / 2, 0, z * 0.51), (3, 38, 15), "black", 0.8)
            m.box((s * (w / 2 + 1.4), 0, z * 0.51), (2, 30, 11), "base", 0.7)
        for t in (-1, 1):
            if army or black:
                X, Y = s * (w / 2 - 8), t * (d / 2 - 8)
                m.box((X, Y, 8), (22, 22, 17), "silver" if army else "accent", 1.7, 6 if army else 10, 3)
                if t < 0:
                    m.rivet(X, Y - 11, 8, 1.6, "iron")
                    m.rivet(X + s * 5, Y - 11, 12, 1, "dark")
            elif not slim:
                m.box((s * (w / 2 - 15), t * (d / 2 - 2), z / 2), (4, 6, z - 2), "trim", 1)
    if not army:
        a = 40 if slim else 52
        m.box((0, -d / 2 - 1, z * 0.59), (a + 13, 5, z * 0.64), "edge", 1.2)
        m.box((0, -d / 2 - 3, z * 0.59), (a + 7, 4, z * 0.54), "base", 1)
        for s in (-1, 1):
            m.box((s * a / 2, -d / 2 - 5, z * 0.68), (9, 7, 14 if slim else 19), "dark", 1.5)
            m.rivet(s * a / 2, -d / 2 - 9, z * 0.67, 2.4, "iron")
        if not slim:
            m.rod((0, -d / 2 - 3, z * 0.68), (0, -d / 2 - 7, z * 0.68), 8, "dark", 14, 0.8)
            m.rod((0, -d / 2 - 7, z * 0.68), (0, -d / 2 - 8, z * 0.68), 5, "iron", 12)
            m.box((0, -d / 2 - 8, z * 0.68), (2, 1, 5), "black", 0.25)
        m.grip(
            0,
            -d / 2 - 9,
            z * 0.66,
            a,
            11 if slim else 22,
            "accent" if med else "dark",
            5,
            5 if slim else 7,
            False,
            pad="accent" if black else None,
        )
    if med:
        for s in (-1, 1):
            for a, b in [(36, 12), (12, 36)]:
                m.box((s * (w / 2 - 0.2), 0, z * 0.48), (1.5 if a == 12 else 1.2, a, b), "accent", 0.15)
    m.group("Lid", (0, d / 2 + 1, z))
    m.box((0, 0, z), (w + 2, d + 2, 3), "edge" if med or n == 2 else "black", 0.6, r, 2)
    m.box((0, 0, z + 4), (w + 6, d + 6, 6), rail, 1.3, r + 1, 2)
    m.shape(
        (0, 0, 0),
        [
            (z + 6, w, d, r),
            (h - 7, w, d, r),
            (h - 2, w - 8, d - 8, r - 3),
            (h, w - 15, d - 15, r - 5 if r > 5 else 2),
        ],
        "base" if army or slim else "trim",
        2,
    )
    for x in xrails:
        path = [
            (x, -d / 2 - 2, z + 4),
            (x, -d / 2 - 2, h - 9),
            (x, -d / 2 + 1, h - 3),
            (x, -d / 2 + 8, h + 1),
            (x, d / 2 - 8, h + 1),
            (x, d / 2 - 1, h - 3),
            (x, d / 2 + 2, h - 9),
            (x, d / 2 + 2, z + 4),
        ]
        m.path(path, (1, 0, 0), bw + 4, 3, "edge", 1)
        m.path(path, (1, 0, 0), bw, 5, rail, 1)
        if not army:
            for s in (-1, 1):
                m.box(
                    (x + s * (bw / 2 - 1.5), 0, h + 3.6),
                    (1.35, d - 18, 0.8),
                    "iron" if black or slim else "base",
                    0.23,
                )
        latch(m, x, -d / 2 - 4, z - 3, bw - 1, 20 if slim else 29, accent)
    m.hinge(w, d, z)
    if n in (2, 6, 7):
        m.group("Body")
        for s in (-1, 1):
            for t in (-1, 1):
                x0 = s * (w / 2 - 20)
                m.box((x0, t * (d / 2 - 0.5), z * 0.5), (3, 5, z - 4), rail, 1)
                m.box((x0, t * (d / 2 + 2.1), z * 0.5), (1, 1, z - 10), "base", 0.26)
        m.group("Lid")
        m.box((0, -d / 2 - 3, z + 4), (w * 0.4, 6, 6), "base", 1)
    if army:
        for s in (-1, 1):
            for t in (-1, 1):
                X, Y = s * (w / 2 - 8), t * (d / 2 - 8)
                m.box((X, Y, h - 7), (22, 22, 19), "silver", 1.6, 5, 2)
                m.rod((X, Y, h + 2), (X, Y, h + 3.5), 2.3, "iron", 8)
                if t < 0:
                    m.rivet(X, Y - 11, h - 7, 1.5)
    if med:
        for a, b in [(43, 14), (14, 43)]:
            m.box((0, 0, h + 0.32), (a, b, 0.8 if a == 14 else 0.6), "accent", 0.12)


def ammo(m):
    w, d, h = m.p.w, m.p.d, m.p.h
    z = h - 13
    m.tub(0, z, w, d, 4, "base", 2.5, 1, marks={"front": "mark"})
    m.box((0, 0, 1), (w + 0.5, d + 0.5, 2), "edge", 0.45, 3)
    m.box((-w / 2 - 1, 0, z - 24), (5, 42, 32), "edge", 1)
    m.grip(-w / 2 - 4, 0, z - 29, 33, 24, "edge", 3, 3, False, True)
    m.group("Lid", (w / 2 + 1, 0, z))
    m.box((0, 0, z + 5), (w + 6, d + 6, 12), "edge", 1.1, 4)
    m.box((0, 0, z + 7), (w + 7, d + 7, 10), "base", 1.3, 4)
    m.box((0, 0, h), (w + 8, d + 8, 3), "trim", 0.8, 4)
    m.box((0, 0, h + 1.3), (w - 12, d - 11, 1.6), "edge", 0.45, 4)
    m.box((0, 0, h + 2), (w - 17, d - 16, 1.6), "base", 0.45, 4)
    for s in (-1, 1):
        m.box((s * 34, 0, h + 3), (15, 14, 3), "edge", 1)
        m.box((s * 34, 0, h + 4), (11, 10, 3), "trim", 0.7)
    m.grip(0, 0, h + 4, 61, 16, "edge", 9, 5)
    m.box((-w / 2 - 4, 0, z - 13), (5, 38, 29), "trim", 1)
    m.rod((-w / 2 - 4, -21, z + 1), (-w / 2 - 4, 21, z + 1), 3, "edge")
    m.rod((-w / 2 - 6, 0, z - 18), (-w / 2 - 8, 0, z - 18), 2.8, "black")
    for s in (-1, 1):
        m.rivet(s * (w / 2 - 7), -d / 2 - 3, z + 6, 1.5, "brass")
    m.rod((w / 2, -23, z), (w / 2, 23, z), 3, "edge")


def toolbox(m):
    w, d, h = m.p.w, m.p.d, m.p.h
    z = 54
    m.tub(0, z, w, d, 3, "base", 2.5, 1)
    m.box((0, 0, 1), (w + 0.5, d + 0.5, 2), "edge", 0.4, 3)
    for s in (-1, 1):
        for t in (-1, 1):
            m.box((s * (w / 2 - 3), t * (d / 2 - 2), z / 2), (7, 6, z - 1), "base", 0.65)
    m.group("Lid", (0, d / 2, z))
    m.box((0, 0, z), (w + 1, d + 1, 2.3), "dark", 0.45, 3)
    for x, length, color in [(0, w, "trim"), (-w / 2 + 3, 7, "base"), (w / 2 - 3, 7, "base")]:
        extra = 1.7 if x else 0
        m.shape(
            (x, 0, 0),
            [
                (z + 1, length, d + extra, 1),
                (h - 12, length, d + extra, 1),
                (h - 2 + extra, length, d - 16 + extra, 1),
                (h + extra, length, d - 23 + extra, 1),
            ],
            color,
        )
    for s in (-1, 1):
        m.box((s * 28, 0, h + 1), (18, 12, 3), "silver", 1)
        latch(m, s * 42, -d / 2 - 1, z - 3, 12, 26, "silver")
    m.grip(0, 0, h + 1, 50, 17, "dark", 9, 7)
    m.hinge(w, d, z)


def cooler(m):
    w, d, h = m.p.w, m.p.d, m.p.h
    z = 69
    m.tub(0, z, w, d, 10, "base", 4, 3, 10)
    for s in (-1, 1):
        m.bar((-37, s * (d / 2 - 4), 2), (-30, s * (d / 2 - 3), 15), 2, 2, "edge")
        m.bar((37, s * (d / 2 - 4), 2), (30, s * (d / 2 - 3), 15), 2, 2, "edge")
        m.box((0, s * (d / 2 - 3), 15), (61, 2, 2), "edge", 0.45)
        m.rod((s * (w / 2 - 2), 0, z - 6), (s * (w / 2 + 5), 0, z - 6), 7, "edge", 12, 0.5)
    m.group("Bail", (0, 0, z - 6))
    m.grip(0, 0, z - 6, w + 12, 58, "trim", 8, 6, pad="base")
    for s in (-1, 1):
        m.rod((s * (w / 2 + 4), 0, z - 6), (s * (w / 2 + 10.5), 0, z - 6), 5, "trim", 12, 0.65)
    m.group("Lid", (0, d / 2, z))
    m.box((0, 0, z), (w + 3, d + 3, 2), "edge", 0.5, 11, 3)
    m.box((0, 0, z + 6), (w + 5, d + 5, 11), "trim", 1.4, 11, 3)
    m.box((0, 0, z + 12), (w + 4, d + 4, 1.7), "iron", 0.3, 11, 3)
    m.box((0, 0, h - 5), (w + 4, d + 4, 11), "trim", 2.4, 12, 3)
    m.box((0, 0, h + 0.6), (w - 15, d - 15, 1.5), "light", 0.55, 8, 2)
    m.box((0, 0, h + 1.1), (w - 21, d - 21, 1.5), "trim", 0.55, 7, 2)
    m.box((0, -d / 2 - 2, z + 12), (39, 6, 6), "light", 1.2)
    m.hinge(w, d, z)
