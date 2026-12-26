"""Sinh mặt đất và mặt nước cả map từ mặt bằng tổng, lưới tam giác thưa ở chỗ phẳng và bám sát mép đường, sân, bờ nước.

    python3 nen_dat.py TONG.pkl <thư mục ra>        (TONG.pkl do bo-cuc/tomtat.py sinh)

Ra nen.npz: mỗi ô đất hoặc nước một lưới (đỉnh, tam giác, màu theo mặt, gốc), và nen.json: số đo, độ cao tại chỗ đặt cây đá.
Quy ước: trục Roblox, x đông, z nam, y cao. Mặt đi được phẳng ở y = 0. Màu lấy theo tên trong style.toml.
"""
import json
import math
import os
import pickle
import sys
import tomllib

import contourpy
import numpy as np
from scipy import ndimage as nd
from scipy.interpolate import LinearNDInterpolator
from scipy.spatial import Delaunay, cKDTree

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "bo-cuc"))
import base  # noqa: E402
import duong_dan  # noqa: E402

O_DAT, LE, CAT, HO_SAU, DOI = 192, 84, 6.5, 7.0, 34.0  # cỡ ô, dải đồi ngoài biên, bề rộng bãi cát, độ sâu đáy hồ, độ cao đồi
MUC_NUOC = -0.7
BUOC = 7.0  # khoảng cách đỉnh dọc mép


def bang_mau():
    d = tomllib.load(open(duong_dan.style(), "rb"))
    c = {k: np.array([int(v[i:i + 2], 16) / 255 for i in (1, 3, 5)]) for k, v in d["palettes"]["main"].items()}
    tron = lambda a, b, t: c[a] * (1 - t) + c[b] * t  # noqa: E731
    c["san_betong"] = tron("be_tong", "kem", 0.5)
    c["san_dat"] = c["dat_nen"]
    c["san_cat"] = tron("vang_nhat", "nghe", 0.4)
    c["san_soi"] = tron("da_sang", "dat_nen", 0.5)
    c["san_go"] = c["go_nhat"]
    c["nhua"] = tron("da_dam", "thep", 0.45)
    c["duong_dat"] = c["duong_sang"]
    c["loi_mon"] = c["duong_dam"]
    c["bo_cat"] = tron("duong_sang", "kem", 0.45)
    c["day_ho"] = tron("dat_nen", "da_dam", 0.4)
    c["day_sau"] = tron("lam_xam", "muc_tim", 0.5)
    c["nuoc_sau"] = tron("lam_xam", "co_vit", 0.25)
    c["nuoc_nong"] = tron("kinh", "lam_xam", 0.55)
    return c, "%s@%s" % (d["pack"]["name"], d["pack"]["version"])


def rai(p, buoc):
    """Chia lại một đường gấp khúc thành các điểm cách đều gần bằng `buoc`."""
    p = np.asarray(p, float)
    s = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(p, axis=0).T))])
    if s[-1] < 1e-6:
        return p[:1]
    n = max(2, int(round(s[-1] / buoc)) + 1)
    t = np.linspace(0, s[-1], n)
    return np.stack([np.interp(t, s, p[:, 0]), np.interp(t, s, p[:, 1])], 1)


def hai_mep(p, rong):
    p = rai(p, BUOC)
    d = np.gradient(p, axis=0)
    d /= np.hypot(d[:, 0], d[:, 1])[:, None] + 1e-9
    v = np.stack([-d[:, 1], d[:, 0]], 1) * rong / 2
    return [p + v, p - v]


def trong_da_giac(poly, x, z):
    q = np.asarray(poly, float)
    r = np.zeros(len(x), bool)
    for (x1, z1), (x2, z2) in zip(q, np.roll(q, -1, 0)):
        c = (z1 > z) != (z2 > z)
        r ^= c & (x < (x2 - x1) * (z - z1) / (z2 - z1 + 1e-12) + x1)
    return r


class Tuyen:
    """Khoảng cách tới mép một nhóm đường: âm là nằm trên đường."""

    def __init__(self, ds):
        q = [(rai(p, 0.5), r) for p, r in ds]
        self.cay = [(cKDTree(a), r / 2) for a, r in q]

    def __call__(self, x, z):
        p = np.stack([x, z], 1)
        d = np.full(len(p), 1e9)
        for t, r in self.cay:
            d = np.minimum(d, t.query(p, distance_upper_bound=60)[0] - r)
        return np.minimum(d, 1e3)


