"""Tự kiểm bố cục: món đè nhau, ra ngoài đất phẳng, lấn đường, phòng đạt mức thoáng, tới được mọi phòng và chỗ đặt, chỗ nấp.

Dùng: python3 check.py [P01 P05 ...]
"""
import importlib
import json
import math
import os
import sys

import numpy as np
from scipy import ndimage as nd

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import base  # noqa: E402
import lib  # noqa: E402

IDS = ["P%02d" % i for i in range(1, 18)]
S = 4  # điểm lưới mỗi stud khi kiểm phòng và lối đi
WALLISH = ("wall_", "fwall_", "post_", "fpost", "door_leaf", "boards")
PAIR_OK = [{"dock_rail", "dock_post"}, {"dock_rail"}, {"rail_buffer", "wagon_rail"}, {"loot_toolbox", "workbench"}, {"dam_wall", "dam_gate"}, {"dam_wall", "fence_metal"}]


def load(id_):
    sys.path.insert(0, os.path.join(lib.HERE, "poi"))
    return importlib.import_module(id_.lower()).p


def load_fixed(id_, B):
    import sua
    p = load(id_)
    sua.fix(p, B)
    lib.nang_san(p)
    return p


class Grid:
    def __init__(self, x0, z0, x1, z1, s=S):
        self.x0, self.z0, self.s = x0, z0, s
        self.shape = (int((z1 - z0) * s), int((x1 - x0) * s))

    def mask(self, polys):
        return base.poly_mask(self.shape, polys, self.x0, self.z0, self.s)

    def ij(self, x, z):
        return int((z - self.z0) * self.s), int((x - self.x0) * self.s)

    def sample(self, a):
        """Lấy mẫu mặt nạ 1 stud của cả map vào lưới này."""
        zz = (np.arange(self.shape[0]) / self.s + self.z0 - base.OZ).astype(int)
        xx = (np.arange(self.shape[1]) / self.s + self.x0 - base.OX).astype(int)
        return a[np.clip(zz, 0, a.shape[0] - 1)][:, np.clip(xx, 0, a.shape[1] - 1)]


def erode(free, r, s=S):
    return nd.distance_transform_edt(free) >= r * s


def max_square(free):
    """Cạnh hình vuông trống lớn nhất (số ô) và góc của nó, quy hoạch động."""
    h, w = free.shape
    dp = np.zeros((h + 1, w + 1), np.int32)
    for i in range(h):
        row = free[i]
        prev = dp[i]
        cur = dp[i + 1]
        for j in np.nonzero(row)[0]:
            cur[j + 1] = 1 + min(prev[j], prev[j + 1], cur[j])
    m = int(dp.max())
    i, j = np.unravel_index(dp.argmax(), dp.shape)
    return m, i - m, j - m


def bounds(p, pad=14):
    xs, zs = [], []
    for z in p.zones:
        for a, b in z["poly"]:
            xs.append(a)
            zs.append(b)
    for it in p.items:
        for a, b in lib.full_rect(it):
            xs.append(a)
            zs.append(b)
    return math.floor(min(xs)) - pad, math.floor(min(zs)) - pad, math.ceil(max(xs)) + pad, math.ceil(max(zs)) + pad


