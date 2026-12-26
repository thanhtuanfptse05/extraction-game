"""Bản sửa cho các món gốc của bộ phong cách có phần rời hoặc hở. Tệp .blend gốc không bị đụng tới:
export_fbx.py và export_blend.py đọc món gốc, gọi hàm sửa ở đây rồi mới xuất.

Mỗi món là danh sách khối rời; khối chọn theo hộp bao. Trục Blender: x, y, z (z lên)."""
import math

import numpy as np


class Khoi:
    def __init__(s, V, F, C):
        s.V, s.F, s.C = np.array(V, float), F, C  # C: màu từng góc của từng mặt

    lo = property(lambda s: s.V.min(0))
    hi = property(lambda s: s.V.max(0))

    def doi(s, d):
        s.V = s.V + np.array(d, float)

    def xoay_x(s, do):
        c = (s.lo + s.hi) / 2
        a = math.radians(do)
        y, z = s.V[:, 1] - c[1], s.V[:, 2] - c[2]
        s.V[:, 1], s.V[:, 2] = c[1] + y * math.cos(a) - z * math.sin(a), c[2] + y * math.sin(a) + z * math.cos(a)

    def mau(s):
        return tuple(np.mean([c for f in s.C for c in f], 0))

    def chep(s, xoay_z=0.0, d=(0, 0, 0), k=1.0):
        a = math.radians(xoay_z)
        V = s.V * k
        V = np.stack([V[:, 0] * math.cos(a) - V[:, 1] * math.sin(a), V[:, 0] * math.sin(a) + V[:, 1] * math.cos(a), V[:, 2]], 1)
        return Khoi(V + np.array(d, float), s.F, s.C)


def hop(x0, x1, y0, y1, z0, z1, mau, toi=0.92):
    V = [(x, y, z) for z in (z0, z1) for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))]
    F = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
    he = (toi * 0.9, 1.0, toi, 1.0, toi, 1.0)
    return Khoi(V, F, [[tuple(min(1, q * h) for q in mau[:3]) + (1.0,)] * 4 for h in he])


