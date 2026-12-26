"""Dung model moi truong theo bo phong cach cua game: khoi phang, canh sac, mau theo dinh.

Mot model = nhieu khoi (hop, lang tru, tru, khoi cat mat). Mau lay bang TEN tu bang `palettes.main`
cua tep style.toml (khong viet ma mau trong tep nay). Sau khi ghep, moi goc mat duoc pha ve mau
`muc_tim` theo muc bi che (chan vat, khe giua hai khoi), giong cach 248 model san co duoc to.
Don vi: 1 = 1 stud, Z huong len, goc o giua day.
"""
import math, random, zlib, tomllib
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

PAL = {}
PACK = ''


def load_style(path):
    global PACK
    d = tomllib.load(open(path, 'rb'))
    PAL.clear()
    for k, v in d['palettes']['main'].items():
        PAL[k] = tuple(int(v[i:i + 2], 16) / 255 for i in (1, 3, 5))
    PACK = '%s@%s' % (d['pack']['name'], d['pack']['version'])
    return d


def _col(c):
    return PAL[c] if isinstance(c, str) else tuple(c)


def mix(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def T(at=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1)):
    m = Matrix.Translation(at)
    m = m @ Matrix.Rotation(math.radians(rot[2]), 4, 'Z') @ Matrix.Rotation(math.radians(rot[1]), 4, 'Y') @ Matrix.Rotation(math.radians(rot[0]), 4, 'X')
    return m @ Matrix.Diagonal((scale[0], scale[1], scale[2], 1))


