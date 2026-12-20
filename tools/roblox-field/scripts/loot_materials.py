"""Industrial Field loot. All moving components are static geometry."""

from loot_mesh import *


def M01(style):
    import random

    rng = random.Random(194)
    for i, (x, y, z, a) in enumerate(
        [
            (-0.521, 0.219, 0, 33),
            (0.365, 0.354, 0, -23),
            (-0.461, -0.405, 0, 83),
            (0.301, -0.342, 0, -41),
            (-0.218, 0.287, 0.13, 78),
            (0.495, -0.257, 0.134, 27),
            (-0.129, -0.328, 0.146, -34),
            (-0.329, 0.096, 0.271, 114),
            (0.168, 0.221, 0.299, -16),
            (0.041, 0.053, 0.399, 62),
            (0.69, 0.311, 0, -49),
        ]
    ):
        with at((x, y, z), rot=(0, 0, a), name="Bent_" + str(i + 1)):
            w = rng.uniform(0.34, 0.521)
            h = rng.uniform(0.61, 1.12)
            rows = [(-0.5, 0.17), (-0.346, 0.051), (-0.118, 0.015), (0.258, 0.031), (0.5, 0.202)]
            layers = []
            for j, (t, z1) in enumerate(rows):
                l = -w * rng.uniform(0.41, 0.65)
                r = w * rng.uniform(0.39, 0.62)
                layers.append(
                    [(l, h * t, z1), (r, h * t, z1), (r, h * t, z1 + 0.048), (l, h * t, z1 + 0.048)]
                )
            bands(layers, [[iron, slate, ART, slate]] * 4, iron, iron)
            if i % 3 == 0:
                cyl((0.081, 0, 0.071), 0.044, 0.016, iron, 10, 0.005, steel, coal)
    for x, y, a, w in [(0.31, -0.927, -28, 0.227), (-0.862, -0.663, 53, 0.219), (0.638, -0.813, 16, 0.113)]:
        block((x, y, 0.024), (w, 0.098, 0.048), iron, 0.011, gray, ART, rot=(0, 0, a))


def M02(style):
    for j in range(3):
        with at((0.022 * (j - 1), 0.021 * (j - 1), j * 0.212), (0, 0, [1, -3, 0][j]), "Plate_" + str(j + 1)):
            perforated(1.36, 2.04, 0.176, 0.524, 0.861, 0.057, gun, ART if j == 2 else gray, alu, 0.019)
            for x in (-0.524, 0.524):
                for y in (-0.861, 0.861):
                    ring((x, y, 0.096), 0.081, 0.057, 0.013, steel, 16, 0.004, silver, slate)
            if j < 2:
                block((0, 0, 0.103), (1.136, 1.822, 0.045), slate, 0.012)


def M03(style):
    for i, (x, z) in enumerate([(-0.276, 0.269), (0.276, 0.269), (0, 0.804)]):
        with at(name="Billet_" + str(i + 1)):
            block((x, 0, z), (0.544, 2.197, 0.537), steel, 0.044, silver, alu)
    for i, y in enumerate([-0.512, 0.492]):
        with at(name="Strapping"):
            pts = [
                (-0.504, y, -0.016),
                (0.504, y, -0.016),
                (0.573, y, 0.058),
                (0.573, y, 0.524),
                (0.318, y, 1.047),
                (0.239, y, 1.103),
                (-0.239, y, 1.103),
                (-0.318, y, 1.047),
                (-0.573, y, 0.524),
                (-0.573, y, 0.058),
            ]
            pathbox(pts, 0.179, 0.054, gray, Y, True, steel)


def M04(style):
    with at(name="Loops"):
        for j in range(8):
            q = j * tau / 8

            def end(t):
                return (
                    0.478 * sin(t) * (1 - 0.84 * sin(t) ** 2) + 0.102 * cos(q) + 0.022 * cos(t * 4 + q),
                    1.124 * cos(t) + 0.066 * sin(3 * q) + 0.056 * cos(q) * cos(t),
                    0.184 + 0.119 * sin(q) + 0.032 * sin(3 * t + q),
                )

            wire([end(i * tau / 48) for i in range(48)], 0.037, [copper, clay, peach, copper][j % 4], 8, True)
        for s in [-1, 1]:
            wire(
                [
                    (s * x, s * y, z)
                    for x, y, z in [
                        (0, 0, 0.218),
                        (0.319, 0.419, 0.147),
                        (0.484, 0.721, 0.073),
                        (0.539, 0.973, 0.051),
                        (0.513, 1.157, 0.054),
                    ]
                ],
                0.038,
                copper,
                8,
            )
    with at(name="Tie"):
        wire(
            [
                (0.243 * cos(i * pi / 9), -0.233 + 0.0049 * i, 0.181 + 0.195 * sin(i * pi / 9))
                for i in range(94)
            ],
            0.047,
            copper,
            9,
            axis=Y,
        )


