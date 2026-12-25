"""Dot 3 cua thu vien model moi truong: may moc, xe chuyen dung, thuyen, do bay theo chu de POI."""
import math
from kitlib import PAL, mix
from models_b1 import C, OLIVE, pallet

REG = []


def model(group, **kw):
    def deco(fn):
        REG.append((fn.__name__, group, fn, kw)); return fn
    return deco


STEEL = lambda: C('thep', 'muc_tim', 0.5)
PIPE = lambda: C('do_gach', 'go_nhat', 0.45)


# ---------------------------------------------------------------- Props: may trong xuong, tram
@model('props_set_dressing', note='may tien')
def lathe(m):
    for x in (-2.6, 2.6):
        m.box(x - 0.8, x + 0.8, -1.0, 1.0, 0, 2.4, STEEL())
    m.box(-3.8, 3.8, -0.9, 0.9, 2.4, 3.2, 'lam_xam')
    m.box(-3.8, -1.8, -1.1, 1.1, 3.2, 5.4, 'co_vit')
    m.cyl(-1.8, 0, 4.3, 0.85, 0.7, 'thep', n=8, axis='x')
    m.cyl(-1.1, 0, 4.3, 0.3, 3.1, 'vang_nhat', n=6, axis='x', j=0.03)
    m.box(2.4, 3.6, -0.7, 0.7, 3.2, 4.8, 'co_vit', dv=-0.05)
    m.cyl(2.0, 0, 4.3, 0.18, 0.5, 'thep', n=6, axis='x')
    m.box(-0.3, 1.1, -1.25, 0.9, 3.2, 3.9, STEEL(), dv=0.08)
    m.cyl(0.4, -1.5, 3.2, 0.55, 0.32, 'nghe', n=8, axis='y')
    m.box(-3.4, -2.2, -1.18, -1.08, 3.6, 4.9, 'thep', j=0.02)
    m.box(-3.6, 3.6, 0.9, 1.3, 2.2, 2.5, STEEL(), dv=-0.05)


@model('props_set_dressing', note='may khoan ban')
def drill_press(m):
    m.box(-1.3, 1.3, -1.6, 1.2, 0, 0.5, STEEL())
    m.cyl(0, 0.6, 0.5, 0.36, 7.0, 'thep', n=6)
    m.box(-1.2, 1.2, -1.4, 0.4, 3.0, 3.4, 'lam_xam')
    m.box(-0.9, 0.9, -1.5, 1.3, 6.3, 8.0, 'co_vit')
    m.box(-0.7, 0.7, 1.3, 2.3, 6.5, 7.8, STEEL())
    m.cyl(0, -0.7, 5.0, 0.3, 1.3, 'thep', n=6)
    m.cyl(0, -0.7, 4.4, 0.12, 0.6, 'vang_nhat', n=5, j=0.02)
    m.cyl(0.9, -0.6, 7.0, 0.5, 0.14, 'nghe', n=8, axis='x')


@model('props_set_dressing', note='tu dien, den bao (khong phai do luc)')
def control_panel(m):
    m.box(-1.7, 1.7, -0.8, 0.8, 0, 0.4, 'muc_tim')
    m.box(-1.8, 1.8, -0.9, 0.9, 0.4, 6.2, C('thep', 'lam_xam', 0.3))
    m.box(-1.55, 1.55, -1.0, -0.9, 0.8, 5.9, 'thep', dv=0.05)
    m.box(-1.2, 1.2, -1.06, -1.0, 4.2, 5.5, 'muc_tim', j=0.02)
    for i, c in enumerate(('do_dao_cu', 'vang_nhat', 'co_sang')):
        m.box(-1.0 + i * 0.75, -0.6 + i * 0.75, -1.08, -1.0, 3.3, 3.7, c, j=0.02)
    m.cyl(0.9, -1.1, 2.3, 0.3, 0.1, 'trang_nga', n=8, axis='y', j=0.02)
    m.cyl(0.0, -1.1, 2.3, 0.3, 0.1, 'trang_nga', n=8, axis='y', j=0.02)
    m.box(-1.2, -0.7, -1.16, -1.0, 1.9, 2.7, 'do_dao_cu', j=0.02)
    m.box(-1.9, 1.9, -1.0, 1.0, 6.2, 6.5, STEEL())
    m.cyl(-1.0, 0, 6.5, 0.3, 1.8, PIPE(), n=6)


@model('props_set_dressing', note='tu may dai radio')
def radio_rack(m):
    m.box(-1.6, 1.6, -1.0, 1.0, 0, 6.6, STEEL())
    for i, z in enumerate((0.5, 2.5, 4.5)):
        m.box(-1.4, 1.4, -1.08, -1.0, z, z + 1.7, 'thep' if i != 1 else C('thep', 'co_vit', 0.5), j=0.03)
        m.cyl(-0.8, -1.16, z + 0.85, 0.32, 0.08, 'vang_nhat', n=8, axis='y', j=0.02)
        for k in range(3):
            m.box(0.0 + k * 0.42, 0.28 + k * 0.42, -1.14, -1.08, z + 0.5, z + 1.2, 'muc_tim', j=0.02)
    m.box(-0.08, 0.08, 0.5, 0.66, 6.6, 9.4, 'thep', j=0.02)
    m.box(-0.5, 0.5, 0.46, 0.7, 8.6, 8.76, 'thep', j=0.02)
    m.box(0.6, 1.3, -0.6, 0.2, 6.6, 7.1, 'muc_tim', j=0.03)


# ---------------------------------------------------------------- Props: ben ca
@model('props_set_dressing', note='gia phoi luoi')
def net_rack(m):
    for x in (-4.0, 4.0):
        for s in (-1, 1):
            w = 0.15 if s > 0 else 0.12
            m.box(x - w, x + w, s * 1.6 - 0.15, s * 1.6 + 0.15, 0, 5.65, 'go_dam', rot=(s * 17, 0, 0), about=(x, s * 1.6, 0))
    m.box(-4.6, 4.6, -0.16, 0.16, 5.1, 5.42, 'go_dam', dv=0.06)
    m.box(-3.6, 3.6, -0.06, 0.06, 1.4, 5.1, 'co_vit', rot=(9, 0, 0), about=(0, 0, 5.1))
    for z in (2.2, 3.4, 4.4):
        m.box(-3.62, 3.62, -0.09, 0.09, z, z + 0.14, C('co_vit', 'muc_tim', 0.4), rot=(9, 0, 0), about=(0, 0, 5.1), j=0.02)
    for x in (-2.4, 0.3, 2.6):
        m.cyl(x, 0.58, 1.2, 0.3, 0.5, 'do_dao_cu', n=6, j=0.04)


