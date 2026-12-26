"""Dot 1 cua thu vien model moi truong: mon dung o khap map. Moi ham dung mot model."""
import math
from kitlib import Model, PAL, mix

REG = []


def model(group, **kw):
    def deco(fn):
        REG.append((fn.__name__, group, fn, kw)); return fn
    return deco


def OLIVE(k=1.0):
    c = mix(mix(PAL['cay_oliu'], PAL['co_dam'], 0.4), PAL['muc_tim'], 0.30)
    return tuple(min(1.0, x * k) for x in c)


def C(a, b=None, t=0.5, k=1.0):
    """Mau pha tu hai ten trong bang, nhan sang toi k."""
    a = PAL[a] if isinstance(a, str) else a
    c = a if b is None else mix(a, PAL[b] if isinstance(b, str) else b, t)
    return tuple(min(1.0, x * k) for x in c)


# ---------------------------------------------------------------- cong thuc dung chung
def planks_x(m, x0, x1, y0, y1, z0, z1, col, w=2.0, j=0.09):
    """Van xep canh nhau doc truc Y, moi tam rong w theo X, dam nhat xen ke."""
    n = max(1, round((x1 - x0) / w)); w = (x1 - x0) / n
    for i in range(n):
        m.box(x0 + i * w, x0 + (i + 1) * w, y0, y1, z0, z1, col, j=j)