def M05(style):
    with at(name="Cable"):
        for z in [0.064, 0.195, 0.326, 0.457]:
            for r in [0.691, 0.827, 0.963]:
                oval(
                    (0, 0, z),
                    r,
                    r,
                    0.068,
                    (
                        red
                        if (r == 0.827 and z == 0.457) or (r == 0.963 and z == 0.195)
                        else [ink, coal, black, coal][round((z - 0.064) / 0.131)]
                    ),
                    36,
                    8,
                )
    with at(name="Ties"):
        for a in (43, 137, 229, 311):
            with at(rot=(0, 0, a)):
                oval((0.827, 0, 0.263), 0.251, 0.303, 0.037, black, 18, 7, (90, 0, 0))
    with at(name="Leads"):
        for s in [-1, 1]:
            wire(
                [
                    (s * x, y, z)
                    for x, y, z in [
                        (0.69, 0.685, 0.211),
                        (0.988, 0.274, 0.14),
                        (1.087, -0.093, 0.077),
                        (1.056, -0.465, 0.064),
                        (0.921, -0.806, 0.069),
                    ]
                ],
                0.06,
                ink,
                8,
            )
            for j in [-1, 1]:
                a = (s * 0.928, -0.771, 0.062)
                b = (s * (0.724 + 0.099 * j), -1.185 - 0.069 * j, 0.044)
                wire([a, (s * (0.851 + 0.054 * j), -0.959, 0.052), b], 0.034, red if j == 1 else cobalt, 8)
                rod(b, (b[0] - 0.069 * s, b[1] - 0.116, 0.032), 0.021, copper, 8)


def chip(p, w, d, count, c=ink):
    with at(p):
        block((0, 0, 0.062), (w, d, 0.102), c, 0.014, slate)
        for i in range(count):
            x = (i - (count - 1) / 2) * w / count
            for s in [-1, 1]:
                pathbox(
                    [
                        (x, s * d * 0.41, 0.07),
                        (x, s * (d * 0.5 + 0.028), 0.063),
                        (x, s * (d * 0.5 + 0.039), 0.002),
                        (x, s * (d * 0.5 + 0.072), 0),
                    ],
                    min(w * 0.57 / count, 0.032),
                    0.017,
                    steel,
                    X,
                )
        cyl((-0.33 * w, -0.239 * d, 0.114), 0.02, 0.005, gray, 9)


def cap(p, r, h, rot=O):
    with at(p, rot):
        cyl(O, r, h, cobalt, 18, 0.014, sky, steel)
        for z in [-0.38 * h, 0.378 * h]:
            ring((0, 0, z), r + 0.004, r - 0.008, 0.026, navy, 18)
        block((0, 0, h / 2 + 0.002), (0.012, r * 1.5, 0.006), iron)
        for s in [-1, 1]:
            rod((s * r * 0.436, 0, -h / 2), (s * r * 0.436, 0, -h / 2 - 0.157), 0.009, steel, 7)