@model('props_set_dressing', note='thung ca xep chong')
def fish_crate(m):
    r = m.rng
    for i in range(3):
        z = i * 0.95; a = r.uniform(-7, 7)
        m.boxc(0, 0, z, 2.8, 1.9, 0.75, 'lam_xam', rot=a)
        m.boxc(0, 0, z + 0.75, 3.0, 2.1, 0.2, C('lam_xam', 'thep', 0.5), rot=a)
    m.boxc(0, 0, 2.86, 2.5, 1.6, 0.16, 'kinh', rot=a, j=0.03)
    m.boxc(3.7, 0.3, 0, 2.8, 1.9, 0.75, 'lam_xam', rot=24)
    m.boxc(3.7, 0.3, 0.75, 3.0, 2.1, 0.2, C('lam_xam', 'thep', 0.5), rot=24)


@model('props_set_dressing', note='phao')
def buoy(m):
    m.cyl(0, 0, 0, 1.0, 0.9, 'do_dao_cu', n=8, r2=1.25)
    m.cyl(0, 0, 0.9, 1.25, 0.5, 'trang_nga', n=8)
    m.cyl(0, 0, 1.4, 1.25, 1.1, 'do_dao_cu', n=8, r2=0.5)
    m.cyl(0, 0, 2.5, 0.16, 1.1, 'muc_tim', n=5)
    m.cyl(0, 0, 3.5, 0.32, 0.3, 'vang_nhat', n=6, j=0.02)


# ---------------------------------------------------------------- Props: xuong cua, kiem lam
@model('props_set_dressing', note='ban cua dia')
def saw_table(m):
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.boxc(sx * 3.0, sy * 1.3, 0, 0.5, 0.5, 2.8, 'go_dam')
    m.box(-3.6, 3.6, -1.8, 1.8, 2.8, 3.2, 'go_nhat')
    m.box(-3.2, 3.2, -1.2, -0.9, 1.0, 1.4, 'go_dam', dv=-0.05)
    m.cyl(0.4, -0.05, 3.1, 1.35, 0.1, 'thep', n=12, axis='y')
    m.box(-0.6, 1.4, -0.5, 0.4, 1.9, 2.8, STEEL())
    m.box(-3.4, 3.4, 1.1, 1.4, 3.2, 3.7, 'go_cam')
    m.cyl(-3.2, 0.55, 3.54, 0.42, 3.4, 'go_cam', n=6, axis='x')
    m.cyl(-3.22, 0.55, 3.54, 0.3, 0.04, 'go_nhat', n=6, axis='x', j=0.02)


@model('props_set_dressing', note='dong cui xep giua hai coc')
def woodpile(m):
    r = m.rng
    for x in (-3.3, 3.3):
        m.box(x - 0.2, x + 0.2, -0.2, 0.2, 0, 3.9, 'go_dam')
    for row in range(4):
        n = 6; w = 6.2 / n
        for i in range(n):
            x = -3.1 + (i + 0.5) * w + r.uniform(-0.04, 0.04)
            h = r.uniform(0.83, 0.9)
            m.box(x - w / 2 + 0.03, x + w / 2 - 0.03, -1.2 + r.uniform(-0.12, 0.12), 1.2 + r.uniform(-0.12, 0.12), row * 0.82, row * 0.82 + h,
                  r.choice(['go_nhat', 'go_cam', 'go_dam']), j=0.07)


@model('props_set_dressing', note='van tay quay tren ong dung')
def valve(m):
    m.cyl(0, 0, 0, 1.5, 0.5, 'thep', n=10)
    m.cyl(0, 0, 0.5, 1.1, 2.3, PIPE(), n=10)
    m.cyl(0, 0, 2.8, 1.5, 0.5, 'thep', n=10)
    m.box(-0.7, 0.7, -0.7, 0.7, 3.3, 4.3, STEEL())
    m.cyl(0, 0, 4.3, 0.2, 1.0, 'thep', n=5)
    m.cyl(0, 0, 5.2, 1.2, 0.22, 'do_dao_cu', n=8)


@model('props_set_dressing', ground=False, note='khuyu ong 90 do, ban kinh ong 1,1 nhu pipe_str; goc o tam goc')
def pipe_elbow(m):
    m.cyl(0, 0, 0, 1.1, 3.1, PIPE(), n=10, axis='x')
    m.cyl(2.5, 0, 0, 1.5, 0.7, 'thep', n=10, axis='x')
    m.cyl(0, 0, 0, 1.1, 3.1, PIPE(), n=10, phase=0)
    m.cyl(0, 0, 2.5, 1.5, 0.7, 'thep', n=10, phase=0)
    m.box(-1.2, 1.2, -1.2, 1.2, -1.2, 1.2, STEEL(), dv=0.05)


@model('props_set_dressing', note='bien tram xang tren cot cao, hinh ve khong chu')
def sign_gas(m):
    m.cyl(0, 0, 0, 1.0, 0.6, 'be_tong', n=6)
    m.box(-0.3, 0.3, -0.3, 0.3, 0.6, 14.0, 'thep')
    m.box(-2.6, 2.6, -0.4, 0.4, 10.0, 15.6, 'trang_nga')
    m.box(-2.66, 2.66, -0.46, 0.46, 9.94, 11.5, 'do_dao_cu', j=0.03)
    for s in (-1, 1):
        y = s * 0.38
        a, b = sorted((y, y + s * 0.1))
        m.cyl(0, a, 13.4, 1.3, abs(b - a), 'nghe', n=8, axis='y', j=0.02)
    m.box(-2.8, 2.8, -0.5, 0.5, 15.6, 16.0, STEEL())


@model('props_set_dressing', note='bang thong tin co mai, hinh ban do khong chu')
def sign_board(m):
    for x in (-3.0, 3.0):
        m.box(x - 0.25, x + 0.25, -0.25, 0.25, 0, 7.46, 'go_dam')
    m.box(-3.0, 3.0, -0.15, 0.15, 2.4, 6.2, 'go_nhat')
    m.box(-2.6, 2.6, -0.22, -0.15, 2.8, 5.8, 'kem', j=0.02)
    m.box(-2.3, -0.4, -0.26, -0.22, 3.2, 5.4, 'co_sang', j=0.03)
    m.box(-0.2, 1.3, -0.26, -0.22, 4.0, 5.4, 'lam_xam', j=0.03)
    m.box(-0.2, 2.2, -0.26, -0.22, 3.2, 3.8, 'duong_sang', j=0.03)
    m.box(1.5, 2.2, -0.26, -0.22, 4.0, 5.4, 'co_dam', j=0.03)
    with m.push(at=(0, 0, 7.6)):
        for s in (-1, 1):
            a, b = sorted((0.0, s * 1.5))
            e = 3.6 if s > 0 else 3.55
            m.box(-e, e, a, b, -0.1, 0.1, 'do_gach', rot=(-s * 26, 0, 0), about=(0, 0, 0), dv=0.03 * s)


