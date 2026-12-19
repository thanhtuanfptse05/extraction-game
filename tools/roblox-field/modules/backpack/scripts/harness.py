from shape import *
import shape

WORN = False


def fit_clearance():
    """Leave relief at the corners of the 2 x 1 x 2 stud standing torso."""
    for ob in shape.LOW.objects:
        if ob.name.startswith(
            ("Shoulder • padded", "Shoulder • reinforcement", "Drink tube • clear", "Yoke • flare")
        ):
            for v in ob.data.vertices:
                x, y, z = v.co
                if z > 3.8:
                    d = max(0, 1 - abs(abs(y) - 0.5) * 4.3)
                    v.co.z += 0.057 * d
        if ob.name.startswith(("Shoulder • return", "Sling • lower webbing")):
            for v in ob.data.vertices:
                x, y, z = v.co
                if abs(x) > 0.92:
                    v.co.x += 0.056 * (1 if x > 0 else -1)
        if ob.name.startswith(("Hip • padded wing", "Hip • belt")):
            for v in ob.data.vertices:
                x, y, z = v.co
                if abs(x) > 0.75:
                    v.co.x += 0.046 * (1 if x > 0 else -1)
                    if y > 0.32:
                        v.co.y += 0.065
        ob.data.update()


def rest(n, w):
    """Relax empty straps into the silhouette in the plate. Keep shoulder contacts."""
    if WORN:
        return
    if n >= 10:
        return
    compression = {1: 0.77, 3: 0.80, 4: 0.88, 5: 0.77, 7: 0.86, 8: 0.82, 9: 1}[n]
    for ob in shape.LOW.objects:
        key = ob.name.split(" •")[0]
        if key not in ("Shoulder", "Sternum", "Hip"):
            continue
        for v in ob.data.vertices:
            x, y, z = v.co
            k = max(0, min(1, (0.53 - y) / 0.89))
            if key == "Hip":
                factor = {7: 0.902, 8: 0.858, 9: 1}[n]
                v.co.x = x * factor
                v.co.y = 0.518 + (y - 0.518) * factor
                continue
            v.co.x = x * (1 - (1 - compression) * k)
            v.co.y = 0.5 + (y - 0.5) * compression


def carry(y, z, w=0.39, mat=WEB):
    tape(
        "Lift loop",
        [(x, y, h) for x, _, h in arch(0, y, z - 0.07, z + 0.144, w, 0.112)],
        0.09,
        mat,
        Y,
        0.036,
    )


