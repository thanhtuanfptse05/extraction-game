"""Closed shells and swept webbing. Author in picture coordinates (right, outward, up)."""

import bpy, bmesh
from math import pi, sin, cos, atan2, radians, hypot
from mathutils import Vector as V

CLOTH = -1
(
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
) = range(16)
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)


def start(collection, material):
    global LOW, MAT
    LOW, MAT = collection, material


project = None
VOLUME = False


def mesh(name, vs, fs, mat, smooth=45, uv=None):
    if project:
        vs = [project(*v) for v in vs]
    me = bpy.data.meshes.new(name)
    me.from_pydata([(-x, y, z) for x, y, z in vs], [], fs)
    me.update()
    ob = bpy.data.objects.new(name, me)
    LOW.objects.link(ob)
    me.materials.append(MAT)
    layer = me.uv_layers.new(name="Atlas")
    for f in me.polygons:
        k = mat if isinstance(mat, int) else mat[f.index]
        ax = max(range(3), key=lambda i: abs(f.normal[i]))
        for l in f.loop_indices:
            j = me.loops[l].vertex_index
            x, y, z = vs[j]
            if k == CLOTH:
                u = (x + 0.13 * y + 1.68) if ax != 0 else (y + 0.31 * x + 0.85)
                v = (z - 1.59 + 0.04 * x) if ax != 2 else (y + 0.71)
                p = (max(0.006, min(0.994, u / 3.48)), max(0.255, min(0.995, 0.26 + v * 0.23)))
                if project:
                    u = (x + 0.11 * y + 1.45) if ax != 0 else (y + 0.18 * x + 0.58)
                    v = z - 1.55 + 0.04 * x if ax != 2 else y + 0.51 + 0.06 * x
                    p = (u / 3.14, 0.26 + v * 0.24)
            else:
                if uv and f.index < len(fs) - 2:
                    u, v = uv[j]
                    if project:
                        side = [uv[a][1] for a in f.vertices]
                        if max(side) - min(side) < 0.0001:
                            v = 0.04 if l in (f.loop_start, f.loop_start + 3) else 0.96
                else:
                    u = 0.5 + (0.22 * x if ax != 0 else 0.24 * (y - 0.88))
                    v = 0.54 + 0.15 * (z - 3)
                    if k in (PATCH, EDGING, WEB):
                        v = ((z * 1.37 if ax != 2 else y * 1.57) % 1) * 0.76 + 0.12
                if project and not (uv and f.index < len(fs) - 2):
                    if ax == 2:
                        v = 0.5 + 0.25 * (y - 0.8)
                    u = max(0.01, min(0.99, u))
                    v = max(0.01, min(0.99, v))
                p = (u, (k * 16 + 1.5 + v * 13) / 1024)
            layer.data[l].uv = p
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bm.normal_update()
    if smooth:
        for f in bm.faces:
            f.smooth = True
        for e in bm.edges:
            e.smooth = e.calc_face_angle(0) < radians(smooth)
    bm.to_mesh(me)
    bm.free()
    me.update()
    return ob


def join_rings(name, rings, mat, sm=45, uv=None):
    n = len(rings[0])
    fs = []
    for i in range(len(rings) - 1):
        for j in range(n):
            a = i * n + j
            b = i * n + (j + 1) % n
            fs.append((a, b, b + n, a + n))
    end = n * (len(rings) - 1)
    fs += [tuple(reversed(range(n))), tuple(range(end, end + n))]
    return mesh(name, [v for r in rings for v in r], fs, mat, sm, uv)


def box(name, ctr, dim, mat=WEB, bevel=0, rot=0, axis="Y"):
    from mathutils import Matrix

    m = Matrix.Rotation(rot, 3, axis)
    a, b, c = [t / 2 for t in dim]
    q = min(a * 0.85, c * 0.85, bevel)
    pts = (
        [(-a, -c), (a, -c), (a, c), (-a, c)]
        if not q
        else [
            (-a + q, -c),
            (a - q, -c),
            (a, -c + q),
            (a, c - q),
            (a - q, c),
            (-a + q, c),
            (-a, c - q),
            (-a, -c + q),
        ]
    )
    return join_rings(name, [[V(ctr) + m @ V((x, y, z)) for x, z in pts] for y in (-b, b)], mat, 0)


