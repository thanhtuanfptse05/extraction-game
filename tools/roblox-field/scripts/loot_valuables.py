"""Collectibles. Each entry builds one independent set of editable parts."""

from loot_mesh import *


def watch(old, style):
    body = steel if old else gold
    bright = silver if old else sun

    def pt(t, x=0, r=1):
        return (x, -r * cos(t), r * sin(t))

    with at(name="Strap"):
        if old:
            arc = [1.276 + i * (tau - 1.312) / 42 for i in range(43)]
            pathbox([pt(t) for t in arc], 0.87, 0.105, sienna, X, False, brown)
            pathbox([pt(t, 0, 0.948) for t in arc], 0.833, 0.022, clay)
            for t in arc[1:-1]:
                for s in (-0.355, 0.355):
                    rod(pt(t - 0.029, s, 1.054), pt(t + 0.029, s, 1.054), 0.011, thread, 5)
            for j in range(7):
                t = 3.14 + 0.23 * j
                cyl(pt(t, 0, 0.934), 0.049, 0.012, espresso, 10, rot=(90 - math.degrees(t), 0, 0))
            for t in (2.32, 2.87):
                block(pt(t), (1, 0.19, 0.21), brown, 0.03, hide, rot=(-math.degrees(t), 0, 0))
            with at(pt(3.54), (-math.degrees(3.54), 0, 0)):
                for s in (-1, 1):
                    block((s * 0.462, 0, 0), (0.07, 0.2, 0.56), iron, 0.028, steel)
                    block((0, 0, s * 0.256), (0.95, 0.176, 0.07), iron, 0.02, steel)
                block((0, -0.093, 0), (0.061, 0.06, 0.53), steel, 0.019)
        else:
            for j in range(17):
                t = 1.36 + j * (tau - 1.48) / 16
                with at(pt(t), (-math.degrees(t), 0, 0)):
                    for x in [-0.325, 0.325]:
                        block((x, 0, 0), (0.295, 0.17, 0.286), gold, 0.031, honey)
                    block((0, -0.028, 0.056), (0.365, 0.209, 0.293), honey, 0.038, sun)
                    cyl((0.47, 0, 0.046), 0.037, 0.012, brass, 8, rot=(0, 90, 0))
    with at(pt(0.62, 0, 0.948), (54.48, 0, 0), "Case"):
        for s in (-1, 1):
            for t in (-1, 1):
                block(
                    (0.475 * s, t * 0.595, -0.107),
                    (0.122, 0.32, 0.239),
                    body,
                    0.032,
                    bright,
                    rot=(-t * 22, 0, 0),
                )
        for t in (-1, 1):
            rod((-0.495, 0.662 * t, -0.167), (0.495, 0.662 * t, -0.167), 0.067, body)
        cyl(O, 0.703, 0.236, body, 40, 0.045, bright)
        ring((0, 0, 0.12), 0.68, 0.566, 0.106, body, 48, 0.023, bright, brass if not old else iron)
        cyl((0, 0, 0.132), 0.574, 0.042, ink, 48, 0.009, body, ART)
        cyl((0.72, 0, 0.024), 0.089, 0.131, body, 16, 0.016, bright, rot=(0, 90, 0))
        for j in range(5):
            cyl((0.68 + 0.02 * j, 0, 0.024), 0.091, 0.01, gray if old else brass, 16, rot=(0, 90, 0))
        with at(name="Dial"):
            if not old or style != "print":
                for j in range(12):
                    with at(rot=(0, 0, j * 30)):
                        block(
                            (0, 0.418, 0.164),
                            (0.026, 0.11 if j % 3 else 0.15, 0.017),
                            gold if not old else brown,
                            0.005,
                        )
            for j, (turn, length, w) in enumerate(
                [(41, 0.307, 0.049), (-66, 0.451, 0.031), (-138, 0.49, 0.012)]
            ):
                with at(rot=(0, 0, turn)):
                    block(
                        (0, length * 0.4, 0.18 + j * 0.013),
                        (w, length * 1.2, 0.015),
                        [coal, espresso, copper][j] if old else [honey, sun, honey][j],
                        0.004,
                    )
            cyl((0, 0, 0.21), 0.047, 0.045, body, 12, 0.01, bright)