@model('props_set_dressing', note='sot hang')
def basket(m):
    m.cyl(0, 0, 0, 0.95, 1.5, C('nghe', 'go_cam', 0.4), n=8, r2=1.3)
    m.cyl(0, 0, 1.5, 1.4, 0.2, 'go_cam', n=8)
    for i, (x, y, c) in enumerate(((-0.4, 0.3, 'do_dao_cu'), (0.45, 0.2, 'nghe'), (0.0, -0.5, 'do_dao_cu'), (0.1, 0.1, 'co_sang'))):
        m.boxc(x, y, 1.3 + i * 0.04, 0.75, 0.75, 0.8 + i * 0.05, c, rot=m.rng.uniform(0, 60))


# ---------------------------------------------------------------- Cover: nong trai, xuong cua, mo da
@model('cover_obstacles', note='kien rom tron, nap nua nguoi')
def hay_bale(m):
    R = 2.2; zc = R * math.cos(math.pi / 10)
    hay = C('nghe', 'vang_nhat', 0.3)
    m.cyl(0, -1.7, zc, R, 3.4, hay, n=10, axis='y', phase=0)
    for y in (-0.9, 0.7):
        m.cyl(0, y, zc, R + 0.08, 0.22, C('nghe', 'go_cam', 0.5), n=10, axis='y', phase=0, j=0.03)


@model('cover_obstacles', note='dong rom kien vuong, che kin nguoi')
def hay_stack(m):
    r = m.rng; hay = C('nghe', 'vang_nhat', 0.3)
    lay = [[(-2.05, -1.6), (2.05, -1.6), (-2.05, 1.6), (2.05, 1.6)], [(-2.05, -1.6), (2.05, -1.6), (0.0, 1.6)], [(-0.3, -0.2)]]
    for li, cells in enumerate(lay):
        for x, y in cells:
            m.boxc(x + r.uniform(-0.08, 0.08), y + r.uniform(-0.08, 0.08), li * 1.86, 4.0, 3.1, 1.9 + r.uniform(-0.04, 0.04), hay, rot=r.uniform(-3, 3) + (0 if li < 2 else 20), j=0.07)


@model('cover_obstacles', note='chong go tron 3-2-1 giua bon coc')
def log_pile(m):
    R = 1.05; L = 12.0; h = R * math.cos(math.pi / 7)
    pos = [(-2.1, 0), (0, 0), (2.1, 0), (-1.05, 1), (1.05, 1), (0, 2)]
    for i, (y, row) in enumerate(pos):
        z = h + row * 1.68; ln = L - m.rng.uniform(0, 0.8); x0 = -ln / 2 + m.rng.uniform(-0.3, 0.3)
        m.cyl(x0, y, z, R, ln, 'go_dam' if i % 2 else C('go_dam', 'go_cam', 0.5), n=7, axis='x')
        for xe in (x0 - 0.03, x0 + ln):
            m.cyl(xe, y, z, R * 0.78, 0.03, 'go_nhat', n=7, axis='x', j=0.04)
    for x in (-4.2, 4.2):
        for s in (-1, 1):
            m.box(x - 0.2, x + 0.2, s * 3.4 - 0.2, s * 3.4 + 0.2, 0, 3.4, 'go_dam', dv=-0.08)


@model('cover_obstacles', note='chong van xe co thanh ke')
def lumber_stack(m):
    r = m.rng; z = 0.0
    for x in (-3.5, 0, 3.5):
        m.box(x - 0.3, x + 0.3, -2.1, 2.1, 0, 0.4, 'go_dam')
    z = 0.4
    for layer in range(4):
        for i in range(3):
            y = -2.1 + i * 1.4
            m.box(-5.0 + r.uniform(-0.25, 0.25), 5.0 + r.uniform(-0.25, 0.25), y + 0.04, y + 1.36, z, z + 0.55, 'go_nhat' if (i + layer) % 2 else C('go_nhat', 'go_cam', 0.45), j=0.07)
        z += 0.55
        if layer < 3:
            for x in (-3.5, 0, 3.5):
                m.box(x - 0.2, x + 0.2, -2.1, 2.1, z, z + 0.22, 'go_dam', dv=0.05)
            z += 0.22


@model('cover_obstacles', note='khoi da xe')
def stone_block(m):
    m.boxc(0, 0, 0, 5.0, 3.4, 3.0, 'da_sang', rot=4)
    m.boxc(3.6, -0.6, 0, 2.6, 3.0, 2.2, 'da_dam', rot=-8)
    m.boxc(0.4, 0.2, 3.0, 3.2, 2.8, 2.2, 'da_sang', rot=15, dv=0.04)
    for x in (-1.5, 0, 1.5):
        m.boxc(x, -1.7 + x * 0.07, 0.4, 0.22, 0.14, 2.3, 'da_dam', rot=4, dv=-0.1)


@model('cover_obstacles', note='dong da dam')
def gravel_pile(m):
    g = C('da_dam', 'dat_nen', 0.35)
    m.cyl(0, 0, 0, 5.2, 1.7, g, n=9, r2=3.4)
    m.cyl(0.2, 0.1, 1.7, 3.4, 1.5, g, n=8, r2=1.5, dv=0.05)
    m.cyl(0.3, 0.2, 3.2, 1.5, 0.8, g, n=6, r2=0.3, dv=0.09)
    for x, y, s in ((4.9, 1.0, 0.7), (-4.6, -2.2, 0.55), (2.0, -4.8, 0.5)):
        m.blob(x, y, 0.3 * s, s, 'da_sang', squash=(1, 1, 0.8), flat=-0.35)