def M06(style):
    block((0, 0.26, 0.055), (1.73, 1.261, 0.094), iron, 0.011, steel, gray)
    for x in [-0.765, 0.765]:
        for y in [-0.28, 0.793]:
            screw(x, y, 0.109, 0.048)
    with at(name="Modules"):
        chip((0.214, 0.091, 0.113), 0.44, 0.222, 6)
        cap((-0.301, 0.544, 0.435), 0.169, 0.619)
        cap((0.26, 0.416, 0.229), 0.118, 0.382, (0, -90, 0))
        block((-0.573, 0.135, 0.288), (0.158, 0.339, 0.357), steel, 0.026, silver, r=0.068)
        block((0.119, 0.753, 0.276), (0.249, 0.125, 0.341), coal, 0.023, iron)
        block((0.665, 0.658, 0.206), (0.259, 0.31, 0.207), green, 0.032, leaf)
        block((-0.579, -0.218, 0.193), (0.236, 0.188, 0.2), gray, 0.021, steel)
        block((-0.567, -0.313, 0.204), (0.083, 0.012, 0.063), black)
        for i in range(3):
            rod((-0.359 + i * 0.084, 0.242, 0.143), (-0.359 + i * 0.084, 0.07, 0.143), 0.03, honey, 8)
            rod((0.595 + i * 0.056, 0.592, 0.223), (0.595 + i * 0.056, 0.373, 0.135), 0.013, steel, 7)
        for i in range(5):
            block(
                (-0.364 + i * 0.146, -0.208, 0.139),
                (0.091, 0.087, 0.057),
                [green, gold, slate, ink, cream][i],
                0.01,
            )
    with at(name="Loose"):
        chip((-0.525, -0.655, 0.023), 0.551, 0.247, 7)
        chip((1.041, 0.307, 0.034), 0.264, 0.151, 4)
        block((0.054, -0.768, 0.067), (0.193, 0.153, 0.117), cobalt, 0.014, sky)
        for i in [-1, 1]:
            rod((0.049 * i + 0.054, -0.798, 0.053), (0.049 * i + 0.054, -1.063, 0.027), 0.016, steel)
        for x, y, a in [(1.063, -0.441, -16), (0.74, -0.226, 64)]:
            with at((x, y, 0.081), rot=(0, 0, a)):
                cyl(O, 0.071, 0.335, tan, 14, 0.018, cream, rot=(90, 0, 0))
                for j, c in enumerate([red, green, brass, brown]):
                    cyl((0, -0.09 + j * 0.056, 0), 0.072, 0.017, c, 14, rot=(90, 0, 0))
                wire(
                    [
                        (-0.031, -0.308, -0.051),
                        (-0.031, -0.256, 0.009),
                        (0, -0.212, 0),
                        (0, 0.223, 0),
                        (0.052, 0.276, -0.051),
                    ],
                    0.012,
                    steel,
                    7,
                    axis=X,
                )


def M07(style):
    perforated(1.823, 1.619, 0.074, 0.803, 0.714, 0.041, pine, ART, green, 0.012)
    for x in [-0.803, 0.803]:
        for y in [-0.714, 0.714]:
            ring((x, y, 0.049), 0.063, 0.041, 0.009, tan, 16)
    for x, n in [(-0.328, 10), (0.354, 9)]:
        w = n * 0.059
        block((x, -0.865, 0), (w, 0.129, 0.073), green, 0.008)
        for j in range(n):
            block((x - w / 2 + 0.033 + j * 0.058, -0.85, 0.038), (0.041, 0.127, 0.012), honey, 0.004)
    with at(name="Integrated"):
        chip((0, 0.14, 0.042), 0.519, 0.478, 10)
        for s in [-1, 1]:
            for j in range(10):
                y = -0.08 + j * 0.049
                pathbox(
                    [(0.211 * s, y, 0.111), (0.286 * s, y, 0.111), (0.302 * s, y, 0.05), (0.34 * s, y, 0.05)],
                    0.023,
                    0.016,
                    steel,
                    Y,
                )
        for x, y, w, a in [
            (-0.338, -0.447, 0.48, 0),
            (0.146, 0.613, 0.469, 0),
            (0.622, 0.159, 0.318, 90),
            (-0.672, 0.093, 0.277, 90),
        ]:
            with at((x, y, 0.043), rot=(0, 0, a)):
                chip(O, w, 0.177, 7)
        block((-0.488, 0.375, 0.117), (0.189, 0.32, 0.149), gray, 0.021, silver, r=0.074)
        for i in range(9):
            x = 0.229 + i * 0.062
            block((x, -0.449, 0.074), (0.039, 0.158, 0.065), khaki if i % 2 else slate, 0.008, steel)
        for i in range(4):
            cyl((-0.673 + i * 0.123, 0.604, 0.063), 0.039, 0.047, brass, 10, 0.009, honey)
        for x, y in [(0.566, 0.622), (0.687, -0.174), (-0.748, -0.31), (-0.295, 0.536)]:
            block((x, y, 0.076), (0.118, 0.067, 0.073), slate, 0.009, silver)