class Model:
    def __init__(self, name, group, ground=True, ao=1.0, note=''):
        self.name, self.group, self.ground, self.ao_k, self.note = name, group, ground, ao, note
        self.verts, self.faces, self.fcol, self.fpart = [], [], [], []
        self.rng = random.Random(zlib.crc32(name.encode()))
        self.stack = [Matrix.Identity(4)]
        self.nparts = 0
        self.dark = set()

    # ---- khung toa do long nhau
    def push(self, at=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1)):
        self.stack.append(self.stack[-1] @ T(at, rot, scale)); return self

    def pop(self):
        self.stack.pop()

    def __enter__(self): return self

    def __exit__(self, *a): self.pop()

    def tone(self, col, j=0.05, dv=0.0):
        """Mau cua mot khoi: mau bang + lech sang toi nho, moi khoi mot muc."""
        c = _col(col); k = 1 + dv + self.rng.uniform(-j, j)
        return tuple(min(1.0, x * k) for x in c)

    def part(self, vs, fs, col, j=0.05, dv=0.0, local=None, dark=False):
        """dark=True: khoi nay la hoc toi (long hang, long ong), khong pha them."""
        m = self.stack[-1] @ (local if local is not None else Matrix.Identity(4))
        b = len(self.verts)
        for v in vs:
            self.verts.append(tuple(m @ Vector(v)))
        c = self.tone(col, j, dv) if j or dv else _col(col)
        flip = m.determinant() < 0
        for f in fs:
            f = [b + i for i in f]
            self.faces.append(f[::-1] if flip else f); self.fcol.append(c); self.fpart.append(self.nparts)
        if dark: self.dark.add(self.nparts)
        self.nparts += 1
        return self.nparts - 1

    # ---- khoi co ban
    def box(self, x0, x1, y0, y1, z0, z1, col, rot=(0, 0, 0), about=None, **k):
        """Hop theo mep. rot (do) quay quanh `about` (mac dinh tam hop)."""
        cx, cy, cz = (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2
        ax, ay, az = about if about else (cx, cy, cz)
        vs = [(x, y, z) for z in (z0, z1) for y in (y0, y1) for x in (x0, x1)]
        vs = [(x - ax, y - ay, z - az) for x, y, z in vs]
        fs = [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)]
        return self.part(vs, fs, col, local=T((ax, ay, az), rot), **k)

    def boxc(self, cx, cy, z0, sx, sy, sz, col, rot=0, **k):
        """Hop theo tam day va kich thuoc, quay quanh truc dung."""
        return self.box(cx - sx / 2, cx + sx / 2, cy - sy / 2, cy + sy / 2, z0, z0 + sz, col, rot=(0, 0, rot), about=(cx, cy, z0), **k)

    def taper(self, cx, cy, z0, sx, sy, sz, tx, ty, col, rot=0, off=(0, 0), **k):
        """Hop thu nho o dinh: day sx x sy, dinh tx x ty, dinh lech `off`."""
        vs = [(-sx / 2, -sy / 2, 0), (sx / 2, -sy / 2, 0), (-sx / 2, sy / 2, 0), (sx / 2, sy / 2, 0),
              (off[0] - tx / 2, off[1] - ty / 2, sz), (off[0] + tx / 2, off[1] - ty / 2, sz), (off[0] - tx / 2, off[1] + ty / 2, sz), (off[0] + tx / 2, off[1] + ty / 2, sz)]
        fs = [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)]
        return self.part(vs, fs, col, local=T((cx, cy, z0), (0, 0, rot)), **k)

    def prism(self, pts, d0, d1, col, plane='xy', **k):
        """Da giac loi `pts` keo dai theo truc thu ba tu d0 den d1. Diem viet theo chieu nao cung duoc: tu xoay lai cho mat quay ra ngoai.
        plane 'xy': pts=(x,y) keo theo z. 'xz': pts=(x,z) keo theo y. 'yz': pts=(y,z) keo theo x."""
        n = len(pts)
        if sum(pts[i - 1][0] * pts[i][1] - pts[i][0] * pts[i - 1][1] for i in range(n)) * (d1 - d0) < 0:
            pts = pts[::-1]
        def P(p, d):
            if plane == 'xy': return (p[0], p[1], d)
            if plane == 'xz': return (p[0], d, p[1])
            return (d, p[0], p[1])
        vs = [P(p, d0) for p in pts] + [P(p, d1) for p in pts]
        fs = [tuple(range(n))[::-1], tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
        if plane == 'xz':
            fs = [f[::-1] for f in fs]
        return self.part(vs, fs, col, **k)

    def cyl(self, cx, cy, z0, r, h, col, n=8, axis='z', r2=None, phase=None, **k):
        """Tru n canh (hoac non cut neu r2). axis 'x'/'y': truc nam ngang, (cx, cy, z0) la tam mat dau."""
        r2 = r if r2 is None else r2
        ph = math.pi / n if phase is None else math.radians(phase)
        ring = lambda rr, z: [(rr * math.cos(ph + 2 * math.pi * i / n), rr * math.sin(ph + 2 * math.pi * i / n), z) for i in range(n)]
        vs = ring(r, 0) + ring(r2, h)
        fs = [tuple(range(n))[::-1], tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
        rot = {'z': (0, 0, 0), 'x': (0, 90, 0), 'y': (-90, 0, 0)}[axis]
        return self.part(vs, fs, col, local=T((cx, cy, z0), rot), **k)

    def tube(self, cx, cy, z0, r_out, r_in, h, col, n=8, axis='z', dark='muc_tim', **k):
        """Ong rong n canh; long ong to mau toi."""
        ph = math.pi / n
        ring = lambda rr, z: [(rr * math.cos(ph + 2 * math.pi * i / n), rr * math.sin(ph + 2 * math.pi * i / n), z) for i in range(n)]
        vs = ring(r_out, 0) + ring(r_out, h) + ring(r_in, 0) + ring(r_in, h)
        N = n
        fs = [(i, (i + 1) % N, N + (i + 1) % N, N + i) for i in range(N)]
        fs += [(2 * N + i, 2 * N + (i + 1) % N, (i + 1) % N, i) for i in range(N)]
        fs += [(N + i, N + (i + 1) % N, 3 * N + (i + 1) % N, 3 * N + i) for i in range(N)]
        rot = {'z': (0, 0, 0), 'x': (0, 90, 0), 'y': (-90, 0, 0)}[axis]
        loc = T((cx, cy, z0), rot)
        p = self.part(vs, fs, col, local=loc, **k)
        vi = ring(r_in, 0) + ring(r_in, h)
        self.part(vi, [(N + i, N + (i + 1) % N, (i + 1) % N, i) for i in range(N)], dark, local=loc, j=0.03, dark=True)
        return p

    def blob(self, cx, cy, cz, r, col, squash=(1, 1, 1), rough=0.16, rot=(0, 0, 0), flat=None, **k):
        """Khoi 20 mat (da, tan, trung). flat: cat phang phia duoi tai do cao nay (theo ban kinh)."""
        t = (1 + 5 ** 0.5) / 2
        vs = [(-1, t, 0), (1, t, 0), (-1, -t, 0), (1, -t, 0), (0, -1, t), (0, 1, t), (0, -1, -t), (0, 1, -t), (t, 0, -1), (t, 0, 1), (-t, 0, -1), (-t, 0, 1)]
        fs = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8),
              (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1)]
        L = math.sqrt(1 + t * t); out = []
        for v in vs:
            s = r * (1 + self.rng.uniform(-rough, rough)) / L
            p = [v[0] * s * squash[0], v[1] * s * squash[1], v[2] * s * squash[2]]
            if flat is not None: p[2] = max(p[2], flat * r)
            out.append(tuple(p))
        return self.part(out, fs, col, local=T((cx, cy, cz), rot), **k)

    def wheel(self, x, y, r, w, col='muc_tim', hub='thep', n=10, side=1):
        """Banh xe: tru n canh truc Y, tam (x, y, r). side=+1: mat ngoai quay ve +Y."""
        y0 = y - w / 2
        self.cyl(x, y0, r, r, w, col, n=n, axis='y')
        if hub:
            hy = y + side * w / 2 - (0.0 if side > 0 else 0.14)
            self.cyl(x, hy, r, r * 0.45, 0.14, hub, n=8, axis='y')

    # ---- to mau: pha ve muc tim o cho bi che
    def bake(self):
        ink = PAL['muc_tim']
        V = [Vector(v) for v in self.verts]
        tris, polys = [], []
        for f in self.faces:
            polys.append(f)
        pv = list(V); pf = [list(f) for f in polys]
        zmin = min(v.z for v in V)
        if self.ground:
            b = len(pv); S = 400.0
            pv += [Vector((-S, -S, 0)), Vector((S, -S, 0)), Vector((S, S, 0)), Vector((-S, S, 0))]; pf.append([b, b + 1, b + 2, b + 3])
        bvh = BVHTree.FromPolygons(pv, pf, all_triangles=False, epsilon=0.0)
        size = max(max(v[i] for v in V) - min(v[i] for v in V) for i in range(3))
        D = min(3.2, max(0.9, 0.22 * size))
        dirs = []
        N = 24
        for i in range(N):  # ban cau, phan bo deu (Fibonacci), trong so cos
            z = 1 - (i + 0.5) / N; rr = math.sqrt(max(0, 1 - z * z)); a = i * 2.39996323
            dirs.append((rr * math.cos(a), rr * math.sin(a), z))
        wsum = sum(d[2] for d in dirs)
        self.loops = []
        for f, c, pid in zip(self.faces, self.fcol, self.fpart):
            P = [V[i] for i in f]
            cen = sum(P, Vector()) / len(P)
            n = Vector()
            for i in range(len(P)):
                n += (P[i] - cen).cross(P[(i + 1) % len(P)] - cen)
            if n.length < 1e-9:
                self.loops.append([c] * len(f)); continue
            n.normalize()
            a = Vector((0, 0, 1)) if abs(n.z) < 0.9 else Vector((1, 0, 0))
            tx = n.cross(a).normalized(); ty = n.cross(tx)
            cols = []
            for p in P:
                if pid in self.dark:
                    cols.append(c); continue
                o = p + (cen - p) * 0.10 + n * 0.02
                occ = 0.0
                for d in dirs:
                    w = tx * d[0] + ty * d[1] + n * d[2]
                    hit = bvh.ray_cast(o, w, D)
                    if hit[0] is not None:
                        occ += d[2] * (1 - hit[3] / D)
                occ /= wsum
                t = min(0.62, occ * 0.95 * self.ao_k)
                if n.z < -0.7 and self.ao_k > 0: t = max(t, 0.30)  # mat huong xuong luon tram
                cols.append(mix(c, ink, t))
            self.loops.append(cols)
        return self

    # ---- so do
    def stats(self):
        xs = self.verts
        mn = [min(v[i] for v in xs) for i in range(3)]; mx = [max(v[i] for v in xs) for i in range(3)]
        return dict(name=self.name, group=self.group, size=[round(mx[i] - mn[i], 2) for i in range(3)], zmin=round(mn[2], 2),
                    tris=sum(len(f) - 2 for f in self.faces), parts=self.nparts, note=self.note)


def to_blender(model, bpy, mat):
    """Tao object Blender: mot luoi, mau theo goc mat trong thuoc tinh 'Col' (BYTE_COLOR), mot vat lieu."""
    me = bpy.data.meshes.new(model.name)
    # moi khoi giu dinh rieng (khong han dinh giua cac khoi), giong bo kit
    me.from_pydata(model.verts, [], model.faces)
    me.update()
    ca = me.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER')
    flat = []
    for cols in model.loops:
        for c in cols:
            flat += [c[0], c[1], c[2], 1.0]
    ca.data.foreach_set('color_srgb', flat)
    for p in me.polygons: p.use_smooth = False
    me.materials.append(mat)
    o = bpy.data.objects.new(model.name, me)
    o['group'] = model.group; o['style'] = PACK
    return o
