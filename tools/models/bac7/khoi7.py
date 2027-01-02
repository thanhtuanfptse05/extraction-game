"""Khối dựng model bậc 7 (kiểu A: màu phẳng, viền đậm). Khung: docs/design/model/khung-do-bac-7.md.

Mỗi hàm thêm một vỏ kín vào phần đang mở (`phan`). Toạ độ theo đơn vị icon (món cao khoảng 2), trước mặt là -Y,
phải +X, trên +Z; `mon(..., rong=...)` cho cỡ thật theo stud.

Màu: 'RRGGBB' rồi tới chất: không ghi = sơn mờ nhẹ, '/k' kim loại, '/b' nhựa bóng, '/x' cao su hay vải,
'*' phát sáng (Neon), '~' kính trong. `man(...)` là màn hình, hình trên đó do code vẽ lúc chạy.
"""

import math
from contextlib import contextmanager

import bmesh
from mathutils import Euler, Matrix, Vector

PI = math.pi
MON = {}
NGAN = [Matrix()]
VO = []  # các vỏ của món đang dựng
PHAN = {}  # tên phần -> thông tin khớp
HIEN = ["Than"]
DUNG = (90, 0, 0)  # đặt hình đùn đứng, mặt quay về trước
NHE = [False]  # bản nhẹ cho điện thoại: số cạnh theo bán kính, vát một đoạn
HUU_NHE = [0.45]  # bản nhẹ: phần tam giác giữ lại của khối hữu cơ
SAI = 0.005  # bản nhẹ: cung tròn lệch tối đa ngần này so với tròn thật (đơn vị món, món cao khoảng 2)


def canh(n, r, it=6):
    """Số cạnh của vòng tròn bán kính r: bản nhẹ chỉ dùng đủ cạnh để mắt thấy tròn."""
    if not NHE[0]:
        return n
    return min(n, max(it, 2 * round(PI * math.sqrt(max(r, 1e-6) / (2 * SAI)) / 2)))


def bot_diem(p, bk, sai, kin):
    """Bản nhẹ: bỏ điểm nằm gần như thẳng hàng trên đường quét (Douglas-Peucker)."""
    n = len(p)
    if n < 4:
        return p, bk

    def dq(a, b):
        u, xa, vt = p[b % n] - p[a], 0, None
        for i in range(a + 1, b):
            w = p[i] - p[a]
            t = max(0, min(1, w.dot(u) / max(u.length_squared, 1e-12)))
            d = (w - u * t).length + (abs(bk[i] - bk[a]) * sai if bk else 0)
            if d > xa:
                xa, vt = d, i
        return [] if xa <= sai else dq(a, vt) + [vt] + dq(vt, b)

    if kin:
        c = [0, n // 3, 2 * n // 3]
        g = [c[0], *dq(c[0], c[1]), c[1], *dq(c[1], c[2]), c[2], *dq(c[2], n)]
    else:
        g = [0, *dq(0, n - 1), n - 1]
    return [p[i] for i in g], [bk[i] for i in g] if bk else None


def mon(ma, **tt):
    def ghi(f):
        MON[ma] = (f, tt)
        return f

    return ghi


def lam_lai():
    VO.clear()
    PHAN.clear()
    NGAN[:] = [Matrix()]
    HIEN[:] = ["Than"]
    PHAN["Than"] = {"cha": None, "goc": (0, 0, 0)}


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
def phan(ten, goc=(0, 0, 0), truc=None, goc_kia=0, quay=False):
    """Phần chuyển động. goc: chỗ khớp; truc: trục khớp; goc_kia: góc sang trạng thái kia; quay: quay tròn được."""
    m = NGAN[-1]
    g = {"cha": HIEN[-1], "goc": tuple(m @ Vector(goc))}
    if truc:
        g["truc"] = tuple((m.to_3x3() @ Vector(truc)).normalized())
        g["goc_kia"] = goc_kia
        g["quay"] = quay
    PHAN[ten] = g
    HIEN.append(ten)
    try:
        yield
    finally:
        HIEN.pop()


def them(bm, mau, loc=(0, 0, 0), rot=(0, 0, 0), s=1, goc_min=38, vien=True):
    lop = bm.verts.layers.float_vector.new("cuc")  # toạ độ riêng của khối, dùng trải hình `tranh`
    for v in bm.verts:
        v[lop] = v.co
    bm.transform(NGAN[-1] @ mt(loc, rot, s))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    if not (mau if isinstance(mau, str) else mau[0]).startswith("#"):
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        if bm.calc_volume(signed=True) < 0:  # khối mép gập có khi bị lật cả vỏ vào trong
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
    bm.verts.ensure_lookup_table()
    mau = [mau] if isinstance(mau, str) else mau
    VO.append(
        {
            "phan": HIEN[-1],
            "dinh": [v.co.copy() for v in bm.verts],
            "mat": [[v.index for v in f.verts] for f in bm.faces],
            "mau": [mau[f.material_index] for f in bm.faces],
            "cuc": [tuple(v[lop]) for v in bm.verts],
            "goc_min": goc_min,
            "vien": vien,
            "ho": 0 if mau[0].startswith("#") else sum(1 for e in bm.edges if len(e.link_faces) != 2),
            "tich": 1 if mau[0].startswith("#") else bm.calc_volume(signed=True),
        }
    )
    bm.free()


def vat(bm, b, doan=1, goc=40):
    if NHE[0]:
        doan, b = 2 if b >= 0.06 else 1, 0 if b < 0.011 else b
    if b > 0:
        bm.normal_update()
        canh = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > math.radians(goc)]
        bmesh.ops.bevel(bm, geom=canh, offset=b, segments=doan, profile=0.6, affect="EDGES", clamp_overlap=True)


