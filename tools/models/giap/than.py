"""Bộ khối ốm theo người cho giáp và mũ. Người R15 dạng khối: trước -Y, trên +Z, chân z=0, thân z 2 đến 4, đầu tâm z 4,6."""
import math
from contextlib import contextmanager

import bmesh
import khoi7 as K
from khoi7 import *  # noqa: F403
from mathutils import Matrix, Vector


def mu(x, e):
    return math.copysign(abs(x) ** e, x)


def cho_be(duong, n, sai):
    """Chỗ cần bẻ trên các đường cong song song (mỗi đường n + 1 điểm) để lệch không quá `sai` (Douglas-Peucker)."""

    def dq(a, b):
        xa, vt = 0, None
        for d in duong:
            u = d[b] - d[a]
            for i in range(a + 1, b):
                w = d[i] - d[a]
                t = max(0, min(1, w.dot(u) / max(u.length_squared, 1e-12)))
                e = (w - u * t).length
                if e > xa:
                    xa, vt = e, i
        return [] if xa <= sai or vt is None else dq(a, vt) + [vt] + dq(vt, b)

    return dq(0, n)


def uon(bm, f, bu=0.09, bv=0.14):
    """Cắt nhỏ rồi uốn: f(u, v, t) -> vị trí. Bản nhẹ chỉ cắt ở chỗ mặt cong thật."""
    k = [(min(v.co[i] for v in bm.verts), max(v.co[i] for v in bm.verts)) for i in (0, 1, 2)]
    for ax, b in ((0, bu), (1, bv)):
        if not b:
            continue
        lo, hi = k[ax]
        if K.NHE[0]:
            N, (a, c) = 48, k[1 - ax]
            dg = []
            for q in (a, (a + c) / 2, c):
                dg.append([f(*((lo + (hi - lo) * i / N, q) if ax == 0 else (q, lo + (hi - lo) * i / N)), k[2][1]) for i in range(N + 1)])
            cat = [lo + (hi - lo) * i / N for i in cho_be(dg, N, K.SAI)]
        else:
            n = int((hi - lo) / b)
            cat = [lo + (hi - lo) * i / (n + 1) for i in range(1, n + 1)]
        for x in cat:
            co, no = [0, 0, 0], [0, 0, 0]
            co[ax], no[ax] = x, 1
            bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=co, plane_no=no, dist=1e-5)
    for v in bm.verts:
        v.co = f(*v.co)


DAN = 0.031  # miếng không viền mỏng hơn ngần này chỉ in vào ảnh màu, không dựng lưới


def danh_dau(day, k):
    """Đánh dấu vỏ vừa thêm là miếng dán mỏng (bản nhẹ bỏ lưới, hình nằm trong ảnh màu nướng từ bản đủ)."""
    if day <= DAN and k.get("vien") is False:
        K.VO[-1]["dan"] = True


def hop(co, loc, mau, b=0.03, rot=(0, 0, 0), doan=2, **k):
    if K.NHE[0] and (max(co) < 0.34 or min(co) < 0.06):  # mép vát đã có trong ảnh màu
        b = 0
    K.hop(co, loc, mau, b, rot, doan, **k)
    danh_dau(min(co), k)


def tru(r, h, loc, mau, truc="z", b=0.02, r2=None, n=28, rot=None, **k):
    if K.NHE[0] and max(r, r2 or 0) < 0.13:
        b, n = 0, min(n, 8 if r > 0.05 else 6)
    K.tru(r, h, loc, mau, truc, b, r2, n, rot, **k)


def dun(diem, day, mau, loc=(0, 0, 0), rot=(0, 0, 0), b=0.02, doan=2, **k):
    if K.NHE[0] and (day < 0.06 or max(max(q) - min(q) for q in zip(*diem)) < 0.5):
        b = 0
    K.dun(diem, day, mau, loc, rot, b, doan, **k)
    danh_dau(day, k)


def phien(diem, day, b, doan=2):
    bm = bmesh.new()
    f = bm.faces.new([bm.verts.new((x, y, 0)) for x, y in diem])
    e = bmesh.ops.extrude_face_region(bm, geom=[f])["geom"]
    bmesh.ops.translate(bm, verts=[v for v in e if isinstance(v, bmesh.types.BMVert)], vec=(0, 0, day))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    vat(bm, 0 if K.NHE[0] and day < 0.06 else min(b, day * 0.45), doan)
    return bm


