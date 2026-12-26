"""Khối dựng hòm loot: màu phẳng theo mặt, mép vát sáng hơn, viền tối là vỏ lật.

1 đơn vị = 2 stud. Đáy z = 0, mặt trước là -Y, phải +X. Mỗi hàm thêm một vỏ kín vào phần đang mở (`phan`).
Màu: 'RRGGBB'; thêm '*' là phát sáng, '~' là kính. Phần chuyển động khai bằng `phan` với bản lề hoặc đoạn trượt.
"""
import math
from contextlib import contextmanager

import bmesh
from mathutils import Euler, Matrix, Vector

SAI = 0.012  # cung tròn lệch tối đa so với tròn thật (đơn vị món)
HOM = {}
VO, PHAN, NGAN, HIEN = [], {}, [Matrix()], ["Than"]


def hom(ma, ten, cap):
    def ghi(f):
        HOM[ma] = dict(ten=ten, cap=cap, dung=f)
        return f
    return ghi


def lam_lai():
    VO.clear()
    PHAN.clear()
    NGAN[:] = [Matrix()]
    HIEN[:] = ["Than"]


def mt(loc=(0, 0, 0), rot=(0, 0, 0), s=1):
    s = (s, s, s) if isinstance(s, (int, float)) else s
    return Matrix.Translation(loc) @ Euler([math.radians(a) for a in rot]).to_matrix().to_4x4() @ Matrix.Diagonal((*s, 1))


@contextmanager
def nhom(loc=(0, 0, 0), rot=(0, 0, 0), s=1):
    NGAN.append(NGAN[-1] @ mt(loc, rot, s))
    try:
        yield
    finally:
        NGAN.pop()


@contextmanager
def phan(ten, goc=(0, 0, 0), truc=None, mo=0, truot=None):
    """Phần chuyển động. goc: chỗ bản lề; truc, mo: trục và góc mở (độ); truot: đoạn trượt khi mở. Trong nhóm, gốc là bản lề."""
    m = NGAN[-1]
    PHAN[ten] = dict(goc=tuple(m @ Vector(goc)), truc=tuple((m.to_3x3() @ Vector(truc)).normalized()) if truc else None, mo=mo,
                     truot=tuple(m.to_3x3() @ Vector(truot)) if truot else None)
    HIEN.append(ten)
    try:
        with nhom(goc):
            yield
    finally:
        HIEN.pop()


def nap(d, h, mo=108, ten="Nap"):
    """Nắp bản lề sau; trong nhóm, tâm nắp ở (0, -d/2, 0)."""
    return phan(ten, (0, d / 2, h), (1, 0, 0), -mo)


def them(bm, mau, loc=(0, 0, 0), rot=(0, 0, 0), s=1, goc=40, vien=True, hop_vo=None, cap=True):
    """mau: một màu, hoặc danh sách theo material_index. Mặt có chỉ số lẻ hơn danh sách một bậc là mép vát (màu sáng).

    vien: có viền tối; cap: có tính vào viền màu cấp (chi tiết nhỏ thòi ra ngoài thì tắt để viền không bị kéo lệch)."""
    M = NGAN[-1] @ mt(loc, rot, s)
    bm.transform(M)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bm.calc_volume(signed=True) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    bm.verts.ensure_lookup_table()
    ds = [mau] if isinstance(mau, str) else list(mau)
    VO.append(dict(phan=HIEN[-1], dinh=[v.co.copy() for v in bm.verts], mat=[[v.index for v in f.verts] for f in bm.faces],
                   mau=[ds[f.material_index] if f.material_index < len(ds) else ds[0] + "^" for f in bm.faces], goc=goc, vien=vien, cap=cap,
                   vo=[M @ Vector(p) for p in hop_vo] if hop_vo else None, ho=sum(len(e.link_faces) != 2 for e in bm.edges)))
    bm.free()


def vat(bm, b, goc=40):
    if b > 0:
        bm.normal_update()
        e = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > math.radians(goc)]
        for f in bmesh.ops.bevel(bm, geom=e, offset=b, segments=1, profile=0.5, affect="EDGES", clamp_overlap=True)["faces"]:
            f.material_index = 1


def canh(r, it=6):
    return max(it, 2 * round(math.pi * math.sqrt(max(r, 1e-6) / (2 * SAI)) / 2))


