"""Phần ngoài POI: vạt cụt được khép thành đồi, cụm chỗ nấp ven đường, lùm cây trong đất phẳng, rừng trên đồi.

Kết quả cố định theo hạt giống, chạy lại ra đúng như cũ. python3 nen.py in số liệu; tong() trả về dữ liệu cả map.
"""
import math
import os

import numpy as np
from scipy import ndimage as nd

import base
import check
import lib
import trai

HAT = 20261225
XA_DUONG, XA_POI, XA_TRAI, NHO_NHAT = 105, 45, 48, 1800  # số tạm


GIU_MO = [(2088, 479), (2696, -275)]  # vạt xa đường nhưng là lối tắt giữa hai POI (P10 với P12, P08 với P17): không khép


def disk(r):
    y, x = np.mgrid[-r:r + 1, -r:r + 1]
    return x * x + y * y <= r * r


def khep(B, polys, camps):
    """Vạt đất phẳng xa đường, xa POI, xa trại: khép thành đồi. Trả về mặt nạ và danh sách từng vạt."""
    flat = B["flat"]
    droad = nd.distance_transform_edt(B["road"] == 0)
    dpoi = nd.distance_transform_edt(~base.poly_mask(flat.shape, polys))
    dt = np.full(flat.shape, 1e9)
    zz, xx = np.mgrid[:flat.shape[0], :flat.shape[1]]
    for c in camps:
        dt = np.minimum(dt, np.hypot(xx + base.OX - c[0], zz + base.OZ - c[1]))
    m = flat & (droad > XA_DUONG) & (dpoi > XA_POI) & (dt > XA_TRAI)
    m = nd.binary_opening(m, disk(5))
    lab, n = nd.label(m)
    out, lst = np.zeros_like(m), []
    for i in range(1, n + 1):
        c = lab == i
        a = int(c.sum())
        cz, cx = nd.center_of_mass(c)
        if a < NHO_NHAT or any(math.dist((cx + base.OX, cz + base.OZ), g) < 30 for g in GIU_MO):
            continue
        out |= c
        lst.append(dict(x=round(cx + base.OX), z=round(cz + base.OZ), dien_tich=a, xa_duong=int(droad[c].max())))
    out = nd.binary_closing(out, disk(4)) & flat
    # không để lại mẩu đất phẳng bị cô lập
    rest, _ = nd.label((flat & ~out) | B["water"])
    keep = rest == rest[int(-755 - base.OZ), int(1560 - base.OX)]
    out |= flat & ~keep
    lst.sort(key=lambda q: (q["z"], q["x"]))
    for i, q in enumerate(lst, 1):
        q["ma"] = "K%d" % i
    return out, lst


def road_points(B, step):
    pts = []
    for r in B["frame"]["duong"]:
        p = r["points"]
        s, nxt = 0.0, 0.0
        for a, b in zip(p, p[1:]):
            L = math.dist(a, b)
            while nxt <= s + L and L > 0:
                t = (nxt - s) / L
                pts.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, (b[0] - a[0]) / L, (b[1] - a[1]) / L, r["width"], r["name"]))
                nxt += step
            s += L
    return pts


BO = [  # cụm chỗ nấp ven đường: (món, dọc đường, ngang ra xa đường, xoay)
    [("rock_c", 0, 0, 10), ("log", 9, 6, 60), ("bush_a", -11, 3, 0)],
    [("hay_stack", 0, 0, 0), ("cart", 10, 5, 30), ("sack_pile", -7.5, 6, 0)],
    [("log_pile", 0, 0, 5), ("stump", 9, 1, 0), ("log", 3, 9, 20)],
    [("car_wreck", 0, 0, 25), ("tires", 14, 1, 0), ("barrels", -12, 6, 0)],
    [("sandbags", 0, 0, 0), ("sandbags", 7, 7, 70), ("sack_pile", -6, 6, 0)],
]


