"""Sinh mat dat ca map tu khung map (T1), kem bo thoai (T2) va mat nuoc (T3).

Dau vao (JSON cau hinh): luoi khung map 0,5 stud (reach, water), tim duong (polyline) va be rong tung tuyen.
Dau ra: ground.npz (moi o dat mot mesh: dinh, tam giac, mau theo mat), ground_dashes.json (vi tri vach ke duong).
Quy uoc: truc Roblox, x dong, z nam, y cao. Mat di duoc phang o y = 0. Mau lay theo TEN trong style.toml.

Dung: python3 ground.py <config.json> <out_dir>
"""
import sys, json, math, os
import numpy as np
from scipy import ndimage as nd

import duong_dan

try:
    import tomllib
except ImportError:  # pragma: no cover
    import tomli as tomllib


def load_palette(path):
    d = tomllib.load(open(path, 'rb'))
    pal = {k: tuple(int(v.lstrip('#')[i:i + 2], 16) / 255 for i in (0, 2, 4)) for k, v in d['palettes']['main'].items()}
    return pal, '%s@%s' % (d['pack']['name'], d['pack']['version'])


def mix(a, b, t):
    return tuple(a[i] * (1 - t) + b[i] * t for i in range(3))


def value_noise(shape, cell, rng):
    """Nhieu gia tri muot, chu ky `cell` o, trong [-1, 1]."""
    gy, gx = shape[0] // cell + 3, shape[1] // cell + 3
    g = rng.uniform(-1, 1, (gy, gx))
    yy, xx = np.mgrid[0:shape[0], 0:shape[1]]
    return nd.map_coordinates(g, [yy / cell + 1, xx / cell + 1], order=3, mode='nearest')


class Field:
    """Truong vo huong tren luoi 1 stud, lay mau song tuyen tinh tai (x, z) bat ky."""
    def __init__(self, a, x0, z0):
        self.a = a.astype(np.float32); self.x0 = x0; self.z0 = z0
        self.gz, self.gx = np.gradient(self.a)

    def at(self, x, z, a=None):
        a = self.a if a is None else a
        return nd.map_coordinates(a, [np.asarray(z) - self.z0, np.asarray(x) - self.x0], order=1, mode='nearest')

    def grad(self, x, z):
        return self.at(x, z, self.gx), self.at(x, z, self.gz)