def ribs(m, x0, x1, z0, z1, col, t=0.4, step=1.5, rw=0.82):
    """Song ton hai mat cua mot tam tuong day 2t: thanh dung nho ra 0.21."""
    n = int((x1 - x0 + 0.001) // step)
    if n < 1: return
    off = ((x1 - x0) - n * step) / 2 + (step - rw) / 2
    for i in range(n):
        a = x0 + off + i * step
        for s in (-1, 1):
            y = sorted((s * (t - 0.11), s * (t + 0.21)))
            m.box(a, a + rw, y[0], y[1], z0 + 0.05, z1 - 0.05, col, j=0.03)


def gable_roof(m, L, W, col, cap=None):
    """Mai hai mai kieu bo kit: tran, da ngang, dau hoi, cac hang la mai xep chong, nep noc."""
    cap = cap or col
    hl, hw = L / 2, W / 2
    m.box(-hl, hl, -hw, hw, -0.25, 0.05, C('go_nhat', 'kem', 0.45), j=0.02)
    for fx in (-0.375, -0.125, 0.125, 0.375):
        m.box(fx * L - 0.35, fx * L + 0.35, -hw + 0.5, hw - 0.5, -0.6, -0.1, 'go_dam')
    rows = max(2, round((hw + 2.0) / 2.335))
    top = 1.25 + 1.5 * (rows - 1)
    rise = top - 0.45
    # dau hoi cao sat mat duoi ngoi (thap hon thi ho mot khe den quanh mai)
    doc = lambda y: 1.17 + 1.5 * (hw + 0.84 - abs(y)) / 2.335
    m.prism([(-hw - 0.2, 0), (hw + 0.2, 0), (hw + 0.2, doc(hw + 0.2)), (0, doc(0)), (-hw - 0.2, doc(hw + 0.2))], -hl + 0.12, hl - 0.12, C("kem", "be_tong", 0.3), plane="yz", j=0.02)
    for s in (-1, 1):
        for k in range(rows):
            y = s * (hw + 0.84 - 2.335 * k); z = 1.25 + 1.5 * k
            ex = hl + (1.5 if k % 2 == 0 else 1.25) + 0.01 * s
            m.box(-ex, ex, y - 1.95, y + 1.95, z - 0.175, z + 0.175, col, rot=(-s * 28.5, 0, 0), j=0.045)  # nga it hon do doc 4 do de mep hang tren noi len, hai hang khong trung mat
        m.box(s * (hl + 0.1) - 0.25, s * (hl + 0.1) + 0.25, -1.3, 1.3, rise * 0.25, rise * 0.25 + 2.2, 'go_dam')
        m.box(s * (hl + 0.25) - 0.25, s * (hl + 0.25) + 0.25, -0.85, 0.85, rise * 0.25 + 0.4, rise * 0.25 + 1.8, 'muc_tim', j=0.02)
    m.box(-hl - 1.8, hl + 1.8, -0.85, 0.85, top + 0.45, top + 1.55, C(cap, 'muc_tim', 0.2))


def pallet(m, cx, cy, s=4.6):
    h = s / 2
    for y in (-h + 0.3, 0, h - 0.3):
        m.box(cx - h, cx + h, cy + y - 0.3, cy + y + 0.3, 0, 0.4, 'go_dam')
    n = 5; w = s / n
    for i in range(n):
        m.box(cx - h + i * w + 0.06, cx - h + (i + 1) * w - 0.06, cy - h, cy + h, 0.4, 0.62, 'go_cam', j=0.08)


def car_wheels(m, xs, y, r, w, n=10):
    for x in xs:
        for s in (-1, 1):
            m.cyl(x, s * y - w / 2, r - 0.1, r, w, 'muc_tim', n=n, axis='y')
            m.cyl(x, s * (y + w / 2) - (0 if s > 0 else 0.14), r - 0.1, r * 0.44, 0.14, 'thep', n=8, axis='y')


# ---------------------------------------------------------------- Modular Kit / Architecture
@model('modular_kit', ao=0.5, note='tuong xuong 12 x 20 co cua lon 8,4 x 12,7 cho xe')
def fwall_bay(m):
    wall = C('lam_xam', 'thep', 0.5, 1.03)
    for s in (-1, 1):
        a, b = sorted((s * 4.6, s * 6.0))
        m.box(a, b, -0.4, 0.4, 0, 19, wall, j=0.02)
        m.box(s * 5.3 - 0.35, s * 5.3 + 0.35, -0.61, -0.29, 0.05, 18.95, wall, j=0.03)
        m.box(s * 5.3 - 0.35, s * 5.3 + 0.35, 0.29, 0.61, 0.05, 18.95, wall, j=0.03)
        a, b = sorted((s * 4.2, s * 5.0))
        m.box(a, b, -0.85, 0.85, 0, 13.0, 'do_gach')
    m.box(-5.2, 5.2, -0.9, 0.9, 12.7, 13.7, 'do_gach', dv=0.04)
    m.box(-4.6, 4.6, -0.4, 0.4, 13.0, 19, wall, j=0.02, dv=-0.04)
    ribs(m, -4.6, 4.6, 13.0, 19, wall)
    m.box(-6, 6, -0.8, 0.8, 19, 20, C('lam_xam', 'muc_tim', 0.25))


@model('modular_kit', note='san 16 x 16 cho choi nho')
def floor_16(m):
    planks_x(m, -8, 8, -8, 8, -0.1, 0.4, 'go_nhat')


@model('modular_kit', ground=False, ao=0.6, note='mai ton cho choi 16 x 16, goc o mep tren tuong')
def roof_16_lam(m):
    gable_roof(m, 16, 16, 'lam_xam')


@model('modular_kit', ground=False, ao=0.6, note='mai doc mot phia cho kho 24 x 24, goc o mep tren tuong')
def roof_shed_24(m):
    hl = 12.0; rise = 6.0; ang = math.degrees(math.atan2(rise, 24))
    m.box(-hl, hl, -12, 12, -0.25, 0.05, C('go_nhat', 'kem', 0.45), j=0.02)
    for fx in (-0.375, -0.125, 0.125, 0.375):
        m.box(fx * 24 - 0.35, fx * 24 + 0.35, -11.5, 11.5, -0.6, -0.1, 'go_dam')
    fill = C('kem', 'be_tong', 0.3)
    for s in (-1, 1):
        a, b = sorted((s * 11.4, s * 11.8))
        m.prism([(-11.95, 0), (11.95, 0), (11.95, rise + 0.25), (-11.95, 0.25)], a, b, fill, plane='yz', j=0.02)
    m.box(-11.4, 11.4, 11.55, 11.95, 0, rise + 0.2, fill, j=0.02, dv=-0.03)
    rows = 9
    for k in range(rows):
        y = -13.2 + k * 3.25; z = 0.35 + (y + 12) * rise / 24
        ex = hl + (1.5 if k % 2 == 0 else 1.25)
        m.box(-ex, ex, y - 1.95, y + 1.95, z - 0.175, z + 0.175, 'lam_xam', rot=(ang + 5, 0, 0), j=0.045)
    m.box(-hl - 1.7, hl + 1.7, 13.2, 14.0, rise + 0.3, rise + 1.2, C('lam_xam', 'muc_tim', 0.2))


@model('modular_kit', note='tuong da thap 8 stud, nap nua nguoi')
def wall_stone_low(m):
    r = m.rng; z = 0.0
    for ci, h in enumerate((1.05, 1.0, 0.95)):
        x = -4.0
        first = True
        while x < 4.0 - 1e-6:
            w = r.uniform(1.3, 2.4)
            if first and ci % 2: w *= 0.55
            first = False
            if 4.0 - (x + w) < 0.9: w = 4.0 - x
            t = r.uniform(0.68, 0.82)
            m.box(x, x + w, -t, t, z, z + h, r.choice(['da_dam', 'da_sang', 'da_dam']), j=0.06)
            x += w
        z += h
    for x, w in ((-3.6, 2.2), (-0.6, 1.7), (1.9, 1.9)):
        m.box(x, x + w, -0.6, 0.6, z, z + r.uniform(0.35, 0.5), 'da_sang', j=0.05)


# ---------------------------------------------------------------- Props: do luc duoc (tay nam cam)
@model('props_set_dressing', note='ket sat, tay quay va khoa mau cam')
def loot_safe(m):
    body = C('thep', 'muc_tim', 0.5)
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.boxc(sx * 1.25, sy * 1.0, 0, 0.5, 0.5, 0.3, 'muc_tim')
    m.box(-1.6, 1.6, -1.3, 1.4, 0.3, 4.5, body)
    m.box(-1.35, 1.35, -1.46, -1.3, 0.6, 4.2, C('thep', 'lam_xam', 0.3))
    for z in (1.1, 3.5):
        m.box(-1.5, -1.3, -1.56, -1.42, z, z + 0.5, 'muc_tim', j=0.02)
    m.cyl(0.45, -1.62, 2.4, 0.6, 0.2, 'cam_luc_do', n=8, axis='y', j=0.02)
    m.box(0.33, 0.57, -1.74, -1.58, 1.55, 3.25, 'cam_luc_do', j=0.02)
    m.box(-0.4, 1.3, -1.77, -1.59, 2.28, 2.52, 'cam_luc_do', j=0.02)
    m.box(-0.95, -0.55, -1.6, -1.44, 2.2, 2.6, 'cam_luc_do', j=0.02)
    m.box(-0.82, -0.68, -1.66, -1.58, 2.3, 2.5, 'muc_tim', j=0.0)


@model('props_set_dressing', note='hom quan dung, chot mau cam')
def loot_crate_mil(m):
    body = OLIVE(1.0)
    for x in (-1.7, 1.7):
        m.box(x - 0.3, x + 0.3, -1.25, 1.25, 0, 0.25, 'go_dam')
    m.box(-2.5, 2.5, -1.2, 1.2, 0.25, 1.85, body)
    m.box(-2.58, 2.58, -1.28, 1.28, 1.85, 2.3, body, dv=0.07)
    for x in (-1.6, 1.6):
        m.box(x - 0.22, x + 0.22, -1.3, 1.3, 0.27, 1.83, C('co_dam', 'muc_tim', 0.45), j=0.03)
        m.box(x - 0.3, x + 0.3, -1.42, -1.26, 1.5, 2.15, 'cam_luc_do', j=0.02)
    for s in (-1, 1):
        a, b = sorted((s * 2.5, s * 2.66))
        m.box(a, b, -0.55, 0.55, 1.05, 1.35, 'muc_tim', j=0.02)
    m.box(-0.6, 0.6, -1.26, -1.2, 0.7, 1.3, 'vang_nhat', j=0.02)


@model('props_set_dressing', note='balo bo lai, khoa mau cam')
def loot_bag(m):
    body = 'co_vit'
    m.taper(0, 0.1, 0, 2.4, 1.5, 2.6, 2.1, 1.25, body)
    m.box(-1.25, 1.25, -0.72, 0.9, 2.45, 2.95, C('co_vit', 'muc_tim', 0.3))
    m.box(-0.8, 0.8, -1.0, -0.62, 0.3, 1.5, C('co_vit', 'muc_tim', 0.18))
    for x in (-0.6, 0.6):
        m.box(x - 0.17, x + 0.17, -0.82, -0.68, 2.2, 2.75, 'cam_luc_do', j=0.02)
        m.box(x - 0.2, x + 0.2, 0.82, 0.98, 0.4, 2.3, 'muc_tim', j=0.03)
    m.cyl(-1.35, 0.1, 3.38, 0.44, 2.7, 'kem', n=8, axis='x')
    for x in (-0.8, 0.8):
        m.box(x - 0.1, x + 0.1, -0.38, 0.58, 2.9, 3.86, 'muc_tim', j=0.02)


# ---------------------------------------------------------------- Props: do trong nha
@model('props_set_dressing', note='ban lam viec co hoc keo')
def desk(m):
    m.box(-3.2, 3.2, -1.5, 1.5, 2.8, 3.2, 'go_nhat')
    m.box(-3.0, -1.2, -1.35, 1.35, 0, 2.8, 'go_cam')
    for i, z in enumerate((0.25, 1.1, 1.95)):
        m.box(-2.85, -1.35, -1.43, -1.33, z, z + 0.7, 'go_nhat', j=0.06)
        m.box(-2.3, -1.9, -1.5, -1.42, z + 0.28, z + 0.42, 'go_dam', j=0.02)
    m.box(2.7, 3.0, -1.35, 1.35, 0, 2.8, 'go_cam')
    m.box(-1.2, 2.7, 1.05, 1.25, 1.2, 2.8, 'go_cam', dv=-0.05)


@model('props_set_dressing', note='giuong tang khung sat')
def bunk_bed(m):
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.boxc(sx * 1.75, sy * 3.95, 0, 0.4, 0.4, 7.4, 'thep')
    for z, mat in ((1.3, 'lam_xam'), (4.7, 'co_vit')):
        m.box(-1.8, 1.8, -3.98, 3.98, z, z + 0.4, C('thep', 'muc_tim', 0.3))
        m.box(-1.6, 1.6, -3.75, 3.75, z + 0.4, z + 1.0, mat)
        m.box(-1.15, 1.15, 2.1, 3.5, z + 1.0, z + 1.45, 'kem')
    for sy in (-1, 1):
        a, b = sorted((sy * 3.85, sy * 4.05))
        m.box(-1.75, 1.75, a, b, 6.5, 6.9, 'thep')
    m.box(-1.92, -1.76, -3.74, 1.2, 6.2, 6.5, 'thep')
    for x in (0.35, 1.45):
        m.box(x - 0.12, x + 0.12, -4.4, -4.2, 0.0, 6.0, C('thep', 'muc_tim', 0.2))
    for z in (1.0, 2.5, 4.0, 5.5):
        m.box(0.35, 1.45, -4.39, -4.21, z, z + 0.22, 'thep', j=0.03)


@model('props_set_dressing', note='chau rua, tu duoi')
def sink(m):
    m.box(-2.1, 2.1, -1.0, 1.1, 0.25, 2.9, 'trang_nga')
    m.box(-2.0, 2.0, -0.95, 1.0, 0, 0.25, 'muc_tim')
    for x in (-1.02, 1.02):
        m.box(x - 0.95, x + 0.95, -1.08, -1.0, 0.5, 2.7, C('trang_nga', 'be_tong', 0.25), j=0.02)
        m.box(x * 0.12 - 0.08 + (0.75 if x < 0 else -0.75) * 0 + x - (0.7 if x > 0 else -0.7), x - (0.7 if x > 0 else -0.7) + 0.08 + x * 0.12, -1.16, -1.08, 1.9, 2.4, 'thep', j=0.02)
    m.box(-2.2, 2.2, -1.15, 1.2, 2.9, 3.2, 'be_tong')
    m.box(-1.0, 1.0, -0.75, 0.6, 3.2, 3.3, 'thep', j=0.02)
    m.box(-0.8, 0.8, -0.55, 0.4, 3.22, 3.34, C('thep', 'muc_tim', 0.55), j=0.0, dark=True)
    m.box(-2.2, 2.2, 0.95, 1.2, 3.2, 4.3, 'trang_nga', dv=-0.04)
    m.box(-0.14, 0.14, 0.62, 0.9, 3.2, 4.1, 'thep', j=0.02)
    m.box(-0.12, 0.12, 0.05, 0.88, 3.9, 4.12, 'thep', j=0.02)


@model('props_set_dressing', note='ghe dau')
def stool(m):
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.boxc(sx * 0.6, sy * 0.6, 0, 0.3, 0.3, 1.7, 'go_dam')
    for sx in (-1, 1):
        m.box(sx * 0.6 - 0.1, sx * 0.6 + 0.1, -0.5, 0.5, 0.6, 0.8, 'go_dam', dv=-0.05)
    m.box(-0.55, 0.55, -0.1, 0.1, 0.62, 0.78, 'go_dam', dv=-0.05)
    m.box(-0.9, 0.9, -0.9, 0.9, 1.7, 2.05, 'go_nhat')


@model('props_set_dressing', note='ke sat cao, co thung va hop')
def shelf_tall(m):
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.boxc(sx * 2.85, sy * 0.85, 0, 0.3, 0.3, 8.4, 'thep')
    lv = (0.5, 2.9, 5.3, 7.7)
    for z in lv:
        m.box(-2.96, 2.96, -0.96, 0.96, z, z + 0.3, C('thep', 'lam_xam', 0.4))
    b = [(-1.9, 0, 0, 1.7, 1.5, 1.5, 'go_cam'), (0.3, 0.1, 0, 1.3, 1.3, 1.1, 'kem'), (2.0, 0, 0, 1.2, 1.4, 1.7, 'do_dao_cu'),
         (-1.6, 0, 1, 2.2, 1.5, 1.2, 'kem'), (1.5, 0.05, 1, 1.6, 1.5, 1.5, 'go_cam'),
         (-2.0, 0, 2, 1.2, 1.3, 1.6, 'co_vit'), (-0.5, 0, 2, 1.4, 1.4, 1.0, 'go_cam'), (1.8, 0, 2, 1.7, 1.5, 1.3, 'nghe')]
    for x, y, l, sx, sy, sz, c in b:
        m.boxc(x, y, lv[l] + 0.3, sx, sy, sz, c, rot=m.rng.uniform(-6, 6))
    m.cyl(0.4, 0, lv[1] + 0.3, 0.5, 1.3, 'lam_xam', n=8)
    m.cyl(0.6, 0.1, lv[3] + 0.3, 0.45, 1.0, 'do_dao_cu', n=8)


# ---------------------------------------------------------------- Props: do bay ngoai san
@model('props_set_dressing', note='dong bao tai')
def sack_pile(m):
    r = m.rng
    cols = ['kem', C('kem', 'dat_nen', 0.5), C('kem', 'dat_nen', 0.3)]
    for i, y in enumerate((-1.75, 0, 1.75)):
        m.boxc(r.uniform(-0.1, 0.1), y, 0.02, 2.9, 1.65, (0.95, 0.9, 0.98)[i], cols[i % 3], rot=r.uniform(-5, 5))
    for i, x in enumerate((-0.78, 0.78)):
        m.boxc(x, r.uniform(-0.3, 0.3), 0.9 + 0.03 * i, 1.5, 2.9, 0.9 - 0.05 * i, cols[(i + 1) % 3], rot=r.uniform(-6, 6))
    m.box(-1.35, 1.35, -0.8, 0.8, 1.82, 2.7, cols[2], rot=(0, 0, 24), dv=0.03)
    m.box(1.55, 2.5, -1.9, 0.9, 0.0, 0.9, cols[1], rot=(0, -38, 12), about=(1.6, -0.5, 0.0))


@model('props_set_dressing', note='pallet bao xi mang')
def cement_bags(m):
    pallet(m, 0, 0, 4.6)
    bag = C('be_tong', 'trang_nga', 0.45)
    z = 0.62; r = m.rng
    for layer in range(3):
        cells = [(i, k) for i in range(2) for k in range(3)]
        if layer == 2: cells = [(0, 0), (0, 1), (1, 0)]
        for i, k in cells:
            if layer % 2 == 0:
                cx, cy, sx, sy = -1.08 + i * 2.16, -1.46 + k * 1.46, 2.08, 1.38
            else:
                cx, cy, sx, sy = -1.46 + k * 1.46, -1.08 + i * 2.16, 1.38, 2.08
            m.boxc(cx, cy, z, sx, sy, 0.62, bag, rot=r.uniform(-2.5, 2.5), j=0.06)
            if layer == 2 or (layer % 2 == 0 and k == 0) :
                pass
        z += 0.62
    m.box(-2.12, -0.04, -2.2, -2.13, 0.78, 1.1, 'do_gach', j=0.02)
    m.box(0.04, 2.12, -2.2, -2.13, 0.78, 1.1, 'do_gach', j=0.02)


@model('props_set_dressing', note='hai binh ga')
def gas_cylinder(m):
    for x, c in ((-0.85, 'do_dao_cu'), (0.85, 'lam_xam')):
        m.cyl(x, 0, 0, 0.82, 0.3, 'muc_tim', n=8)
        m.cyl(x, 0, 0.3, 0.75, 3.3, c, n=8)
        m.cyl(x, 0, 3.6, 0.75, 0.5, c, n=8, r2=0.36, dv=0.05)
        m.cyl(x, 0, 4.1, 0.26, 0.4, 'thep', n=6)
        m.box(x - 0.42, x + 0.42, -0.1, 0.1, 4.25, 4.42, 'thep', j=0.02)
    m.box(-1.75, 1.75, 0.72, 0.9, 0, 3.0, 'thep', dv=-0.06)
    m.box(-1.75, 1.75, -0.9, 0.88, 2.2, 2.42, C('thep', 'muc_tim', 0.35))


@model('props_set_dressing', note='cuon cap dung tren vanh')
def cable_reel(m):
    R = 2.4
    for y in (-1.3, 0.95):
        m.cyl(0, y, R * math.cos(math.pi / 12), R, 0.35, 'go_nhat', n=12, axis='y', phase=15)
    m.cyl(0, -0.95, R * math.cos(math.pi / 12), 1.55, 1.9, 'muc_tim', n=10, axis='y')
    for y in (-1.42, 1.3):
        m.cyl(0, y, R * math.cos(math.pi / 12), 0.5, 0.12, 'thep', n=6, axis='y')
    for s in (-1, 1):
        m.box(s * 1.0 - 0.5, s * 1.0 + 0.5, -1.2, 1.2, 0, 0.3, 'go_dam', rot=(0, s * 14, 0))


@model('props_set_dressing', note='xe cut kit')
def wheelbarrow(m):
    m.cyl(2.3, -0.22, 0.85, 0.85, 0.44, 'muc_tim', n=10, axis='y')
    m.cyl(2.3, -0.3, 0.85, 0.3, 0.6, 'thep', n=6, axis='y')
    for s in (-1, 1):
        m.box(-3.6, 2.5, s * 0.95 - 0.12, s * 0.95 + 0.12, 1.2, 1.44, 'go_dam', rot=(0, 9, s * -9))
        m.boxc(-1.0, s * 1.05, 0, 0.24, 0.24, 1.35, 'thep')
    m.taper(0.2, 0, 1.45, 2.4, 1.6, 1.25, 3.6, 2.6, 'lam_xam', off=(0.25, 0))
    m.box(-1.35, 1.95, -1.1, 1.1, 2.68, 2.74, C('lam_xam', 'muc_tim', 0.45), j=0.0, dark=True)


# ---------------------------------------------------------------- Cover / Obstacles
@model('cover_obstacles', note='may keo')
def tractor(m):
    red = 'do_dao_cu'
    for s in (-1, 1):
        m.cyl(-2.4, s * 2.75 - 0.75, 2.2, 2.3, 1.5, 'muc_tim', n=12, axis='y')
        m.cyl(-2.4, s * 3.5 - (0 if s > 0 else 0.16), 2.2, 1.0, 0.16, 'nghe', n=8, axis='y')
        m.cyl(3.5, s * 2.1 - 0.45, 1.2, 1.3, 0.9, 'muc_tim', n=10, axis='y')
        m.cyl(3.5, s * 2.55 - (0 if s > 0 else 0.14), 1.2, 0.55, 0.14, 'nghe', n=8, axis='y')
        a, b = sorted((s * 1.75, s * 3.6))
        m.box(-4.4, -0.5, a, b, 4.65, 4.95, red)
        a, b = sorted((s * 1.55, s * 1.82))
        m.box(-4.2, -0.7, a, b, 2.6, 4.75, red, dv=-0.05)
    chas = C('thep', 'muc_tim', 0.55)
    m.box(-4.0, 4.4, -1.0, 1.0, 1.3, 2.7, chas)
    m.box(3.1, 3.9, -2.0, 2.0, 0.95, 1.45, chas)
    m.box(-2.75, -2.05, -2.2, 2.2, 1.85, 2.55, chas, dv=-0.04)
    m.box(-3.7, -1.0, -1.65, 1.65, 2.65, 3.5, chas, dv=0.03)
    m.box(0.4, 4.7, -1.3, 1.3, 2.7, 4.9, red)
    m.box(4.7, 4.85, -1.05, 1.05, 2.9, 4.6, 'thep', j=0.02)
    for y in (-0.7, 0.7):
        m.box(4.85, 4.97, y - 0.28, y + 0.28, 3.9, 4.4, 'vang_nhat', j=0.02)
    m.cyl(2.3, 0.75, 4.9, 0.24, 2.3, 'muc_tim', n=6)
    m.box(-3.3, -1.7, -0.9, 0.9, 3.5, 3.95, 'muc_tim', j=0.03)
    m.box(-3.5, -3.1, -0.88, 0.88, 3.9, 5.4, 'muc_tim', j=0.03)
    m.box(-0.3, 0.45, -1.65, 1.65, 2.74, 4.55, chas, dv=0.05)
    m.box(-0.75, -0.45, -0.12, 0.12, 4.0, 5.6, 'thep', rot=(0, -28, 0))
    m.cyl(-1.25, 0, 5.45, 0.75, 0.16, 'muc_tim', n=8, axis='x')
    for y in (-1.45, 1.45):
        m.box(-4.0, -3.7, y - 0.15, y + 0.15, 4.45, 8.4, 'thep')
        m.box(-0.2, 0.1, y - 0.15, y + 0.15, 4.4, 8.4, 'thep')
    m.box(-4.4, 0.6, -1.85, 1.85, 8.4, 8.75, 'nghe')


@model('cover_obstacles', note='ro-mooc thanh go')
def trailer(m):
    for s in (-1, 1):
        m.cyl(-1.2, s * 3.15 - 0.45, 1.2, 1.3, 0.9, 'muc_tim', n=10, axis='y')
        m.cyl(-1.2, s * 3.6 - (0 if s > 0 else 0.14), 1.2, 0.55, 0.14, 'thep', n=8, axis='y')
        a, b = sorted((s * 1.6, s * 2.1))
        m.box(-5.4, 5.4, a, b, 1.7, 2.3, C('thep', 'muc_tim', 0.5))
    m.box(-1.5, -0.9, -2.7, 2.7, 1.0, 1.5, C('thep', 'muc_tim', 0.5))
    for i in range(3):
        y = -2.85 + i * 1.9
        m.box(-5.5, 5.5, y, y + 1.9, 2.3, 2.75, 'go_cam', j=0.08)
    for s in (-1, 1):
        for x in (-5.2, -1.75, 1.75, 5.2):
            m.box(x - 0.2, x + 0.2, s * 2.85 - 0.15, s * 2.85 + 0.15, 2.75, 5.3, 'go_dam')
        for z in (3.3, 4.4):
            m.box(-5.5, 5.5, s * 3.02 - 0.1, s * 3.02 + 0.1, z, z + 0.7, 'go_nhat', j=0.07)
    for z in (3.3, 4.4):
        m.box(-5.72, -5.52, -2.9, 2.9, z, z + 0.7, 'go_nhat', j=0.07)
    m.box(5.4, 8.6, -0.25, 0.25, 1.75, 2.2, 'thep')
    m.box(7.5, 7.9, -0.2, 0.2, 0, 1.75, 'thep', dv=-0.06)
    m.box(8.5, 9.0, -0.35, 0.35, 1.6, 2.35, 'muc_tim', j=0.02)


@model('cover_obstacles', note='xe van thung kin')
def van(m):
    car_wheels(m, (-4.5, 4.6), 2.9, 1.3, 1.0)
    w = 'trang_nga'
    m.box(-7.3, 7.1, -3.2, 3.2, 1.0, 4.3, w)
    m.box(-7.3, 2.5, -3.2, 3.2, 4.3, 7.6, w, dv=-0.02)
    m.box(-7.36, 2.56, -3.27, 3.27, 3.55, 4.35, 'co_vit', j=0.03)
    m.box(2.5, 5.5, -3.1, 3.1, 4.3, 7.2, w)
    m.box(5.35, 5.62, -2.7, 2.7, 4.7, 6.8, 'kinh', j=0.02)
    for s in (-1, 1):
        a, b = sorted((s * 3.02, s * 3.17))
        m.box(2.9, 5.0, a, b, 4.75, 6.7, 'kinh', j=0.02)
        m.box(6.95, 7.22, s * 2.2 - 0.55, s * 2.2 + 0.55, 2.9, 3.6, 'vang_nhat', j=0.02)
        m.box(-7.42, -7.2, s * 2.6 - 0.3, s * 2.6 + 0.3, 2.2, 3.4, 'do_gach', j=0.02)
    m.box(7.0, 7.5, -3.2, 3.2, 1.05, 1.8, 'be_tong')
    m.box(-7.6, -7.2, -3.2, 3.2, 1.05, 1.8, 'be_tong')
    m.box(-7.38, -7.28, -0.08, 0.08, 1.9, 7.3, 'muc_tim', j=0.0)
    m.box(-7.42, -7.3, -0.6, -0.25, 3.9, 4.6, 'thep', j=0.02)
    m.box(7.02, 7.16, -1.5, 1.5, 2.1, 2.7, C('thep', 'muc_tim', 0.5), j=0.02)


@model('cover_obstacles', note='xe hong ke tren gach, mat banh va nap may')
def car_wreck(m):
    rust = C('do_gach', 'go_dam', 0.55, 0.95)
    for x in (-4.0, 4.0):
        for y in (-2.3, 2.3):
            m.boxc(x, y, 0, 1.5, 1.2, 0.45, 'be_tong', rot=m.rng.uniform(-8, 8))
            m.boxc(x, y, 0.45, 1.2, 1.4, 0.45, 'be_tong', rot=m.rng.uniform(-8, 8))
    with m.push(at=(0, 0, 0.0), rot=(2.0, -1.5, 0)):
        m.box(-6.25, 6.25, -3.0, 3.0, 0.9, 3.1, rust)
        m.box(-6.6, -6.0, -3.0, 3.0, 0.95, 1.65, C('be_tong', 'muc_tim', 0.3))
        m.box(-3.9, 2.7, -2.6, 2.6, 2.85, 5.05, rust, dv=-0.03)
        m.box(-3.1, 1.9, -2.67, 2.67, 3.33, 4.68, 'muc_tim', j=0.02, dark=True)
        m.box(-3.62, 2.72, -1.95, 1.95, 3.33, 4.68, 'muc_tim', j=0.02, dark=True)
        m.box(-0.85, -0.35, -2.72, 2.72, 3.0, 5.0, rust, dv=-0.06)
        m.box(-3.2, 2.0, -2.3, 2.3, 4.9, 5.3, rust, dv=0.04)
        m.box(3.0, 6.0, -2.5, 2.5, 3.02, 3.14, 'muc_tim', j=0.02, dark=True)
        m.box(3.6, 5.2, -1.2, 1.2, 2.9, 3.5, C('thep', 'muc_tim', 0.5))
        for s in (-1, 1):
            for x in (-4.0, 4.0):
                m.cyl(x, s * 3.02 - (0.1 if s > 0 else 0), 1.6, 1.35, 0.1, 'muc_tim', n=10, axis='y', j=0.02, dark=True)
    m.box(2.6, 5.9, -5.6, -5.4, 0.0, 3.0, rust, rot=(-22, 0, 6), about=(4.2, -5.5, 0.0), dv=0.05)
    m.cyl(-2.2, -5.2, 0, 1.25, 1.0, 'muc_tim', n=10)
    m.cyl(-2.2, -5.2, 1.0, 0.55, 0.06, 'thep', n=8)


@model('cover_obstacles', note='ong cong be tong nam ngang')
def concrete_pipe(m):
    R = 2.7; zc = R * math.cos(math.pi / 10)
    col = C('be_tong', 'trang_nga', 0.25)
    m.tube(-3.5, 0, zc, R, 2.15, 7.0, col, n=10, axis='x')
    m.tube(-3.75, 0, zc, R + 0.18, 2.15, 0.7, col, n=10, axis='x', dv=-0.05)
    for s in (-1, 1):
        for x in (-2.2, 2.2):
            a, b = sorted((s * 1.3, s * 2.3))
            m.prism([(a, 0), (b, 0), ((a if s > 0 else b), 0.7)] if s > 0 else [(a, 0), (b, 0), (b, 0.7)], x - 0.5, x + 0.5, 'go_dam', plane='yz')


@model('cover_obstacles', note='leu lon quan dung')
def tent_big(m):
    can = OLIVE(0.97)
    hw, eave, ridge, hl = 5.0, 3.2, 7.0, 7.0
    sl = math.hypot(hw, ridge - eave) + 0.5; ang = math.degrees(math.atan2(ridge - eave, hw))
    for s in (-1, 1):
        a, b = sorted((s * (hw - 0.1), s * (hw + 0.1)))
        m.box(-hl, hl, a, b, 0, eave + 0.1, can, dv=-0.04)
    for s in (-1, 1):
        with m.push(at=(0, 0, ridge), rot=(-s * ang, 0, 0)):
            a, b = sorted((0.0, s * sl))
            m.box(-hl - 0.15 - 0.01 * s, hl + 0.15 + 0.01 * s, a, b, -0.1, 0.1, can, dv=0.03 * s)
    pw = hw - 0.1
    pent = [(-pw, 0), (pw, 0), (pw, eave), (0, ridge), (-pw, eave)]
    m.prism(pent, -hl, -hl + 0.2, can, plane='yz', dv=-0.06)
    zd = eave + (hw - 2.0) * (ridge - eave) / hw
    m.prism([(-pw, 0), (-2.0, 0), (-2.0, zd), (-pw, eave)], hl - 0.2, hl, can, plane='yz', dv=-0.06)
    m.prism([(2.0, 0), (pw, 0), (pw, eave), (2.0, zd)], hl - 0.2, hl, can, plane='yz', dv=-0.06)
    m.prism([(-2.0, zd - 0.9), (2.0, zd - 0.9), (2.0, zd), (0, ridge), (-2.0, zd)], hl - 0.2, hl, can, plane='yz', dv=-0.02)
    m.box(hl - 0.6, hl - 0.5, -2.0, 2.0, 0, zd - 0.9, 'muc_tim', j=0.02, dark=True)
    m.box(hl + 0.0, hl + 0.14, -2.9, -1.9, 0, zd - 1.0, can, rot=(0, 0, -18), about=(hl, -2.0, 0), dv=0.06)
    for x in (-hl - 0.25, hl + 0.25):
        m.box(x - 0.2, x + 0.2, -0.2, 0.2, 0, ridge + 0.5, 'go_dam')
    for s in (-1, 1):
        for x in (-5.5, 0, 5.5):
            m.box(x - 0.12, x + 0.12, s * (hw + 1.6) - 0.12, s * (hw + 1.6) + 0.12, 0, 0.9, 'go_dam', rot=(s * 20, 0, 0))


# ---------------------------------------------------------------- Trai linh va o quai
@model('props_set_dressing', note='co trai linh (do gach, khac co rut lui mau bac ha)')
def flag_camp(m):
    m.cyl(0, 0, 0, 0.75, 0.5, 'be_tong', n=6)
    m.box(-0.16, 0.16, -0.16, 0.16, 0.5, 12.2, 'go_dam')
    m.box(0.16, 2.9, -0.07, 0.07, 9.3, 11.7, 'do_gach')
    m.box(2.9, 4.1, -0.07, 0.07, 10.75, 11.7, 'do_gach', dv=-0.04)
    m.box(2.9, 4.1, -0.07, 0.07, 9.3, 10.25, 'do_gach', dv=-0.04)
    m.box(-0.3, 0.3, -0.3, 0.3, 12.2, 12.5, 'vang_nhat', j=0.02)


@model('props_set_dressing', note='giuong xep da chien')
def cot(m):
    can = OLIVE(1.05)
    for s in (-1, 1):
        m.box(-3.2, 3.2, s * 1.25 - 0.11, s * 1.25 + 0.11, 1.35, 1.57, 'go_dam')
    m.box(-3.1, 3.1, -1.25, 1.25, 1.42, 1.56, can)
    for x in (-2.4, 0, 2.4):
        for s in (-1, 1):
            m.box(x + s * 0.12 - 0.1, x + s * 0.12 + 0.1, -1.55, 1.55, 0.68, 0.88, 'go_dam', rot=(s * 27, 0, 0), dv=-0.04)
    m.cyl(2.0, -1.0, 2.0, 0.46, 2.0, 'kem', n=8, axis='y')


@model('props_set_dressing', note='o quai: vanh canh kho va trung')
def nest(m):
    r = m.rng
    m.cyl(0, 0, 0, 3.3, 0.3, 'duong_dam', n=9)
    for layer, (R, n, z) in enumerate(((3.5, 9, 0.15), (3.25, 8, 0.75), (3.6, 7, 1.25))):
        for i in range(n):
            a = 2 * math.pi * (i + 0.5 * layer) / n + r.uniform(-0.12, 0.12)
            L = r.uniform(2.4, 3.3)
            with m.push(at=(R * math.cos(a), R * math.sin(a), z), rot=(r.uniform(-10, 10), r.uniform(-12, 12), math.degrees(a) + 90 + r.uniform(-14, 14))):
                m.box(-L / 2, L / 2, -0.26, 0.26, 0, 0.5, r.choice(['go_dam', 'go_cam', 'go_dam']), j=0.07)
    for x, y, s in ((-0.7, 0.4, 1.0), (0.9, 0.7, 0.85), (0.2, -0.9, 0.92)):
        m.blob(x, y, 0.12 + 0.93 * s, 0.85 * s, 'kem', squash=(0.82, 0.82, 1.15), rough=0.05, rot=(r.uniform(-12, 12), r.uniform(-12, 12), r.uniform(0, 90)))


@model('props_set_dressing', note='bo xuong thu lon')
def bones(m):
    b = C('trang_nga', 'dat_nen', 0.22)
    m.box(-3.4, 2.6, -0.28, 0.28, 2.3, 2.85, b, rot=(0, 5, 0))
    for i in range(4):
        x = -2.7 + i * 1.5; h = 3.0 + abs(i - 1.5) * 0.02
        for s in (-1, 1):
            a, c = sorted((s * 0.15, s * 1.7))
            m.box(x - 0.2, x + 0.2, a, c, 2.35, 2.75, b, j=0.04, rot=(s * 14, 0, 0), about=(x, 0, 2.55))
            m.box(x - 0.17, x + 0.17, s * 1.75 - 0.2, s * 1.75 + 0.2, 2.95 - h, 2.95, b, rot=(s * -10, 0, 0), about=(x, s * 1.75, 2.95), j=0.04)
    with m.push(at=(4.2, 0.3, 0), rot=(0, 0, 18)):
        m.box(-1.0, 1.0, -0.85, 0.85, 0, 1.5, b)
        m.box(0.9, 2.6, -0.55, 0.55, 0, 0.95, b, dv=-0.04)
        for s in (-1, 1):
            m.box(-0.7, -0.3, s * 0.95 - 0.2, s * 0.95 + 0.2, 1.1, 2.6, b, rot=(s * -30, 0, 0), about=(-0.5, s * 0.95, 1.1))
            m.box(-0.25, 0.25, s * 0.86 - 0.02, s * 0.86 + 0.02, 0.75, 1.2, 'muc_tim', j=0.0, dark=True)
    for (x, y, a) in ((-1.5, 3.4, 25), (1.8, -3.3, -40)):
        with m.push(at=(x, y, 0), rot=(0, 0, a)):
            m.box(-1.6, 1.6, -0.2, 0.2, 0.05, 0.45, b)
            for e in (-1.6, 1.6):
                m.box(e - 0.28, e + 0.28, -0.42, 0.42, 0.0, 0.6, b, j=0.04)


@model('terrain_ground', ao=0.8, note='mieng hang da cua o quai (hoc toi, khong vao duoc)')
def den_mouth(m):
    r = m.rng
    m.box(-4.6, 4.6, 0.6, 3.6, 0, 9.0, C('muc_tim', None, 0, 0.72), j=0.0, dark=True)
    spec = [(-6.4, 1.2, 3.6, 5.2, (1.0, 1.0, 1.45)), (6.3, 1.0, 3.4, 5.0, (1.0, 1.05, 1.4)),
            (-4.6, 2.6, 8.6, 4.6, (1.25, 1.0, 0.9)), (4.4, 2.4, 8.9, 4.4, (1.2, 1.0, 0.85)), (0, 2.2, 11.2, 5.0, (1.7, 1.0, 0.62)),
            (-8.8, 3.6, 1.8, 3.6, (1.1, 1.0, 0.9)), (8.9, 3.4, 1.6, 3.4, (1.1, 1.0, 0.9)), (0, 6.5, 4.5, 7.0, (1.5, 0.9, 1.2)),
            (-5.2, -2.2, 0.7, 1.5, (1.1, 1.0, 0.8)), (6.0, -2.6, 0.6, 1.3, (1.0, 1.1, 0.8))]
    for x, y, z, rad, sq in spec:
        m.blob(x, y, z, rad, r.choice(['da_dam', 'da_sang', 'da_dam']), squash=sq, rough=0.14, rot=(r.uniform(-20, 20), r.uniform(-20, 20), r.uniform(0, 180)), j=0.05)
    m.blob(0, 2.4, 14.0, 3.2, 'co_dam', squash=(2.2, 1.2, 0.3), rough=0.1)
    m.verts = [(x, y, max(z, -0.2)) for x, y, z in m.verts]
