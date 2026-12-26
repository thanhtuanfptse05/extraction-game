"""Đợt 6: điểm rút là trạm dừng của một đoàn thợ săn đi xe địa hình (Tuán yêu cầu 25/12).

Bên có điểm rút thấy xe, trại, cột sáng. Người khác thấy `lum_*` đúng chỗ, đúng cỡ hai chiếc xe: đá và bụi rậm. Hai bên
dùng chung một khối va chạm nên chỗ nấp công bằng. Màu bạc hà chỉ dùng cho dấu hiệu rút. Đầu xe quay về +X.
Không có hòm hay thùng nhỏ nào trên xe: người chơi dễ nhầm là đồ lục được.
"""
import math
from kitlib import T
from mathutils import Vector
from models_b1 import C, OLIVE

REG = []


def tach(m, buoc=0.025):
    """Hai khối có mặt trùng mặt phẳng và chồng nhau thì nhấp nháy khi vẽ: nới khối sau ra một chút cho tới khi hết trùng."""
    def mat():
        ra = []
        for f, k in zip(m.faces, m.fpart):
            P = [Vector(m.verts[i]) for i in f]
            c, n = sum(P, Vector()) / len(P), Vector()
            for i in range(len(P)):
                n += (P[i] - c).cross(P[(i + 1) % len(P)] - c)
            if n.length > 1e-9:
                n.normalize()
                ra.append((k, n, n.dot(c), [min(p[a] for p in P) for a in range(3)], [max(p[a] for p in P) for a in range(3)]))
        return ra
    for _ in range(12):
        F, noi = mat(), set()
        for i, a in enumerate(F):
            for b in F[i + 1:]:
                if a[0] != b[0] and a[0] not in noi and b[0] not in noi and a[1].dot(b[1]) > 0.998 and abs(a[2] - b[2]) < 0.012 \
                        and all(a[3][k] < b[4][k] + 1e-4 and b[3][k] < a[4][k] + 1e-4 for k in range(3)):
                    noi.add(max(a[0], b[0]))
        if not noi:
            return
        for k in noi:
            v = sorted({i for f, q in zip(m.faces, m.fpart) if q == k for i in f})
            lo, hi = ([g(m.verts[i][a] for i in v) for a in range(3)] for g in (min, max))
            for i in v:
                m.verts[i] = tuple((lo[a] + hi[a]) / 2 + (m.verts[i][a] - (lo[a] + hi[a]) / 2) * (1 + 2 * buoc / max(hi[a] - lo[a], 0.1)) for a in range(3))


def model(group, phang=False, **kw):
    """phang: món nằm sát đất, các mảnh cùng mặt phẳng là cố ý (ghép cạnh, không chồng nhau)."""
    def deco(fn):
        def lam(m):
            fn(m)
            if not phang:
                tach(m)
        lam.__name__ = fn.__name__
        REG.append((fn.__name__, group, lam, kw)); return fn
    return deco


DARK = lambda k=0.6: C('thep', 'muc_tim', k)
BAT = lambda: C('nghe', 'kem', 0.45)  # vải bạt
MINT = 'bac_ha_rut_lui'


def banh(m, x, y, r, w):
    """Bánh gai: lốp 10 cạnh, vành sáng hai bên."""
    s = 1 if y > 0 else -1
    m.cyl(x, y - w / 2, r, r, w, 'muc_tim', n=10, axis='y', j=0.03)
    a = y + s * w / 2 - (0 if s > 0 else 0.12)
    m.cyl(x, a, r, r * 0.52, 0.12, 'kem', n=8, axis='y', j=0.03)


def cuon(m, x, y, z, r, dai, col, axis='y'):
    """Cuộn lều, túi ngủ có hai dây buộc."""
    if axis == 'y':
        m.cyl(x, y - dai / 2, z + r, r, dai, col, n=8, axis='y')
        for t in (-0.28, 0.28):
            m.cyl(x, y + t * dai - 0.1, z + r, r * 1.1, 0.2, 'go_dam', n=8, axis='y', j=0.02)
    else:
        m.cyl(x - dai / 2, y, z + r, r, dai, col, n=8, axis='x')
        for t in (-0.28, 0.28):
            m.cyl(x + t * dai - 0.1, y, z + r, r * 1.1, 0.2, 'go_dam', n=8, axis='x', j=0.02)