def V01(style):
    watch(True, style)


def V02(style):
    watch(False, style)


def V03(style):
    with at(rot=(90, 0, 0), name="Band"):
        lathe(
            [
                (1, -0.22),
                (1.04, -0.15),
                (1.064, 0),
                (1.04, 0.15),
                (1, 0.22),
                (0.964, 0.239),
                (0.899, 0.239),
                (0.873, 0.19),
                (0.873, -0.19),
                (0.9, -0.239),
                (0.964, -0.239),
            ],
            [gold, honey, gold, honey, sun, lemon, gold, brass, gold, honey, gold],
            48,
            True,
        )


def V04(style):
    def xy(t):
        return (0.802 * sin(t) * (1 - 0.28 * cos(t)), -1.07 * cos(t), 0.088)

    with at(name="Chain"):
        for i in range(34):
            t = i * tau / 34
            a, b = V(xy(t + 0.01)), V(xy(t - 0.01))
            oval(
                xy(t),
                0.145,
                0.076,
                0.022,
                honey,
                16,
                6,
                (53 if i % 2 else -33, 0, math.degrees(atan2(a.y - b.y, a.x - b.x))),
            )
    with at((0, -1.195, 0.073), name="Pendant"):
        oval(O, 0.069, 0.113, 0.028, gold, 16, 7, (0, 39, 0))
        outline = [
            (0, 0.01),
            (0.16, -0.169),
            (0.196, -0.35),
            (0.13, -0.479),
            (0, -0.60),
            (-0.13, -0.479),
            (-0.196, -0.35),
            (-0.16, -0.169),
        ]
        flat(outline, 0, 0.097, brass, honey)
        wire([(x, y, 0.054) for x, y in outline], 0.022, sun, 7, True)
        ball((0, -0.303, 0.041), (0.124, 0.194, 0.088), gold, 14)
        oval((0, -0.304, 0.087), 0.122, 0.184, 0.014, lemon)


def V05(style):
    bands(
        [
            [(x, y, z) for x, y in rounded(w, d, 0.084)]
            for w, d, z in [(1, 2.21, 0), (1.058, 2.28, 0.05), (0.87, 2.02, 0.461), (0.801, 1.944, 0.5)]
        ],
        [brass, gold, sun],
        ART,
        brass,
    )