def hop(co, loc, mau, b=0.03, rot=(0, 0, 0), **k):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bm.transform(Matrix.Diagonal((*co, 1)))
    vat(bm, b if b >= 0.02 and min(co) >= 0.075 else 0)
    c = [(x * co[0] / 2, y * co[1] / 2, z * co[2] / 2) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
    them(bm, mau, loc, rot, hop_vo=c, **k)


TRUC = {"z": (0, 0, 0), "x": (0, 90, 0), "y": (90, 0, 0)}


def tru(r, h, loc, mau, truc="z", b=0, r2=None, rot=None, n=None, **k):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=n or canh(max(r, r2 or 0)), radius1=r, radius2=r if r2 is None else r2, depth=h)
    vat(bm, b, 50)
    them(bm, mau, loc, rot or TRUC[truc], goc=50, **k)


def tien(bien, mau, loc=(0, 0, 0), rot=(0, 0, 0), n=None, s=1, vong=False, a0=0, **k):
    """Tròn xoay kín quanh Z. bien: [(r, z)] từ dưới lên; vong: biên dạng khép (vành)."""
    if not vong:
        bien = ([(0, bien[0][1])] if bien[0][0] > 1e-5 else []) + list(bien) + ([(0, bien[-1][1])] if bien[-1][0] > 1e-5 else [])
    n = n or canh(max(q[0] for q in bien), 6)
    bm = bmesh.new()
    goc = [2 * math.pi * i / n + math.radians(a0) for i in range(n)]
    vv = [[bm.verts.new((0, 0, z))] if r <= 1e-5 else [bm.verts.new((r * math.cos(a), r * math.sin(a), z)) for a in goc] for r, z in bien]
    for j in range(len(vv) if vong else len(vv) - 1):
        a, b = vv[j], vv[(j + 1) % len(vv)]
        for i in range(n):
            q = (i + 1) % n
            if len(a) > 1 or len(b) > 1:
                bm.faces.new([a[0], b[q], b[i]] if len(a) == 1 else [a[i], a[q], b[0]] if len(b) == 1 else [a[i], a[q], b[q], b[i]])
    them(bm, mau, loc, rot, s, **k)


def cau(r, loc, mau, s=(1, 1, 1), n=None, **k):
    n = n or canh(r * max(s))
    m = max(3, n // 2)
    tien([(r * math.sin(math.pi * i / m), -r * math.cos(math.pi * i / m)) for i in range(m + 1)], mau, loc, n=n, s=s, goc=80, **k)


def vanh(r1, r2, z1, z2, mau, **k):
    tien([(r1, z1), (r2, z1), (r2, z2), (r1, z2)], mau, vong=True, **k)


def quet(tam, r, mau, kin=False, m=None, bk=None, **k):
    """Ống đa giác m cạnh dọc đường gấp khúc."""
    p = [Vector(q) for q in tam]
    n, m = len(p), m or (6 if r >= 0.04 else 5)
    t = [(p[(i + 1) % n] - p[i - 1] if kin or 0 < i < n - 1 else p[1] - p[0] if i == 0 else p[-1] - p[-2]).normalized() for i in range(n)]
    u = t[0].orthogonal().normalized()
    bm, vv = bmesh.new(), []
    for i in range(n):
        u = (u - t[i] * u.dot(t[i])).normalized()
        w = t[i].cross(u)
        q = r * (bk[i] if bk else 1)
        vv.append([bm.verts.new(p[i] + (u * math.cos(2 * math.pi * j / m) + w * math.sin(2 * math.pi * j / m)) * q) for j in range(m)])
    for i in range(n if kin else n - 1):
        a, b = vv[i], vv[(i + 1) % n]
        for j in range(m):
            bm.faces.new([a[j], a[(j + 1) % m], b[(j + 1) % m], b[j]])
    if not kin:
        bm.faces.new(vv[0][::-1])
        bm.faces.new(vv[-1])
    them(bm, mau, goc=65, **k)


def xuyen(R, r, loc, mau, truc="z", rot=None, n=None, m=5, **k):
    n = n or canh(R, 8)
    with nhom(loc, rot or TRUC[truc]):
        quet([(R * math.cos(2 * math.pi * i / n), R * math.sin(2 * math.pi * i / n), 0) for i in range(n)], r, mau, True, m, **k)


def cong(diem, moi=3):
    """Đường cong mềm đi qua các điểm."""
    p = [Vector(q) for q in diem]
    p = [p[0] * 2 - p[1]] + p + [p[-1] * 2 - p[-2]]
    ra = []
    for i in range(1, len(p) - 2):
        a, b, c, d = p[i - 1:i + 3]
        for j in range(moi):
            t = j / moi
            ra.append(((b * 2) + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t * t + (b * 3 - a - c * 3 + d) * t**3) / 2)
    return ra + [p[-2]]


def dun(diem, day, mau, loc=(0, 0, 0), rot=(0, 0, 0), b=0, **k):
    """Đùn hình phẳng (XY) dày `day`, tâm giữa bề dày."""
    bm = bmesh.new()
    f = bm.faces.new([bm.verts.new((x, y, -day / 2)) for x, y in diem])
    e = bmesh.ops.extrude_face_region(bm, geom=[f])["geom"]
    bmesh.ops.translate(bm, verts=[v for v in e if isinstance(v, bmesh.types.BMVert)], vec=(0, 0, day))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    vat(bm, b, 60)
    them(bm, mau, loc, rot, **k)


def tron(r, x=0, y=0, n=None, a0=0, a1=360):
    dong = a1 - a0 >= 360
    n = n or canh(r)
    return [(x + r * math.cos(math.radians(a0 + (a1 - a0) * i / (n if dong else n - 1))), y + r * math.sin(math.radians(a0 + (a1 - a0) * i / (n if dong else n - 1)))) for i in range(n)]


def bo_goc(w, h, r):
    n = 2 if r < 0.09 else 3
    ra = []
    for cx, cy, a in ((w / 2 - r, h / 2 - r, 0), (-w / 2 + r, h / 2 - r, 90), (-w / 2 + r, -h / 2 + r, 180), (w / 2 - r, -h / 2 + r, 270)):
        ra += tron(r, cx, cy, n, a, a + 90)
    return ra


def tam(w, h, day, mau, loc, rot=(0, 0, 0), r=0.06, b=0, **k):
    dun(bo_goc(w, h, r), day, mau, loc, rot, b, **k)


def loft(vong, mau, day=True, dinh=True, mep=(), **k):
    """vong: [(điểm xy, z)] cùng số điểm. mep: số thứ tự dải là mép sáng."""
    bm = bmesh.new()
    ds = [[bm.verts.new((x, y, z)) for x, y in p] for p, z in vong]
    n = len(ds[0])
    for j, (a, b) in enumerate(zip(ds, ds[1:])):
        for i in range(n):
            bm.faces.new([a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]]).material_index = j in mep
    if day:
        bm.faces.new(ds[0][::-1])
    if dinh:
        bm.faces.new(ds[-1])
    them(bm, mau, **k)