class Truong:
    def __init__(self, a, le):
        self.a, self.le = a, le

    def __call__(self, x, z):
        return nd.map_coordinates(self.a, [np.asarray(z) - base.OZ + self.le - 0.5, np.asarray(x) - base.OX + self.le - 0.5], order=1, mode="nearest")

    def vien(self, muc):
        n, m = self.a.shape
        g = contourpy.contour_generator(np.arange(m) + base.OX - self.le + 0.5, np.arange(n) + base.OZ - self.le + 0.5, self.a)
        return [q for q in g.lines(muc) if len(q) > 12]


def nhieu(shape, cell, rng):
    h, w = shape
    g = rng.random((h // cell + 3, w // cell + 3))
    return nd.zoom(g, cell, order=1)[:h, :w] * 2 - 1


def duoi_cau(M):
    """Mặt nước thật: hai cầu và cầu tàu là món đặt bên trên nên bên dưới vẫn là nước."""
    w = M["B"]["water"].copy()
    che = np.zeros(w.shape, bool)
    for c in M["B"]["frame"]["cau"]:
        i, j = int(c["z"] - base.OZ), int(c["x"] - base.OX)
        che[i - 14:i + 15, j - int(c["dai"] / 2):j + int(c["dai"] / 2) + 1] = True
    kin = nd.binary_closing(w, np.ones((41, 1), bool)) & che
    tau = np.zeros(w.shape, bool)
    for i in (i for p in M["P"] for i in p.items if i["name"] == "dock_deck"):
        a, b = int(i["z"] - base.OZ), int(i["x"] - base.OX)
        tau[a - 8:a + 9, b - 14:b + 15] = True
    return w | kin | (tau & nd.binary_closing(w, np.ones((25, 1), bool)))


def luoi_tam_giac(x0, x1, z0, z1, b, rng):
    X, Z = np.meshgrid(np.arange(x0, x1, b), np.arange(z0, z1, b * 0.866))
    X = X + (np.arange(X.shape[0]) % 2)[:, None] * b / 2
    q = np.stack([X.ravel(), Z.ravel()], 1)
    return q + rng.uniform(-0.17, 0.17, q.shape) * b


def main(pkl, ra):
    M = pickle.load(open(pkl, "rb"))
    os.makedirs(ra, exist_ok=True)
    C, pack = bang_mau()
    rng = np.random.default_rng(20261225)
    le = LE + 40
    flat = np.pad(M["flat"], le)
    nuoc = np.pad(duoi_cau(M), le)
    trong = flat | nuoc
    sd = lambda m: nd.gaussian_filter(nd.distance_transform_edt(~m) - nd.distance_transform_edt(m), 1.6)  # noqa: E731
    f_ngoai, f_nuoc = Truong(sd(trong), le), Truong(sd(nuoc), le)  # âm: trong map, dưới nước
    f_doi, f_mang = Truong(nhieu(flat.shape, 46, rng) * 0.6 + nhieu(flat.shape, 17, rng) * 0.4, le), Truong(nhieu(flat.shape, 70, rng), le)

    duong = M["B"]["frame"]["duong"]
    nhua = Tuyen([(r["points"], r["width"]) for r in duong if r["surface"] == "asphalt"])
    dat = Tuyen([(r["points"], r["width"]) for r in duong if r["surface"] != "asphalt"])
    mon = Tuyen([(c.mon, 7) for c in M["C"]])
    khu = [(z["mat"], np.asarray(z["poly"], float)) for p in M["C"] + M["P"] for z in p.zones if z["mat"] != "co"]

    def trong_khu(x, z):
        r = np.full(len(x), -1)
        for i, (_, q) in enumerate(khu):
            a = (x > q[:, 0].min()) & (x < q[:, 0].max()) & (z > q[:, 1].min()) & (z < q[:, 1].max())
            if a.any():
                j = np.nonzero(a)[0]
                r[j[trong_da_giac(q, x[j], z[j])]] = i
        return r

    # đỉnh bám mép, xếp theo thứ tự ưu tiên; mép bị thứ khác che thì bỏ
    dinh = np.zeros((0, 2))
    giua = []

    def them(ds, giu, buoc=BUOC, kin=False):
        nonlocal dinh
        for q in ds:
            p = np.concatenate([rai(q[[i, (i + 1) % len(q)]], buoc)[:-1] for i in range(len(q))]) if kin else rai(q, buoc)
            p = p[giu(p[:, 0], p[:, 1])]
            if len(dinh) and len(p):
                p = p[cKDTree(dinh).query(p)[0] > 2.4]
            if len(p):
                chon = [0]
                for i in range(1, len(p)):
                    if np.hypot(*(p[i] - p[chon[-1]])) > 2.4:
                        chon.append(i)
                p = p[chon]
                dinh = np.concatenate([dinh, p])
                g = (p[1:] + p[:-1]) / 2
                giua.append(g[np.hypot(*(p[1:] - p[:-1]).T) < buoc * 1.5])

    tren = lambda x, z: f_ngoai(x, z) < 1  # noqa: E731
    for r in duong:
        if r["surface"] == "asphalt":
            them(hai_mep(r["points"], r["width"]), lambda x, z: tren(x, z) & (nhua(x, z) > -0.4) & (f_nuoc(x, z) > 0))
    for r in duong:
        if r["surface"] != "asphalt":
            them(hai_mep(r["points"], r["width"]), lambda x, z: tren(x, z) & (dat(x, z) > -0.4) & (nhua(x, z) > 0.4) & (f_nuoc(x, z) > 0))
    k_duong = lambda x, z: (nhua(x, z) > 0.8) & (dat(x, z) > 0.8)  # noqa: E731
    them(f_nuoc.vien(0), tren, 6)
    them(f_ngoai.vien(0), lambda x, z: f_nuoc(x, z) > 1.5, 7)
    for _, q in khu:
        them([q], lambda x, z: tren(x, z) & k_duong(x, z) & (f_nuoc(x, z) > 0), 7, kin=True)
    them([m for c in M["C"] for m in hai_mep(c.mon, 7)], lambda x, z: tren(x, z) & k_duong(x, z) & (trong_khu(x, z) < 0))
    them(f_nuoc.vien(CAT), lambda x, z: tren(x, z) & k_duong(x, z) & (trong_khu(x, z) < 0), 7)
    n_mep = len(dinh)

    # đỉnh lấp giữa: thưa dần theo khoảng cách tới biên, chừa trống quanh mép để cạnh tam giác nằm đúng trên mép
    x0, x1 = base.OX - LE, base.OX + M["flat"].shape[1] + LE
    z0, z1 = base.OZ - LE, base.OZ + M["flat"].shape[0] + LE
    canh = cKDTree(np.concatenate([dinh] + giua))
    for b, dk in ((15, lambda o, w: (o <= 0) & (w > 0)), (11, lambda o, w: (o <= 0) & (w <= 0)), (10, lambda o, w: (o > 0) & (o < 34)), (15, lambda o, w: (o >= 34) & (o < 90)),
                  (24, lambda o, w: o >= 90)):
        q = luoi_tam_giac(x0, x1, z0, z1, b, rng)
        q = q[dk(f_ngoai(q[:, 0], q[:, 1]), f_nuoc(q[:, 0], q[:, 1]))]
        q = q[(q[:, 0] > x0 + 8) & (q[:, 0] < x1 - 8) & (q[:, 1] > z0 + 8) & (q[:, 1] < z1 - 8)]
        q = q[canh.query(q)[0] > 4.6]
        cu = cKDTree(dinh)
        dinh = np.concatenate([dinh, q[cu.query(q)[0] > b * 0.55]])
    vx, vz = np.linspace(x0, x1, round((x1 - x0) / 24) + 1), np.linspace(z0, z1, round((z1 - z0) / 24) + 1)[1:-1]
    dinh = np.concatenate([dinh] + [np.stack([vx, np.full(len(vx), e)], 1) for e in (z0, z1)] + [np.stack([np.full(len(vz), e), vz], 1) for e in (x0, x1)])
    tri = Delaunay(dinh).simplices
    x, z = dinh.T
    a, b, c = tri.T
    cheo = (x[b] - x[a]) * (z[c] - z[a]) - (z[b] - z[a]) * (x[c] - x[a])
    tri = np.where((cheo > 0)[:, None], tri[:, [0, 2, 1]], tri)[np.abs(cheo) > 0.2]  # nhìn từ trên thấy mặt trước

    # độ cao
    o, w = f_ngoai(x, z), f_nuoc(x, z)
    n_ = np.arange(len(x)) < n_mep
    doi = DOI * np.clip((o - 0.8) / 70, 0, 1) ** 0.75 * (1 + 0.38 * f_doi(x, z)) + np.where((o > 4) & ~n_, rng.uniform(-0.8, 0.8, len(x)), 0)
    y = np.where(o > 0.8, np.maximum(doi, 0), 0.0)
    y = np.where((w < -0.6) & (o <= 0.8), -np.clip(0.9 - w * 0.3, 0, HO_SAU), y)

    # màu theo mặt
    cx, cz = x[tri].mean(1), z[tri].mean(1)
    o, w, pt = f_ngoai(cx, cz), f_nuoc(cx, cz), f_mang(cx, cz)
    co = np.where((pt > 0.12)[:, None], C["co_sang"], C["co_dam"])
    mau, loai = co.copy(), np.zeros(len(cx), int)
    dat_ = lambda m, k, so: (mau.__setitem__(m, C[k]), loai.__setitem__(m, so))  # noqa: E731
    xa = np.clip((o - 6) / 40, 0, 1)[:, None]
    thong = np.where((pt > -0.1)[:, None], C["thong_dam"], C["thong_sang"])
    m = o > 0.3
    mau[m] = (co * (1 - xa) + thong * xa)[m]
    phang = o <= 0.3
    dat_(phang & (w >= 0) & (w < CAT), "bo_cat", 2)
    dat_(phang & (mon(cx, cz) < 0) & (w >= 0), "loi_mon", 3)
    k = trong_khu(cx, cz)
    for i, (ten, _) in enumerate(khu):
        dat_(phang & (k == i) & (w >= 0), "san_" + ten, 4)
    dat_(phang & (dat(cx, cz) < 0) & (w >= 0), "duong_dat", 5)
    dat_(phang & (nhua(cx, cz) < 0) & (w >= 0), "nhua", 6)
    s = np.clip(-w / 22, 0, 1)[:, None]
    m = w < 0
    mau[m] = (C["day_ho"] * (1 - s) + C["day_sau"] * s)[m]
    mau = np.clip(mau * (1 + rng.uniform(-0.03, 0.03, (len(mau), 1))), 0, 1)

    ghi, so = {}, dict(dat=0, nuoc=0, dat_tri=0, nuoc_tri=0, vach=0)

    def o_luoi(kieu, V, T, K, cao):
        g = V[T].mean(1)
        ox, oz = np.floor((g[:, 0] - x0) / O_DAT).astype(int), np.floor((g[:, 2] - z0) / O_DAT).astype(int)
        ox, oz = np.clip(ox, 0, round((x1 - x0) / O_DAT) - 1), np.clip(oz, 0, round((z1 - z0) / O_DAT) - 1)  # dải thừa ở rìa nhập vào ô bên cạnh
        for i, j in sorted(set(zip(oz.tolist(), ox.tolist()))):
            m = (oz == i) & (ox == j)
            u, inv = np.unique(T[m], return_inverse=True)
            v = V[u]
            goc = np.array([(v[:, 0].min() + v[:, 0].max()) / 2, cao, (v[:, 2].min() + v[:, 2].max()) / 2])
            ten = "%s_%02d_%02d" % (kieu, i, j)
            ghi[ten + "|v"], ghi[ten + "|t"], ghi[ten + "|c"], ghi[ten + "|o"] = (v - goc).astype(np.float32), inv.reshape(-1, 3).astype(np.int32), K[m].astype(np.float32), goc.astype(np.float32)
            so[kieu] += 1
            so[kieu + "_tri"] += int(m.sum())

    V = np.stack([x, y, z], 1)
    # vạch kẻ giữa đường nhựa: mỗi vạch dài 6, rộng 0,7, cách nhau 14, nhô 0,04
    vt, vv, vc = [], [], []
    for r in duong:
        if r["surface"] == "asphalt":
            p = rai(r["points"], 1.0)
            for i in range(8, len(p) - 8, 14):
                g, d = p[i], p[i + 3] - p[i - 3]
                d = d / (np.hypot(*d) + 1e-9)
                if f_nuoc([g[0]], [g[1]])[0] < 4 or f_ngoai([g[0]], [g[1]])[0] > -3:
                    continue
                e = np.array([-d[1], d[0]]) * 0.35
                q = [g - d * 3 - e, g - d * 3 + e, g + d * 3 + e, g + d * 3 - e]
                k0 = len(V) + len(vv)
                vv += [(a[0], 0.04, a[1]) for a in q]
                vt += [(k0, k0 + 1, k0 + 2), (k0, k0 + 2, k0 + 3)]
                vc += [C["trang_nga"]] * 2
                so["vach"] += 1
    V2, vt = np.concatenate([V, np.array(vv)]), np.array(vt)
    A, B_, C_ = V2[vt[:, 0]], V2[vt[:, 1]], V2[vt[:, 2]]
    len_ = np.cross(B_ - A, C_ - A)[:, 1] < 0
    vt[len_] = vt[len_][:, [0, 2, 1]]
    o_luoi("dat", V2, np.concatenate([tri, vt]), np.concatenate([mau, np.array(vc)]), 0.0)
    assert (np.cross(V[tri[:, 1]] - V[tri[:, 0]], V[tri[:, 2]] - V[tri[:, 0]])[:, 1] > 0).all(), "có mặt đất úp ngược"

    # mặt nước
    q = luoi_tam_giac(x0, x1, z0, z1, 15, rng)
    q = q[f_nuoc(q[:, 0], q[:, 1]) < 17]
    wt = Delaunay(q).simplices
    g = q[wt].mean(1)
    canh_dai = np.max([np.hypot(*(q[wt[:, i]] - q[wt[:, (i + 1) % 3]]).T) for i in range(3)], axis=0)
    giu = (np.min([f_nuoc(*q[wt[:, i]].T) for i in range(3)] + [f_nuoc(*g.T)], axis=0) < 1.5) & (canh_dai < 40)
    wt, g = wt[giu], g[giu]
    d = q[wt]
    ch = (d[:, 1, 0] - d[:, 0, 0]) * (d[:, 2, 1] - d[:, 0, 1]) - (d[:, 1, 1] - d[:, 0, 1]) * (d[:, 2, 0] - d[:, 0, 0])
    wt = np.where((ch > 0)[:, None], wt[:, [0, 2, 1]], wt)
    mang = f_mang(np.clip(g[:, 0], x0, x1), g[:, 1])
    wc = np.where((mang > 0.05)[:, None], C["nuoc_nong"], C["nuoc_sau"] * 0.5 + C["nuoc_nong"] * 0.5) * (1 + rng.uniform(-0.025, 0.025, (len(wt), 1)))
    o_luoi("nuoc", np.stack([q[:, 0], MUC_NUOC + rng.uniform(-0.05, 0.05, len(q)), q[:, 1]], 1), wt, np.clip(wc, 0, 1), 0.0)

    # nước không được lộ ra trên mặt đi: tìm tam giác đất phẳng nào nằm dưới mực nước mà ngoài bờ
    cao = LinearNDInterpolator(Delaunay(dinh), y)
    cay = [i for i in M["cay"] + M["da"]]
    yy = cao([(i["x"], i["z"]) for i in cay])
    mon_phang = [i for p in M["P"] + M["C"] for i in p.items] + [i for v in M["V"] for i in v["mon"]]
    yp = cao([(i["x"], i["z"]) for i in mon_phang])
    lech = [(i["name"], i["x"], i["z"], round(float(h), 2)) for i, h in zip(mon_phang, yp) if h > 0.05]
    pi, pj = np.nonzero(M["flat"][::4, ::4])
    hp = cao(np.stack([pj * 4 + base.OX + 0.5, pi * 4 + base.OZ + 0.5], 1))
    np.savez_compressed(os.path.join(ra, "nen.npz"), **ghi)
    info = dict(style=pack, o=O_DAT, **so, dinh_mep=n_mep, dien_tich_mat=round(float(np.abs(cheo).sum() / 2)), mon_bi_doi_de=len(lech), mon_bi_doi_de_vd=lech[:20],
                mat_di_cao_hon_01=round(float((hp > 0.1).mean()), 4), mat_di_thap_hon_01=round(float((hp < -0.1).mean()), 4), mat_di_cao_nhat=round(float(np.nanmax(hp)), 2))
    json.dump(dict(info, cay_y=[round(float(h), 2) for h in yy]), open(os.path.join(ra, "nen.json"), "w"), ensure_ascii=False)
    print(json.dumps(info, ensure_ascii=False, indent=1))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