def V06(style):
    block(O, (2.11, 0.86, 1.18), coal, 0.066, slate, r=0.138)
    block((0, 0, -0.544), (2.13, 0.878, 0.124), ink, 0.026, slate, r=0.125)
    block((0, 0, 0.534), (2.135, 0.885, 0.27), iron, 0.033, steel, r=0.139)
    block((-0.808, -0.332, -0.035), (0.53, 0.663, 1.125), ink, 0.083, coal, r=0.203)
    block((-0.81, -0.358, 0.506), (0.574, 0.639, 0.178), iron, 0.032, steel, r=0.202)
    with at(name="Controls"):
        with at((0.043, 0, 0.636), (90, 0, 0)):
            flat(
                [(-0.48, 0), (-0.354, 0.32), (-0.232, 0.38), (0.232, 0.38), (0.354, 0.32), (0.48, 0)],
                0,
                0.754,
                slate,
                iron,
            )
            block((0, 0.4, 0), (0.462, 0.04, 0.49), coal, 0.012, steel)
            block((0, 0.43, 0), (0.29, 0.039, 0.415), ink, 0.008)
            for x in [-0.18, 0.18]:
                block((x, 0.449, 0), (0.068, 0.051, 0.403), iron, 0.013, steel)
        for x, y, z, r in [
            (-0.798, -0.47, 0.61, 0.139),
            (-0.62, 0.093, 0.71, 0.177),
            (0.757, -0.121, 0.713, 0.192),
            (-0.937, 0.168, 0.71, 0.084),
        ]:
            cyl((x, y, z), r, 0.115, coal, 22, 0.014, gray, steel)
            cyl((x, y, z + 0.062), r * 0.721, 0.018, gray, 22, 0.004, steel)
            for j in range(18):
                with at((x, y, z), rot=(0, 0, j * 20)):
                    block((r, 0, 0), (0.014, 0.024, 0.072), iron)
        for x in [-1.082, 1.082]:
            cyl((x, 0, 0.352), 0.085, 0.11, iron, 12, 0.01, steel, rot=(0, 90, 0))
        block((0, 0.447, 0), (1.51, 0.078, 0.881), black, 0.03)
        block((0, 0.495, 0), (1.392, 0.037, 0.748), night, 0.013)
        for z in [0.231, 0.026, -0.2]:
            cyl((0.9, 0.444, z), 0.067, 0.077, iron, 12, 0.013, steel, rot=(-90, 0, 0))
        for x, z, r in [(0.729, 0.006, 0.1), (0.648, 0.53, 0.053), (-0.554, 0.57, 0.048)]:
            cyl((x, -0.456, z), r, 0.084, ink, 16, 0.012, steel, slate, rot=(90, 0, 0))
    with at((0.07, -0.42, -0.007), (90, 0, 0), "Lens"):
        for z, r, h, c in [
            (0.059, 0.574, 0.146, ink),
            (0.18, 0.543, 0.168, slate),
            (0.286, 0.514, 0.118, black),
            (0.433, 0.499, 0.237, coal),
            (0.576, 0.494, 0.068, ink),
            (0.643, 0.467, 0.078, coal),
        ]:
            cyl((0, 0, z), r, h, c, 36, 0.01, iron)
        for j in range(40):
            with at(rot=(0, 0, j * 9)):
                block((0.501, 0, 0.43), (0.017, 0.039, 0.202), slate, 0.004)
        for r, z, c in [(0.433, 0.685, iron), (0.38, 0.692, black), (0.334, 0.688, gun)]:
            ring((0, 0, z), r, r - 0.049, 0.04, c, 36, 0.008, gray if c == iron else slate)
        ball((0, 0, 0.673), (0.286, 0.286, 0.073), navy, 26)
        ball((0.024, -0.016, 0.704), (0.193, 0.193, 0.047), night, 24)
        ball((-0.104, 0.095, 0.75), (0.048, 0.067, 0.009), sky, 12)
        ball((-0.064, 0.147, 0.752), (0.019, 0.019, 0.01), frost, 9)


def screen(w, h, z, r):
    block((0, 0, z), (w, h, 0.021), black, 0.006, coal, ART, r=r, n=6)


def mobile(phone):
    w = 1 if phone else 1.51
    r = 0.165 if phone else 0.106
    block(O, (w, 2.04, 0.132), gun if phone else steel, 0.019, alu if phone else silver, r=r, n=6)
    block(
        (0, 0, 0.064),
        (w - 0.024, 2.012, 0.026),
        black if phone else steel,
        0.009,
        iron if phone else silver,
        r=r * 0.97,
        n=6,
    )
    with at(name="Display"):
        screen(w - (0.085 if phone else 0.194), 1.924 if phone else 1.731, 0.08, r * 0.75 if phone else 0.018)
        if phone:
            block((0, 0.93, 0.091), (0.279, 0.064, 0.017), black, 0.006, r=0.031)
            block((-0.245, 0.702, 0.114), (0.42, 0.442, 0.057), slate, 0.012, gray, r=0.109)
            for x, y in [(-0.339, 0.793), (-0.339, 0.606), (-0.162, 0.672)]:
                cyl((x, y, 0.148), 0.083, 0.041, iron, 20, 0.008, steel, ink)
                cyl((x, y, 0.171), 0.063, 0.013, black, 18, 0.003, slate, night)
                ball((x - 0.016, y + 0.018, 0.18), (0.016, 0.015, 0.006), gun, 8)
            cyl((-0.151, 0.822, 0.152), 0.036, 0.013, cream, 12)
        else:
            cyl((0, 0.932, 0.079), 0.019, 0.011, black, 12)
            cyl((0, -0.933, 0.081), 0.065, 0.009, iron, 24, 0.004, ink, alu)
    with at(name="Ports"):
        block((0, -1.022, 0), (0.173, 0.013, 0.052), black, 0.004)
        for i in [-1, 1]:
            for j in range(4):
                cyl((i * (0.16 + j * 0.042), -1.023, 0), 0.011, 0.009, ink, 8, rot=(90, 0, 0))
            block((w / 2, 0.57 * i, 0), (0.006, 0.018, 0.105), slate)
        block((w / 2 + 0.007, 0.24, 0), (0.024, 0.334, 0.045), slate, 0.009, gray)


