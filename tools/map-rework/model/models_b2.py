"""Dot 2 cua thu vien model moi truong: kieu nha moi (go, tre), ben go, quay cho, dap, duong ray."""
import math
from kitlib import PAL, mix
from models_b1 import C, gable_roof

REG = []


def model(group, **kw):
    def deco(fn):
        REG.append((fn.__name__, group, fn, kw)); return fn
    return deco


def BAMBOO(k=1.0):
    c = mix(PAL['nghe'], PAL['cay_oliu'], 0.38)
    return tuple(min(1.0, x * k) for x in c)


def spans(x0, x1, holes):
    """Cac doan [a, b] cua [x0, x1] khong nam trong lo (hx0, hx1)."""
    out = [(x0, x1)]
    for h0, h1 in holes:
        nxt = []
        for a, b in out:
            if h1 <= a or h0 >= b: nxt.append((a, b)); continue
            if h0 > a: nxt.append((a, h0))
            if h1 < b: nxt.append((h1, b))
        out = nxt
    return [(a, b) for a, b in out if b - a > 0.05]


# ---------------------------------------------------------------- nha go: tam 8 x 12, van ngang
ROWS_GO = [0.8, 2.5, 4.2, 5.9, 7.6, 9.3, 11.0]


def wood_wall(m, hole=None):
    """hole = (x0, x1, z0, z1) lo cua; z0, z1 trung mep van."""
    m.box(-4, 4, -0.68, 0.68, 0, 0.8, 'go_dam')
    for i in range(6):
        z0, z1 = ROWS_GO[i], ROWS_GO[i + 1]
        holes = [(hole[0], hole[1])] if hole and hole[2] <= z0 + 0.01 and hole[3] >= z1 - 0.01 else []
        t = 0.5 if i % 2 == 0 else 0.44
        col = 'go_nhat' if i % 2 == 0 else C('go_nhat', 'go_cam', 0.55)
        for a, b in spans(-4, 4, holes):
            m.box(a, b, -t, t, z0, z1, col, j=0.06)
    m.box(-4, 4, -0.68, 0.68, 11.0, 12.0, 'go_dam')
    for s in (-1, 1):
        a, b = sorted((s * 3.55, s * 3.98))
        m.box(a, b, -0.6, 0.6, 0.82, 10.98, 'go_dam', dv=0.04)


@model('modular_kit', ao=0.3, note='tuong nha go 8 x 12, van ngang')
def wall_go_solid(m):
    wood_wall(m)


@model('modular_kit', ao=0.3, note='tuong nha go co cua 5,3 x 9,07')
def wall_go_door(m):
    m.box(-4, -3.3, -0.68, 0.68, 0, 0.8, 'go_dam'); m.box(3.3, 4, -0.68, 0.68, 0, 0.8, 'go_dam')
    for i in range(6):
        z0, z1 = ROWS_GO[i], ROWS_GO[i + 1]
        holes = [(-2.75, 2.75)] if i < 5 else []
        t = 0.5 if i % 2 == 0 else 0.44
        col = 'go_nhat' if i % 2 == 0 else C('go_nhat', 'go_cam', 0.55)
        for a, b in spans(-4, 4, holes):
            m.box(a, b, -t, t, z0, z1, col, j=0.06)
    m.box(-4, 4, -0.68, 0.68, 11.0, 12.0, 'go_dam')
    for s in (-1, 1):
        a, b = sorted((s * 3.55, s * 3.98))
        m.box(a, b, -0.6, 0.6, 0.82, 10.98, 'go_dam', dv=0.04)
        a, b = sorted((s * 2.65, s * 3.25))
        m.box(a, b, -0.75, 0.75, 0, 9.28, C('go_dam', 'muc_tim', 0.15))
    m.box(-3.5, 3.5, -0.8, 0.8, 9.07, 9.82, C('go_dam', 'muc_tim', 0.15), dv=0.05)