def co_duoi(m, x, y, z0, z1, dai=2.6, cao=1.3):
    """Cần ăng ten và cờ đuôi nheo bạc hà."""
    m.box(x - 0.08, x + 0.08, y - 0.08, y + 0.08, z0, z1, 'muc_tim', j=0.0)
    m.prism([(x - 0.08, z1 - 0.15), (x - 0.08 - dai, z1 - 0.15 - cao * 0.62), (x - 0.08, z1 - 0.15 - cao)][::-1], y - 0.07, y + 0.07, MINT, plane='xz', j=0.02)


@model('cover_obstacles', note='xe jeep mui tran cua doan tho san')
def jeep(m):
    son = C('nghe', 'cay_oliu', 0.38)
    for x in (-3.7, 3.8):
        for s in (-1, 1):
            banh(m, x, s * 2.75, 1.55, 1.15)
    m.box(-5.5, 5.5, -1.9, 1.9, 1.25, 2.05, DARK())
    m.box(-5.7, 1.7, -2.85, 2.85, 2.05, 2.4, son, dv=-0.06)
    # hông xe: thấp ở chỗ cửa để thấy ghế
    for s in (-1, 1):
        a, b = sorted((s * 2.5, s * 2.85))
        m.box(-5.7, -2.1, a, b, 2.4, 4.3, son)
        m.box(-2.1, 0.9, a, b, 2.4, 3.05, son, dv=0.03)
        m.box(0.9, 1.7, a, b, 2.4, 4.3, son)
        a, b = sorted((s * 2.2, s * 3.45))
        m.box(2.05, 5.6, a, b, 3.2, 3.5, son, dv=-0.1)
        m.box(1.75, 2.15, a, b, 2.3, 3.45, son, dv=-0.1)
        a, b = sorted((s * 2.85, s * 3.45))
        m.box(-5.4, -2.0, a, b, 3.2, 3.5, son, dv=-0.1)
        m.box(-2.0, 1.75, a, b, 1.75, 2.05, DARK(0.4))
    m.box(-5.7, -5.35, -2.5, 2.5, 2.4, 4.3, son, dv=-0.03)
    m.taper(3.65, 0, 2.05, 3.9, 4.4, 2.25, 3.8, 3.9, son, off=(-0.05, 0))
    m.box(1.9, 5.3, -0.55, 0.55, 4.28, 4.4, MINT, j=0.02)
    # mặt trước
    m.box(5.55, 5.75, -2.2, 2.2, 2.1, 4.1, son, dv=0.06)
    for i in range(5):
        m.box(5.74, 5.84, -0.98 + i * 0.44, -0.78 + i * 0.44, 2.45, 3.8, 'muc_tim', j=0.0)
    for s in (-1, 1):
        m.cyl(5.7, s * 1.6, 3.3, 0.48, 0.22, 'vang_nhat', n=8, axis='x', j=0.02)
    m.box(5.75, 6.45, -3.1, 3.1, 1.6, 2.25, DARK(0.45))
    m.cyl(6.1, -0.9, 2.6, 0.38, 1.8, 'thep', n=8, axis='y')
    m.box(5.95, 6.25, -1.3, -0.9, 2.25, 3.05, DARK()); m.box(5.95, 6.25, 0.9, 1.3, 2.25, 3.05, DARK())
    # kính gập, vô lăng, ghế
    with m.push(at=(1.35, 0, 4.25), rot=(0, -12, 0)):
        for s in (-1, 1):
            a, b = sorted((s * 2.3, s * 2.65)); m.box(-0.13, 0.13, a, b, 0, 2.1, son, dv=-0.05)
        m.box(-0.13, 0.13, -2.65, 2.65, 2.0, 2.3, son, dv=-0.05)
        m.box(-0.05, 0.05, -2.3, 2.3, 0.05, 2.0, 'kinh', j=0.02)
    m.box(0.7, 1.4, -2.5, 2.5, 3.3, 4.25, DARK(0.45))
    m.cyl(0.25, 1.2, 4.1, 0.62, 0.16, 'muc_tim', n=8, axis='x', j=0.0)
    for y in (-1.25, 1.25):
        m.box(-1.9, -0.3, y - 0.85, y + 0.85, 2.4, 3.3, 'go_dam')
        m.box(-2.2, -1.75, y - 0.85, y + 0.85, 3.1, 4.9, 'go_dam', rot=(0, -8, 0))
    # khung chống lật và giá nóc
    for x in (-2.55, -5.3):
        for s in (-1, 1):
            m.box(x - 0.14, x + 0.14, s * 2.6 - 0.14, s * 2.6 + 0.14, 4.3, 6.75, DARK())
        m.box(x - 0.14, x + 0.14, -2.6, 2.6, 6.6, 6.88, DARK())
    for s in (-1, 1):
        m.box(-5.3, 0.95, s * 2.6 - 0.13, s * 2.6 + 0.13, 6.62, 6.86, DARK())
    m.box(0.8, 1.05, -2.6, 2.6, 6.6, 6.88, DARK())
    for x in (-4.2, -1.3, -0.1):
        m.box(x - 0.12, x + 0.12, -2.6, 2.6, 6.72, 6.92, DARK(0.4))
    cuon(m, -4.4, 0, 6.9, 0.62, 4.4, 'do_gach')
    cuon(m, -3.1, 0.2, 6.9, 0.55, 3.8, 'kem')
    cuon(m, -1.0, -0.1, 6.9, 0.58, 4.2, 'co_vit')
    # đuôi xe: bánh dự phòng, hai can dầu dẹt, xẻng
    m.cyl(-6.55, 0.5, 3.6, 1.45, 0.85, 'muc_tim', n=10, axis='x', j=0.03)
    m.cyl(-6.67, 0.5, 3.6, 0.7, 0.12, 'kem', n=8, axis='x', j=0.03)
    m.cyl(3.0, 2.3, 4.0, 0.2, 2.9, 'muc_tim', n=6, j=0.0); m.box(2.75, 3.45, 2.05, 2.55, 6.8, 7.2, 'muc_tim', j=0.0)
    m.box(-5.0, -2.3, 2.86, 2.98, 3.75, 3.9, 'go_nhat'); m.box(-2.4, -1.6, 2.84, 3.02, 3.5, 4.15, 'thep')
    co_duoi(m, -5.55, -2.5, 4.3, 12.2)