def M08(style):
    for i, (x, y) in enumerate(
        [(-0.517, 0.141), (-0.016, 0.142), (-0.573, -0.324), (-0.064, -0.336), (0.571, -0.498)]
    ):
        with at(
            (x, y, 0.554 if i != 4 else 0.222), (90, 0, -23) if i == 4 else (0, 0, 18), "Cell_" + str(i + 1)
        ):
            cyl(O, 0.225, 1.045, coal, 24, 0.018, slate)
            cyl((0, 0, 0.363), 0.228, 0.325, gold if i != 0 else slate, 24, 0.011, honey if i != 0 else gray)
            ring((0, 0, 0.527), 0.218, 0.171, 0.022, brass if i else iron, 24, 0.007, sun if i else gray)
            cyl((0, 0, 0.531), 0.165, 0.024, steel, 22, 0.009, silver)
            cyl((0, 0, 0.556), 0.086, 0.056, gray, 20, 0.009, silver, steel)
            cyl((0, 0, -0.521), 0.187, 0.027, iron, 20, 0.008, gray)
            for w, h in [(0.116, 0.023), (0.023, 0.119)]:
                block((0, -0.229, 0.365), (w, 0.009, h), black)


def M09(style):
    block((0, 0, 0.557), (1.332, 1.82, 1.109), coal, 0.041, slate)
    for z in [0.073, 1.043]:
        block((0, 0, z), (1.423, 1.878, 0.139), ink, 0.023, slate)
    block((0, 0, 1.135), (1.444, 1.931, 0.126), coal, 0.023, iron)
    with at(name="Cover"):
        block((-0.151, 0, 1.244), (0.948, 1.816, 0.115), slate, 0.021, iron)
        for i in [-1, 1]:
            cyl((0.528, 0.721 * i, 1.243), 0.123, 0.09, iron, 14, 0.013, steel)
            cyl(
                (0.528, 0.721 * i, 1.339),
                0.096,
                0.173,
                red if i > 0 else gray,
                14,
                0.013,
                coral if i > 0 else steel,
            )
            block(
                (-0.282, i * 0.526, 1.309),
                (0.339, 0.622, 0.021),
                wine if i > 0 else iron,
                0.009,
                slate,
                red if i > 0 else steel,
            )
            block((-0.306, i * 0.526, 1.323), (0.047, 0.354, 0.012), (wine if i > 0 else gray))
            block((0.289, i * 0.395, 1.329), (0.493, 0.091, 0.068), ink, 0.015, gray)
        block((0.503, 0, 1.329), (0.116, 0.862, 0.068), slate, 0.013, gray)
    with at(name="Label"):
        block((0.673, 0, 0.61), (0.021, 1.393, 0.529), gray, 0.01)
        block((0.687, -0.347, 0.738), (0.011, 0.587, 0.142), wine)
        for j in range(3):
            block((0.687, -0.426, 0.577 - 0.063 * j), (0.012, 0.411 - j * 0.066, 0.028), slate)
        block((0.687, 0.411, 0.461), (0.011, 0.393, 0.084), steel)
        for i in [-1, 1]:
            block((0, 0.913 * i, 0.803), (0.518, 0.052, 0.097), black, 0.011, slate)
            for j in range(6):
                block((-0.546 + 0.206 * j, 0.923 * i, 0.173), (0.129, 0.051, 0.072), slate, 0.012, iron)


def M10(style):
    count = 18

    def gear_layer(z, b):
        return [
            ((r - b) * cos(t), (r - b) * sin(t), z)
            for j in range(count)
            for off, r in [(-0.458, 0.829), (-0.248, 0.829), (-0.183, 1), (0.183, 1), (0.248, 0.829)]
            for t in [(j + off) * tau / count]
        ]

    n = count * 5
    bands(
        [
            gear_layer(-0.157, 0.013),
            gear_layer(-0.139, 0),
            gear_layer(0.139, 0),
            gear_layer(0.157, 0.013),
            ringpts(0.709, 0.157, n, -0.458 * tau / count),
            ringpts(0.694, 0.143, n, -0.458 * tau / count),
            ringpts(0.694, -0.157, n, -0.458 * tau / count),
        ],
        [gray, iron, steel, gray, alu, slate, iron],
        closed=True,
    )
    ring((0, 0, -0.036), 0.697, 0.399, 0.239, iron, 44, 0.019, gray)
    ring((0, 0, 0.097), 0.681, 0.426, 0.029, gray, 40, 0.012, steel)
    with at(name="Hub"):
        a = 0.205
        inner = [
            (0.288 * cos(t), 0.288 * sin(t)) for i in range(39) for t in [pi / 2 + a + i * (tau - 2 * a) / 38]
        ]
        inner.extend([(0.059, 0.36), (-0.059, 0.36)])
        n = len(inner)
        bands(
            [
                ringpts(0.441, -0.157, n, pi / 2 + a),
                ringpts(0.441, 0.138, n, pi / 2 + a),
                ringpts(0.424, 0.166, n, pi / 2 + a),
                [(x, y, 0.166) for x, y in inner],
                [(x, y, -0.157) for x, y in inner],
            ],
            [iron, steel, gray, slate, iron],
            closed=True,
        )