# ---------------------------------------------------------------- Cover: ga, xe chuyen dung, thuyen
@model('cover_obstacles', ground=False, note='toa hang kin, banh dat tren ray (day banh o do cao 0,95)')
def wagon_rail(m):
    zr = 0.95; red = 'do_gach'
    for x in (-6.8, -4.1, 4.1, 6.8):
        for y in (-2.4, 2.4):
            m.cyl(x, y - 0.3, zr + 1.2, 1.2, 0.6, 'muc_tim', n=10, axis='y')
    for x in (-5.4, 5.4):
        m.box(x - 2.2, x + 2.2, -2.9, 2.9, zr + 0.9, zr + 1.7, STEEL())
    m.box(-10.0, 10.0, -3.6, 3.6, zr + 1.7, zr + 2.5, STEEL(), dv=0.06)
    m.box(-9.8, 9.8, -3.9, 3.9, zr + 2.5, zr + 9.6, red)
    for x in (-8.6, -6.2, -3.8, 3.8, 6.2, 8.6):
        for s in (-1, 1):
            a, b = sorted((s * 3.9, s * 4.08))
            m.box(x - 0.3, x + 0.3, a, b, zr + 2.6, zr + 9.5, red, dv=-0.06, j=0.03)
    for s in (-1, 1):
        a, b = sorted((s * 3.9, s * 4.14))
        m.box(-2.8, 2.8, a, b, zr + 2.9, zr + 8.9, C('do_gach', 'go_dam', 0.5), j=0.03)
        a, b = sorted((s * 4.14, s * 4.26))
        m.box(-0.5, -0.2, a, b, zr + 5.0, zr + 6.4, 'thep', j=0.02)
    m.box(-10.1, 10.1, -4.2, 4.2, zr + 9.6, zr + 10.0, C('do_gach', 'muc_tim', 0.35))
    m.box(-10.0, 10.0, -2.6, 2.6, zr + 10.0, zr + 10.5, C('do_gach', 'muc_tim', 0.35), dv=0.05)
    for s in (-1, 1):
        for y in (-2.4, 2.4):
            m.cyl(s * 10.0 - (0 if s > 0 else 0.9), y, zr + 2.1, 0.55, 0.9, 'muc_tim', n=8, axis='x')


@model('cover_obstacles', note='may xuc banh xich')
def excavator(m):
    yel = 'nghe'
    for s in (-1, 1):
        a, b = sorted((s * 1.9, s * 3.5))
        m.box(-5.0, 5.0, a, b, 0.5, 2.2, 'muc_tim')
        m.box(-5.5, 5.5, a + 0.1, b - 0.1, 0.0, 1.7, 'muc_tim', dv=-0.06)
        for x in (-4.0, 0, 4.0):
            m.cyl(x, b if s > 0 else a - 0.12, 1.2, 0.7, 0.12, 'thep', n=8, axis='y')
    m.box(-2.4, 2.4, -1.9, 1.9, 1.0, 2.7, STEEL())
    m.cyl(0, 0, 2.7, 2.6, 0.5, STEEL(), n=10, dv=0.06)
    m.box(-4.6, 2.6, -3.3, 3.3, 3.2, 4.2, yel)
    m.box(-4.6, -1.0, -3.2, 3.2, 4.2, 6.6, yel, dv=-0.04)
    m.box(-4.9, -4.6, -2.6, 2.6, 3.4, 6.0, STEEL())
    m.box(-0.6, 2.6, 0.4, 3.2, 4.2, 8.0, yel)
    m.box(2.5, 2.72, 0.7, 2.9, 5.0, 7.6, 'kinh', j=0.02)
    m.box(-0.2, 2.2, 3.1, 3.3, 5.0, 7.6, 'kinh', j=0.02)
    m.box(-0.8, 2.8, 0.2, 3.4, 8.0, 8.35, STEEL())
    # can: hai doan va gau
    with m.push(at=(1.6, -1.3, 4.2), rot=(0, -52, 0)):
        m.box(0, 9.0, -0.6, 0.6, -0.7, 0.7, yel)
        with m.push(at=(9.0, 0, 0), rot=(0, 98, 0)):
            m.box(0, 6.5, -0.45, 0.45, -0.5, 0.5, yel, dv=-0.05)
            m.cyl(0, -0.75, 0, 0.6, 1.5, STEEL(), n=6, axis='y')
            with m.push(at=(6.5, 0, 0), rot=(0, 55, 0)):
                m.box(-0.4, 2.2, -1.2, 1.2, -1.6, 0.4, STEEL())
                m.box(2.2, 2.7, -1.1, 1.1, -1.55, -1.1, 'thep')
    m.cyl(1.6, -2.0, 4.2, 0.7, 1.4, STEEL(), n=6, axis='y')


def boat(m, col='go_cam'):
    """Thuyen go dai 11: day, hai man, mui nhon, duoi vuong, hai ghe."""
    m.prism([(-5.0, -1.6), (2.6, -1.6), (5.6, 0), (2.6, 1.6), (-5.0, 1.6)], 0.0, 0.35, C(col, 'muc_tim', 0.3), plane='xy')
    for s in (-1, 1):
        a, b = sorted((s * 1.6, s * 1.95))
        m.box(-5.2, 2.7, a, b, 0.2, 2.1, col, rot=(s * -9, 0, 0), about=(0, s * 1.6, 0.2))
        with m.push(at=(2.6, s * 1.85, 0.2), rot=(s * -9, 0, s * -28.5)):
            a, b = sorted((0.0, s * -0.35))
            m.box(0, 3.6, a, b, 0, 1.9, col, dv=0.04)
        m.box(-5.3, 2.9, s * 2.1 - 0.2, s * 2.1 + 0.2, 2.0, 2.3, 'go_dam', dv=0.05)
    m.box(-5.45, -5.0, -1.85, 1.85, 0.2, 2.1, col, dv=-0.05)
    for x in (-2.8, 0.6):
        m.box(x - 0.5, x + 0.5, -1.8, 1.8, 1.25, 1.5, 'go_nhat')
    m.box(-4.9, 2.6, -1.5, 1.5, 0.35, 0.45, C(col, 'muc_tim', 0.5), j=0.0, dark=True)


@model('cover_obstacles', note='thuyen go nho, dat tren mat nuoc hoac tren bo')
def boat_small(m):
    boat(m, 'go_cam')


@model('cover_obstacles', note='thuyen keo len bo, nghieng, co mai cheo')
def boat_beached(m):
    with m.push(at=(0, 0, 0.55), rot=(16, 0, 0)):
        boat(m, 'lam_xam')
    for x in (-3.0, 1.5):
        m.box(x - 0.3, x + 0.3, -2.6, -0.2, 0, 0.5, 'go_dam')
    with m.push(at=(0, 3.0, 0.1), rot=(0, 0, 8)):
        m.box(-3.6, 2.6, -0.1, 0.1, 0, 0.2, 'go_dam')
        m.box(2.6, 4.4, -0.35, 0.35, 0.02, 0.16, 'go_nhat')


