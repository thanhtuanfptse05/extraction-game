"""Dot 4 cua thu vien model moi truong: cac manh dia hinh dat tay (vach, luong ruong, nen ray).
Mat dat, bo thoai va mat nuoc cua ca map do tools/ground.py sinh ra, khong nam o day."""
import math
from models_b1 import C
from models_b3 import blade

REG = []


def model(group, **kw):
    def deco(fn):
        REG.append((fn.__name__, group, fn, kw)); return fn
    return deco


def rock_col(m, x, y, r, h, col, top='co_dam', n=6, lean=(0, 0)):
    """Tru da n canh thu nho len dinh, co chop co."""
    ph = m.rng.uniform(0, 60)
    with m.push(at=(x, y, 0), rot=(lean[0], lean[1], 0)):
        m.cyl(0, 0, -0.3, r, h + 0.3, col, n=n, r2=r * m.rng.uniform(0.72, 0.86), phase=ph)
        if top:
            m.cyl(0, 0, h, r * 0.84, m.rng.uniform(0.9, 1.5), top, n=n - 1, r2=r * 0.6, phase=ph + 20, j=0.06)


@model('terrain_ground', ao=0.8, note='vach da thap, dai 24 cao 12, chan tam nhin va chan duong trong POI')
def cliff_low(m):
    r = m.rng
    for x, y, rr, h, c in ((-8.6, 0.6, 5.0, 11.0, 'da_sang'), (-2.6, -0.4, 5.6, 12.6, 'da_dam'), (3.6, 0.8, 5.2, 10.4, 'da_sang'), (9.0, -0.2, 4.6, 11.6, 'da_dam')):
        rock_col(m, x, y, rr, h + r.uniform(-0.4, 0.4), C(c, 'da_dam', 0.3), lean=(r.uniform(-3, 3), r.uniform(-3, 3)))
    for x, y, sx, sy, h, a in ((-10.5, -3.6, 4.4, 3.6, 4.6, 12), (-4.6, -4.4, 5.0, 3.4, 3.6, -8), (1.4, -4.0, 4.6, 3.8, 5.2, 6), (7.4, -4.2, 5.2, 3.6, 4.0, -14)):
        m.boxc(x, y, -0.2, sx, sy, h, C('da_dam', 'muc_tim', 0.12), rot=a, j=0.07)


@model('terrain_ground', ao=0.8, note='vach mo da ba bac, dai 24, moi bac cao 8 lui 6')
def cliff_quarry(m):
    r = m.rng
    for i in range(3):
        y0 = i * 6.0; z1 = (i + 1) * 8.0
        m.box(-12, 12, y0, y0 + 6.0 + (0.0 if i < 2 else 2.0), -0.3, z1, 'da_sang' if i % 2 == 0 else C('da_sang', 'da_dam', 0.45), dv=-0.03 * i)
        for x in (-9.0, -3.2, 2.4, 8.2):
            xx = x + r.uniform(-1.2, 1.2)
            m.box(xx - 0.3, xx + 0.3, y0 - 0.12, y0 + 0.05, i * 8.0 + 0.6, z1 - 0.6, 'da_dam', j=0.04)
        m.box(-12, 12, y0 - 0.2, y0 + 0.03, i * 8.0 + 3.6 + r.uniform(-0.5, 0.5), i * 8.0 + 4.0 + r.uniform(0, 0.4), C('da_dam', 'dat_nen', 0.3), j=0.03)
    m.box(-12.2, 12.2, 12.6, 20.2, 24.0, 25.2, 'co_dam')
    for x, y, s in ((-7.0, -2.4, 1.5), (5.5, -1.8, 1.1), (-1.0, 4.0, 1.0)):
        m.boxc(x, y, 0 if y < 0 else 8.0, 2.6 * s, 2.0 * s, 1.6 * s, 'da_sang', rot=r.uniform(-25, 25), j=0.08)


@model('terrain_ground', note='o ruong 24 x 24: 6 luong dat, cay moc theo hang')
def field_rows(m):
    r = m.rng
    m.box(-12, 12, -12, 12, -0.3, 0.06, C('dat_nen', 'go_dam', 0.25))
    for i in range(6):
        y = -10 + i * 4.0
        m.prism([(y - 1.3, 0.06), (y + 1.3, 0.06), (y + 0.6, 0.62), (y - 0.6, 0.62)], -11.6 + r.uniform(0, 0.5), 11.6 - r.uniform(0, 0.5), C('dat_nen', 'go_dam', 0.45), plane='yz', j=0.06)
        for k in range(6):
            x = -10.0 + k * 4.0 + r.uniform(-0.3, 0.3)
            for q in range(2):
                a = q * 3.1 + r.uniform(-0.4, 0.4)
                with m.push(at=(0, 0, 0.62)):
                    blade(m, x, y, a, r.uniform(0.4, 0.8), r.uniform(1.0, 1.7), 0.28, 'co_sang' if (i + k) % 3 else 'cay_oliu')


@model('terrain_ground', note='nen da dam duoi duong ray, dai 24; dat rail_track len tren o do cao 0,45')
def rail_bed(m):
    r = m.rng
    g = C('da_dam', 'dat_nen', 0.4)
    m.prism([(-5.4, -0.2), (5.4, -0.2), (4.2, 0.45), (-4.2, 0.45)], -12, 12, g, plane='yz')
    for k in range(9):
        x = -11 + k * 2.7 + r.uniform(-0.6, 0.6); s = r.choice([-1, 1])
        m.blob(x, s * r.uniform(4.3, 5.2), 0.1, r.uniform(0.3, 0.55), 'da_sang', squash=(1, 1, 0.7), flat=-0.3)