def M11(style):
    ring(O, 1, 0.843, 0.385, gray, 48, 0.032, silver, iron)
    ring(O, 0.61, 0.457, 0.385, gray, 48, 0.032, silver, iron)
    ring((0, 0, -0.081), 0.853, 0.598, 0.196, coal, 44, 0.019, slate)
    ring((0, 0, 0.037), 0.829, 0.625, 0.059, slate, 44, 0.012, iron)
    with at(name="Rolling_elements"):
        for i in range(15):
            t = i * tau / 15
            ball((0.725 * cos(t), 0.725 * sin(t), 0.081), 0.112, steel, 12, 8)


def M12(style):
    with at(name="Fasteners"):
        for x, y, z, a, tilt in [(0.029, 0.213, 0.207, -12, 0), (0.028, 0.132, 0.456, 72, 12)]:
            with at((x, y, z), rot=(0, tilt, a)):
                cyl(O, 0.126, 1.612, iron, 18, 0.012, steel, rot=(0, 90, 0))
                for j in range(23):
                    cyl((-0.784 + j * 0.064, 0, 0), 0.151, 0.057, gray, 14, 0.022, steel, rot=(0, 90, 0))
                for s in ([-1, 1] if a < 0 else [1]):
                    cyl((s * 0.809, 0, 0), 0.264, 0.232, gray, 6, 0.033, steel, rot=(0, 90, 0))
    with at(name="Hardware"):
        for x, y in [(-0.737, -0.487), (0.524, -0.632)]:
            ring((x, y, 0.092), 0.266, 0.143, 0.185, gray, 6, 0.024, steel, slate)
            for j in range(3):
                ring((x, y, 0.039 + j * 0.049), 0.151, 0.114, 0.031, iron, 16, 0.009, gray)
        ring((-0.178, -0.742, 0.037), 0.227, 0.138, 0.065, steel, 26, 0.012, silver, iron)