@model('cover_obstacles', note='may bom lon')
def pump_big(m):
    m.box(-4.2, 4.2, -2.2, 2.2, 0, 0.6, 'be_tong')
    m.box(-3.9, 3.9, -1.8, 1.8, 0.6, 1.0, STEEL())
    m.cyl(-3.6, 0, 2.6, 1.6, 3.6, 'lam_xam', n=10, axis='x')
    for x in (-3.3, -2.5, -1.7, -0.9):
        m.cyl(x, 0, 2.6, 1.72, 0.3, C('lam_xam', 'muc_tim', 0.3), n=10, axis='x', j=0.03)
    m.cyl(0.0, 0, 2.6, 0.5, 1.0, 'thep', n=6, axis='x')
    m.cyl(1.9, -0.9, 2.9, 2.2, 1.8, 'co_vit', n=10, axis='y')
    m.cyl(1.9, -1.15, 2.9, 1.0, 0.25, 'thep', n=8, axis='y')
    m.cyl(3.0, 0, 2.9, 1.1, 1.6, PIPE(), n=10, axis='x')
    m.cyl(4.2, 0, 2.9, 1.5, 0.5, 'thep', n=10, axis='x')
    m.cyl(1.9, 0, 4.6, 1.1, 2.4, PIPE(), n=10, phase=0)
    m.cyl(1.9, 0, 6.6, 1.5, 0.5, 'thep', n=10, phase=0)
    m.box(-0.6, 0.6, 1.2, 2.0, 1.0, 3.6, C('thep', 'lam_xam', 0.3))
    m.box(-0.3, 0.3, 2.0, 2.08, 2.6, 3.2, 'do_dao_cu', j=0.02)


@model('cover_obstacles', note='bon nam ngang tren hai goi')
def tank_h(m):
    R = 3.2; zc = 4.6
    for x in (-3.8, 3.8):
        m.box(x - 0.7, x + 0.7, -2.6, 2.6, 0, 2.6, 'be_tong')
    m.cyl(-6.0, 0, zc, R, 12.0, 'trang_nga', n=10, axis='x', phase=0)
    m.cyl(6.0, 0, zc, R, 0.7, 'trang_nga', n=10, axis='x', phase=0, r2=R * 0.72, dv=-0.05)
    m.cyl(-6.7, 0, zc, R * 0.72, 0.7, 'trang_nga', n=10, axis='x', phase=0, r2=R, dv=-0.05)
    for x in (-3.8, 0.0, 3.8):
        m.cyl(x - 0.25, 0, zc, R + 0.1, 0.5, 'do_gach', n=10, axis='x', phase=0, j=0.03)
    m.cyl(1.6, 0, zc + R - 0.2, 0.8, 0.8, 'thep', n=8)
    for s in (-0.45, 0.45):
        m.box(-2.0 + s - 0.08, -2.0 + s + 0.08, 3.25, 3.41, 0, 7.2, 'thep', j=0.02)
    for z in (1.0, 2.2, 3.4, 4.6, 5.8, 7.0):
        m.box(-2.45, -1.55, 3.26, 3.4, z, z + 0.16, 'thep', j=0.02)


@model('cover_obstacles', note='may nghien da')
def crusher(m):
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.boxc(sx * 3.8, sy * 2.8, 0, 0.9, 0.9, 5.0, 'muc_tim')
    m.box(-4.4, 4.4, -3.4, 3.4, 4.6, 5.4, STEEL())
    m.box(-3.6, 3.6, -3.0, 3.0, 5.4, 9.6, 'nghe')
    m.taper(0, 0, 9.6, 6.4, 5.2, 3.0, 9.0, 7.4, 'nghe', dv=-0.05)
    m.box(-4.4, 4.4, -3.6, 3.6, 12.6, 13.0, STEEL())
    m.box(-3.9, 3.9, -3.1, 3.1, 12.98, 13.02, 'muc_tim', j=0.0, dark=True)
    m.cyl(0.5, -3.0 - 0.7, 7.4, 2.3, 0.7, 'do_gach', n=10, axis='y')
    m.cyl(0.5, -3.95, 7.4, 0.6, 0.25, 'thep', n=6, axis='y')
    m.taper(0, 0, 2.2, 3.0, 2.6, 2.4, 5.4, 4.6, STEEL(), dv=0.05)
    m.box(-1.4, 1.4, -1.2, 1.2, 0.9, 2.2, STEEL())
    m.cyl(0, 0, 0, 2.6, 0.9, C('da_dam', 'dat_nen', 0.35), n=8, r2=0.8)


@model('cover_obstacles', note='bang tai nghieng tren tru, dai 24 cao 10')
def conveyor_tall(m):
    L = 26.0; ang = math.degrees(math.atan2(9.0, 24.0))
    with m.push(at=(-12, 0, 1.6), rot=(0, -ang, 0)):
        m.box(0, L, -1.5, 1.5, -0.25, 0.1, 'muc_tim')
        for s in (-1, 1):
            a, b = sorted((s * 1.5, s * 1.85))
            m.box(-0.2, L + 0.2, a, b, -0.6, 0.45, 'nghe')
        m.cyl(L, -1.45, -0.1, 0.6, 2.9, 'thep', n=8, axis='y')
        m.cyl(0, -1.45, -0.1, 0.6, 2.9, 'thep', n=8, axis='y')
    for x, h in ((-9.0, 2.2), (-1.0, 5.2), (7.0, 8.2)):
        for s in (-1, 1):
            m.box(x - 0.3, x + 0.3, s * 1.9 - 0.3, s * 1.9 + 0.3, 0, h, STEEL())
        m.box(x - 0.2, x + 0.2, -1.9, 1.9, h * 0.45, h * 0.45 + 0.4, STEEL(), dv=0.06)
    m.box(-13.5, -10.5, -2.2, 2.2, 0, 0.9, 'be_tong')
    m.taper(-11.5, 0, 2.1, 2.4, 2.4, 2.5, 4.4, 4.0, 'nghe', dv=-0.05)


# ---------------------------------------------------------------- Cover: cho
@model('cover_obstacles', note='ban quay cho phu vai, co thung hang')
def stall_table(m):
    for x in (-2.8, 2.8):
        for s in (-1, 1):
            w = 0.15 if s > 0 else 0.12
            m.box(x - w, x + w, -0.15, 0.15, 0, 3.0, 'go_dam', rot=(s * 20, 0, 0), about=(x, 0, 1.5))
    m.box(-3.6, 3.6, -1.6, 1.6, 2.8, 3.1, 'go_nhat')
    m.box(-3.74, 3.74, -1.72, -1.6, 1.3, 3.14, 'kem')
    m.box(-3.7, 3.7, -1.7, 1.7, 3.1, 3.16, 'kem', dv=0.03)
    for x, c in ((-2.4, 'do_dao_cu'), (-0.2, 'nghe'), (2.1, 'co_sang')):
        a = m.rng.uniform(-8, 8)
        m.boxc(x, 0.1, 3.16, 1.9, 1.5, 0.75, 'go_cam', rot=a)
        m.boxc(x, 0.1, 3.91, 1.6, 1.2, 0.3, c, rot=a)