@model('cover_obstacles', note='xe tai dia hinh thung bat cua doan tho san')
def xe_san(m):
    son = OLIVE(1.12)
    for x in (-5.0, 5.3):
        for s in (-1, 1):
            banh(m, x, s * 3.05, 1.8, 1.3)
    m.box(-8.4, 8.0, -2.0, 2.0, 1.6, 2.5, DARK())
    # đầu xe
    m.taper(5.85, 0, 2.5, 4.3, 5.0, 2.5, 4.1, 4.4, son, off=(-0.1, 0))
    m.box(3.9, 7.6, -0.6, 0.6, 4.98, 5.1, MINT, j=0.02)
    for s in (-1, 1):
        a, b = sorted((s * 2.3, s * 3.8))
        m.box(3.3, 7.5, a, b, 3.7, 4.05, son, dv=-0.1)
        m.box(2.9, 3.4, a, b, 2.3, 4.0, son, dv=-0.1)
        a, b = sorted((s * 3.0, s * 3.75)); m.box(-0.2, 2.9, a, b, 1.9, 2.25, DARK(0.4))
        m.cyl(7.95, s * 1.75, 3.75, 0.52, 0.22, 'vang_nhat', n=8, axis='x', j=0.02)
    m.box(7.95, 8.08, -1.15, 1.15, 2.75, 4.6, 'muc_tim', j=0.0)
    for i in range(3):
        m.box(8.06, 8.16, -1.15, 1.15, 2.95 + i * 0.6, 3.2 + i * 0.6, 'thep', j=0.02)
    m.box(8.0, 8.8, -3.5, 3.5, 1.8, 2.6, DARK(0.45))
    m.cyl(8.4, -1.0, 2.98, 0.42, 2.0, 'thep', n=8, axis='y')
    # buồng lái
    m.box(-0.2, 3.8, -3.2, 3.2, 2.5, 5.2, son)
    m.taper(1.75, 0, 5.2, 3.9, 6.3, 2.5, 3.1, 5.7, son, off=(-0.25, 0), dv=0.03)
    with m.push(at=(3.45, 0, 6.35), rot=(0, -14, 0)):
        m.box(-0.06, 0.12, -2.45, 2.45, -0.85, 0.85, 'kinh', j=0.02)
    for s in (-1, 1):
        with m.push(at=(1.55, s * 3.02, 6.35), rot=(s * 6.5, 0, 0)):
            m.box(-1.25, 1.1, -0.1, 0.1, -0.85, 0.8, 'kinh', j=0.02)
        a, b = sorted((s * 3.2, s * 3.32)); m.box(0.2, 0.9, a, b, 4.3, 4.5, 'thep', j=0.02)
    # giá nóc, đèn, cuộn lều
    for s in (-1, 1):
        m.box(-0.1, 2.9, s * 2.5 - 0.12, s * 2.5 + 0.12, 7.95, 8.15, DARK())
    for x in (0.0, 1.4, 2.8):
        m.box(x - 0.12, x + 0.12, -2.6, 2.6, 7.7, 8.0, DARK())
    for i in range(4):
        m.cyl(2.95, -1.8 + i * 1.2, 8.35, 0.4, 0.3, 'vang_nhat', n=8, axis='x', j=0.02)
    cuon(m, 0.5, 0, 8.05, 0.6, 4.2, 'do_gach'); cuon(m, 1.75, 0.1, 8.05, 0.52, 3.6, 'kem')
    # thùng gỗ và mái bạt
    m.box(-8.6, -0.4, -3.4, 3.4, 2.5, 2.95, 'go_dam')
    for s in (-1, 1):
        for i in range(2):
            a, b = sorted((s * 3.2, s * 3.45)); m.box(-8.6, -0.4, a, b, 2.95 + i * 0.72, 3.62 + i * 0.72, 'go_nhat', j=0.07)
        a, b = sorted((s * 2.3, s * 3.2)); m.box(-8.2, -0.8, a, b, 3.5, 3.85, 'go_cam')
    m.box(-0.62, -0.4, -3.2, 3.2, 2.95, 8.0, BAT(), dv=-0.08)
    arc = [(-3.45, 4.4), (-3.35, 6.9), (-2.2, 8.6), (0, 9.15), (2.2, 8.6), (3.35, 6.9), (3.45, 4.4)]
    trong = [(-3.2, 4.4), (-3.1, 6.8), (-2.05, 8.35), (0, 8.87), (2.05, 8.35), (3.1, 6.8), (3.2, 4.4)]
    for i in range(6):
        q = [arc[i], arc[i + 1], trong[i + 1], trong[i]]
        m.prism(q[::-1], -8.6, -0.4, BAT(), plane='yz', j=0.05)
        w = [(y * 1.03, z + 0.12) for y, z in (arc[i], arc[i + 1])] + [trong[i + 1], trong[i]]
        for x in (-8.7, -4.65, -0.7):
            m.prism(w[::-1], x, x + 0.35, C('go_dam', 'nghe', 0.35), plane='yz', j=0.02)
    for s in (-1, 1):  # dải nhận ra nhau
        a, b = sorted((s * 3.38, s * 3.48)); m.box(-4.0, -1.0, a, b, 5.1, 6.3, MINT, j=0.02, rot=(s * 2.3, 0, 0))
    m.box(-9.3, -8.6, -1.6, 1.6, 1.5, 1.75, DARK()); m.box(-9.2, -8.6, -3.4, 3.4, 2.0, 2.45, DARK(0.45))
    # xẻng, rìu cài hông
    m.box(-7.6, -4.2, 3.46, 3.6, 3.2, 3.38, 'go_cam'); m.box(-4.3, -3.3, 3.44, 3.64, 2.95, 3.65, 'thep')
    m.cyl(3.3, -3.05, 5.0, 0.22, 3.4, 'muc_tim', n=6, j=0.0); m.box(3.05, 3.85, -3.3, -2.8, 8.2, 8.65, 'muc_tim', j=0.0)
    co_duoi(m, -0.1, 3.0, 7.0, 14.5, 3.0, 1.5)