def folded(fabric):
    for j in range(2):
        color = [tan, sage][j] if fabric else coal
        rim = [khaki, olive][j] if fabric else ink
        with at((0, 0, j * 0.436), rot=(0, 0, -3 * j), name="Fold_" + str(j + 1)):
            pts = [(-0.692, 0.029), (-0.384, 0.022), (0, 0.02), (0.42, 0.023), (0.654, 0.029)]
            pts.extend(
                [(0.654 + 0.182 * cos(i * pi / 12), 0.211 + 0.182 * sin(i * pi / 12)) for i in range(-5, 7)]
            )
            pts.extend([(0.368, 0.411), (0.126, 0.428), (-0.158, 0.422), (-0.441, 0.409), (-0.664, 0.393)])
            pts.extend(
                [(-0.664 + 0.122 * cos(i * pi / 12), 0.271 + 0.122 * sin(i * pi / 12)) for i in range(7, 19)]
            )
            pts.extend([(-0.36, 0.146), (0.037, 0.145), (0.38, 0.148), (0.6, 0.15)])
            pts.extend(
                [(0.6 + 0.061 * cos(i * pi / 10), 0.211 + 0.061 * sin(i * pi / 10)) for i in range(-4, 6)]
            )
            pts.extend([(0.32, 0.276), (0.0, 0.272), (-0.295, 0.274), (-0.608, 0.271)])
            profile = []
            for i, (y, z) in enumerate(pts):
                a = pts[max(0, i - 1)]
                b = pts[min(i + 1, len(pts) - 1)]
                vec = V((0, b[0] - a[0], b[1] - a[1])).normalized()
                profile.append((V((0, y, z)), X.cross(vec)))
            layers = []
            for k in range(15):
                u = k / 7 - 1

                def sample(p, v, s):
                    a = p + v * s * (0.056 if fabric else 0.048)
                    a.z += (
                        max(0, a.z - 0.243)
                        * (0.359 if fabric else 0.204)
                        * (1 - u * u)
                        * (1 - (a.y / 0.862) ** 2)
                    )
                    a.x = 0.768 * u * (0.991 + 0.009 * sin(a.y * 9 + j))
                    a.y += 0.019 * cos(5 * u + j)
                    a.z += 0.012 * sin(4 * u + j)
                    return a

                layers.append(
                    [sample(p, v, 1) for p, v in profile] + [sample(p, v, -1) for p, v in profile[::-1]]
                )
            bands(layers, color, rim, rim)
            if fabric:
                for side in [0, 14]:
                    wire([p for p in layers[side][6:23]], 0.009, khaki if j else earth, 6, axis=X)
    if not fabric:
        with at(name="Keeper"):
            pathbox(
                [(0.251, y, z + 0.457) for y, z in rounded(1.777, 1.002, 0.201, 6)],
                0.166,
                0.052,
                soil,
                X,
                True,
                iron,
            )
    else:
        with at(name="Turnback"):
            layers = []
            for i in range(14):
                u = i / 13
                x = 1.523 * u - 0.761
                y = 0.311 - 0.486 * u + 0.097 * sin(tau * u)
                z = 0.939 + 0.097 * sin(pi * u)
                layers.append(
                    [
                        (x, y, z + 0.048),
                        (x, y + 0.123, z + 0.033),
                        (x, 0.698, 0.923),
                        (x, 0.81, 0.882),
                        (x, 0.84, 0.821),
                        (x, 0.774, 0.849),
                        (x, 0.65, 0.862),
                        (x, y + 0.127, z - 0.024),
                        (x, y, z - 0.015),
                    ]
                )
            bands(layers, cream, khaki, khaki)
            wire([V(layer[0]) + V((0, 0.022, 0.003)) for layer in layers], 0.008, khaki, 6, axis=Z)


def M13(style):
    folded(False)


def M14(style):
    folded(True)


def M15(style):
    import random

    rng = random.Random(66)
    layers = []
    for j in range(24):
        y = (j / 23 - 0.5) * 2.206
        pts = []
        for i in range(90):
            a = i * tau / 36
            r = 0.177 + 0.00338 * i
            t = -pi / 2 - a
            x, z = r * cos(t), r * sin(t)
            pts.append((V((x, y, z)), V((cos(t), 0, sin(t)))))
        layers.append([p + n * 0.051 for p, n in pts] + [p - n * 0.051 for p, n in pts[::-1]])
    bands(layers, hide, brown, sienna)
    with at(name="Loose_edge"):
        layers = []
        for j in range(24):
            y = (j / 23 - 0.5) * 2.175
            x = 0.648 + rng.uniform(-0.046, 0.038)
            layers.append(
                [
                    (-0.174, y, -0.51),
                    (0.112, y, -0.535),
                    (0.476, y, -0.512),
                    (x, y, -0.521),
                    (x, y, -0.462),
                    (0.457, y, -0.456),
                    (0.143, y, -0.477),
                    (-0.174, y, -0.452),
                ]
            )
        bands(layers, hide, brown, brown)
        layers = []
        for j in range(24):
            y = (j / 23 - 0.5) * 2.194
            t = 0.373 + 0.086 * sin(y * 4) + rng.uniform(-0.084, 0.082)
            row = [
                (r * cos(a), y, r * sin(a))
                for r, order in [(0.494, range(8)), (0.436, range(7, -1, -1))]
                for i in order
                for a in [t + (2.8 - t) * i / 7]
            ]
            layers.append(row)
        bands(layers, hide, sienna, brown)
    with at(name="Lacing"):
        for y in [-0.041, 0.042]:
            oval((0, y, -0.009), 0.511, 0.539, 0.039, bark, 28, 7, (90, 0, 0))
        wire(
            [(0.339, -0.093, 0.4), (0.449, -0.067, 0.314), (0.436, 0.103, 0.293), (0.405, 0.176, 0.369)],
            0.032,
            clay,
            7,
            axis=Z,
        )