@model('modular_kit', ao=0.3, note='tuong nha go co cua so')
def wall_go_window(m):
    wood_wall(m, hole=(-2.2, 2.2, 4.2, 9.3))
    f = C('go_dam', 'muc_tim', 0.15)
    m.box(-2.8, 2.8, -0.95, 0.95, 3.9, 4.4, f)
    m.box(-2.7, 2.7, -0.73, 0.73, 8.95, 9.5, f, dv=0.05)
    for s in (-1, 1):
        a, b = sorted((s * 2.0, s * 2.5))
        m.box(a, b, -0.68, 0.68, 4.4, 8.95, f)
    m.box(-0.18, 0.18, -0.3, 0.3, 4.4, 8.95, f, dv=0.06)
    m.box(-2.0, 2.0, -0.28, 0.28, 6.5, 6.86, f, dv=0.06)


@model('modular_kit', note='cot go goc nha, chan da')
def post_go(m):
    m.box(-0.85, 0.85, -0.85, 0.85, 0, 11.98, 'go_dam')
    m.box(-1.0, 1.0, -1.0, 1.0, 0, 1.0, 'da_dam')
    m.box(-0.95, 0.95, -0.95, 0.95, 11.0, 12.0, 'go_dam', dv=-0.08)


# ---------------------------------------------------------------- nha tre: tam 8 x 12, than tre dung
def bamboo_wall(m, hole=None, n=12):
    """hole = (x0, x1, z0, z1). Than tre dung, hai nep ngang, da tren va da duoi."""
    for a, b in spans(-4, 4, [(hole[0], hole[1])] if hole and hole[2] <= 0.01 else []):
        m.box(a, b, -0.62, 0.62, 0, 0.7, 'go_dam')
    m.box(-4, 4, -0.62, 0.62, 11.2, 12.0, 'go_dam')
    w = 8.0 / n
    for i in range(n):
        a = -4 + i * w; b = a + w
        t = 0.36 if i % 2 == 0 else 0.30
        col = BAMBOO(1.0 if i % 3 else 0.9)
        segs = [(0.7, 11.2)]
        if hole and b > hole[0] + 0.01 and a < hole[1] - 0.01:
            segs = [(z0, z1) for z0, z1 in ((0.7, hole[2]), (hole[3], 11.2)) if z1 - z0 > 0.05]
        for z0, z1 in segs:
            m.box(a + 0.03, b - 0.03, -t, t, z0, z1, col, j=0.06)
    for z in (2.6, 9.6):
        holes = [(hole[0], hole[1])] if hole and hole[2] < z < hole[3] else []
        for a, b in spans(-4, 4, holes):
            m.box(a, b, -0.5, 0.5, z, z + 0.45, 'go_dam', dv=0.05)


@model('modular_kit', ao=0.4, note='tuong nha tre 8 x 12')
def wall_tre_solid(m):
    bamboo_wall(m)


@model('modular_kit', ao=0.4, note='tuong nha tre co cua 5,3 x 9,07')
def wall_tre_door(m):
    bamboo_wall(m, hole=(-2.67, 2.67, 0.0, 9.3))
    f = 'go_dam'
    # da duoi bi cat o cua: ve lai hai doan
    for s in (-1, 1):
        a, b = sorted((s * 2.65, s * 3.25))
        m.box(a, b, -0.72, 0.72, 0, 9.3, f)
    m.box(-3.5, 3.5, -0.78, 0.78, 9.07, 9.82, f, dv=0.05)


@model('modular_kit', ao=0.4, note='tuong nha tre co cua so')
def wall_tre_window(m):
    bamboo_wall(m, hole=(-2.0, 2.0, 4.2, 8.8))
    f = 'go_dam'
    m.box(-2.6, 2.6, -0.85, 0.85, 3.85, 4.3, f)
    m.box(-2.5, 2.5, -0.7, 0.7, 8.7, 9.2, f, dv=0.05)
    for s in (-1, 1):
        a, b = sorted((s * 1.95, s * 2.4))
        m.box(a, b, -0.62, 0.62, 4.3, 8.7, f)
    for x in (-0.7, 0.7):
        m.box(x - 0.16, x + 0.16, -0.16, 0.16, 4.3, 8.7, BAMBOO(0.85))