def mem(k):
    """Bản nhẹ: mép vát một đoạn vẫn trông tròn vì pháp tuyến tính theo diện tích, mặt lớn giữ phẳng."""
    if NHE[0]:
        k.setdefault("goc_min", 50)


def hop(co, loc, mau, b=0.03, rot=(0, 0, 0), doan=2, **k):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bm.transform(Matrix.Diagonal((*co, 1)))
    vat(bm, min(b, min(co) * 0.45), doan)
    mem(k)
    them(bm, mau, loc, rot, **k)


TRUC = {"z": (0, 0, 0), "x": (0, 90, 0), "y": (90, 0, 0)}


def tru(r, h, loc, mau, truc="z", b=0.02, r2=None, n=28, rot=None, **k):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=canh(n, max(r, r2 or 0)), radius1=r, radius2=r if r2 is None else r2, depth=h)
    vat(bm, min(b, h * 0.45, r * 0.45), 2, 50)
    them(bm, mau, loc, rot or TRUC[truc], **k)


def cau(r, loc, mau, s=(1, 1, 1), rot=(0, 0, 0), n=20, **k):
    bm = bmesh.new()
    n = canh(n, r * max(s))
    bmesh.ops.create_uvsphere(bm, u_segments=n, v_segments=max(4, n // 2), radius=r)
    them(bm, mau, loc, rot, s, goc_min=70, **k)


def tien(bien, mau, loc=(0, 0, 0), rot=(0, 0, 0), dai=None, n=40, s=1, vong=False, **k):
    """Khối tròn xoay kín. bien: [(r, z)] từ dưới lên, hai đầu tự đóng về trục; vong=True: biên dạng khép (vành)."""
    if not vong:
        bien = ([(0, bien[0][1])] if bien[0][0] > 1e-5 else []) + list(bien) + ([(0, bien[-1][1])] if bien[-1][0] > 1e-5 else [])
    n = canh(n, max(q[0] for q in bien), 8)
    ds, cs = [mau], bmesh.new()
    vv = [
        [cs.verts.new((0, 0, z))]
        if r <= 1e-5
        else [cs.verts.new((r * math.cos(2 * PI * i / n), r * math.sin(2 * PI * i / n), z)) for i in range(n)]
        for r, z in bien
    ]
    m = len(vv)
    for j in range(m if vong else m - 1):
        a, b, mi = vv[j], vv[(j + 1) % m], 0
        if dai and j in dai:
            if dai[j] not in ds:
                ds.append(dai[j])
            mi = ds.index(dai[j])
        for i in range(n):
            q = (i + 1) % n
            if len(a) == 1 and len(b) == 1:
                continue
            f = [a[0], b[q], b[i]] if len(a) == 1 else [a[i], a[q], b[0]] if len(b) == 1 else [a[i], a[q], b[q], b[i]]
            cs.faces.new(f).material_index = mi
    them(cs, ds, loc, rot, s, **k)


def vanh(r1, r2, z1, z2, mau, **k):
    tien([(r1, z1), (r2, z1), (r2, z2), (r1, z2)], mau, vong=True, **k)


def quet(tam, r, mau, kin=False, m=8, loc=(0, 0, 0), rot=(0, 0, 0), s=1, bk=None, m2=None, **k):
    """Quét đa giác m cạnh dọc đường gấp khúc."""
    p = [Vector(q) for q in tam]
    if NHE[0]:
        p, bk = bot_diem(p, bk, SAI, kin)
        m = canh(m, r, 4)
    n = len(p)
    t = [(p[(i + 1) % n] - p[i - 1] if kin or 0 < i < n - 1 else p[1] - p[0] if i == 0 else p[-1] - p[-2]).normalized() for i in range(n)]
    u = t[0].orthogonal().normalized()
    bm, vv = bmesh.new(), []
    for i in range(n):
        u = (u - t[i] * u.dot(t[i])).normalized()
        w = t[i].cross(u)
        rr = r * (bk[i] if bk else 1)
        vv.append([bm.verts.new(p[i] + (u * math.cos(2 * PI * j / m) + w * math.sin(2 * PI * j / m)) * rr) for j in range(m)])
    for i in range(n if kin else n - 1):
        a, b = vv[i], vv[(i + 1) % n]
        lech = 0
        if kin and i == n - 1:
            lech = min(range(m), key=lambda d: sum((a[j].co - b[(j + d) % m].co).length for j in range(m)))
        for j in range(m):
            bm.faces.new([a[j], a[(j + 1) % m], b[(j + 1 + lech) % m], b[(j + lech) % m]])
    if not kin:
        bm.faces.new(vv[0][::-1])
        bm.faces.new(vv[-1])
    them(bm, mau, loc, rot, s, goc_min=62, **k)


def xuyen(R, r, loc, mau, truc="z", rot=None, n=36, cung=360, **k):
    kin = cung >= 360
    n = canh(n, R, 8) if kin else n
    p = [(R * math.cos(math.radians(cung) * i / n), R * math.sin(math.radians(cung) * i / n), 0) for i in range(n + (not kin))]
    quet(p, r, mau, kin, loc=loc, rot=rot or TRUC[truc], **k)


def cong(diem, moi=5):
    """Đường cong mềm đi qua các điểm."""
    p = [Vector(q) for q in diem]
    p = [p[0] * 2 - p[1]] + p + [p[-1] * 2 - p[-2]]
    ra = []
    for i in range(1, len(p) - 2):
        a, b, c, d = p[i - 1 : i + 3]
        for j in range(moi):
            t = j / moi
            ra.append(((b * 2) + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t * t + (b * 3 - a - c * 3 + d) * t**3) / 2)
    return ra + [p[-2]]


def dun(diem, day, mau, loc=(0, 0, 0), rot=(0, 0, 0), b=0.02, doan=2, **k):
    """Đùn một hình phẳng (XY) dày `day`, tâm ở giữa bề dày."""
    bm = bmesh.new()
    f = bm.faces.new([bm.verts.new((x, y, -day / 2)) for x, y in diem])
    e = bmesh.ops.extrude_face_region(bm, geom=[f])["geom"]
    bmesh.ops.translate(bm, verts=[v for v in e if isinstance(v, bmesh.types.BMVert)], vec=(0, 0, day))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if b:
        vat(bm, min(b, day * 0.45), doan)
        mem(k)
    them(bm, mau, loc, rot, **k)


def tranh(co, ten, loc, rot=(0, 0, 0), day=0.02, nen="2B2F38"):
    """Tấm mỏng có hình tĩnh (nhãn, sọc cảnh báo) nướng vào ảnh màu; mặt có hình quay về +Z của tấm."""
    _tam(co, "@" + ten, loc, rot, day, nen)


def man(co, ten, loc, rot=(0, 0, 0), r=0.0):
    """Màn hình: mảnh riêng, UV 0 đến 1, code vẽ hình lúc chạy."""
    bm = bmesh.new()
    p = [(-co[0] / 2, -co[1] / 2), (co[0] / 2, -co[1] / 2), (co[0] / 2, co[1] / 2), (-co[0] / 2, co[1] / 2)]
    if r:
        p = bo_goc(co[0], co[1], r)
    bm.faces.new([bm.verts.new((x, y, 0)) for x, y in p])
    them(bm, f"#{ten}|{co[0]}|{co[1]}", loc, rot, vien=False)


def _tam(co, mau, loc, rot, day, nen):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bm.transform(Matrix.Diagonal((co[0], co[1], day, 1)))
    bm.normal_update()
    for f in bm.faces:
        f.material_index = 1 if f.normal.z > 0.9 else 0
    them(bm, [nen, f"{mau}|{co[0]}|{co[1]}"], loc, rot, vien=False)


def tron(r, x=0, y=0, n=24, a0=0, a1=360):
    if NHE[0]:
        n = canh(n, r) if a1 - a0 >= 360 else min(n, max(3, round(canh(48, r) * (a1 - a0) / 360) + 1))
    k = n if a1 - a0 >= 360 else n - 1
    return [(x + r * math.cos(math.radians(a0 + (a1 - a0) * i / k)), y + r * math.sin(math.radians(a0 + (a1 - a0) * i / k))) for i in range(n)]


def bo_goc(w, h, r, n=5):
    ra = []
    for cx, cy, a in ((w / 2 - r, h / 2 - r, 0), (-w / 2 + r, h / 2 - r, 90), (-w / 2 + r, -h / 2 + r, 180), (w / 2 - r, -h / 2 + r, 270)):
        ra += tron(r, cx, cy, n, a, a + 90)
    return ra


def tam(w, h, day, mau, loc, rot=(0, 0, 0), r=0.08, b=0.02, **k):
    """Tấm bo góc, mặt quay +Z của tấm."""
    dun(bo_goc(w, h, r), day, mau, loc, rot, b, **k)


def oc(loc, r=0.045, rot=(0, 0, 0), mau="C9D2DE/k"):
    """Đầu ốc có rãnh, mặt quay +Z."""
    with nhom(loc, rot):
        tru(r, 0.035, (0, 0, 0), mau, b=0.01, n=12, vien=False)
        hop((r * 1.3, r * 0.3, 0.02), (0, 0, 0.013), "343A4A", 0, rot=(0, 0, 35), vien=False)


def khe(n, w, h, buoc, loc, rot=(0, 0, 0), mau="20242F/x", day=0.02):
    """Hàng khe thoáng: n thanh w x h, cách nhau buoc theo X."""
    with nhom(loc, rot):
        for i in range(n):
            tam(w, h, day, mau, ((i - (n - 1) / 2) * buoc, 0, 0), r=min(w, h) * 0.45, b=0, vien=False)


def huu_co(cac_cau, mau, o=0.05, lam_min=6, tam_giac=2600, **k):
    """Khối hữu cơ liền: nhiều cầu (tâm, bán kính, tỉ lệ) hòa vào nhau rồi làm mịn."""
    import bpy

    tam_giac = tam_giac * HUU_NHE[0] if NHE[0] else tam_giac
    bm = bmesh.new()
    for c, r, s in cac_cau:
        t = bmesh.new()
        bmesh.ops.create_icosphere(t, subdivisions=3, radius=r)
        t.transform(Matrix.Translation(c) @ Matrix.Diagonal((*s, 1)))
        me = bpy.data.meshes.new("t")
        t.to_mesh(me)
        t.free()
        bm.from_mesh(me)
        bpy.data.meshes.remove(me)
    me = bpy.data.meshes.new("hc")
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new("hc", me)
    bpy.context.collection.objects.link(ob)
    a = ob.modifiers.new("r", "REMESH")
    a.mode, a.voxel_size = "VOXEL", o
    a = ob.modifiers.new("s", "SMOOTH")
    a.factor, a.iterations = 0.6, lam_min
    a = ob.modifiers.new("d", "DECIMATE")
    a.ratio = 1
    dg = bpy.context.evaluated_depsgraph_get()
    n = len(ob.evaluated_get(dg).data.polygons) * 2
    a.ratio = min(1, tam_giac / n)
    dg.update()
    bm = bmesh.new()
    bm.from_mesh(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).data)
    bpy.data.objects.remove(ob)
    them(bm, mau, goc_min=180, **k)