def lang_kinh(pts, x0, x1, mau):
    """Khối kéo dài theo x từ đa giác (y, z) ngược chiều kim khi nhìn từ +x."""
    n = len(pts)
    V = [(x0, y, z) for y, z in pts] + [(x1, y, z) for y, z in pts]
    F = [tuple(range(n - 1, -1, -1)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
    return Khoi(V, F, [[tuple(mau[:3]) + (1.0,)] * len(f) for f in F])


def tach(me):
    """Tách lưới thành các khối rời (đỉnh trùng chỗ coi như dính)."""
    V = [tuple(v.co) for v in me.vertices]
    cha = list(range(len(V)))

    def goc(a):
        while cha[a] != a:
            cha[a] = cha[cha[a]]
            a = cha[a]
        return a
    thay = {}
    for i, v in enumerate(V):
        k = tuple(round(q, 3) for q in v)
        if k in thay:
            cha[goc(i)] = goc(thay[k])
        else:
            thay[k] = i
    for p in me.polygons:
        for a in p.vertices:
            cha[goc(a)] = goc(p.vertices[0])
    mau = me.color_attributes["Col"].data
    nhom = {}
    for p in me.polygons:
        nhom.setdefault(goc(p.vertices[0]), []).append(p)
    ra = []
    for ps in nhom.values():
        idx = sorted({a for p in ps for a in p.vertices})
        m = {a: i for i, a in enumerate(idx)}
        ra.append(Khoi([V[a] for a in idx], [tuple(m[a] for a in p.vertices) for p in ps],
                       [[tuple(mau[i].color_srgb) for i in p.loop_indices] for p in ps]))
    return ra


# ---- từng món
def cay(cao):
    def f(K):
        """Thân cây ngắn hơn mép dưới tán: kéo ngọn thân cắm vào giữa tán, giữ độ thon."""
        than = max((k for k in K if k.hi[0] - k.lo[0] < 2.6 and k.lo[2] < 0), key=lambda k: k.hi[2])
        z0, z1 = than.lo[2], than.hi[2]
        ngon = than.V[:, 2] > (z0 + z1) / 2
        tam = than.V[ngon].mean(0)
        than.V[ngon] = tam + (than.V[ngon] - tam) * 0.85
        than.V[ngon, 2] += cao - z1
    return f


DAY_TAN = 8.0  # đáy tán thông, stud (Tuán 25/12, câu 62): cao hơn đầu người 2,8


def thong(K):
    """Tán cây thông lớn nằm ngang mặt người, chui vào được mà không ra được: nâng cả tán lên, kéo dài thân."""
    tan = [k for k in K if k.hi[0] - k.lo[0] > 4 and k.hi[2] > 2]
    nang = DAY_TAN - min(k.lo[2] for k in tan)
    for k in K:
        if k in tan:
            k.doi((0, 0, nang))
        elif k.hi[2] > 2:
            k.V[k.V[:, 2] > 2, 2] += nang


def thong_be(K):
    """Cây thông bé: kéo mép tầng tán dưới cùng xuống sát đất cho tán đặc tới gốc, bỏ gờ rễ nằm kín bên trong (Tuán 25/12)."""
    duoi = min((k for k in K if k.hi[0] - k.lo[0] > 4), key=lambda k: k.lo[2])
    mep = np.hypot(duoi.V[:, 0], duoi.V[:, 1]) > 3
    duoi.V[mep, 2] -= duoi.V[mep, 2].min() + 0.15
    for k in [k for k in K if k.hi[2] < 1]:
        K.remove(k)


def mai(K):
    """Đầu hồi thấp hơn mái một khe, các hàng ngói gần như trùng mặt (nhấp nháy): nâng đầu hồi, bẻ nhẹ từng hàng ngói."""
    hoi = next(k for k in K if len(k.V) == 6)
    x0, x1, w = hoi.lo[0], hoi.hi[0], hoi.hi[1]
    hw = w - 0.2
    def doc(y): return 1.17 + 1.5 * (hw + 0.84 - y) / 2.335
    m = hoi.mau()
    K.remove(hoi)
    K.append(lang_kinh([(-w, 0), (w, 0), (w, doc(w)), (0, doc(0)), (-w, doc(w))], x0 - 0.08, x1 + 0.08, m))
    for k in K:
        d = k.hi - k.lo
        if len(k.V) == 8 and 3.3 < d[1] < 3.6 and d[0] > 20:
            k.xoay_x(4 if (k.lo[1] + k.hi[1]) > 0 else -4)


def bench(K):
    tru = next(k for k in K if k.lo[2] < 0.1)
    for s in (-1, 1):
        x = sorted((s * 2.12, s * 2.48))
        K.append(hop(x[0], x[1], -0.79, -0.5, 2.3, 3.66, tru.mau()))


def campfire(K):
    cui = next(k for k in K if len(k.V) > 20)
    K += [cui.chep(118, (0.03, 0.02, 0.0), 0.96), cui.chep(241, (-0.02, 0.03, 0.02), 1.04)]


def cont_open(K):
    for k in K:
        if k.lo[0] > 11:
            k.doi((-1.3, -0.12 if k.lo[1] > 0 else 0.12, 0))


def forklift(K):
    ghe = next(k for k in K if abs(k.lo[2] - 3.7) < 0.02)
    ghe.doi((0, 0, -0.15))
    cot = next(k for k in K if k.hi[2] > 9.4)
    m = cot.mau()
    K += [hop(2.3, 2.95, -1.15, 1.15, 1.5, 2.1, m), hop(2.82, 3.18, -1.15, 1.15, 8.8, 9.2, m)]


def well(K):
    for k in K:
        if len(k.V) == 8 and k.hi[2] < 7.6 and k.hi[2] > 7.4:
            k.V[k.V[:, 2] > 7, 2] = 8.7


def workbench(K):
    k = next(k for k in K if k.hi[2] > 7.3)
    k.V[k.V[:, 2] < 4, 2] = 3.5


SUA = dict(pine_a=("foliage_nature", thong), pine_b=("foliage_nature", thong), pine_c=("foliage_nature", thong_be),
           tree_green=("foliage_nature", cay(11.0)), tree_gold=("foliage_nature", cay(12.8)),
           roof_24_san=("modular_kit", mai), roof_24_thong=("modular_kit", mai), roof_32_lam=("modular_kit", mai),
           bench=("props_set_dressing", bench), campfire=("props_set_dressing", campfire),
           workbench=("props_set_dressing", workbench), cont_open=("cover_obstacles", cont_open),
           forklift=("cover_obstacles", forklift), well=("cover_obstacles", well))


def doi_tuong(bpy, ten, tep, mat=None):
    """Đọc món gốc từ tệp .blend của bộ, sửa, trả về object mới cùng tên."""
    with bpy.data.libraries.load(tep) as (a, b):
        b.objects = [n for n in a.objects if n == ten]
    if not b.objects:
        raise SystemExit("không thấy %s trong %s" % (ten, tep))
    cu = b.objects[0]
    K = tach(cu.data)
    SUA[ten][1](K)
    V, F, C = [], [], []
    for k in K:
        n = len(V)
        V += [tuple(float(q) for q in v) for v in k.V]
        F += [tuple(n + a for a in f) for f in k.F]
        C += [c for f in k.C for q in f for c in tuple(q)[:3] + (1.0,)]
    me = bpy.data.meshes.new(ten)
    me.from_pydata(V, [], F)
    me.update()
    me.color_attributes.new("Col", "BYTE_COLOR", "CORNER").data.foreach_set("color_srgb", C)
    for m in ([mat] if mat else list(cu.data.materials)):
        me.materials.append(m)
    bpy.data.objects.remove(cu)
    return bpy.data.objects.new(ten, me)