def V07(style):
    mobile(True)


def V08(style):
    mobile(False)


def V09(style):
    block(O, (2.16, 1.445, 0.112), iron, 0.039, steel, r=0.097)
    block((0, 0, 0.057), (2.16, 1.445, 0.042), steel, 0.016, silver, r=0.095)
    block((0, -0.459, 0.079), (0.731, 0.384, 0.013), iron, 0.004, r=0.03)
    block((0, -0.459, 0.086), (0.703, 0.357, 0.01), alu, 0.003, r=0.027)
    for i in [-1, 1]:
        cyl((i * 0.745, 0.662, 0.106), 0.067, 0.394, slate, 14, rot=(0, 90, 0))
        for j in range(3):
            block((1.081 * i, 0.38 - 0.185 * j, 0.009), (0.011, 0.127, 0.038), black)
    with at(name="Keys"):
        block((0, 0.195, 0.08), (1.974, 0.838, 0.008), iron)
        for j in range(6):
            x = -0.961
            for width in ([1.2, 1, 1, 5.6, 1, 1, 1, 1, 1.2] if j == 0 else [1.32] + [1] * 12 + [1.68]):
                w = width * 0.1282
                block((x + w / 2, -0.14 + j * 0.134, 0.094), (w - 0.012, 0.119, 0.027), coal, 0.006, slate)
                x += w
    with at((0, 0.672, 0.113), (75, 0, 0), "Lid"):
        block((0, 0.68, 0), (2.16, 1.391, 0.076), slate, 0.018, iron, r=0.074)
        block((0, 0.68, 0.04), (2.112, 1.335, 0.02), ink, 0.006, r=0.054)
        with at((0, 0.706, 0.06)):
            screen(1.984, 1.177, 0, 0.022)
        cyl((0, 1.32, 0.055), 0.018, 0.013, gun, 12)


def V10(style):
    block(O, (1.446, 2.081, 0.308), coal, 0.049, slate, r=0.073)
    block((0, 0, 0.165), (1.452, 2.081, 0.079), iron, 0.011, steel, gray, r=0.079)
    pts = [
        (-0.522, -0.902),
        (0.519, -0.902),
        (0.64, -0.698),
        (0.583, -0.367),
        (0.629, 0.426),
        (0.522, 0.743),
        (0.24, 0.932),
        (-0.212, 0.932),
        (-0.578, 0.71),
        (-0.635, 0.398),
        (-0.567, -0.418),
        (-0.64, -0.697),
    ]
    flat(pts, 0.215, 0.026, slate, iron)
    flat([(x * 0.96, y * 0.96) for x, y in pts], 0.235, 0.022, gray, steel)
    block((0, 0, 0.247), (0.808, 1.268, 0.018), cream, 0.005, silver, ART, r=0.052)
    for i in [-1, 1]:
        for y in [-0.942, 0.043, 0.942]:
            screw(0.637 * i, y, 0.209, 0.048)
            cyl((0.722 * i, y * 0.913, -0.029), 0.039, 0.021, steel, 12, 0.006, gray, ink, rot=(0, 90, 0))
    with at(name="Interface"):
        block((-0.079, -1.044, -0.044), (0.982, 0.053, 0.154), black, 0.017, slate)
        for j in range(13):
            block((-0.499 + j * 0.069, -1.073, -0.044), (0.035, 0.02, 0.048), khaki)