def roundxy(w, d, r, sub=2):
    a, b = w / 2, d / 2
    r = min(a * 0.965, b * 0.965, r)
    for j, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        for i in range(sub + 1):
            t = (j + i / sub) * pi / 2
            yield sx * (a - r) + r * cos(t), sy * (b - r) + r * sin(t)


def loft(name, rows, rad=0.16, mat=CLOTH, sub=2, sm=56):
    """Rows are (height, width, depth, center depth, horizontal shift [,radius])."""
    rings = []
    for z, w, d, y, x, *rr in rows:
        rings.append([(x + u, y + v, z) for u, v in roundxy(w, d, rr[0] if rr else rad, sub)])
    return join_rings(name, rings, mat, sm)


def pouch(name, x, y, z, w, d, h, r=0.1, mat=CLOTH, sub=2, dome=0.0):
    v = min(r * 0.76, h * 0.2)
    return loft(
        name,
        [
            (z, w - v * 1.5, d - v * 1.3, y, x),
            (z + v * 0.32, w - v * 0.36, d - v * 0.27, y, x),
            (z + v, w, d, y, x),
            (z + h - v - dome, w, d, y, x),
            (z + h - v * 0.28 - dome * 0.28, w - v * 0.46 - dome * 0.51, d - v * 0.41, y, x),
            (z + h, w - v * 1.51 - dome * 1.47, d - v * 1.41, y, x),
        ],
        r,
        mat,
        sub,
    )


def sweep(name, pts, w, t, mat=WEB, across=X, rounds=0, sm=None):
    points = list(map(V, pts))
    density = min(0.216, 0.964 / sum((q - p).length for p, q in zip(points, points[1:])))
    closed = VOLUME and name in ("Sleep mat • cinch", "09 • External tube frame")
    if closed:
        assert (points[0] - points[-1]).length < 1e-6
        points.pop()
    rings = []
    uv = []
    length = 0
    for i, p in enumerate(points):
        if i:
            length += (p - points[i - 1]).length
        prev = (p - points[max(0, i - 1)]).normalized()
        nex = (points[min(i + 1, len(points) - 1)] - p).normalized()
        if closed:
            prev = (p - points[i - 1]).normalized()
            nex = (points[(i + 1) % len(points)] - p).normalized()
        line = (prev + nex).normalized()
        v = V(across)
        b = line.cross(v).normalized()
        a = b.cross(line).normalized()
        assert b.length > 0.9 and (i == 0 or prev.length > 0.9), name
        width = w if isinstance(w, (int, float)) else w[i]
        depth = t if isinstance(t, (int, float)) else t[i]
        if rounds:
            co = [(cos(j * 2 * pi / rounds), sin(j * 2 * pi / rounds)) for j in range(rounds)]
        else:
            co = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
        rings.append([p + a * (u * width * 0.5) + b * (v * depth * 0.5) for u, v in co])
        uv.extend([(0.016 + length * density, (u + 1) / 2) for u, v in co])
    if project:
        # Keep zipper teeth and webbing repeats at the same pitch on short sweeps.
        uv = [(0.016 + (u - 0.016) * min(1, length * 0.0049 / 0.964), v) for u, v in uv]
    if closed:
        n = len(rings[0])
        faces = []
        for i in range(len(rings)):
            a, b = i * n, (i + 1) % len(rings) * n
            for j in range(n):
                k = (j + 1) % n
                faces.append((a + j, a + k, b + k, b + j))
        return mesh(name, [v for r in rings for v in r], faces, mat, 69 if rounds else 53, uv)
    return join_rings(name, rings, mat, (69 if rounds else 53) if sm is None else sm, uv)