@model('cover_obstacles', note='xe keo tay hai banh')
def cart(m):
    for s in (-1, 1):
        m.cyl(0, s * 2.2 - 0.2, 1.75, 1.85, 0.4, 'go_dam', n=10, axis='y')
        m.cyl(0, s * 2.42 - (0 if s > 0 else 0.04) - 0.02, 1.75, 0.5, 0.08, 'thep', n=6, axis='y')
    m.box(-0.2, 0.2, -2.0, 2.0, 1.55, 1.95, 'go_dam', dv=-0.06)
    m.box(-2.8, 2.8, -1.8, 1.8, 2.0, 2.35, 'go_nhat')
    for s in (-1, 1):
        a, b = sorted((s * 1.65, s * 1.85))
        m.box(-2.8, 2.8, a, b, 2.35, 3.3, 'go_cam')
        m.box(2.6, 5.6, s * 1.3 - 0.12, s * 1.3 + 0.12, 2.0, 2.24, 'go_dam', rot=(0, 6, 0), about=(2.6, s * 1.3, 2.1))
    m.box(-2.95, -2.75, -1.85, 1.85, 2.35, 3.3, 'go_cam', dv=-0.05)
    m.box(-2.4, -2.1, -0.15, 0.15, 0, 2.0, 'go_dam')
    m.boxc(-1.0, 0.2, 2.35, 1.8, 1.6, 1.2, 'kem', rot=10)
    m.boxc(1.2, -0.2, 2.35, 1.5, 1.7, 0.9, C('kem', 'dat_nen', 0.5), rot=-12)


# ================================================================ helper: thanh xien giua hai diem
def beam(m, p0, p1, t, col, t2=None, **k):
    """Thanh tiet dien vuong canh t (dau kia t2) noi p0 voi p1."""
    t2 = t if t2 is None else t2
    d = [p1[i] - p0[i] for i in range(3)]; L = math.sqrt(sum(x * x for x in d)); d = [x / L for x in d]
    up = (0, 0, 1) if abs(d[2]) < 0.95 else (1, 0, 0)
    u = [up[1] * d[2] - up[2] * d[1], up[2] * d[0] - up[0] * d[2], up[0] * d[1] - up[1] * d[0]]
    n = math.sqrt(sum(x * x for x in u)); u = [x / n for x in u]
    v = [d[1] * u[2] - d[2] * u[1], d[2] * u[0] - d[0] * u[2], d[0] * u[1] - d[1] * u[0]]
    vs = []
    for p, tt in ((p0, t), (p1, t2)):
        for sy in (-1, 1):
            for sx in (-1, 1):
                vs.append(tuple(p[i] + (sx * u[i] + sy * v[i]) * tt / 2 for i in range(3)))
    fs = [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)]
    return m.part(vs, fs, col, **k)


def blade(m, x, y, ang, lean, L, w, col):
    """La nhon: tu dien dung tu goc (x, y), nga ra ngoai theo huong ang."""
    ca, sa = math.cos(ang), math.sin(ang)
    tip = (x + ca * lean, y + sa * lean, L)
    z = -m.rng.uniform(0.03, 0.14)
    b = [(x - sa * w, y + ca * w, z), (x + sa * w, y - ca * w, z), (x - ca * w * 0.6, y - sa * w * 0.6, z)]
    vs = b + [tip]
    # mat quay ra ngoai (Roblox khong ve mat sau)
    m.part(vs, [(0, 1, 2), (1, 0, 3), (2, 1, 3), (0, 2, 3)], col, j=0.09)


# ---------------------------------------------------------------- Foliage
def bamboo(m, n, hmin, hmax, spread):
    r = m.rng
    for i in range(n):
        a = 2 * math.pi * i / n + r.uniform(-0.3, 0.3); d = r.uniform(0.3, spread)
        x, y = math.cos(a) * d, math.sin(a) * d
        h = r.uniform(hmin, hmax); lean = r.uniform(0.6, 2.0)
        top = (x + math.cos(a) * lean, y + math.sin(a) * lean, h)
        col = C('cay_oliu', 'cay_vang', r.uniform(0.15, 0.45))
        beam(m, (x, y, -0.1), top, 0.5, col, t2=0.26)
        for f in (0.3, 0.6):
            p = tuple((x, y, 0)[k] + (top[k] - (x, y, 0)[k]) * f for k in range(3))
            m.boxc(p[0], p[1], p[2], 0.62 - f * 0.2, 0.62 - f * 0.2, 0.16, C('cay_oliu', 'muc_tim', 0.3), rot=math.degrees(a), j=0.03)
        for kk in range(2):
            f = 0.78 + kk * 0.2
            p = tuple((x, y, 0)[k] + (top[k] - (x, y, 0)[k]) * f for k in range(3))
            m.blob(p[0] + r.uniform(-0.5, 0.5), p[1] + r.uniform(-0.5, 0.5), p[2], r.uniform(1.3, 1.9), 'cay_oliu' if kk else 'co_sang', squash=(1.25, 1.25, 0.6), j=0.07)


@model('foliage_nature', note='bui tre cao, chan tam nhin')
def bamboo_a(m):
    bamboo(m, 5, 15, 21, 1.4)


@model('foliage_nature', note='bui tre thap')
def bamboo_b(m):
    bamboo(m, 3, 10, 14, 0.9)


@model('foliage_nature', note='cay la do, cung dang tree_green')
def tree_red(m):
    r = m.rng
    m.cyl(0, 0, -0.2, 1.05, 11.4, 'go_dam', n=7, r2=0.7)  # than cam sau vao tan
    m.cyl(0, 0, -0.1, 1.65, 1.0, C('go_dam', 'muc_tim', 0.2), n=7, r2=1.0)
    red = lambda t: C('do_dao_cu', 'cay_vang', t)
    m.blob(0, 0, 12.0, 5.3, red(0.25), squash=(1, 1, 0.84), rough=0.1)
    for a, d, z, rr, t in ((0.9, 3.6, 9.4, 3.4, 0.4), (2.9, 3.9, 9.8, 3.6, 0.15), (4.9, 3.5, 9.5, 3.3, 0.35), (0.3, 1.2, 14.8, 3.2, 0.5)):
        m.blob(math.cos(a) * d, math.sin(a) * d, z, rr, red(t), squash=(1, 1, 0.72), rough=0.12)


@model('foliage_nature', note='duong xi, tham thap trong rung')
def fern(m):
    r = m.rng
    for i in range(9):
        a = 2 * math.pi * i / 9 + r.uniform(-0.2, 0.2)
        blade(m, math.cos(a) * 0.25, math.sin(a) * 0.25, a, r.uniform(1.6, 2.4), r.uniform(1.2, 2.2), 0.5, 'co_dam' if i % 2 else 'thong_sang')