def ven_duong(B, flat, occ_far, camps, polys):
    """Cụm nấp luân phiên hai bên đường, cách nhau khoảng 75 stud, bỏ quãng đã có POI; hai đầu cầu luôn có."""
    droad = nd.distance_transform_edt(B["road"] == 0)
    dpoi = nd.distance_transform_edt(~base.poly_mask(flat.shape, polys))
    res, used = [], []
    cau = [(c["x"] + s * (c["dai"] / 2 + 22), c["z"]) for c in B["frame"]["cau"] for s in (-1, 1)]
    order = sorted(road_points(B, 12), key=lambda p: min(math.dist(p[:2], c) for c in cau) > 14)
    side = 1
    for x, z, ux, uz, w, name in order:
        i, j = int(z - base.OZ), int(x - base.OX)
        gan_cau = min(math.dist((x, z), c) for c in cau) <= 14
        if not (0 <= i < flat.shape[0] and 0 <= j < flat.shape[1]):
            continue
        if any(math.dist((x, z), u[:2]) < 72 for u in used if not (gan_cau and u[2] != side)):
            continue
        if dpoi[i, j] < 38 and not gan_cau:
            continue
        for s in (side, -side):
            px, pz = x - uz * s * (w / 2 + 11), z + ux * s * (w / 2 + 11)
            bo = BO[(len(res) * 3 + 1) % len(BO)]
            f = lib.Frame(px, pz, math.degrees(math.atan2(-uz * s, ux * s)))
            its = []
            for n, a, b, r in bo:
                qx, qz = f.pt(a, b)
                its.append(dict(name=n, x=round(qx, 1), z=round(qz, 1), rot=round((f.rot + r) % 360), y=0.0, zone="V"))
            ok = True
            for it in its:
                for cx, cz in lib.full_rect(it):
                    a, b = int(cz - base.OZ), int(cx - base.OX)
                    if not (0 <= a < flat.shape[0] and 0 <= b < flat.shape[1]) or not flat[a, b] or droad[a, b] < 2 or occ_far[a, b]:
                        ok = False
            if ok:
                res.append(dict(ma="V%d" % (len(res) + 1), x=round(px), z=round(pz), duong=name, cau=gan_cau, mon=its))
                used.append((x, z, s))
                side = -s
                break
    return res