@model('props_set_dressing', note='mai bat mac canh xe, canh cao phia y=0')
def mai_bat(m):
    n = 5
    for i in range(n):
        x = -5 + i * 2.0
        m.prism([(0, 7.9), (0, 7.65), (-6.5, 6.15), (-6.5, 6.4)], x, x + 2.0, C('cay_oliu', 'nghe', 0.5 + 0.12 * (i % 2)), plane='yz', j=0.05)
        m.prism([(-6.5, 6.4), (-6.5, 5.55), (-6.62, 5.55), (-6.62, 6.4)], x, x + 2.0, C('cay_oliu', 'nghe', 0.5 + 0.12 * (i % 2)), plane='yz', j=0.05, dv=-0.05)
    for x in (-4.8, 4.8):
        m.box(x - 0.14, x + 0.14, -6.35, -6.07, 0, 6.2, 'go_dam')
        L = math.hypot(2.0, 5.5) / 2
        m.box(x - 0.05, x + 0.05, -7.22 - L, -7.22 + L, 3.3, 3.4, 'vang_nhat', rot=(math.degrees(math.atan2(5.5, 2.0)), 0, 0), j=0.0)
        m.box(x - 0.12, x + 0.12, -8.35, -8.1, 0, 0.7, 'go_dam')


@model('props_set_dressing', note='ban xep trai ban do')
def ban_do_san(m):
    for i in range(3):
        m.box(-2.4, 2.4, -1.35 + i * 0.9, -0.45 + i * 0.9, 2.75, 2.95, 'go_nhat', j=0.07)
    for x in (-1.9, 1.9):
        for s in (-1, 1):
            m.box(x - 0.12, x + 0.12, -0.12, 0.12, -0.1, 2.95, 'go_dam', rot=(s * 24, 0, 0), about=(x, 0, 1.45))
    m.box(-1.7, 1.2, -1.0, 1.0, 2.95, 3.02, 'trang_nga', j=0.0, rot=(0, 0, 5))
    m.box(-1.2, 0.0, -0.5, -0.35, 3.02, 3.07, MINT, j=0.0, rot=(0, 0, 24)); m.box(-0.1, 0.8, 0.1, 0.25, 3.02, 3.07, MINT, j=0.0, rot=(0, 0, -18))
    m.cyl(0.75, -0.2, 3.02, 0.2, 0.06, 'do_dao_cu', n=6, j=0.0)
    m.cyl(1.8, 0.65, 2.95, 0.32, 0.18, 'muc_tim', n=8, j=0.0); m.cyl(1.8, 0.65, 3.13, 0.26, 0.6, 'vang_nhat', n=6, j=0.0); m.cyl(1.8, 0.65, 3.73, 0.36, 0.2, 'muc_tim', n=8, r2=0.12, j=0.0)