def doc_theo(ds, w):
    """Dải rộng w chạy theo đường gấp khúc phẳng -> đa giác."""
    p = [Vector(q) for q in ds]
    t, d = [], []
    for i in range(len(p)):
        a = (p[min(i + 1, len(p) - 1)] - p[max(i - 1, 0)]).normalized()
        n = Vector((-a.y, a.x)) * w / 2
        t.append(tuple(p[i] + n))
        d.append(tuple(p[i] - n))
    return t + d[::-1]


class Hinh:
    """Thân dạng cột có mặt cắt siêu elip (a, b, n), co giãn theo z: [(z, ka, kb, dy)]."""

    def __init__(s, a, b, n=4.5, tam=(0, 0), co=None):
        s.a, s.b, s.tt, s.co = a, b, tam, co or [(0, 1, 1, 0)]
        q = []
        N = 720
        for i in range(N + 1):
            g = 2 * math.pi * i / N
            q.append((a * mu(math.sin(g), 2 / n), -b * mu(math.cos(g), 2 / n)))
        s.q, s.l = q, [0]
        for i in range(N):
            s.l.append(s.l[-1] + math.dist(q[i], q[i + 1]))
        s.L = s.l[-1]
        s.sau, s.ben = s.L / 2, s.L / 4

    def cosz(s, z):
        c = s.co
        if z <= c[0][0]:
            return c[0][1:]
        for p, q in zip(c, c[1:]):
            if z <= q[0]:
                t = (z - p[0]) / (q[0] - p[0])
                t = t * t * (3 - 2 * t)
                return tuple(p[i] + (q[i] - p[i]) * t for i in (1, 2, 3))
        return c[-1][1:]

    def p2(s, u):
        u %= s.L
        lo, hi = 0, len(s.l) - 1
        while hi - lo > 1:
            m = (lo + hi) // 2
            if s.l[m] <= u:
                lo = m
            else:
                hi = m
        t = (u - s.l[lo]) / max(1e-9, s.l[hi] - s.l[lo])
        a, b = s.q[lo], s.q[hi]
        return Vector((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t))

    def phap(s, u, z):
        ka, kb, _ = s.cosz(z)
        d = s.p2(u + 0.02) - s.p2(u - 0.02)
        d = Vector((d.x * ka, d.y * kb))
        return Vector((-d.y, d.x)).normalized() * -1

    def diem(s, u, z, o=0):
        ka, kb, dy = s.cosz(z)
        p, n = s.p2(u), s.phap(u, z)
        return Vector((p.x * ka + n.x * o + s.tt[0], p.y * kb + n.y * o + dy + s.tt[1], z))

    def om(s, diem, day, mau, u0=0, z0=0, lech=0.0, b=0.025, doan=2, **k):
        k.setdefault("goc_min", 42)
        bm = phien(diem, day, b, doan)
        uon(bm, lambda x, y, t: s.diem(u0 + x, z0 + y, lech + t))
        them(bm, mau, **k)
        danh_dau(day, k)

    def tam(s, w, h, day, mau, u0=0, z0=0, lech=0.0, r=0.08, b=0.025, **k):
        s.om(bo_goc(w, h, min(r, w * 0.49, h * 0.49)), day, mau, u0, z0, lech, b, **k)

    def dai(s, ds, w, mau, day=0.035, lech=0.0, b=0.008, **k):
        s.om(doc_theo(ds, w), day, mau, 0, 0, lech, b, **k)

    def khoi(s, zs, mau, n=64, u0=0, u1=None, dai=None, **k):
        """Khối đặc quấn quanh: zs = [(z, lech)] từ dưới lên."""
        k.setdefault("goc_min", 48)
        bm = bmesh.new()
        ds = [mau]
        us = [s.L * i / n for i in range(n)]
        if K.NHE[0]:  # chỉ giữ cạnh ở góc cong
            d = [Vector((*s.p2(s.L * i / 96), 0)) for i in range(97)]
            us = [s.L * i / 96 for g in range(4) for i in [g * 24] + [g * 24 + q for q in cho_be([d[g * 24 : g * 24 + 25]], 24, K.SAI)]]
            n = len(us)
        vv = [[bm.verts.new(s.diem(u, z, o)) for u in us] for z, o in zs]
        for j, (a, c) in enumerate(zip(vv, vv[1:])):
            mi = 0
            if dai and j in dai:
                if dai[j] not in ds:
                    ds.append(dai[j])
                mi = ds.index(dai[j])
            for i in range(n):
                bm.faces.new([a[i], a[(i + 1) % n], c[(i + 1) % n], c[i]]).material_index = mi
        bm.faces.new(vv[0][::-1])
        bm.faces.new(vv[-1])
        them(bm, ds, **k)

    def vong(s, z0, z1, o0, o1, mau, b=0.02, **k):
        """Vành quấn quanh có bề dày (đai, viền áo): từ lệch o0 tới o1."""
        s.khoi([(z0, o0), (z0, o1 - b), (z0 + b, o1), (z1 - b, o1), (z1, o1 - b), (z1, o0)], mau, **k)

    @contextmanager
    def tai(s, u, z, o=0.0, nghieng=0):
        p, n = s.diem(u, z, o), s.phap(u, z)
        g = math.degrees(math.atan2(n.x, -n.y))
        with nhom(tuple(p), (0, 0, g)):
            with nhom(rot=(0, nghieng, 0)):
                yield