def harness(n, top, bottom, w, hip=False, loop=False):
    """The shoulder pads bridge the R15 shoulders. Lower ends shown unloaded."""
    colour = UNDER
    shoulder = CLOTH if n in (5, 8, 9, 13, 16, 17, 19, 21, 23, 24) else EDGING
    slim = n == 1
    a = 0.57 if slim else 0.68
    foot = max(2.04, bottom + 0.21)
    for s in [-1, 1]:
        inn = s * min(0.38, w * 0.31)
        pouch(
            "Air channel • lumbar pad",
            inn,
            0.571,
            max(bottom + 0.15, 2.16),
            min(w * 0.4, 0.40),
            0.122,
            min(1.47, top - max(bottom + 0.15, 2.16) - 0.095),
            0.057,
            UNDER,
            1,
        )
        p = [
            (inn, 0.651, top - 0.17),
            (s * 0.505, 0.524, max(4.018, top - 0.028)),
            (s * a, 0.352, 4.077),
            (s * (a + 0.028), 0.10, 4.129),
            (s * (a + 0.034), -0.293, 4.117),
            (s * (a + 0.042), -0.503, 4.058),
            (s * (a + 0.052), -0.591, 3.915),
            (s * (a + 0.069), -0.629, 3.687),
            (s * (a + 0.093), -0.642, 3.17),
            (s * (a + 0.117), -0.593, 2.987),
        ]
        widths = [0.152, 0.181, 0.224, 0.231, 0.234, 0.223, 0.21, 0.194, 0.172, 0.131]
        if slim:
            widths = [t * 0.81 for t in widths]
        strap("Shoulder • padded arc", p, widths, shoulder, 0.087 if not slim else 0.065)
        strap(
            "Shoulder • reinforcement",
            [
                (x, y + dy, z + dz)
                for (x, y, z), (dy, dz) in zip(
                    p[1:],
                    [
                        (0, 0.043),
                        (0, 0.045),
                        (0, 0.046),
                        (0, 0.046),
                        (-0.019, 0.04),
                        (-0.04, 0.022),
                        (-0.046, 0.002),
                        (-0.045, 0),
                        (-0.043, 0),
                    ],
                )
            ],
            0.101,
            colour,
            0.014,
        )
        x = s * (a + 0.117)
        box("Shoulder • adjuster", (x, -0.596, 2.98), (0.149, 0.095, 0.11), CLIP)
        if WORN:
            strap(
                "Shoulder • return",
                [
                    (x, -0.598, 3.01),
                    (s * 0.886, -0.574, 2.77),
                    (s * 1.01, -0.549, 2.572),
                    (s * 1.055, -0.398, 2.421),
                    (s * 1.057, 0.265, foot + 0.128),
                    (s * 1.04, 0.502, foot + 0.02),
                    (s * 0.819, 0.584, foot),
                    (s * w * 0.4, 0.679, foot),
                ],
                0.078,
                colour,
                0.029,
            )
        else:
            strap(
                "Shoulder • return",
                [
                    (x, -0.598, 3.01),
                    (x, -0.561, 2.848),
                    (x * 0.937, -0.397, 2.614),
                    (x * 0.819, -0.193, 2.445),
                    (x * 0.733, 0.208, foot + 0.058),
                    (s * w * 0.38, 0.485, foot),
                    (s * w * 0.38, 0.669, foot),
                ],
                0.074,
                colour,
                0.026,
            )
        strap(
            "Shoulder • loose end",
            [
                (x, -0.614, 2.989),
                (s * (a + 0.139), -0.647, 2.726),
                (s * (a + 0.162), -0.693, 2.475),
                (s * (a + 0.119), -0.849, 2.263 if n != 4 else 2.171),
            ],
            0.084,
            colour,
            0.024,
        )
    tape(
        "Sternum • cross strap",
        [(-a - 0.08, -0.652, 3.51), (0, -0.667, 3.51), (a + 0.08, -0.652, 3.51)],
        0.08,
        colour,
        t=0.03,
    )
    box("Sternum • latch", (0.17, -0.68, 3.51), (0.16, 0.06, 0.103), CLIP)
    if loop:
        carry(0.824, top - 0.015)
    if hip:
        z = 2.197
        for s in [-1, 1]:
            pts = [
                (s * 0.36, 0.612, z),
                (s * 0.891, 0.547, z),
                (s * 1.036, 0.474, z),
                (s * 1.081, 0.28, z),
                (s * 1.09, -0.174, z),
                (s * 1.057, -0.398, z),
            ]
            tape("Hip • padded wing", pts, [0.23, 0.398, 0.398, 0.402, 0.352, 0.266], shoulder, Z, 0.114)
            tape(
                "Hip • belt",
                [
                    (s * 0.67, 0.693, z),
                    (s * 0.939, 0.579, z),
                    (s * 1.13, 0.444, z),
                    (s * 1.154, -0.249, z),
                    (s * 1.048, -0.558, z),
                    (s * 0.899, -0.618, z),
                    (0, -0.627, z),
                ],
                0.15,
                colour,
                Z,
                0.032,
            )
        box("Hip • buckle", (0, -0.645, z), (0.303, 0.091, 0.192), CLIP, 0.02)
        box("Hip • release", (0, -0.696, z), (0.154, 0.032, 0.131), LATCH)
    rest(n, w)