@model('foliage_nature', note='la sung tren mat nuoc')
def lily(m):
    r = m.rng
    for i, (x, y, rr) in enumerate(((0, 0, 1.5), (2.6, 0.9, 1.1), (-1.9, 2.3, 1.2), (0.9, -2.5, 0.9), (-2.5, -1.0, 0.8))):
        m.cyl(x, y, 0, rr, 0.1 + i * 0.015, 'co_sang' if rr > 1.0 else 'thong_sang', n=7, phase=r.uniform(0, 50), j=0.08)
    m.blob(0.2, 0.1, 0.42, 0.5, 'trang_nga', squash=(1, 1, 0.7), flat=-0.6)
    m.blob(-1.8, 2.4, 0.36, 0.4, 'vang_nhat', squash=(1, 1, 0.7), flat=-0.6)


@model('foliage_nature', note='da phang, buoc qua duoc')
def rock_flat(m):
    m.blob(0, 0, 0.5, 3.6, 'da_dam', squash=(1.25, 1.0, 0.32), flat=-0.15, rough=0.12)
    m.blob(2.3, 1.7, 1.0, 2.3, 'da_sang', squash=(1.2, 1.0, 0.3), flat=-0.43, rough=0.12)
    m.blob(-3.0, -1.8, 0.3, 1.2, 'da_sang', squash=(1, 1, 0.5), flat=-0.25)


@model('foliage_nature', note='mot luong cay trong dai 12')
def crop(m):
    r = m.rng
    m.prism([(-0.9, 0), (0.9, 0), (0.45, 0.45), (-0.45, 0.45)], -6.0, 6.0, C('dat_nen', 'go_dam', 0.35), plane='yz')
    for i in range(8):
        x = -5.25 + i * 1.5 + r.uniform(-0.15, 0.15)
        for k in range(4):
            a = k * math.pi / 2 + r.uniform(-0.4, 0.4)
            blade(m, x, 0, a, r.uniform(0.5, 0.9), r.uniform(1.3, 1.9), 0.3, 'co_sang' if (i + k) % 2 else 'cay_oliu')
        if i % 3 == 1:
            m.blob(x, 0, 1.2, 0.42, 'nghe', squash=(1, 1, 1.2))


# ---------------------------------------------------------------- Hero landmarks
def lattice(m, w0, w1, z0, z1, col, t=0.6, brace=True):
    """Mot dot thap gian: 4 chan xien, vanh ngang tren, giang cheo."""
    cs = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
    for sx, sy in cs:
        beam(m, (sx * w0, sy * w0, z0), (sx * w1, sy * w1, z1), t, col)
    for i in range(4):
        a, b = cs[i], cs[(i + 1) % 4]
        beam(m, (a[0] * w1, a[1] * w1, z1 - t * 0.3), (b[0] * w1, b[1] * w1, z1 - t * 0.3), t * (0.7 if i % 2 else 0.6), col, dv=0.05)
        if brace:
            beam(m, (a[0] * w0, a[1] * w0, z0 + t), (b[0] * w1, b[1] * w1, z1 - t), t * 0.5, col, dv=-0.06)


@model('hero_landmarks', ao=0.6, note='cot dai radio 70, moc nhin tu xa')
def radio_mast(m):
    m.box(-6.5, 6.5, -6.5, 6.5, 0, 1.2, 'be_tong')
    ws = [5.0, 3.9, 3.0, 2.2, 1.5, 0.95]; zs = [1.2, 13, 25, 37, 48, 58]
    for i in range(5):
        lattice(m, ws[i], ws[i + 1], zs[i], zs[i + 1], 'do_dao_cu' if i % 2 == 0 else 'trang_nga', t=0.75 - i * 0.07)
    m.box(-1.5, 1.5, -1.5, 1.5, 58, 58.6, STEEL())
    m.cyl(0, 0, 58.6, 0.35, 11.0, 'trang_nga', n=6, r2=0.15)
    m.cyl(0, 0, 69.4, 0.45, 0.6, 'do_dao_cu', n=6, j=0.02)
    for z, a in ((44, 30), (52, 200)):
        with m.push(at=(0, 0, z), rot=(0, 0, a)):
            m.cyl(1.6, 0, 0, 1.5, 0.5, 'trang_nga', n=8, axis='x', r2=1.9)
            m.box(0.6, 1.6, -0.2, 0.2, -0.2, 0.2, STEEL())
    m.box(-0.4, 0.4, -5.3, -5.0, 1.2, 13, STEEL(), dv=0.05)
    for z in range(2, 13, 1):
        m.box(-0.7, 0.7, -5.42, -5.3, z, z + 0.16, 'thep', j=0.02)


@model('hero_landmarks', note='chao thu song lon tren be')
def dish(m):
    m.cyl(0, 0, 0, 5.2, 1.6, 'be_tong', n=8)
    m.cyl(0, 0, 1.6, 2.2, 7.4, 'trang_nga', n=8, r2=1.5)
    m.box(-2.6, 2.6, -1.6, 1.6, 9.0, 11.4, STEEL())
    with m.push(at=(0, -0.6, 12.2), rot=(52, 0, 0)):
        m.cyl(0, 0, 0, 2.0, 1.0, STEEL(), n=10, r2=5.0)
        m.cyl(0, 0, 1.0, 5.0, 1.6, 'trang_nga', n=10, r2=9.5)
        m.cyl(0, 0, 2.6, 9.5, 0.9, 'trang_nga', n=10, r2=11.0, dv=-0.05)
        m.cyl(0, 0, 3.42, 10.6, 0.1, C('trang_nga', 'thep', 0.5), n=10, r2=10.6, j=0.0, dark=True)
        for a in (30, 150, 270):
            ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
            beam(m, (ca * 7.5, sa * 7.5, 2.4), (0, 0, 9.5), 0.3, STEEL())
        m.cyl(0, 0, 9.0, 0.9, 1.4, 'do_dao_cu', n=6)