def cord(name, p, diam=0.022, mat=TRIM, axis=Y, sides=6):
    return sweep(name, p, diam, diam, mat, axis, sides)


def tape(name, p, w=0.085, mat=WEB, axis=Z, t=0.018):
    return sweep(name, p, w, t, mat, axis)


def strap(name, p, w=0.1, mat=WEB, t=0.02):
    return sweep(name, p, w, t, mat, X)


def disc(name, x, y, z, r, dep, mat, steps=12):
    return join_rings(
        name,
        [
            [
                (x + r * cos(j * 2 * pi / steps), y + k, z + r * sin(j * 2 * pi / steps))
                for j in range(steps)
            ]
            for k in (-dep * 0.5, dep * 0.5)
        ],
        mat,
        0,
    )


def frontclip(x, y, z, w=0.13, turn=0, mat=CLIP):
    def plate(n, dx, dz, a, b, c, k, r=0):
        box(
            n,
            (
                x + w * (dx * cos(turn) + dz * sin(turn)),
                y + w * k,
                z + w * (dz * cos(turn) - dx * sin(turn)),
            ),
            (w * a, w * b, w * c),
            r and LATCH or mat,
            0 if r else w * 0.08,
            turn,
        )

    plate("Clasp • receiver", 0, 0, 1, 0.31, 1.25, 0)
    plate("Clasp • tongue", 0, 0.20, 0.59, 0.14, 0.68, 0.18, 1)
    for d in (-0.41, 0.41):
        box(
            "Clasp • slot",
            (x + w * d * sin(turn), y + w * 0.16, z + w * d * cos(turn)),
            (0.74 * w, 0.036 * w, 0.115 * w),
            GROOVE,
            0,
            turn,
        )


def sideclip(s, x, y, z, w=0.12):
    box("Compression • clamp", (s * x, y, z), (0.046, w * 1.34, w), CLIP)
    for k in [-0.38, 0.38]:
        box("Compression • bar", (s * (x + 0.025), y + k * w, z), (0.025, w * 0.18, w * 1.03), LATCH)


def pull(x, y, z, dx=0.04, length=0.23, mat=TRIM):
    box("Zipper • slider", (x, y, z), (0.072, 0.060, 0.082), CLIP, 0.015)
    cord(
        "Zipper • cord",
        [
            (x, y + 0.022, z),
            (x + dx * 0.8, y + 0.05, z - length * 0.54),
            (x + dx, y + 0.057, z - length),
        ],
        0.021,
        mat,
        X,
        5,
    )
    box(
        "Zipper • grip",
        (x + dx, y + 0.057, z - length),
        (0.038, 0.042, 0.085),
        mat,
        0.01,
        -atan2(dx, length),
    )


def arch(x, y, low, high, w, r):
    a = w * 0.5
    return [
        (x - a, y, low),
        (x - a, y, high - r),
        (x - a + 0.28 * r, y, high - 0.28 * r),
        (x - a + r, y, high),
        (x + a - r, y, high),
        (x + a - 0.28 * r, y, high - 0.28 * r),
        (x + a, y, high - r),
        (x + a, y, low),
    ]


def rows(x, y, z, w, num, step=0.176, mat=WEB, tall=0.091, curve=0.025):
    for i in range(num):
        h = z + i * step
        tape(
            "PALS • row %02d" % (i + 1),
            [(x + f * w, y - curve * q, h) for f, q in ((-0.50, 1), (-0.393, 0), (0.393, 0), (0.50, 1))],
            tall,
            LOOP if mat == WEB else mat,
            t=0.028,
        )


def patch(x, y, z, w, h):
    box("Loop panel • bound edge", (x, y, z), (w, 0.023, h), EDGING, 0.015)
    box("Loop panel • pile", (x, y + 0.014, z), (w - 0.029, 0.012, h - 0.026), PATCH, 0.009)
