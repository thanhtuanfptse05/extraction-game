"""Local drafting units. +Z up, -Y front. All solids use closed contours."""

from math import cos, pi, sin, tau

from mathutils import Matrix, Vector


class Parts:
    def __init__(self, n, spec):
        self.n = n
        self.p = spec
        self.groups = {}
        self.group("Body")

    def group(self, name, pivot=(0, 0, 0)):
        self.active = self.groups.setdefault(name, (pivot, []))[1]

    def loft(self, rows, mat, marks=None, local=None):
        # First and last contours are capped. Reverse inner profile for an open vessel.
        k = len(rows[0])
        assert all(len(r) == k for r in rows)
        points = [tuple(p) for row in rows for p in row]
        faces = [tuple(range(k - 1, -1, -1))]
        for i in range(0, len(points) - k, k):
            for j in range(k):
                a, b = i + j, i + (j + 1) % k
                faces.append((a, b, b + k, a + k))
        faces.append(tuple(range(len(points) - k, len(points))))
        self.active.append((points, faces, mat, marks or {}, local))

    @staticmethod
    def rect(w, d, r=0, steps=1):
        if r <= 0:
            return [(-w / 2, -d / 2), (w / 2, -d / 2), (w / 2, d / 2), (-w / 2, d / 2)]
        r = min(w * 0.499, d * 0.499, r)
        return [
            (sx * (w / 2 - r) + r * cos(a), sy * (d / 2 - r) + r * sin(a))
            for j, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1)))
            for i in range(steps + 1)
            for a in [(j + i / steps) * pi / 2]
        ]

    def shape(self, pos, profile, mat, steps=1, rot=None, marks=None):
        loc = [[(a, b, z) for a, b in self.rect(w, d, r, steps)] for z, w, d, r in profile]
        M = rot or Matrix.Identity(3)
        rows = [[Vector(pos) + M @ Vector(v) for v in row] for row in loc]
        self.loft(rows, mat, marks, [q for row in loc for q in row])

    def box(self, pos, size, mat, b=0, r=None, steps=1, rot=None, marks=None):
        w, d, h = size
        b = min(b, min(size) * 0.42)
        r = r if r is not None else 1.6 * b
        z = h / 2
        if b > 0:
            profile = [
                (-z, w - 2 * b, d - 2 * b, max(0.1, r - b)),
                (-z + b, w, d, r),
                (z - b, w, d, r),
                (z, w - 2 * b, d - 2 * b, max(0.1, r - b)),
            ]
        else:
            profile = [(-z, w, d, r), (z, w, d, r)]
        self.shape(pos, profile, mat, steps, rot, marks)

    def tub(self, z0, z1, w, d, r, mat, t=3, steps=2, flare=0, marks=None):
        b = min(t * 0.6, 1.8)
        self.shape(
            (0, 0, 0),
            [
                (z0, w - flare - 2 * b, d - flare - 2 * b, r - b),
                (z0 + b, w - flare, d - flare, r),
                (z1 - b, w, d, r),
                (z1, w - b, d - b, r - b * 0.5),
                (z1, w - 2 * t, d - 2 * t, max(0.5, r - t)),
                (z0 + t, w - flare - 2 * t, d - flare - 2 * t, max(0.5, r - t)),
            ],
            mat,
            steps,
            marks=marks,
        )

    def rod(self, a, b, r, mat, sides=10, bevel=0, marks=None):
        v = Vector(b) - Vector(a)
        L = v.length
        M = v.to_track_quat("Z", "Y").to_matrix()
        k = min(L * 0.4, bevel, r * 0.4)
        profile = [(0, r - k), (L, r - k)] if not k else [(0, r - k), (k, r), (L - k, r), (L, r - k)]
        loc = [
            [(rad * cos(tau * i / sides), rad * sin(tau * i / sides), z) for i in range(sides)]
            for z, rad in profile
        ]
        self.loft(
            [[Vector(a) + M @ Vector(q) for q in row] for row in loc],
            mat,
            marks,
            [q for row in loc for q in row],
        )

    def bar(self, a, b, width, depth, mat, bevel=0.5, normal=(0, 1, 0)):
        v = Vector(b) - Vector(a)
        u = v.normalized()
        w = Vector(normal).cross(u).normalized()
        M = Matrix((u, w, u.cross(w))).transposed()
        self.box((Vector(a) + Vector(b)) * 0.5, (v.length, width, depth), mat, bevel, rot=M)

    def path(self, points, normal, w, t, mat, roundness=0):
        # Sweep normal is fixed, tangents follow each mitred corner.
        P = list(map(Vector, points))
        N = Vector(normal).normalized()
        profile = self.rect(w, t, min(w, t) * 0.22 if roundness == 1 else 0)
        if roundness > 2:
            profile = [
                (w * 0.5 * cos(tau * j / roundness), t * 0.5 * sin(tau * j / roundness))
                for j in range(roundness)
            ]
        rows = []
        for i, p in enumerate(P):
            prev = (p - P[i - 1]).normalized() if i else (P[1] - p).normalized()
            nex = (P[i + 1] - p).normalized() if i < len(P) - 1 else prev
            tangent = (prev + nex).normalized()
            width = (N - tangent * N.dot(tangent)).normalized()
            side = tangent.cross(width).normalized() / max(0.75, prev.dot(tangent))
            rows.append([p + width * a + side * b for a, b in profile])
        self.loft(rows, mat)

    def rivet(self, x, y, z, r=1.6, mat="iron"):
        self.rod((x, y + 0.25, z), (x, y - 1, z), r, mat, 8, 0.25)

    def hinge(self, w, d, z):
        for x in (-w * 0.3, w * 0.3):
            self.rod((x - w * 0.066, d / 2 + 1, z), (x + w * 0.066, d / 2 + 1, z), 2.3, "iron", 10, 0.4)
            for a in (-1, 1):
                self.box((x + a * w * 0.042, d / 2, z), (w * 0.014, 5, 5), "dark", 0.6)

    def grip(self, x, y, z, width, rise, mat, depth=6, thick=6, top=True, side=False, pad=None):
        h = width / 2
        s = 1 if top else -1
        bend = min(7, width / 5, rise * 0.38)
        ctrl = [
            (-h, 0),
            (-h, rise - bend),
            (-h + bend * 0.28, rise - 0.3 * bend),
            (-h + bend, rise),
            (h - bend, rise),
            (h - 0.28 * bend, rise - 0.3 * bend),
            (h, rise - bend),
            (h, 0),
        ]
        points = [(x, y + a, z + s * b) if side else (x + a, y, z + s * b) for a, b in ctrl]
        normal = (1, 0, 0) if side else (0, 1, 0)
        self.path(points, normal, depth, thick, mat, 1)
        if pad:
            self.box(
                (x, y, z + s * rise),
                (depth + 1.5, width * 0.65, thick + 2) if side else (width * 0.65, depth + 1.5, thick + 2),
                pad,
                1.3,
            )


def rotation(axis, a):
    return Matrix.Rotation(a, 3, axis)