@model('props_set_dressing', note='gia phoi da va sung huou')
def gia_da(m):
    for x in (-3.0, 3.0):
        for s in (-1, 1):
            m.box(x - 0.15, x + 0.15, -0.15, 0.15, 0, 6.6, 'go_dam', rot=(s * 15, 0, 0), about=(x, 0, 6.2))
    m.cyl(-3.7, 0, 6.05, 0.17, 7.4, 'go_cam', n=6, axis='x')
    # tấm da: nửa bề rộng theo từng mức cao, bốn chân da xòe ra
    muc = [(0.0, 0.95), (-0.9, 1.3), (-1.5, 0.85), (-2.7, 0.95), (-3.5, 1.3)]
    for cx, col in ((-1.45, 'go_nhat'), (1.35, C('go_cam', 'muc_tim', 0.2))):
        for (z0, w0), (z1, w1) in zip(muc, muc[1:]):
            m.prism([(cx - w1, 6.0 + z1), (cx + w1, 6.0 + z1), (cx + w0, 6.0 + z0), (cx - w0, 6.0 + z0)], -0.32, -0.18, col, plane='xz', j=0.05)
    # sọ hươu ở đầu xà
    with m.push(at=(3.75, 0, 6.2)):
        m.taper(0.25, 0, -0.9, 0.35, 0.45, 1.1, 0.5, 0.85, 'trang_nga', j=0.02)
        for s in (-1, 1):
            for (y0, z0, y1, z1) in ((0.3, 0.2, 1.15, 1.0), (1.15, 1.0, 1.35, 2.2), (0.8, 0.7, 0.6, 1.7), (1.25, 1.5, 1.95, 2.1)):
                L = math.hypot(y1 - y0, z1 - z0); an = math.degrees(math.atan2(z1 - z0, y1 - y0))
                with m.push(at=(0.25, s * y0, z0), rot=((an if s > 0 else 180 - an), 0, 0)):
                    m.box(-0.1, 0.1, 0, L, -0.1, 0.1, 'vang_nhat', j=0.02)