def M16(style):
    ring(O, 0.904, 0.592, 0.618, gray, 48, 0.015, steel, iron)
    ring(O, 0.594, 0.514, 0.616, khaki, 48, 0.011, tan, bark)
    for r in [0.649, 0.724, 0.771, 0.824, 0.866]:
        ring((0, 0, 0.31), r, r - 0.007, 0.004, iron, 44)
    with at(name="Torn_strip"):
        layers = []
        for j in range(19):
            u = j / 9 - 1
            y = -1.303 + 0.037 * cos(j * 2.53)
            pts = [
                (-0.899, 0.252),
                (-0.918, 0.062),
                (-0.927, -0.091),
                (-0.989, -0.219),
                (-1.089, -0.278),
                (-1.189, -0.291),
                (y, -0.273 + 0.01 * cos(j * 2)),
            ]
            layers.append(
                [
                    (
                        0.256 * u,
                        y0 + 0.036 * u * u + 0.014 * s * max(0, min(1, 3 * (z + 0.25))),
                        z + 0.013 * s * max(0, min(1, 3 * (0.15 - z))) + 0.007 * sin(u * 6),
                    )
                    for s, seq in [(1, pts), (-1, pts[::-1])]
                    for y0, z in seq
                ]
            )
        bands(layers, steel, iron, gray)


def M17(style):
    bands(
        [
            [(x + dx, y, z) for x, y in rounded(w, d, r, 4)]
            for w, d, z, r, dx in [
                (0.86, 0.39, 0, 0.078, 0),
                (0.942, 0.477, 0.057, 0.09, 0),
                (0.942, 0.477, 1.239, 0.091, 0),
                (0.911, 0.449, 1.339, 0.087, 0),
                (0.426, 0.416, 1.623, 0.116, -0.214),
                (0.388, 0.375, 1.646, 0.134, -0.218),
            ]
        ],
        [cobalt, navy, cobalt, cobalt, navy],
        navy,
        navy,
    )
    with at(name="Grip"):
        for s in [-1, 1]:
            for j in range(4):
                block((s * 0.427, 0, 0.383 + j * 0.196), (0.136, 0.486, 0.098), navy, 0.023, cobalt, r=0.058)
        block((0, -0.241, 0.652), (0.722, 0.031, 1.101), night, 0.014, gun, r=0.042)
        block((0, -0.263, 0.654), (0.647, 0.981, 0.021), gun, 0.009, navy, ART, r=0.052, rot=(90, 0, 0))
    with at((-0.216, 0, 1.703), name="Cap"):
        cyl((0, 0, -0.066), 0.185, 0.137, night, 24, 0.021, navy)
        cyl((0, 0, 0.032), 0.201, 0.209, mustard, 28, 0.016, sun, honey)
        for i in range(27):
            with at(rot=(0, 0, i * 360 / 27)):
                block((0.204, 0, 0.032), (0.014, 0.017, 0.154), gold)