class Cau:
    """Vòm siêu cầu: tâm c, bán kính r=(rx, ry, rz), độ vuông e1 (dọc), e2 (ngang); 1 = tròn, nhỏ hơn = vuông hơn."""

    def __init__(s, c, r, e1=0.8, e2=0.9):
        s.c, s.r, s.e1, s.e2 = Vector(c), r, e1, e2

    def g(s, lon, lat):
        a, b = math.radians(lon), math.radians(lat)
        c = mu(math.cos(b), s.e1)
        return Vector((s.r[0] * c * mu(math.sin(a), s.e2), -s.r[1] * c * mu(math.cos(a), s.e2), s.r[2] * mu(math.sin(b), s.e1)))

    def phap(s, lon, lat):
        lat = max(-84, min(84, lat))
        x = s.g(lon + 2, lat) - s.g(lon - 2, lat)
        y = s.g(lon, lat + 2) - s.g(lon, lat - 2)
        return x.cross(y).normalized()

    def diem(s, lon, lat, o=0):
        n = s.phap(lon, lat)
        if lat > 78:
            t = min(1, (lat - 78) / 10)
            n = (n * (1 - t) + Vector((0, 0, 1)) * t).normalized()
        return s.c + s.g(lon, lat) + n * o

    def vo(s, mep, o0, o1, mau, n=56, m=12, dinh=90, b=0.02, **k):
        """Vỏ dày phủ từ mép dưới mep(lon) lên đỉnh. mep: số hoặc [(lon 0..180, lat)] đối xứng, nội suy mềm."""
        k.setdefault("goc_min", 50)

        def lay(lon):
            if isinstance(mep, (int, float)):
                return mep
            x = abs((lon + 180) % 360 - 180)
            for p, q in zip(mep, mep[1:]):
                if x <= q[0]:
                    t = (x - p[0]) / max(1e-6, q[0] - p[0])
                    t = t * t * (3 - 2 * t)
                    return p[1] + (q[1] - p[1]) * t
            return mep[-1][1]

        bm = bmesh.new()
        mt = m
        if K.NHE[0]:
            n, m, mt = min(n, 28), max(4, round(m * 0.45)), 3

        def lop(o, dl=0.0, m=m):
            hang = []
            for j in range(m):
                hang.append([])
                for i in range(n):
                    lon = 360 * i / n
                    a = lay(lon) + dl
                    hang[-1].append(bm.verts.new(s.diem(lon, a + (dinh - 2 - a) * (j / (m - 1)) ** 0.9, o)))
            return hang

        g = math.degrees(b / max(s.r))
        ng, tr = lop(o1, g), lop(o0, 0, mt)
        mp = [bm.verts.new(s.diem(360 * i / n, lay(360 * i / n), o1 - b)) for i in range(n)]
        for i in range(n):
            q = (i + 1) % n
            for j in range(m - 1):
                bm.faces.new([ng[j][i], ng[j][q], ng[j + 1][q], ng[j + 1][i]])
            for j in range(mt - 1):
                bm.faces.new([tr[j][q], tr[j][i], tr[j + 1][i], tr[j + 1][q]])
            bm.faces.new([mp[i], mp[q], ng[0][q], ng[0][i]])
            bm.faces.new([tr[0][i], tr[0][q], mp[q], mp[i]])
            if dinh < 90:
                bm.faces.new([ng[-1][i], ng[-1][q], tr[-1][q], tr[-1][i]])
        if dinh >= 90:
            bm.faces.new(ng[-1])
            bm.faces.new(tr[-1][::-1])
        them(bm, mau, **k)

    def om(s, diem, day, mau, lon=0, lat=0, lech=0.0, b=0.02, doan=2, xoay=0, **k):
        """Miếng phẳng (u, v theo stud) dán lên vòm, tâm ở (lon, lat)."""
        k.setdefault("goc_min", 45)
        c, d = math.cos(math.radians(xoay)), math.sin(math.radians(xoay))
        diem = [(x * c - y * d, x * d + y * c) for x, y in diem]
        r = (s.r[0] + s.r[1]) / 2

        def f(x, y, t):
            la = lat + math.degrees(y / s.r[2])
            return s.diem(lon + math.degrees(x / (r * max(0.25, abs(math.cos(math.radians(la))) ** s.e1))), la, lech + t)

        bm = phien(diem, day, b, doan)
        uon(bm, f, 0.08, 0.08)
        them(bm, mau, **k)
        danh_dau(day, k)

    def doc(s, ds, w, mau, day=0.03, lech=0.0, m=5, **k):
        """Gân hay dây chạy trên vòm qua các điểm (lon, lat)."""
        day_du = [ds[0]]  # chia nhỏ để dây nằm sát mặt vòm, không đâm xuyên qua mũ
        for (a, b), (c, d) in zip(ds, ds[1:]):
            q = max(1, math.ceil(math.hypot(c - a, d - b) / 6))
            day_du += [(a + (c - a) * i / q, b + (d - b) * i / q) for i in range(1, q + 1)]
        ds = day_du
        s._bang([s.diem(a, b, lech + day / 2) for a, b in ds], [s.phap(a, b) for a, b in ds], w, day, mau, **k)
        danh_dau(day, k)

    @staticmethod
    def _bang(p, n, w, day, mau, **k):
        bang(p, w, day, mau, n=n, **k)

    @contextmanager
    def tai(s, lon, lat, o=0.0, xoay=0):
        p, n = s.diem(lon, lat, o), s.phap(lon, lat)
        x = (s.g(lon + 2, min(80, lat)) - s.g(lon - 2, min(80, lat))).normalized()
        z = x.cross(-n).normalized() if False else n.cross(x).normalized()
        M = Matrix((x, -n, z)).transposed().to_4x4()
        K.NGAN.append(K.NGAN[-1] @ Matrix.Translation(p) @ M @ Matrix.Rotation(math.radians(xoay), 4, "Y"))
        try:
            yield
        finally:
            K.NGAN.pop()