@model('modular_kit', note='cot tre goc nha: bo ba than tre, chan da')
def post_tre(m):
    m.box(-1.0, 1.0, -1.0, 1.0, 0, 0.9, 'da_dam')
    for i, (x, y, k) in enumerate(((-0.38, -0.38, 1.0), (0.4, -0.3, 0.9), (0.0, 0.42, 0.95), (-0.42, 0.4, 0.88), (0.45, 0.45, 1.02))):
        m.cyl(x, y, 0.86 + 0.01 * i, 0.42, 11.14 - 0.05 * i, BAMBOO(k), n=6)
    for z in (2.2, 6.2, 10.4):
        m.box(-0.92, 0.92, -0.92, 0.92, z, z + 0.4, 'go_dam', dv=0.05)


@model('modular_kit', ground=False, ao=0.6, note='mai la cho nha 24 x 24, goc o mep tren tuong')
def roof_24_la(m):
    gable_roof(m, 24, 24, C('nghe', 'dat_nen', 0.55, 0.96), cap='go_cam')


@model('modular_kit', ground=False, ao=0.6, note='mai do gach cho nha 32 x 24')
def roof_32_san(m):
    gable_roof(m, 32, 24, 'do_gach')


@model('modular_kit', ground=False, ao=0.6, note='mai xanh co vit cho nha 32 x 24')
def roof_32_thong(m):
    gable_roof(m, 32, 24, C('co_vit', 'lam_xam', 0.35, 0.98))


@model('modular_kit', note='rao tre 8 stud')
def fence_tre(m):
    r = m.rng; n = 11; w = 9.4 / n
    for i in range(n):
        x = -4.7 + (i + 0.5) * w
        h = 4.3 + r.uniform(-0.25, 0.45)
        m.cyl(x, 0, -0.02, 0.3, h, BAMBOO(r.choice([0.9, 1.0, 1.05])), n=5, phase=r.uniform(0, 72))
    for z in (1.0, 3.0):
        m.box(-4.9, 4.9, 0.2, 0.52, z, z + 0.42, 'go_dam')


# ---------------------------------------------------------------- ben go
@model('modular_kit', ground=False, note='san ben go 24 x 12, mat san ngang mat dat, da o duoi')
def dock_deck(m):
    for i in range(12):
        x = -12 + i * 2.0
        m.box(x + 0.04, x + 1.96, -6, 6, -0.1, 0.4, 'go_nhat' if i % 2 else C('go_nhat', 'go_cam', 0.5), j=0.07)
    for y in (-5.0, 0, 5.0):
        m.box(-12, 12, y - 0.4, y + 0.4, -0.9, -0.1, 'go_dam')


@model('modular_kit', ground=False, note='coc ben: goc o mat san, than cam xuong nuoc 9 stud')
def dock_post(m):
    m.cyl(0, 0, -9.0, 0.75, 12.0, 'go_dam', n=7)
    m.cyl(0, 0, 3.0, 0.9, 0.35, C('go_dam', 'muc_tim', 0.25), n=7)
    m.cyl(0, 0, 1.9, 0.86, 0.5, 'kem', n=7, j=0.03)


@model('modular_kit', note='lan can ben go 12 stud')
def dock_rail(m):
    for x in (-5.6, 0, 5.6):
        m.box(x - 0.35, x + 0.35, -0.35, 0.35, -0.1, 4.1, 'go_dam')
    m.box(-6.0, 6.0, -0.22, 0.22, 3.4, 3.95, 'go_nhat')
    m.box(-6.0, 6.0, -0.2, 0.2, 1.8, 2.3, 'go_nhat', dv=-0.06)