def dai_vong(q1, q2, z1, z2, mau, day=0.05, **k):
    """Đai ôm quanh thân, rỗng giữa để không lấp lòng hòm. q1, q2: đường bao dưới và trên."""
    x = max(p[0] for p in q1)
    y = max(p[1] for p in q1)
    trong = lambda q: [(a * (1 - day / x), b * (1 - day / y)) for a, b in q]
    loft([(q1, z1), (q2, z2), (trong(q2), z2), (trong(q1), z1), (q1, z1)], mau, day=False, dinh=False, **k)


def lap(co, loc):
    """Khối chỉ dùng khi tính viền màu cấp: lấp chỗ lõm để viền không chạy vào trong lòng hòm."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bm.transform(Matrix.Diagonal((*co, 1)))
    them(bm, "lap", loc)


def chau(w, d, h, mau, day=0.07, sau=None, r=0.06, duoi=1.0, trong="2A2D36", **k):
    """Thân hộp rỗng miệng, góc bo r, đáy thu theo `duoi`; lòng tô màu `trong`."""
    sau = sau or h - 0.12
    def q(a, b, s=1):
        return [(x * s, y * s) for x, y in bo_goc(a, b, r)]
    def lo(z):
        n = len(bo_goc(w, d, r))
        p = bo_goc(w - 2 * day, d - 2 * day, max(r - day, 0.02) if n == 8 else max(r - day, 0.09))
        return p, z
    c = 0.035
    loft([(q(w - 2 * c, d - 2 * c, duoi), 0), (q(w, d, duoi + (1 - duoi) * c / h), c), (q(w, d), h - 0.03), (q(w - 0.05, d - 0.05), h), lo(h), lo(h - sau)], mau, mep=(0, 2), **k)
    loft([(q(w - 0.06, d - 0.06, duoi), 0.01), (q(w - 0.06, d - 0.06), h - 0.01)], "lap")
    p, z = lo(h - sau)
    trong_ = [(x * 1.001, y * 1.001) for x, y in p]
    bm = bmesh.new()  # lớp lót lòng: thành và đáy, mặt quay vào trong
    a = [bm.verts.new((x * 0.998, y * 0.998, z + 0.008)) for x, y in trong_]
    b = [bm.verts.new((x * 0.985, y * 0.985, h - 0.03)) for x, y in trong_]
    b2 = [bm.verts.new((x * 1.02, y * 1.02, h - 0.03)) for x, y in trong_]
    a2 = [bm.verts.new((x * 1.02, y * 1.02, z - 0.02)) for x, y in trong_]
    n = len(a)
    for u, v in ((a, b), (b, b2), (b2, a2)):
        for i in range(n):
            bm.faces.new([u[i], v[i], v[(i + 1) % n], u[(i + 1) % n]])
    bm.faces.new(a)
    bm.faces.new(a2[::-1])
    them(bm, trong, vien=False)


def bon(x, y):
    for a in (-1, 1):
        for b in (-1, 1):
            yield a * x, b * y, a, b


def goc_hop(w, d, z, mau, c=0.24, h=0.24, t=0.035, b=0.04, **k):
    for x, y, *_ in bon(w / 2 - c / 2 + t, d / 2 - c / 2 + t):
        hop((c, c, h), (x, y, z), mau, b, **k)


def dai(w, d, h, x, mau, r=0.14, t=0.03):
    for q in (-1, 1):
        hop((r, 0.08, h), (x, q * (d / 2 + t - 0.04), h / 2), mau, 0.02)


def dinh(ds, mau="C9D2DE", r=0.035):
    """Đầu đinh lục giác trên mặt trước."""
    for p in ds:
        tru(r, 0.05, p, mau, "y", n=6, vien=False)


def tay_hong(w, h, mau, L=0.42, ra=0.13, r=0.04, cs="1F232D"):
    for q in (-1, 1):
        x = q * w / 2
        for y in (-1, 1):
            hop((0.08, 0.1, 0.13), (x + q * 0.02, y * L / 2, h), mau, 0, vien=False)
        quet([(x + q * 0.03, -L / 2, h), (x + q * ra, -L / 2 + 0.04, h - 0.03), (x + q * ra, L / 2 - 0.04, h - 0.03), (x + q * 0.03, L / 2, h)], r, cs)


def de_chot(x, y, z, w=0.2, h=0.3, nen="4B546A"):
    hop((w * 1.15, 0.06, h * 0.5), (x, y - 0.01, z - h * 0.5), nen, 0, vien=False)


def chot(x, y, z, mau, w=0.2, h=0.3, nen="4B546A"):
    """Lẫy khóa, gắn vào nắp và đi theo nắp."""
    hop((w, 0.08, h), (x, y - 0.045, z - h * 0.12), mau, 0.022, cap=False)
    hop((w * 0.55, 0.04, 0.05), (x, y - 0.09, z - h * 0.32), nen, 0, vien=False)


def lot(w, d, mau="2F3340", z=-0.012):
    """Lớp lót mặt trong nắp."""
    tam(w - 0.16, d - 0.16, 0.03, mau, (0, 0, z), vien=False)


def van(w, d, h, mau, n=4, z=0, ke=0.02):
    """Ván ngang bốn mặt."""
    hh = h / n
    for i in range(n):
        m, zz = mau[i % len(mau)], z + hh * (i + 0.5)
        for q in (-1, 1):
            hop((w, 0.08, hh - ke), (0, q * (d / 2 - 0.04), zz), m, 0.02, vien=False)
            hop((0.08, d - 0.16, hh - ke), (q * (w / 2 - 0.04), 0, zz), m, 0.02, vien=False)


def long_go(w, d, h, mau="3A2A20", trong="4A3424"):
    chau(w - 0.05, d - 0.05, h - 0.03, mau, 0.09, r=0.03, trong=trong)


def sao(r1, r2, n=5, a0=90):
    return [((r1 if i % 2 == 0 else r2) * math.cos(math.radians(a0 + 180 * i / n)), (r1 if i % 2 == 0 else r2) * math.sin(math.radians(a0 + 180 * i / n))) for i in range(2 * n)]


def soc(w, h, loc, rot, n=6, a="F5C518", b="2B303D", day=0.05, ng=0.12):
    """Dải sọc cảnh báo chéo."""
    with nhom(loc, rot):
        tam(w, h, day, b, (0, 0, 0), r=0.03, vien=False)
        for i in range(n):
            x, k = -w / 2 + w / n * (i + 0.5), w / n * 0.27
            g = lambda v: max(-w / 2, min(w / 2, v))
            dun([(g(x - k - ng / 2), -h / 2 + .015), (g(x + k - ng / 2), -h / 2 + .015), (g(x + k + ng / 2), h / 2 - .015), (g(x - k + ng / 2), h / 2 - .015)], day + 0.02, a, vien=False)