@model('props_set_dressing', note='noi treo ba chan tren lua trai')
def noi_treo(m):
    for a in (90, 210, 330):
        with m.push(rot=(0, 0, a)):
            m.box(-0.12, 0.12, -0.12, 0.12, 0, 5.6, 'go_dam', rot=(0, -24, 0), about=(0, 0, 5.2))
    m.box(-0.04, 0.04, -0.04, 0.04, 3.3, 5.2, 'muc_tim', j=0.0)
    m.cyl(0, 0, 2.2, 0.75, 1.0, DARK(0.7), n=8, r2=0.95); m.cyl(0, 0, 3.2, 1.05, 0.16, 'thep', n=8)


def cong(m, diem, col, n=6, **k):
    """Khối cong thon dần (ngà, sừng): diem = [(x, y, z, bán kính)] từ gốc tới ngọn."""
    P = [Vector(d[:3]) for d in diem]
    vs = []
    for i, p in enumerate(P):
        t = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
        a = t.cross(Vector((0, 0, 1)) if abs(t.z) < 0.95 else Vector((0, 1, 0))).normalized()
        b = t.cross(a)
        vs += [tuple(p + (a * math.cos(2 * math.pi * q / n) + b * math.sin(2 * math.pi * q / n)) * diem[i][3]) for q in range(n)]
    fs = [tuple(range(n))[::-1], tuple(range(len(vs) - n, len(vs)))]
    for i in range(len(P) - 1):
        fs += [(i * n + q, i * n + (q + 1) % n, (i + 1) * n + (q + 1) % n, (i + 1) * n + q) for q in range(n)]
    return m.part(vs, fs, col, **k)


@model('hero_landmarks', ground=False, ao=0.0, note='vong rut: vien tron bac ha nam sat dat, ban kinh 6')
def vong_rut(m):
    n = 40; a, b = 5.62, 6.0
    goc = [2 * math.pi * i / n for i in range(n)]
    vs = [(r * math.cos(g), r * math.sin(g), z) for r, z in ((a, 0.1), (b, 0.1), (b, 0.0), (a, 0.0)) for g in goc]
    fs = [(k * n + i, (k + 1) % 4 * n + i, (k + 1) % 4 * n + (i + 1) % n, k * n + (i + 1) % n) for k in range(3) for i in range(n)]
    fs += [(3 * n + i, i, (i + 1) % n, 3 * n + (i + 1) % n) for i in range(n)]
    m.part(vs, fs, MINT, j=0.0)