def M18(style):
    def level(x, y):
        return 0.067 + 0.071 * (x / 1.41) ** 4 + 0.041 * sin(x * 4 + y) * cos(y * 2) + 0.044 * y * y

    rows = []
    for j in range(29):
        x = 2.717 * (j / 28 - 0.5)
        rows.append(
            [
                (x, y, level(x, y) + 0.035 * s)
                for s, ns in [(1, range(15)), (-1, range(14, -1, -1))]
                for i in ns
                for y in [(i / 14 - 0.5) * (1.721 + 0.052 * sin(6 * x))]
            ]
        )
    bands(rows, olive, moss, moss)
    for s in [-1, 1]:
        wire(
            [(x, s * 0.801, level(x, s * 0.801) + 0.037) for x in [-1.3 + i * 2.6 / 28 for i in range(29)]],
            0.014,
            earth,
            6,
        )
        wire(
            [(s * 1.304, y, level(s * 1.304, y) + 0.033) for y in [-0.8 + i * 0.114 for i in range(15)]],
            0.017,
            moss,
            6,
        )
        block((s * 1.456, 0.153, 0.124), (0.347, 0.186, 0.043), moss, 0.018, olive, rot=(0, 0, 8 * s))
    with at((-0.693, 0.012, 0.18), name="Wrench"):
        block((0, -0.04, 0), (0.122, 0.942, 0.065), gray, 0.018, silver)
        block((0, -0.006, 0.031), (0.059, 0.781, 0.013), iron, 0.004)
        ring((0, -0.534, 0), 0.143, 0.079, 0.084, steel, 12, 0.012, silver, iron)
        flat(
            [
                (-0.065, 0.337),
                (-0.188, 0.478),
                (-0.157, 0.624),
                (-0.077, 0.67),
                (-0.088, 0.511),
                (0.046, 0.469),
                (0.099, 0.519),
                (0.091, 0.649),
                (0.181, 0.583),
                (0.178, 0.438),
                (0.053, 0.331),
            ],
            0,
            0.08,
            iron,
            steel,
        )
    with at((-0.246, 0.057, 0.211), name="Driver"):
        cyl((0, 0.255, 0), 0.033, 0.741, steel, 10, rot=(90, 0, 0))
        block((0, 0.628, 0), (0.089, 0.147, 0.024), iron, 0.007, steel)
        cyl((0, -0.381, 0), 0.101, 0.579, coal, 12, 0.031, iron, rot=(90, 0, 0))
        for y in [-0.643, -0.125]:
            cyl((0, y, 0), 0.106, 0.074, gold, 12, 0.011, sun, rot=(90, 0, 0))
    for j, x in enumerate([0.228, 0.811]):
        with at((x, 0.072, 0.19), name="Pliers_" + str(j + 1)):
            for s in [-1, 1]:
                wire(
                    [
                        (s * 0.164, -0.702, 0.043),
                        (s * 0.173, -0.591, 0.051),
                        (s * 0.131, -0.279, 0.033),
                        (s * 0.054, -0.081, 0.012),
                        (0, 0.085, 0.012),
                    ],
                    [0.057, 0.072, 0.077, 0.071, 0.051],
                    ink if j else gold,
                    9,
                )
                points = [
                    (0.007, 0.093),
                    (0.111, 0.067),
                    (0.154, 0.278),
                    (0.093, 0.381),
                    (0.042, 0.601 if j else 0.469),
                    (0.009, 0.599 if j else 0.481),
                    (0.042, 0.249),
                ]
                flat([(s * u, v) for u, v in points], 0.039, 0.078, iron, steel)
            cyl((0, 0.128, 0.061), 0.119, 0.089, gray, 14, 0.011, silver)
            cyl((0, 0.128, 0.111), 0.039, 0.023, iron, 12, 0.006, steel)
    with at(name="Tool_loops"):
        for x, w in [(-0.693, 0.129), (-0.246, 0.139), (0.228, 0.264), (0.811, 0.266)]:
            pathbox(
                [(x + w * cos(t), -0.174, 0.125 + 0.202 * sin(t)) for t in [i * pi / 12 for i in range(13)]],
                0.198,
                0.036,
                olive,
                Y,
                False,
                khaki,
            )
        for y in (-0.43, 0.421):
            screw(-1.102, y, 0.16, 0.049)


def perforated(w, d, h, x, y, r, side, top, edge, b):
    """Tessellate the two faces together with four circular openings."""
    from mathutils.geometry import tessellate_polygon

    outline = rounded(w - 2 * b, d - 2 * b, 0.029, 2)
    loops = [outline]
    for sx in [-1, 1]:
        for sy in [-1, 1]:
            loops.append(
                [(sx * x + r * cos(t), sy * y - r * sin(t)) for t in [i * tau / 16 for i in range(16)]]
            )
    faces = tessellate_polygon([[V((u, v, 0)) for u, v in path] for path in loops])
    coords = sum(loops, [])
    n = len(coords)
    vertices = [(u, v, s * h / 2) for s in [1, -1] for u, v in coords]
    fs = []
    cs = []
    us = []
    for face in faces:
        fs.extend([face, [i + n for i in face]])
        cs.extend([top, side])
        us.extend([[(0.5 + coords[i][0] / w, 0.5 + coords[i][1] / d) for i in face], None])
    for k in range(4):
        j = len(outline) + 16 * k
        for i in range(16):
            a = j + i
            t = j + (i + 1) % 16
            fs.append([a, t, t + n, a + n])
            cs.append(ink)
            us.append(None)
    N = len(outline)
    for s in [-1, 1]:
        vertices.extend((u, v, s * (h / 2 - b)) for u, v in rounded(w, d, 0.029 + b, 2))
    for a, t, c in [(0, 2 * n, edge), (2 * n, 2 * n + N, side), (2 * n + N, n, edge)]:
        for i in range(N):
            j = (i + 1) % N
            fs.append([a + i, a + j, t + j, t + i])
            cs.append(c)
            us.append(None)
    mesh(vertices, fs, cs, us)