def poisson(rng, mask, r, tries=200000):
    idx = np.argwhere(mask)
    rng.shuffle(idx)
    cell = r / math.sqrt(2)
    grid = {}
    out = []
    for i, j in idx[:tries]:
        a, b = int(i // cell), int(j // cell)
        if any((q := grid.get((a + da, b + db))) is not None and (q[0] - i) ** 2 + (q[1] - j) ** 2 < r * r for da in range(-2, 3) for db in range(-2, 3)):
            continue
        grid[a, b] = (i, j)
        out.append((int(i), int(j)))
    return out


def cay(B, flat, dong, camps, polys):
    """Lùm cây trong đất phẳng và rừng trên đồi."""
    rng = np.random.default_rng(HAT)
    droad = nd.distance_transform_edt(B["road"] == 0)
    dpoi = nd.distance_transform_edt(~base.poly_mask(flat.shape, polys))
    dedge = nd.distance_transform_edt(~(flat | B["water"]))
    dwat = nd.distance_transform_edt(~B["water"])
    docc = nd.distance_transform_edt(~dong)
    zz, xx = np.mgrid[:flat.shape[0], :flat.shape[1]]
    dt = np.full(flat.shape, 1e9)
    for c in camps:
        dt = np.minimum(dt, np.hypot(xx + base.OX - c[0], zz + base.OZ - c[1]))
    dv = np.min([np.hypot(xx + base.OX - a, zz + base.OZ - b) for a, b in trai.VAO + trai.RUT], 0)
    items = []

    def add(n, i, j, rot=None):
        items.append(dict(name=n, x=round(j + base.OX + .5, 1), z=round(i + base.OZ + .5, 1), rot=int(rng.integers(0, 360) if rot is None else rot), y=0.0, zone="R"))

    ok = flat & (droad > 13) & (dpoi > 10) & (dt > 44) & (docc > 9) & (dv > 14)
    lum = poisson(rng, ok & (droad > 20), 38)
    kieu = [("tree_green", "tree_green", "tree_gold", "bush_a"), ("pine_a", "pine_b", "pine_c", "rock_b"), ("tree_green", "tree_gold", "bush_a", "rock_a"), ("tree_red", "tree_green", "bush_b", "log")]
    taken = np.zeros(flat.shape, bool)
    for i, j in lum:
        tay = j + base.OX < 2350
        k = kieu[int(rng.choice(4, p=(.3, .2, .3, .2) if tay else (.2, .4, .3, .1)))]
        for t in range(int(rng.integers(3, 6))):
            for _ in range(8):
                a, r = rng.uniform(0, 2 * math.pi), rng.uniform(3, 13)
                p, q = int(i + r * math.sin(a)), int(j + r * math.cos(a))
                if 0 <= p < flat.shape[0] and 0 <= q < flat.shape[1] and ok[p, q] and not taken[max(0, p - 5):p + 6, max(0, q - 5):q + 6].any():
                    add(k[t % len(k)], p, q)
                    taken[p, q] = True
                    break
    n_phang = len(items)
    # sân, nhà và lối của các nơi chừa trống: tán thông rộng 8 nên gốc cây cách ít nhất 9, đá vách cách 14
    dsan = nd.distance_transform_edt(~(dong | base.poly_mask(flat.shape, polys)))
    doi = ~flat & ~B["water"] & (dwat > 6)
    ria = doi & (dedge > 5) & (dedge <= 34) & (dsan > 9)
    xa = doi & (dedge > 34) & (dedge <= 80)
    for i, j in poisson(rng, ria, 19):
        add(str(rng.choice(["pine_a", "pine_b", "pine_c", "tree_green", "tree_gold"], p=(.25, .2, .25, .2, .1))), i, j)
    n_ria = len(items) - n_phang
    for i, j in poisson(rng, xa, 40):
        add(str(rng.choice(["pine_a", "pine_b"])), i, j)
    da = []
    for i, j in poisson(rng, doi & (dedge > 1) & (dedge <= 4) & (dsan > 14), 30):
        da.append(dict(name=str(rng.choice(["rock_c", "rock_a", "cliff_low"], p=(.5, .3, .2))), x=j + base.OX, z=i + base.OZ, rot=int(rng.integers(0, 360)), y=0.0, zone="R"))
    return items, da, dict(lum=len(lum), cay_phang=n_phang, cay_ria=n_ria, cay_xa=len(items) - n_phang - n_ria, da=len(da))


def tam_nhin(B, flat, chan, n=900):
    """Từ điểm trên đường nhìn 24 hướng: tỉ lệ hướng thấy thông quá 200 stud và tầm xa trung vị."""
    pts = road_points(B, 25)
    L = []
    for x, z, *_ in pts[:n]:
        i, j = z - base.OZ, x - base.OX
        for k in range(24):
            a = k * math.pi / 12
            t = np.arange(4, 420, 2)
            p, q = (i + t * math.sin(a)).astype(int), (j + t * math.cos(a)).astype(int)
            good = (p >= 0) & (q >= 0) & (p < flat.shape[0]) & (q < flat.shape[1])
            hit = chan[p[good], q[good]]
            L.append(t[good][hit.argmax()] if hit.any() else 420)
    L = np.array(L)
    return dict(trung_vi=int(np.median(L)), qua_200=round(float((L > 200).mean()), 3))


def tong():
    B = base.load()
    P = [check.load_fixed(i, B) for i in check.IDS]
    C = trai.all_camps(B)
    polys = [z["poly"] for p in P for z in p.zones] + [lib.full_rect(it) for p in P for it in p.items if lib.rects(it)]
    cc = [(r[3], r[4]) for r in trai.CHO]
    cl, kl = khep(B, polys, cc)
    chot = os.path.join(base.HERE, "khep-chot.npz")
    if os.path.exists(chot):  # nền đã tải lên game theo hình khép này; đổi món trong bố cục không được làm nền lệch. Xóa tệp để tính lại.
        cl = np.load(chot)["khep"]
    flat = B["flat"] & ~cl
    occ = base.poly_mask(flat.shape, [r for p in P + C for it in p.items for r in lib.rects(it)])
    mon = np.zeros(flat.shape, bool)
    for p in C:
        for a, b in zip(p.mon, p.mon[1:]):
            for t in np.linspace(0, 1, 60):
                mon[int(a[1] + (b[1] - a[1]) * t - base.OZ), int(a[0] + (b[0] - a[0]) * t - base.OX)] = True
    dong = occ | nd.binary_dilation(mon, iterations=4)
    V = ven_duong(B, flat, nd.binary_dilation(dong, iterations=5), cc, polys)
    dong |= base.poly_mask(flat.shape, [r for v in V for it in v["mon"] for r in lib.rects(it)])
    T, D, so = cay(B, flat, dong, cc, polys + [z["poly"] for c in C for z in c.zones])
    M = dict(B=B, P=P, C=C, khep=cl, khep_ds=kl, flat=flat, V=V, cay=T, da=D, so=so, occ=occ, mon=mon)
    import don
    so.update(don.don(M, polys + [z["poly"] for c in C for z in c.zones]))
    return M


if __name__ == "__main__":
    import time
    t0 = time.time()
    M = tong()
    B, flat = M["B"], M["flat"]
    droad = nd.distance_transform_edt(B["road"] == 0)
    pm = base.poly_mask(flat.shape, [z["poly"] for p in M["P"] + M["C"] for z in p.zones])
    dz = nd.distance_transform_edt(~pm)
    for t, f in (("cũ", B["flat"]), ("mới", flat)):
        print(t, "mặt đi được %d nghìn stud2, xa đường trên 40: %.0f%%, xa đường trên 40 và xa mọi nơi trên 40: %.0f%%" % (f.sum() / 1000, 100 * (f & (droad > 40)).sum() / f.sum(), 100 * (f & (droad > 40) & (dz > 40)).sum() / f.sum()))
    print(M["khep_ds"])
    print(M["so"], "ven đường", len(M["V"]), "đầu cầu", sum(v["cau"] for v in M["V"]))
    tall = ~(flat | B["water"])
    t1 = tall | base.poly_mask(flat.shape, [r for p in M["P"] + M["C"] for it in p.items if lib.KIT[it["name"]]["h"] >= 5 for r in lib.rects(it)] + [r for v in M["V"] for it in v["mon"] if lib.KIT[it["name"]]["h"] >= 5 for r in lib.rects(it)])
    t2 = t1.copy()
    for it in M["cay"]:
        if it["name"].startswith(("tree", "pine")):
            i, j = int(it["z"] - base.OZ), int(it["x"] - base.OX)
            t2[max(0, i - 2):i + 3, max(0, j - 2):j + 3] = True
    print("tầm nhìn từ đường: đất trống", tam_nhin(B, flat, tall), "có nhà", tam_nhin(B, flat, t1), "có cây", tam_nhin(B, flat, t2))
    n = sum(len(p.items) for p in M["P"] + M["C"]) + sum(len(v["mon"]) for v in M["V"]) + len(M["cay"]) + len(M["da"])
    tr = sum(lib.KIT[i["name"]]["tris"] for p in M["P"] + M["C"] for i in p.items) + sum(lib.KIT[i["name"]]["tris"] for i in M["cay"] + M["da"])
    print("số mảnh", n, "tam giác", tr, "%.0fs" % (time.time() - t0))