def V11(style):
    block((0, 0.177, 0), (0.832, 1.634, 0.376), wine, 0.069, red, r=0.163)
    for y in [-0.557, 0.918]:
        block((0, y, 0), (0.838, 0.177, 0.388), iron, 0.027, steel, r=0.056)
    block((0, -0.19, 0.186), (0.443, 0.82, 0.034), espresso, 0.012, r=0.084)
    block((0, -0.264, 0.209), (0.353, 0.69, 0.041), gray, 0.015, silver, r=0.072)
    with at(name="Plug"):
        block((0, -0.896, 0), (0.622, 0.558, 0.21), steel, 0.021, silver)
        block((0, -1.176, 0), (0.541, 0.01, 0.13), black)
        block((0, -1.184, 0.031), (0.494, 0.012, 0.047), slate)
        for i in [-1, 1]:
            block((0.144 * i, -0.982, 0.107), (0.101, 0.122, 0.008), black)
        oval((0, 1.006, 0), 0.219, 0.261, 0.058, gray, 20, 8)


def V12(style):
    with at(name="Plinth"):
        for z, w, d, h, c in [
            (0.04, 1.11, 0.73, 0.1, antique),
            (0.107, 1.063, 0.693, 0.05, bronze),
            (0.187, 0.985, 0.639, 0.13, aged),
            (0.29, 1.084, 0.713, 0.102, antique),
        ]:
            block((0, 0, z), (w, d, h), c, 0.019, bronze, r=0.036)
        for j in range(-3, 4):
            ball((j * 0.129, -0.318, 0.2), (0.062, 0.023, 0.044), patina, 8, 4)
        with at((0, -0.36, 0), (90, 0, 0)):
            flat([(-0.324, 0.34), (0, 0.098), (0.324, 0.34)], 0, 0.03, aged, verdigris)
            flat([(-0.241, 0.332), (0, 0.15), (0.241, 0.332)], 0.019, 0.012, antique, patina)
    with at(name="Robe"):
        bands(
            [
                [(x, y + yc, z) for x, y, _ in ringpts(1, 0, 18) for x, y in [(x * w, y * d)]]
                for z, w, d, yc in [
                    (0.43, 0.34, 0.232, 0),
                    (0.65, 0.286, 0.205, -0.009),
                    (0.781, 0.245, 0.186, -0.004),
                    (0.978, 0.278, 0.201, -0.004),
                    (1.146, 0.292, 0.158, 0.011),
                    (1.219, 0.254, 0.136, 0),
                    (1.272, 0.127, 0.112, 0),
                ]
            ],
            [aged, patina, antique, antique, bronze, aged],
            aged,
            aged,
        )
        for j in range(4):
            wire(
                [
                    (
                        -0.227 + 0.464 * i / 14,
                        -0.106 - 0.094 * sin(i * pi / 14),
                        1.19 - 0.054 * j - (0.116 + j * 0.017) * sin(i * pi / 14) + 0.019 * i / 14,
                    )
                    for i in range(15)
                ],
                0.018,
                bronze if j % 2 == 0 else patina,
                7,
                axis=Y,
            )
        for j in range(3):
            wire(
                [
                    (
                        -0.194 + 0.401 * i / 12,
                        -0.093 - 0.101 * sin(i * pi / 12),
                        0.834 - 0.044 * j + 0.112 * i / 12 - 0.024 * sin(i * pi / 12),
                    )
                    for i in range(13)
                ],
                0.016,
                bronze if j != 1 else patina,
                6,
                axis=Y,
            )
        for s in [-1, 1]:
            ball((s * 0.236, -0.045, 0.475), (0.305, 0.22, 0.16), antique, 16, 7, rot=(0, 0, s * -11))
            ball(
                (0.035 * s, -0.228, 0.517 + 0.043 * s),
                (0.371, 0.093, 0.089),
                bronze if s == 1 else aged,
                16,
                7,
                rot=(0, -12 * s, 0),
            )
            ball((0.215 * s, -0.162, 0.61 + s * 0.034), (0.149, 0.086, 0.062), patina, 12)
            for i in range(3):
                ball(
                    (s * (0.316 + i * 0.011), -0.166 + i * 0.032, 0.611 + s * 0.03),
                    (0.029, 0.023, 0.02),
                    bronze,
                    7,
                    4,
                )
    with at(name="Hands"):
        for s in [-1, 1]:
            wire(
                [
                    (0.226 * s, 0, 1.17),
                    (0.294 * s, 0.008, 1.107),
                    (0.342 * s, -0.004, 1.008),
                    (0.368 * s, -0.021, 0.86),
                ],
                [0.09, 0.121, 0.097, 0.073],
                antique,
                12,
                axis=Y,
            )
            ring((s * 0.34, 0, 1.008), 0.113, 0.075, 0.057, bronze, 14, 0.01, khaki, rot=(0, -s * 16, 0))
        wire(
            [(-0.37, -0.02, 0.88), (-0.368, -0.119, 0.811), (-0.378, -0.234, 0.699), (-0.371, -0.293, 0.59)],
            [0.074, 0.081, 0.063, 0.054],
            antique,
            11,
            axis=X,
        )
        ball((-0.37, -0.303, 0.563), (0.073, 0.054, 0.099), bronze, 10)
        for i in range(4):
            ball((-0.417 + 0.033 * i, -0.342, 0.519), (0.018, 0.024, 0.072), bronze, 8, 4)
        wire(
            [(0.368, -0.023, 0.869), (0.362, -0.108, 0.782), (0.231, -0.192, 0.747), (0.097, -0.227, 0.724)],
            [0.074, 0.083, 0.071, 0.052],
            antique,
            12,
            axis=Z,
        )
        ball((0.021, -0.24, 0.721), (0.145, 0.073, 0.049), bronze, 12)
        for i in range(4):
            ball((-0.051, -0.273 + 0.026 * i, 0.745), (0.085, 0.015, 0.019), bronze, 7, 4)
    with at((0, -0.01, 1.433), name="Head"):
        cyl((0, 0.01, -0.172), 0.117, 0.243, antique, 16)
        bands(
            [
                [(x * w, y * d + cy, z) for x, y, _ in ringpts(1, 0, 18)]
                for z, w, d, cy in [
                    (-0.159, 0.056, 0.07, -0.084),
                    (-0.111, 0.133, 0.129, -0.05),
                    (-0.016, 0.175, 0.16, -0.029),
                    (0.116, 0.178, 0.166, -0.014),
                    (0.198, 0.168, 0.153, 0.008),
                    (0.24, 0.109, 0.129, 0.009),
                ]
            ],
            antique,
        )
        for s in [-1, 1]:
            ball((s * 0.181, -0.005, -0.026), (0.043, 0.061, 0.129), bronze, 10)
            ball((s * 0.197, -0.049, -0.007), (0.022, 0.019, 0.066), aged, 8)
            oval((s * 0.181, -0.037, -0.133), 0.035, 0.059, 0.009, bronze, 12, 5, (90, 0, 0))
            for z, c in [(0.063, aged), (0.017, soil)]:
                wire(
                    [
                        (
                            s * (0.027 + i * 0.016),
                            -0.191 + 0.043 * i / 6,
                            z + 0.019 * sin(pi * i / 6) * (1 if z > 0.04 else -0.63),
                        )
                        for i in range(7)
                    ],
                    0.009,
                    c,
                    6,
                    axis=Z,
                )
            ball((s * 0.072, -0.164, 0.023), (0.053, 0.019, 0.023), bronze, 9, 5)
        ball((0, -0.189, -0.009), (0.027, 0.037, 0.076), bronze, 10)
        ball((0, -0.209, -0.044), (0.041, 0.021, 0.022), bronze, 10, 4)
        ball((0, -0.184, -0.089), (0.055, 0.018, 0.014), aged, 10, 4)
        ball((0, -0.18, -0.104), (0.041, 0.015, 0.012), bronze, 10, 4)
        ball((0, -0.191, 0.099), 0.012, khaki, 8, 4)
        ball((0, 0.014, 0.177), (0.202, 0.18, 0.143), aged, 18, 8)
        for j in range(3):
            for i in range(14 - j * 2):
                t = (i + j * 0.5) * tau / (14 - j * 2)
                ball(
                    ((0.17 - 0.023 * j) * cos(t), (0.153 - 0.024 * j) * sin(t), 0.157 + 0.053 * j),
                    0.037,
                    antique if (i + j) % 4 else patina,
                    7,
                    4,
                )
        ball((0, 0, 0.329), (0.109, 0.107, 0.137), antique, 14)
        for z, r in [(0.301, 0.117), (0.374, 0.108), (0.409, 0.091)]:
            ring((0, 0, z), r, r * 0.65, 0.029, bronze, 16, 0.005)