def main(cfg_path, out_dir):
    cfg = json.load(open(cfg_path)); os.makedirs(out_dir, exist_ok=True)
    pal, pack = load_palette(cfg.get('style') or duong_dan.style())
    rng = np.random.default_rng(cfg.get('seed', 8))
    g = np.load(os.path.join(os.path.dirname(os.path.abspath(cfg_path)), cfg['grid']))
    X0, Z0 = cfg['grid_origin']                     # toa do the gioi cua o (0, 0) trong luoi 0,5 stud
    if 'flat' in g:                                  # khung.npz cua bo-cuc: da o luoi 1 stud
        reach = g['flat'].astype(bool); water = g['water'].astype(bool) & ~reach
    else:                                            # khung goc cua map cu: luoi 0,5 stud, dua ve 1 stud
        reach = g['reach'][::2, ::2] | g['reach'][1::2, ::2] | g['reach'][::2, 1::2] | g['reach'][1::2, 1::2]
        water = g['water'][::2, ::2] & ~reach
    H, W = reach.shape
    base = reach | water                             # trong map: mat di, nuoc va cac vat nho nam giua (nha, cum da)
    holes, nh = nd.label(nd.binary_fill_holes(base) & ~base)
    small = np.bincount(holes.ravel()) < cfg.get('hole_max', 6000); small[0] = False
    inside = nd.binary_opening(base | small[holes], iterations=2)   # vung kin lon khong di duoc thi thanh doi chan
    lab, n = nd.label(inside); inside = lab == (np.argmax(np.bincount(lab.ravel())[1:]) + 1)
    water &= inside
    sd = lambda m: nd.distance_transform_edt(~m) - nd.distance_transform_edt(m)   # am o trong
    f_out = Field(sd(inside), X0, Z0)                # > 0: ngoai map
    f_wat = Field(sd(water), X0, Z0)                 # < 0: trong nuoc
    # duong: khoang cach toi tim duong tru nua be rong, lay nho nhat tren moi tuyen cung loai
    kinds = {}
    for r in cfg['roads']:
        m = np.zeros((H, W), bool); p = np.array(r['points'], float)
        for a, b in zip(p[:-1], p[1:]):
            nseg = int(max(2, np.hypot(*(b - a)) * 2))
            xs = np.linspace(a[0], b[0], nseg) - X0; zs = np.linspace(a[1], b[1], nseg) - Z0
            ok = (xs >= 0) & (xs < W - 1) & (zs >= 0) & (zs < H - 1); m[np.round(zs[ok]).astype(int), np.round(xs[ok]).astype(int)] = True
        d = nd.distance_transform_edt(~m) - r['width'] / 2
        k = r['surface']; kinds[k] = np.minimum(kinds[k], d) if k in kinds else d
    f_road = {k: Field(v, X0, Z0) for k, v in kinds.items()}
    hill = Field(value_noise((H, W), 46, rng) * 0.6 + value_noise((H, W), 17, rng) * 0.4, X0, Z0)
    patch = Field(value_noise((H, W), 70, rng), X0, Z0)

    S = cfg.get('cell', 4); T = cfg.get('tile', 96); N = T // S; SAND = cfg.get('sand_width', 5.0)
    margin = cfg.get('margin', 132)
    ys, xs = np.nonzero(inside)
    bx0 = math.floor((xs.min() + X0 - margin) / T) * T; bx1 = math.ceil((xs.max() + X0 + margin) / T) * T
    bz0 = math.floor((ys.min() + Z0 - margin) / T) * T; bz1 = math.ceil((ys.max() + Z0 + margin) / T) * T
    gx = np.arange(bx0, bx1 + 1, S, dtype=float); gz = np.arange(bz0, bz1 + 1, S, dtype=float)
    VX, VZ = np.meshgrid(gx, gz)

    # keo dinh gan mep duong va mep nuoc ve dung mep, de mep thang va muot thay vi rang cua
    def snap(f, lim=1.7):
        nonlocal VX, VZ
        d = f.at(VX, VZ); ax, az = f.grad(VX, VZ); ln = np.hypot(ax, az) + 1e-6
        m = (np.abs(d) < lim) & (f_out.at(VX, VZ) < 2)
        VX = np.where(m, VX - d * ax / ln, VX); VZ = np.where(m, VZ - d * az / ln, VZ)
    f_sand = Field(f_wat.a - SAND, X0, Z0)
    edges = [f_road[k] for k in sorted(f_road)] + [f_wat, f_sand, f_out]
    for f in edges: snap(f, 2.0)

    dO = f_out.at(VX, VZ); dW = f_wat.at(VX, VZ)
    # chon duong cheo cua moi o sao cho khong cat ngang mep (mep duong, mep nuoc, mep cat, mep map)
    PAR = (np.add.outer(np.arange(VX.shape[0] - 1), np.arange(VX.shape[1] - 1)) % 2).astype(bool)   # True: cheo b-d
    done = np.zeros(PAR.shape, bool)
    for f in edges:
        d = f.at(VX, VZ); sg = np.where(np.abs(d) < 0.2, 0, np.sign(d))
        a_, b_, c_, d_ = sg[:-1, :-1], sg[:-1, 1:], sg[1:, 1:], sg[1:, :-1]
        cross_ac = a_ * c_ < 0; cross_bd = b_ * d_ < 0
        m = ~done & (cross_ac ^ cross_bd)
        PAR = np.where(m, cross_ac, PAR); done |= cross_ac | cross_bd
    # do cao: trong map phang; duoi nuoc thoai dan; ngoai map nang len thanh doi chan
    Hmax = cfg.get('hill_height', 34)
    up = np.clip((dO - 1.5) / 70.0, 0, 1)
    hy = Hmax * (up ** 0.75) * (1 + 0.38 * hill.at(VX, VZ)) + np.where(dO > 3, rng.uniform(-0.45, 0.45, VX.shape), 0)
    VY = np.where(dO > 1.5, np.maximum(hy, 0), 0.0)
    bed = -np.clip((-dW - 0.5) * 0.32, 0, cfg.get('lake_depth', 7)) + np.where(dW < -4, rng.uniform(-0.3, 0.3, VX.shape), 0)
    VY = np.where((dW < -0.5) & (dO <= 1.5), bed, VY)

    C = {k: np.array(v) for k, v in pal.items()}
    col_rock = [C['da_dam'], C['da_sang']]
    tiles = []; ntri = 0
    wat_tiles = []
    for tz in range(int((bz1 - bz0) / T)):
        for tx in range(int((bx1 - bx0) / T)):
            i0, j0 = tz * N, tx * N
            sub = (slice(i0, i0 + N + 1), slice(j0, j0 + N + 1))
            if dO[sub].min() > margin - 6: continue
            vx, vy, vz = VX[sub].ravel(), VY[sub].ravel(), VZ[sub].ravel()
            idx = np.arange((N + 1) ** 2).reshape(N + 1, N + 1)
            a, b, c, d = idx[:-1, :-1].ravel(), idx[:-1, 1:].ravel(), idx[1:, 1:].ravel(), idx[1:, :-1].ravel()
            par = PAR[i0:i0 + N, j0:j0 + N].ravel()
            t1 = np.where(par[:, None], np.stack([a, d, b], 1), np.stack([a, d, c], 1))
            t2 = np.where(par[:, None], np.stack([b, d, c], 1), np.stack([a, c, b], 1))
            tri = np.concatenate([t1, t2])                     # nhin tu tren (y+) nguoc chieu kim dong ho trong he x, z
            cx = vx[tri].mean(1); cz = vz[tri].mean(1); cy = vy[tri].mean(1)
            o = f_out.at(cx, cz); w = f_wat.at(cx, cz)
            # do doc
            p0 = np.stack([vx[tri[:, 0]], vy[tri[:, 0]], vz[tri[:, 0]]], 1); p1 = np.stack([vx[tri[:, 1]], vy[tri[:, 1]], vz[tri[:, 1]]], 1); p2 = np.stack([vx[tri[:, 2]], vy[tri[:, 2]], vz[tri[:, 2]]], 1)
            nrm = np.cross(p1 - p0, p2 - p0); nrm /= (np.linalg.norm(nrm, axis=1, keepdims=True) + 1e-9); slope = 1 - np.abs(nrm[:, 1])
            pt = patch.at(cx, cz)
            grass = np.where((pt > 0.12)[:, None], C['co_sang'], C['co_dam'])
            col = grass.copy()
            far = np.clip((o - 6) / 40, 0, 1)[:, None]
            woods = np.where((pt > -0.1)[:, None], C['thong_dam'], C['thong_sang'])
            col = np.where((o > 1.0)[:, None], grass * (1 - far) + woods * far, col)
            rock = np.where((hill.at(cx * 1.7, cz * 1.7) > 0)[:, None], col_rock[0], col_rock[1])
            col = np.where(((slope > 0.3) & (o > 1.0))[:, None], rock, col)
            col = np.where(((w < SAND) & (w >= 0) & (o <= 1))[:, None], C['duong_sang'] * 0.55 + C['kem'] * 0.45, col)          # bo cat
            dep = np.clip(-w / 22, 0, 1)[:, None]
            col = np.where((w < 0)[:, None], (C['dat_nen'] * 0.6 + C['da_dam'] * 0.4) * (1 - dep) + (C['lam_xam'] * 0.5 + C['muc_tim'] * 0.5) * dep, col)
            order = cfg.get('surface_order', ['dirt', 'asphalt'])
            scol = {'dirt': C['dat_nen'], 'asphalt': C['duong_sang'], 'gravel': C['da_sang'] * 0.6 + C['dat_nen'] * 0.4}
            for k in order:
                if k not in f_road: continue
                r = f_road[k].at(cx, cz)
                on = (r < 0) & (w >= 0) & (o <= 1)
                col = np.where(on[:, None], scol[k] * (1 - 0.08 * (r > -2.2))[:, None], col)
            col = col * (1 + rng.uniform(-0.035, 0.035, (len(tri), 1)))
            ox, oz = bx0 + tx * T + T / 2, bz0 + tz * T + T / 2
            verts = np.stack([vx - ox, vy, vz - oz], 1).astype(np.float32)
            tiles.append(dict(name='dat_%02d_%02d' % (tz, tx), origin=(ox, 0.0, oz), verts=verts, tris=tri.astype(np.int32), cols=np.clip(col, 0, 1).astype(np.float32)))
            ntri += len(tri)
            # mat nuoc: o 8 stud, chi o cho co nuoc
            if w.min() < 1:
                M = T // 8; wgx = np.linspace(-T / 2, T / 2, M + 1)
                WX, WZ = np.meshgrid(wgx + ox, wgx + oz); wi = np.arange((M + 1) ** 2).reshape(M + 1, M + 1)
                a, b, c, d = wi[:-1, :-1].ravel(), wi[:-1, 1:].ravel(), wi[1:, 1:].ravel(), wi[1:, :-1].ravel()
                wt = np.concatenate([np.stack([a, d, c], 1), np.stack([a, c, b], 1)])
                wcx = WX.ravel()[wt].mean(1); wcz = WZ.ravel()[wt].mean(1); wd = f_wat.at(wcx, wcz)
                keep = wd < 3.5
                if keep.any():
                    wt = wt[keep]; wd = wd[keep]
                    deep = C['lam_xam'] * 0.75 + C['co_vit'] * 0.25; mid = C['kinh'] * 0.45 + C['lam_xam'] * 0.55
                    wp = patch.at(wcx[keep] * 2.3 + 500, wcz[keep] * 2.3)
                    wc = np.where((wp > 0.05)[:, None], mid, deep * 0.5 + mid * 0.5) * (1 + rng.uniform(-0.025, 0.025, (len(wt), 1)))
                    wv = np.stack([WX.ravel() - ox, np.zeros(WX.size), WZ.ravel() - oz], 1).astype(np.float32)
                    wat_tiles.append(dict(name='water_%02d_%02d' % (tz, tx), origin=(ox, cfg.get('water_level', -0.7), oz), verts=wv, tris=wt.astype(np.int32), cols=np.clip(wc, 0, 1).astype(np.float32)))

    # vach ke duong nhua: mot vach moi 14 stud doc tim duong
    dashes = []
    for r in cfg['roads']:
        if r['surface'] != 'asphalt' or not r.get('dashes', True): continue
        p = np.array(r['points'], float); seg = np.hypot(*np.diff(p, axis=0).T); s = np.concatenate([[0], np.cumsum(seg)])
        for t in np.arange(7, s[-1] - 7, 14):
            i = min(len(seg) - 1, np.searchsorted(s, t) - 1); u = (t - s[i]) / seg[i]
            x, z = p[i] + (p[i + 1] - p[i]) * u; dx, dz = p[i + 1] - p[i]
            if f_wat.at([x], [z])[0] < 2 or f_out.at([x], [z])[0] > 0: continue
            dashes.append(dict(x=round(float(x), 2), z=round(float(z), 2), rot=round(math.degrees(math.atan2(-dz, dx)), 1), road=r['name']))
    out = {}
    for kind, lst in (('g', tiles), ('w', wat_tiles)):
        for t in lst:
            for k in ('verts', 'tris', 'cols'): out['%s|%s|%s' % (kind, t['name'], k)] = t[k]
            out['%s|%s|origin' % (kind, t['name'])] = np.array(t['origin'], np.float32)
    np.savez_compressed(os.path.join(out_dir, 'ground.npz'), **out)
    json.dump(dashes, open(os.path.join(out_dir, 'ground_dashes.json'), 'w'))
    info = dict(style=pack, tile=T, cell=S, bounds=[bx0, bz0, bx1, bz1], ground_tiles=len(tiles), ground_tris=int(ntri), water_tiles=len(wat_tiles),
                water_tris=int(sum(len(t['tris']) for t in wat_tiles)), dashes=len(dashes), water_level=cfg.get('water_level', -0.7),
                inside_area=int(inside.sum()), water_area=int(water.sum()))
    json.dump(info, open(os.path.join(out_dir, 'ground_info.json'), 'w'), indent=1)
    print(json.dumps(info))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