# ---------------------------------------------------------------- cong trai, quay cho
@model('modular_kit', note='cong trai: hai tru, xa ngang, hai canh mo; long cong 10,8 stud')
def gate_farm(m):
    for s in (-1, 1):
        m.box(s * 6.0 - 0.6, s * 6.0 + 0.6, -0.6, 0.6, 0, 11.6, 'go_dam')
        m.box(s * 6.0 - 0.8, s * 6.0 + 0.8, -0.8, 0.8, 0, 1.0, 'da_dam')
        with m.push(at=(s * 5.4, 0.6, 0), rot=(0, 0, s * 72 + (0 if s > 0 else 180))):
            # canh cong dai 4,8, ban le o goc toa do
            for z in (1.0, 2.2, 3.4):
                m.box(0.1, 4.8, -0.12, 0.12, z, z + 0.5, 'go_nhat', j=0.07)
            m.box(0.0, 0.4, -0.18, 0.18, 0.5, 4.3, 'go_cam')
            m.box(4.5, 4.9, -0.18, 0.18, 0.5, 4.3, 'go_cam')
            m.box(0.3, 5.0, -0.26, -0.13, 0.9, 1.3, 'go_cam', rot=(0, -33, 0), about=(0.3, -0.2, 1.1), dv=-0.05)
    m.box(-7.2, 7.2, -0.5, 0.5, 10.4, 11.3, 'go_dam', dv=0.05)
    for x in (-1.6, 1.6):
        m.box(x - 0.08, x + 0.08, -0.08, 0.08, 9.3, 10.4, 'muc_tim', j=0.02)
    m.box(-2.6, 2.6, -0.16, 0.16, 7.9, 9.3, 'go_nhat')
    m.box(-2.2, 2.2, -0.2, 0.2, 8.3, 8.9, 'bien_chi_dan', j=0.03)


@model('modular_kit', note='quay cho 12 x 8, mai bat soc')
def stall_frame(m):
    for x in (-5.6, 5.6):
        m.box(x - 0.25, x + 0.25, -3.75, -3.25, 0, 7.92, 'go_dam')
        m.box(x - 0.25, x + 0.25, 3.25, 3.75, 0, 9.72, 'go_dam')
    m.box(-5.9, 5.9, -3.9, -2.5, 2.7, 3.1, 'go_nhat')
    m.box(-5.7, 5.7, -3.7, -3.4, 0.2, 2.7, 'go_cam')
    m.box(-5.7, 5.7, 3.3, 3.6, 0.2, 9.66, 'go_cam', dv=-0.05)
    m.box(-5.5, 5.5, 2.0, 3.3, 4.6, 4.9, 'go_nhat', dv=-0.04)
    ang = math.degrees(math.atan2(9.4 - 7.6, 7.0))
    with m.push(at=(0, -4.6, 7.55), rot=(ang, 0, 0)):
        for i in range(6):
            x = -6.3 + i * 2.1
            m.box(x, x + 2.1, 0, 9.4, 0, 0.22, 'do_dao_cu' if i % 2 == 0 else 'kem', j=0.03)
    for i in range(6):
        x = -6.3 + i * 2.1
        m.box(x, x + 2.1, -4.72, -4.56, 6.55, 7.68, 'do_dao_cu' if i % 2 == 0 else 'kem', j=0.03)
    for x, c in ((-4.0, 'nghe'), (-1.6, 'do_dao_cu'), (0.9, 'co_dam')):
        m.boxc(x, -3.2, 3.1, 1.7, 1.1, 0.7, 'go_cam', rot=m.rng.uniform(-6, 6))
        m.boxc(x, -3.2, 3.8, 1.4, 0.8, 0.28, c, rot=m.rng.uniform(-6, 6))


# ---------------------------------------------------------------- dap
def dam_crest(m, L=24.0):
    conc = C('be_tong', 'trang_nga', 0.2)
    m.box(-L / 2, L / 2, -5.0, 5.0, -0.7, 0.3, conc)
    for s in (-1, 1):
        a, b = sorted((s * 4.2, s * 5.0))
        m.box(-L / 2, L / 2, a, b, 0.3, 3.4, conc, dv=-0.04)
        a, b = sorted((s * 4.05, s * 5.15))
        m.box(-L / 2, L / 2, a, b, 3.4, 3.9, C('be_tong', 'muc_tim', 0.15))
    return conc