def V13(style):
    profile = [
        (0.164, 0),
        (0.181, 0.021),
        (0.18, 0.056),
        (0.149, 0.078),
        (0.187, 0.126),
        (0.262, 0.238),
        (0.311, 0.373),
        (0.321, 0.489),
        (0.312, 0.581),
        (0.278, 0.648),
        (0.204, 0.702),
        (0.155, 0.741),
        (0.144, 0.797),
        (0.151, 0.892),
        (0.172, 0.935),
        (0.203, 0.959),
        (0.205, 0.984),
        (0.191, 1),
        (0.161, 1),
        (0.154, 0.978),
        (0.12, 0.909),
        (0.111, 0.805),
        (0.119, 0.739),
        (0.166, 0.68),
        (0.24, 0.616),
        (0.279, 0.557),
        (0.285, 0.462),
        (0.267, 0.343),
        (0.216, 0.218),
        (0.121, 0.111),
    ]
    lathe(
        profile,
        [navy, cream, navy] + [ART] * 13 + [navy, cream, ivory, tan] + [cream] * 9,
        48,
        False,
        cream,
        cream,
        True,
        off=-0.371,
    )
    for z, r in [(0.055, 0.18), (0.737, 0.162), (0.952, 0.202)]:
        oval((0, 0, z), r, r, 0.006, navy, 40, 6)