@model('hero_landmarks', ao=0.7, note='coi xay gio nong trai, bon canh')
def windmill(m):
    m.cyl(0, 0, 0, 7.4, 2.0, 'da_dam', n=8)
    m.cyl(0, 0, 2.0, 6.6, 24.0, 'kem', n=8, r2=4.2)
    m.cyl(0, 0, 26.0, 4.7, 1.0, 'go_dam', n=8)
    m.cyl(0, 0, 27.0, 4.6, 5.0, 'do_gach', n=8, r2=1.2)
    m.box(-1.5, 1.5, -6.75, -6.4, 2.0, 8.5, 'go_dam', rot=(-6.2, 0, 0), about=(0, -6.6, 2.0))
    for z in (13.5, 20.0):
        m.box(-1.0, 1.0, -6.2 + (z - 2) * 0.1, -4.9 + (z - 2) * 0.1, z, z + 2.4, 'lam_xam', j=0.03)
    m.cyl(0, -7.4, 25.0, 0.7, 3.6, 'go_dam', n=6, axis='y')
    with m.push(at=(0, -7.2, 25.0), rot=(0, 22, 0)):
        for k in range(4):
            with m.push(rot=(0, k * 90, 0)):
                m.box(-0.3, 0.3, -0.3, 0.3, 0.7, 19.0, 'go_dam')
                m.box(0.3, 4.2, -0.12, 0.12, 4.0, 18.6, 'trang_nga', dv=-0.03 * k)
                for z in (7.0, 11.0, 15.0):
                    m.box(0.25, 4.3, -0.2, 0.2, z, z + 0.3, 'go_nhat', j=0.03)
    m.cyl(0, -7.9, 25.0, 1.2, 0.5, 'go_nhat', n=8, axis='y')


@model('hero_landmarks', ao=0.7, note='banh xe nuoc ben nha xay, duong kinh 20')
def water_wheel(m):
    R = 10.0; zc = 9.0
    for s in (-1, 1):
        y = s * 3.4
        a, b = sorted((y - 0.5, y + 0.5))
        m.prism([(-5.5, 0), (5.5, 0), (1.2, zc + 1.2), (-1.2, zc + 1.2)], a, b, 'da_dam', plane='xz')
    m.cyl(0, -4.4, zc, 0.8, 8.8, 'go_dam', n=8, axis='y')
    for s in (-1, 1):
        y = s * 2.0
        for k in range(8):
            a = math.radians(k * 45 + 10); ca, sa = math.cos(a), math.sin(a)
            beam(m, (ca * 0.75, y, zc + sa * 0.75), (ca * (R - 0.2), y, zc + sa * (R - 0.2)), 0.5 - 0.02 * k, 'go_dam', j=0.06)
        m.tube(0, y - 0.35, zc, R + 0.3, R - 0.5, 0.7, 'go_cam', n=16, axis='y', dark=C('go_cam', 'muc_tim', 0.35))
    for k in range(16):
        a = math.radians(k * 22.5 + 10 + 11.25)
        with m.push(at=(math.cos(a) * (R - 0.6), 0, zc + math.sin(a) * (R - 0.6)), rot=(0, -math.degrees(a), 0)):
            m.box(-1.0, 1.0, -1.9, 1.9, -0.12, 0.12, 'go_nhat', j=0.08)
    m.box(-14.0, -3.0, -1.6, 1.6, 19.6, 20.0, 'go_dam')
    for s in (-1, 1):
        a, b = sorted((s * 1.6, s * 1.9))
        m.box(-14.0, -3.0, a, b, 19.6, 20.8, 'go_cam')
    for x in (-13.0, -10.9):
        for s in (-1, 1):
            m.box(x - 0.3, x + 0.3, s * 2.12 - 0.3, s * 2.12 + 0.3, 0, 20.4, 'go_dam', dv=-0.05)


@model('hero_landmarks', ao=0.6, note='cau truc cong, khoang thong 30 x 22, ga va xuong cua')
def crane_gantry(m):
    yel = 'nghe'
    for sx in (-1, 1):
        x = sx * 17.0
        m.box(x - 1.4, x + 1.4, -7.5, 7.5, 0, 1.6, STEEL())
        for sy in (-1, 1):
            beam(m, (x, sy * 6.5, 1.6), (x, sy * 1.6, 24.0), 1.4, yel)
        m.box(x - 0.6, x + 0.6, -4.3, 4.3, 12.0, 13.0, yel, dv=-0.05)
    m.box(-20.0, 20.0, -2.2, 2.2, 24.0, 27.0, yel)
    for x in range(-18, 19, 4):
        m.box(x - 0.2, x + 0.2, -2.32, 2.32, 24.3, 26.7, C('nghe', 'muc_tim', 0.25), j=0.03)
    m.box(-4.5, -0.5, -3.0, 3.0, 27.0, 30.0, STEEL())
    m.box(-4.2, -0.8, -3.1, -3.0, 27.8, 29.4, 'kinh', j=0.02)
    m.box(-2.8, -2.2, -0.3, 0.3, 14.0, 24.0, 'muc_tim')
    m.box(-3.8, -1.2, -1.0, 1.0, 12.4, 14.0, STEEL())
    m.box(-2.9, -2.1, -0.4, 0.4, 10.6, 12.4, 'do_dao_cu', j=0.02)
    m.box(-21.0, -20.0, -2.6, 2.6, 23.6, 27.4, 'do_dao_cu', j=0.03)
    m.box(20.0, 21.0, -2.6, 2.6, 23.6, 27.4, 'do_dao_cu', j=0.03)


@model('hero_landmarks', ao=0.6, note='bien quang cao lon ven duong, hinh ve khong chu')
def billboard(m):
    for x in (-8.0, 8.0):
        m.box(x - 1.3, x + 1.3, -1.3, 1.3, 0, 1.0, 'be_tong')
        m.box(x - 0.6, x + 0.6, -0.6, 0.6, 1.0, 16.0, STEEL())
        beam(m, (x, 4.5, 1.0), (x, 0.6, 14.0), 0.5, STEEL(), dv=0.06)
    m.box(-14.0, 14.0, -1.0, -0.6, 14.0, 28.0, 'trang_nga')
    m.box(-14.4, 14.4, -1.1, 0.0, 13.4, 14.0, STEEL())
    m.box(-14.4, 14.4, -1.1, 0.0, 28.0, 28.6, STEEL())
    m.box(-13.2, 13.2, -1.08, -1.0, 14.8, 20.0, 'co_sang', j=0.03)
    m.box(-13.2, 13.2, -1.08, -1.0, 20.0, 27.2, 'kinh', j=0.03)
    m.cyl(7.0, -1.16, 23.4, 2.4, 0.08, 'nghe', n=10, axis='y', j=0.02)
    m.prism([(-12.0, 20.0), (-2.0, 20.0), (-7.0, 25.5)], -1.16, -1.08, 'thong_dam', plane='xz', j=0.03)
    m.prism([(-6.0, 20.0), (3.0, 20.0), (-1.5, 24.0)], -1.2, -1.16, 'thong_sang', plane='xz', j=0.03)
    m.box(-13.4, -4.0, 0.0, 0.5, 12.6, 13.4, STEEL(), dv=0.05)