@model('hero_landmarks', ground=False, ao=0.8, note='doan dap 24 stud: goc o mat duong tren dap, than dap ha xuong 18 stud')
def dam_wall(m):
    conc = dam_crest(m)
    body = C('be_tong', 'da_dam', 0.35)
    m.prism([(-5.0, -0.7), (-5.0, -18.0), (9.0, -18.0), (5.0, -0.7)], -12, 12, body, plane='yz', j=0.03)
    for x in (-8.0, 0.0, 8.0):
        m.prism([(5.0, -1.5), (9.0, -18.0), (11.5, -18.0), (5.6, -1.5)], x - 0.9, x + 0.9, body, plane='yz', dv=0.06)
    for z in (-6.0, -12.0):
        m.box(-12, 12, -5.25, -5.0, z, z + 0.7, body, dv=-0.07)


@model('hero_landmarks', ground=False, ao=0.8, note='doan dap co hai cua xa va gian nang cua')
def dam_gate(m):
    conc = dam_crest(m)
    body = C('be_tong', 'da_dam', 0.35)
    for x0, x1 in ((-12, -9.0), (-1.5, 1.5), (9.0, 12)):
        m.prism([(-5.0, -0.7), (-5.0, -18.0), (9.0, -18.0), (5.0, -0.7)], x0, x1, body, plane='yz', j=0.03)
    for cx in (-5.25, 5.25):
        m.box(cx - 3.75, cx + 3.75, -4.6, -3.9, -18.0, -5.0, 'lam_xam')
        for z in (-15.0, -11.5, -8.0):
            m.box(cx - 3.75, cx + 3.75, -4.85, -4.6, z, z + 0.6, C('lam_xam', 'muc_tim', 0.3), j=0.03)
        m.box(cx - 3.75, cx + 3.75, -3.9, 8.0, -18.0, -17.2, C('muc_tim', None, 0, 0.75), j=0.0, dark=True)
        m.box(cx - 3.75, cx + 3.75, 4.0, 4.4, -17.2, -0.7, C('muc_tim', None, 0, 0.75), j=0.0, dark=True)
        # gian nang: hai tru va xa tren mat dap
        for s in (-1, 1):
            m.box(cx + s * 3.0 - 0.5, cx + s * 3.0 + 0.5, -5.0, -3.6, 3.9, 9.5, conc, dv=-0.03)
        m.box(cx - 3.9, cx + 3.9, -5.2, -3.4, 9.5, 10.6, C('be_tong', 'muc_tim', 0.15))
        m.box(cx - 0.3, cx + 0.3, -4.6, -4.0, 0.32, 9.5, 'thep')
        m.cyl(cx, -3.4, 7.2, 1.3, 0.3, 'nghe', n=8, axis='y')
        m.cyl(cx, -4.1, 7.2, 0.35, 1.15, 'thep', n=6, axis='y')


# ---------------------------------------------------------------- duong ray
@model('modular_kit', note='doan ray 24 stud, khoang cach hai ray 4,8')
def rail_track(m):
    for i in range(8):
        x = -10.5 + i * 3.0
        m.box(x - 0.5, x + 0.5, -3.7, 3.7, 0, 0.4, 'go_dam', j=0.08)
    for y in (-2.4, 2.4):
        m.box(-12, 12, y - 0.22, y + 0.22, 0.4, 0.95, C('thep', 'muc_tim', 0.45), j=0.02)


@model('modular_kit', note='chan cuoi duong ray')
def rail_buffer(m):
    red = 'do_dao_cu'
    for y in (-2.4, 2.4):
        m.box(-0.3, 0.3, y - 0.3, y + 0.3, 0, 4.2, C('thep', 'muc_tim', 0.45))
        m.box(-3.6, 1.7, y - 0.25, y + 0.25, 0.0, 0.5, C('thep', 'muc_tim', 0.45), rot=(0, -48, 0), about=(-3.4, y, 0.2), dv=0.05)
        m.cyl(0.3, y, 3.3, 0.75, 0.35, 'muc_tim', n=8, axis='x')
    m.box(-0.45, 0.35, -3.6, 3.6, 2.6, 4.0, red)
    for y in (-1.2, 0, 1.2):
        m.box(0.35, 0.42, y - 0.3, y + 0.3, 2.6, 4.0, 'trang_nga', j=0.02)
    for i in range(2):
        m.box(-3.0 + i * 3.0 - 0.5, -3.0 + i * 3.0 + 0.5, -3.7, 3.7, 0, 0.4, 'go_dam', j=0.08)