def V14(style):
    n = 10
    v = [(0, 0, -1.086)]
    for r, z, t in [(1, 0.016, 0), (0.987, 0.101, 0), (0.748, 0.382, pi / n), (0.432, 0.579, 0)]:
        v.extend(ringpts(r, z, n, t))
    f = []
    c = []
    shades = [
        [deep, emerald, jade, teal, aqua],
        [emerald, seafoam, ice, aqua, teal],
        [emerald, jade, seafoam, deep, aqua],
        [aqua, ice, emerald, seafoam, patina],
    ]
    for i in range(n):
        j = (i + 1) % n
        f.append((0, 1 + j, 1 + i))
        c.append(shades[0][i % 5])
        for k in range(3):
            l = 1 + k * n
            a, b, d, e = l + i, l + j, l + n + i, l + n + j
            f.extend([(a, b, d), (b, e, d)] if k != 2 else [(a, b, e), (a, e, d)])
            c.extend([shades[k + 1][(i + k) % 5], shades[k + 1][(i * 3 + 3) % 5]])
    f.append(tuple(range(31, 41)))
    c.append(seafoam)
    mesh(v, f, c)


def V15(style):
    import random

    rng = random.Random(120)
    for j in range(21):
        block(
            (rng.uniform(-0.012, 0.012), rng.uniform(-0.02, 0.02), j * 0.024),
            (1, 2.112, 0.0246),
            [sage, tan, khaki, cream][j % 4],
            0.002,
            earth if j % 3 == 0 else khaki,
            ART if j == 20 else cream,
            rot=(0, 0, rng.uniform(-1, 1)),
        )
    with at((0, 0, 0.24), name="Wrapper"):
        for y, w, c in [(0, 0.411, tan), (0, 0.36, ivory), (-0.188, 0.017, brass), (0.188, 0.017, brass)]:
            pathbox(
                [
                    (x, y, z)
                    for x, z in rounded(1.066 if c == tan else 1.088, 0.547 if c == tan else 0.568, 0.041)
                ],
                w,
                0.022,
                c,
                Y,
                True,
            )