@model('hero_landmarks', note='den hieu: chan go ba canh, long den co tinh the bac ha; cot sang la hieu ung trong game')
def den_hieu(m):
    for a in (90, 210, 330):
        with m.push(rot=(0, 0, a)):
            cong(m, [(2.0, 0, -0.1, 0.2), (0.55, 0, 4.2, 0.17), (0.62, 0, 6.6, 0.13)], 'go_dam', n=5, j=0.04)
            m.box(0.4, 0.75, -0.26, 0.26, 3.95, 4.5, 'go_nhat', j=0.03)
    m.cyl(0, 0, 4.2, 0.95, 0.35, 'nghe', n=8, r2=1.15); m.cyl(0, 0, 4.55, 1.0, 0.12, DARK(), n=8, j=0.0)
    with m.push(at=(0, 0, 4.6)):
        cong(m, [(0, 0, 0, 0.35), (0, 0, 0.75, 0.62), (0, 0, 1.5, 0.45), (0, 0, 2.1, 0.05)], MINT, j=0.0)
    m.tube(0, 0, 6.45, 0.95, 0.72, 0.25, 'nghe', n=8)


@model('terrain_ground', phang=True, ground=False, ao=0.0, note='nen dat dam phang va vet banh xe, chi ben co diem rut thay')
def san_dat(m):
    n = 14; g = []
    for i in range(n):
        a = 2 * math.pi * i / n; r = 13.5 * (1 + m.rng.uniform(-.1, .1)); g.append((r * math.cos(a), r * math.sin(a) * 0.95))
    for i in range(n):
        m.prism([(0, 0), g[i], g[(i + 1) % n]], -0.15, 0.1, 'dat_nen', j=0.05)
    for x in (8.6, 14.2):  # vết hai bánh jeep ra đường
        for k in range(3):
            m.box(x - 0.55 - k * 0.5, x + 0.55 - k * 0.5, -13.5 - k * 4.0, -9.7 - k * 4.0, -0.15, 0.14, 'duong_dam', j=0.05, rot=(0, 0, -7))


def lum(m, dai, rong, cao, da, bui):
    """Lùm đá và bụi rậm lấp đúng khối chữ nhật dai x rong x cao."""
    for x, y, r, s in da:
        m.blob(x * dai / 2, y * rong / 2, r * 0.55, r, 'da_dam' if m.rng.random() < .5 else 'da_sang', squash=(1.1, 1, s), rough=0.2, flat=-0.55, rot=(0, 0, m.rng.uniform(0, 360)), j=0.06)
    for x, y, z, r in bui:
        m.blob(x * dai / 2, y * rong / 2, z * cao, r, m.rng.choice(('thong_dam', 'thong_sang', 'co_dam', 'cay_oliu')), squash=(1.05, 1, 0.85), rough=0.2, rot=(0, 0, m.rng.uniform(0, 360)), j=0.06)


@model('foliage_nature', note='nguoi khac thay thay cho jeep')
def lum_jeep(m):
    lum(m, 12.5, 6.4, 5.0, [(-0.62, 0.1, 2.7, 1.0), (0.05, -0.1, 3.0, 1.15), (0.68, 0.12, 2.5, 0.95)],
        [(-0.85, -0.7, .2, 1.5), (-0.35, 0.8, .22, 1.6), (0.35, 0.8, .2, 1.5), (0.35, -0.85, .2, 1.5), (-0.3, -0.85, .22, 1.6), (0.92, -0.5, .2, 1.4), (-0.3, 0.1, .72, 1.6), (0.42, 0.1, .62, 1.5), (0.95, 0.6, .16, 1.2)])


@model('foliage_nature', note='nguoi khac thay thay cho xe tai')
def lum_xe(m):
    lum(m, 17.0, 7.0, 8.6, [(-0.66, 0.0, 3.9, 1.35), (-0.1, 0.05, 4.1, 1.45), (0.5, -0.05, 3.5, 1.15), (0.86, 0.1, 2.5, 1.0)],
        [(-0.9, -0.85, .14, 1.8), (-0.5, 0.95, .15, 1.9), (0.0, 0.95, .14, 1.8), (0.5, 0.95, .13, 1.7), (-0.45, -0.95, .15, 1.9), (0.1, -0.95, .14, 1.8), (0.6, -0.9, .13, 1.7), (-0.95, 0.5, .16, 1.8), (-0.8, -0.35, .55, 2.0), (-0.1, -0.6, .5, 1.9), (0.45, 0.4, .5, 1.8), (-0.35, 0.55, .6, 1.9), (0.98, -0.3, .14, 1.4)])