def bang(p, w, day, mau, n=None, ngang=None, kin=False, **k):
    """Dải chữ nhật (rộng w, dày day) theo đường 3D. n: pháp tuyến từng điểm, hoặc ngang: hướng bề rộng cố định."""
    k.setdefault("goc_min", 50)
    p = [Vector(q) for q in p]
    N = len(p)
    if K.NHE[0]:  # bỏ điểm gần thẳng hàng, mặt cắt còn 4 cạnh
        giu = list(range(N))
        if N > 3:
            giu = [0, *cho_be([p], N - 1, K.SAI), N - 1]
            if kin and len(giu) < 5:
                giu = list(range(0, N, max(1, N // 8)))
        p, n = [p[i] for i in giu], [n[i] for i in giu] if n else None
        w = [w[i] for i in giu] if isinstance(w, (list, tuple)) else w
        N = len(p)
    bm, vv = bmesh.new(), []
    for i in range(N):
        t = (p[(i + 1) % N] - p[i - 1] if kin or 0 < i < N - 1 else p[1] - p[0] if i == 0 else p[-1] - p[-2]).normalized()
        if n:
            x = t.cross(n[i]).normalized()
            y = n[i]
        else:
            x = Vector(ngang).normalized()
            y = x.cross(t).normalized()
        ww = w[i] if isinstance(w, (list, tuple)) else w
        a, c = x * ww / 2, y * day / 2
        e = 0.8
        vv.append([bm.verts.new(p[i] + q) for q in ((a + c, a - c, -a - c, -a + c) if K.NHE[0] else (a * e + c, a + c * 0.3, a - c * 0.3, a * e - c, -a * e - c, -a - c * 0.3, -a + c * 0.3, -a * e + c))])
    for i in range(N if kin else N - 1):
        a, b = vv[i], vv[(i + 1) % N]
        c = len(a)
        for j in range(c):
            bm.faces.new([a[j], a[(j + 1) % c], b[(j + 1) % c], b[j]])
    if not kin:
        bm.faces.new(vv[0][::-1])
        bm.faces.new(vv[-1])
    them(bm, mau, **k)


@contextmanager
def _guong(x):
    with nhom(s=(x, 1, 1)):
        yield


def hai_ben(f):
    """Dựng f() hai bên trái phải (đối xứng qua mặt x=0)."""
    for x in (1, -1):
        with _guong(x):
            f()


# ---- số người chung ----
THAN = Hinh(1.0, 0.5, 20)  # góc gần vuông như thân R15 thật, để góc thân không lòi ra ngoài áo
TAY = Hinh(0.47, 0.47, 6, tam=(1.52, 0))
DAU = Cau((0, 0, 4.62), (0.6, 0.6, 0.6), 0.55, 0.95)


def nguoi(da="E3C6A8", quan="8D95A3", ao="AEB5C1"):
    THAN.khoi([(1.98, -0.06), (2.04, 0), (3.94, 0), (4.0, -0.06)], ao)
    hai_ben(lambda: TAY.khoi([(1.98, -0.07), (2.04, 0), (3.93, 0), (4.0, -0.07)], ao))
    hai_ben(lambda: Hinh(0.47, 0.48, 6, tam=(0.5, 0)).khoi([(1.0, 0), (1.93, 0), (1.97, -0.03)], quan))
    tru(0.34, 0.3, (0, 0, 4.02), da, n=24)
    K_ = DAU
    K_.vo(-88, -0.5, 0, da, m=16)
    for x in (-1, 1):
        cau(0.075, (x * 0.2, -0.585, 4.55), "2A2F3E/b", s=(1, 0.35, 1.35), vien=False)


def khoa(w=0.16, h=0.12, mau="2A2E38/b"):
    """Khóa cài nhựa, mặt quay -Y tại gốc hiện tại."""
    hop((w, 0.045, h), (0, -0.02, 0), mau, 0.015)
    hop((w * 0.5, 0.05, h * 0.45), (0, -0.03, 0), "4A5060/b", 0.01, vien=False)


def tui(w, h, d, mau, nap=None, nut="2A2E38/b", sau=0.0):
    """Túi hộp có nắp, gốc ở giữa lưng túi, mặt ngoài quay -Y."""
    nap = nap or mau
    hop((w, d, h), (0, -d / 2, 0), mau, min(0.05, d * 0.3), doan=2)
    hop((w * 1.06, d * 1.1, h * 0.34), (0, -d * 0.53, h * 0.36), nap, min(0.04, d * 0.3), doan=2)
    if nut:
        hop((w * 0.2, 0.04, h * 0.3), (0, -d * 1.1 - 0.005, h * 0.2), nut, 0.012, vien=False)


def bang_dan(n, w, h, buoc, mau, sau=0.02):
    """Hàng dải đai (molle) nằm ngang, gốc giữa, mặt quay -Y."""
    for i in range(n):
        hop((w, sau, h), (0, -sau / 2, (i - (n - 1) / 2) * buoc), mau, 0.006, vien=False)


def tai_nghe(kieu="tron", mau="3A404C/b", dem="22262F/x", nhan=None, x=0.6, z=4.55, day=0.2, mic=True, co=1.0, y=0.02):
    def f():
        with nhom((x, y, z), (0, 0, 90)):  # mặt ngoài quay +X
            with nhom(rot=(0, 0, 0), s=co):
                if kieu == "tron":
                    tru(0.27, 0.12, (0, -0.02, 0), dem, "y", 0.05)
                    tru(0.24, day, (0, -0.06 - day / 2, 0), mau, "y", 0.05)
                    tru(0.13, 0.04, (0, -0.07 - day, 0), nhan or mau, "y", 0.015)
                elif kieu == "vuong":
                    dun(bo_goc(0.44, 0.58, 0.13), 0.12, dem, (0, -0.02, 0), DUNG, 0.04)
                    dun(bo_goc(0.4, 0.54, 0.1), day, mau, (0, -0.06 - day / 2, 0), DUNG, 0.045)
                    dun(bo_goc(0.24, 0.3, 0.06), 0.04, nhan or mau, (0, -0.07 - day, 0.04), DUNG, 0.012)
                    for i in range(3):
                        hop((0.2, 0.03, 0.025), (0, -0.075 - day, -0.17 - i * 0.04), dem, 0, vien=False)
                elif kieu == "goc":
                    p = [(-0.2, -0.3), (0.12, -0.3), (0.24, -0.12), (0.24, 0.16), (0.1, 0.3), (-0.16, 0.3), (-0.25, 0.1), (-0.25, -0.14)]
                    dun([(a * 1.08, b * 1.08) for a, b in p], 0.12, dem, (0, -0.02, 0), DUNG, 0.03)
                    dun(p, day, mau, (0, -0.06 - day / 2, 0), DUNG, 0.05)
                    dun([(a * 0.55, b * 0.55) for a, b in p], 0.05, nhan or mau, (0, -0.07 - day, 0), DUNG, 0.015)

    hai_ben(f)
    if mic:
        quet(cong([(x + 0.12, -0.12, z - 0.18), (x + 0.1, -0.42, z - 0.3), (0.42, -0.66, z - 0.33), (0.2, -0.72, z - 0.31)], 6), 0.026, dem, m=8)
        cau(0.07, (0.18, -0.72, z - 0.31), dem, s=(1.4, 0.8, 0.8))


def quai_vai(mau, w=0.3, x=0.56, day=0.07, o=0.1, zt=3.55, zs=3.55, **k):
    """Dây vai từ ngực vòng qua vai ra lưng."""
    p = [(x, -0.5 - o, zt), (x, -0.5 - o, 3.8), (x, -0.5 - o * 0.7, 3.98), (x, -0.36, 4.0 + o), (x, 0, 4.02 + o), (x, 0.36, 4.0 + o), (x, 0.5 + o * 0.7, 3.98), (x, 0.5 + o, 3.8), (x, 0.5 + o, zs)]
    hai_ben(lambda: bang(cong(p, 3), w, day, mau, ngang=(1, 0, 0), **k))




def quai_cam(mau, y=-0.12, z0=4.72, rong=0.09):
    p = [(0.64, y + 0.1, z0), (0.62, y, 4.4), (0.5, y - 0.2, 4.1), (0.28, y - 0.32, 3.97), (0, y - 0.36, 3.94)]
    hai_ben(lambda: bang(cong(p, 5), rong, 0.045, mau, n=None, ngang=(0.1, 1, 0.1)))
    with nhom((0, y - 0.38, 3.95)):
        khoa(0.16, 0.08)


def kinh_bao_ho(vo, mat, day, lat=0, z=4.7, c=1.0, r=0.62):
    """Kính bảo hộ một mảnh ôm mặt."""
    D = Cau((0, 0, z), (r, r - 0.02, r - 0.02), 0.6, 0.85)
    p = [(-0.5, 0.08), (-0.46, 0.17), (0.46, 0.17), (0.5, 0.08), (0.47, -0.1), (0.3, -0.18), (0.12, -0.1), (-0.12, -0.1), (-0.3, -0.18), (-0.47, -0.1)]
    D.om([(a * c, b * c) for a, b in p], 0.14, vo, 0, lat, 0.0, 0.04)
    D.om([(a * 0.86 * c, b * 0.74 * c) for a, b in p], 0.04, mat, 0, lat, 0.13, 0.02)
    D.om([(-0.3, -0.03), (-0.2, -0.03), (-0.08, 0.1), (-0.18, 0.1)], 0.012, "FFF3D6/b", 0, lat, 0.168, 0, vien=False)
    D.doc([(a, lat) for a in (40, 60, 80, 100)], 0.13, day, 0.04, 0.02)
    D.doc([(-a, lat) for a in (40, 60, 80, 100)], 0.13, day, 0.04, 0.02)


def vom_vai(mau, r=(0.53, 0.54, 0.5), z=3.6, mep=((0, 6), (90, -14), (180, 6)), day=0.1, e=0.6, x=1.5, o=0.02, **k):
    c = Cau((x, 0, z), r, e, e)
    c.vo(list(mep), o, o + day, mau, **k)
    return c


def duong(h, ds, o):
    """Đường 3D trên thân qua các điểm (u, z)."""
    ra = []
    for (a, b), (c, d) in zip(ds, ds[1:]):
        for i in range(8):
            t = i / 8
            ra.append(h.diem(a + (c - a) * t, b + (d - b) * t, o))
    return ra + [h.diem(ds[-1][0], ds[-1][1], o)]


def vanh_day(h, z, r, mau, o=0.0, **k):
    """Dây thừng hay ống tròn quấn một vòng quanh thân."""
    quet([h.diem(h.L * i / 48, z, o) for i in range(48)], r, mau, True, m=8, **k)


def bong(h, z0, z1, n, mau, o=0.03, phong=0.08, **k):
    """Lớp chần bông: n múi ngang."""
    zs, s = [], (z1 - z0) / n
    for i in range(n):
        for t, q in ((0.04, 0), (0.2, 0.7), (0.5, 1), (0.8, 0.7), (0.96, 0)):
            zs.append((z0 + (i + t) * s, o + q * phong))
    h.khoi([(z0, o - 0.04)] + zs + [(z1, o - 0.04)], mau, goc_min=60, **k)


def manh_vo(f, w, h, nx, ny, seed=1, khe=0.045, cat=0.5):
    """Chia ô w x h thành mảnh đá vỡ lệch nhau; gọi f(đa giác, tâm, i)."""
    import random

    g = random.Random(seed)
    P = [[(-w / 2 + w * i / nx + (0 if i in (0, nx) else g.uniform(-1, 1) * w / nx * 0.28), -h / 2 + h * j / ny + (0 if j in (0, ny) else g.uniform(-1, 1) * h / ny * 0.28)) for i in range(nx + 1)] for j in range(ny + 1)]
    ds = []
    for j in range(ny):
        for i in range(nx):
            q = [P[j][i], P[j][i + 1], P[j + 1][i + 1], P[j + 1][i]]
            if g.random() < cat:
                ds += [[q[0], q[1], q[2]], [q[0], q[2], q[3]]] if g.random() < 0.5 else [[q[0], q[1], q[3]], [q[1], q[2], q[3]]]
            else:
                ds.append(q)
    for n, q in enumerate(ds):
        cx, cy = sum(a for a, _ in q) / len(q), sum(b for _, b in q) / len(q)
        ra = []
        for a, b in q:
            d = math.hypot(a - cx, b - cy)
            m = max(0.2, 1 - khe / d)
            ra.append((cx + (a - cx) * m, cy + (b - cy) * m))
        f(ra, (cx, cy), n)


def sao(r, k=0.45, n=5):
    return [((r if i % 2 == 0 else r * k) * math.sin(math.pi * i / n), (r if i % 2 == 0 else r * k) * math.cos(math.pi * i / n)) for i in range(2 * n)]


def long_thu(p, r, mau, n=2, seed=3):
    """Viền lông thú: chùm cầu nhỏ dọc theo đường p."""
    import random

    g = random.Random(seed)
    ds = []
    for q in p:
        for _ in range(n * 3):
            d = Vector((g.uniform(-1, 1), g.uniform(-1, 1), g.uniform(-1, 1))) * r * 0.6
            ds.append((tuple(Vector(q) + d), r * g.uniform(0.5, 0.75), (1, 1, 1.15)))
    huu_co(ds, mau, o=0.03, lam_min=2, tam_giac=9000)