def check(p, B, verbose=True):
    err, info = [], {}
    g = Grid(*bounds(p))
    flat, road = g.sample(B["flat"]), g.sample(B["road"]) > 0
    solid = [it for it in p.items if lib.rects(it)]
    own = np.zeros(g.shape, np.int32)
    occ = np.zeros(g.shape, bool)
    for n, it in enumerate(solid, 1):
        m = g.mask(lib.rects(it))
        nm = it["name"]
        water_ok = nm in ("dock_post", "dock_rail", "boat_small", "buoy", "dam_wall", "dam_gate", "water_wheel", "fish_crate", "loot_crate_mil", "loot_chest", "fence_metal") and p.id in ("P07", "P16")
        if not water_ok and not nm.startswith("cliff") and not (it.get("chan") and nm == "rock_c"):
            out = (m & ~flat).sum() / S / S
            if out > 1.0:
                err.append("ngoài đất phẳng: %s (%.0f, %.0f) %.0f stud2" % (nm, it["x"], it["z"], out))
        o = (m & road).sum() / S / S
        if o > 2.5:
            err.append("lấn đường: %s (%.0f, %.0f) %.0f stud2" % (nm, it["x"], it["z"], o))
        hit = own[m]
        for k in np.unique(hit[hit > 0]):
            other = solid[k - 1]
            if nm.startswith(WALLISH) and other["name"].startswith(WALLISH):
                continue
            if {nm, other["name"]} in PAIR_OK or (it.get("chan") and other.get("chan")):
                continue
            ov = (own == k) & m
            area = ov.sum() / S / S
            if area > 0.35 and nd.binary_erosion(ov, np.ones((3, 3))).any():  # bỏ phần dính mép do làm tròn lưới
                err.append("đè nhau: %s (%.1f, %.1f) và %s (%.1f, %.1f) %.1f stud2" % (nm, it["x"], it["z"], other["name"], other["x"], other["z"], area))
        own[m & (own == 0)] = n
        occ |= m
    walk = flat | g.mask([lib.full_rect(it) for it in p.items if it["name"] == "dock_deck"])
    free = walk & ~occ
    # thân người bề ngang 2 stud lan từ đường hoặc từ mép vùng của POI
    body = erode(free, 1.0)
    lab, _ = nd.label(body)
    big = np.bincount(lab.ravel())
    big[0] = 0
    main = lab == big.argmax()
    near = nd.binary_dilation(main, iterations=int(3.6 * S))
    # phòng
    rooms = []
    for h in p.houses:
        if h["closed"]:
            continue
        f = lib.Frame(h["x"], h["z"], h["rot"])
        lg = Grid(-h["w"] / 2, -h["d"] / 2, h["w"] / 2, h["d"] / 2)
        lin = [it for it in p.items if abs(it["x"] - h["x"]) < 60 and abs(it["z"] - h["z"]) < 60]
        polys = []
        for it in lin:
            for r in lib.rects(it):
                polys.append([((x - f.x) * f.c - (z - f.z) * f.s, (x - f.x) * f.s + (z - f.z) * f.c) for x, z in r])
        lf = ~lg.mask(polys)
        for name, x0, z0, x1, z1 in h["rooms"]:
            i0, j0 = lg.ij(x0, z0)
            i1, j1 = lg.ij(x1, z1)
            sub = lf[i0:i1, j0:j1]
            sq, si, sj = max_square(sub[::2, ::2])
            sq = sq * 2 / S
            ok = min(x1 - x0, z1 - z0) >= 16
            # lối rộng 6 từ khoảng trống giữa phòng tới từng cửa của phòng
            wide = erode(np.pad(sub, 1), 2.95)[1:-1, 1:-1]
            wl, _ = nd.label(wide)
            c = wl[min(int(si * 2 + sq * S / 2), wl.shape[0] - 1), min(int(sj * 2 + sq * S / 2), wl.shape[1] - 1)]
            dist = nd.distance_transform_edt(wl != c) / S if c else np.full(sub.shape, 99.0)
            bad = []
            for dx, dz, side, half in h["doors"] + h["inner"]:
                if x0 - 1 <= dx <= x1 + 1 and z0 - 1 <= dz <= z1 + 1:
                    i, j = min(max(int((dz - z0) * S), 0), sub.shape[0] - 1), min(max(int((dx - x0) * S), 0), sub.shape[1] - 1)
                    if dist[i, j] > 4.6:
                        bad.append("%s%.0f,%.0f hở %.1f" % (side, dx, dz, dist[i, j]))
            cx, cz = f.pt((x0 + x1) / 2, (z0 + z1) / 2)
            rooms.append(dict(nha=h["name"], phong=name, rong=x1 - x0, sau=z1 - z0, trong=round(sq, 1)))
            if not ok:
                err.append("phòng nhỏ hơn 16: %s / %s" % (h["name"], name))
            if sq < 12:
                err.append("khoảng trống giữa phòng %.1f dưới 12: %s / %s" % (sq, h["name"], name))
            if bad:
                err.append("lối 6 stud bị vướng tới cửa %s: %s / %s" % ("; ".join(bad), h["name"], name))
            ii, jj = g.ij(cx, cz)
            if not near[ii, jj]:
                err.append("không tới được phòng: %s / %s" % (h["name"], name))
    # cửa ngoài thông 6 stud
    for h in p.houses:
        f = lib.Frame(h["x"], h["z"], h["rot"])
        for dx, dz, side, half in h["doors"]:
            nx, nz = {"N": (0, -1), "S": (0, 1), "W": (-1, 0), "E": (1, 0)}[side]
            for t in np.arange(-6, 6.1, 0.5):
                for q in (-1, 0, 1):
                    i, j = g.ij(*f.pt(dx + nx * t + nz * q, dz + nz * t + nx * q))
                    if not free[i, j]:
                        err.append("cửa bị chắn: %s %s%.0f,%.0f tại %.1f stud" % (h["name"], side, dx, dz, t))
                        break
                else:
                    continue
                break
    # chỗ đặt hòm và lính
    for s in p.slots():
        i, j = g.ij(s["x"], s["z"])
        if not near[i, j]:
            err.append("không tới được chỗ đặt: %s (%.0f, %.0f)" % (s["name"], s["x"], s["z"]))
    n_sold = 0
    for q in p.squads:
        for x, z in q["pts"]:
            n_sold += 1
            i, j = g.ij(x, z)
            if not main[i, j]:
                err.append("chỗ đứng lính bị vướng: %s (%.0f, %.0f)" % (q["role"], x, z))
        for x, z in q["route"] or []:
            i, j = g.ij(x, z)
            if not main[i, j]:
                err.append("điểm tuần bị vướng: %s (%.0f, %.0f)" % (q["role"], x, z))
    # chỗ nấp: vật cao từ 2,5 trở lên; đo trong các khu sân, bỏ trong nhà
    cov = np.zeros(g.shape, bool)
    for it in solid:
        if lib.KIT[it["name"]]["h"] >= 2.4 and it["name"] not in ("lamp", "pole", "fence_wood", "fence_tre", "fence_metal"):
            cov |= g.mask(lib.rects(it))
    zone = g.mask([z["poly"] for z in p.zones]) & free
    dist = nd.distance_transform_edt(~cov) / S
    dz = np.where(zone, dist, 0)
    i, j = np.unravel_index(dz.argmax(), dz.shape)
    if dz.max() > 14:
        err.append("xa chỗ nấp %.1f tại (%.0f, %.0f)" % (dz.max(), j / S + g.x0, i / S + g.z0))
    tris = sum(lib.KIT[it["name"]]["tris"] for it in p.items)
    sl = p.slots()
    info = dict(mon=len(p.items), tam_giac=tris, nha=sum(not h["closed"] for h in p.houses), phong=len(rooms), cho_hom=len(sl), hom4=sum(s["tier"] == 4 for s in sl), linh=n_sold,
                linh_trong=sum(len(q["pts"]) for q in p.squads if q["where"] == "trong"), nap_xa=round(float(dz.max()), 1), trong_nho_nhat=min((r["trong"] for r in rooms), default=0), khu=len(p.zones), phong_ct=rooms)
    if not 10 <= n_sold <= 15:
        err.append("số chỗ lính %d ngoài 10 đến 15" % n_sold)
    if not info["hom4"]:
        err.append("chưa có chỗ hòm cấp 4")
    return err, info


if __name__ == "__main__":
    ids = [a for a in sys.argv[1:] if a.startswith("P")] or IDS
    B = base.load()
    out = {}
    tot = 0
    for id_ in ids:
        p = load(id_) if "--tho" in sys.argv else load_fixed(id_, B)
        err, info = check(p, B)
        tot += len(err)
        out[id_] = dict(loi=err, **info)
        print("%s %s: %s" % (id_, p.name, {k: v for k, v in info.items() if k != "phong_ct"}))
        for e in err:
            print("   -", e)
    print("TỔNG LỖI", tot)
    if "--json" in sys.argv:
        json.dump(out, open(os.path.join(lib.HERE, "ket-qua-kiem.json"), "w"), ensure_ascii=False, indent=1)
