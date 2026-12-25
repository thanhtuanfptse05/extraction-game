"""Gom mọi thứ cần đặt trong Studio thành dung.json, từ mặt bằng tổng và mặt đất đã sinh.

    python3 xuat_dung.py TONG.pkl <thư mục có nen.npz, nen.json> dung.json

dung.json (tọa độ thế giới của map, stud; y tính từ mặt sàn):
  phan    {mã phần: [[tên món, x, z, rot, y, ty lệ ngang], ...]}  P01..P17, T1..T8, O1..O7, V (chỗ nấp ven đường), PHU (cây thấp), CAU, R1..R4 (rừng theo góc phần tư)
  tuong   [[x1, z1, x2, z2], ...]    tường giới hạn vô hình, nhóm va chạm MapLimits
  chan    [[x1, z1, x2, z2, cao], ...]   tường vô hình trong lòng đồi để đồi chặn đạn, tầm nhìn và camera
  co      {tên món: tỷ lệ}   món đặt nhỏ hay to hơn model
  tan     {tên cây: {cao, r, duoi, tren}}   tán thấp đặc, chặn người, đạn và mắt địch: bán kính, độ cao gốc lớn nhất mà tán còn thấp hơn đầu người, đáy và đỉnh khối chặn
  san     [x, z, rộng x, rộng z]     sàn va chạm phẳng
  cho     {mã phần: {hom, linh, tuan}}  chỗ đặt hòm và lính, dùng ở chặng lớp game
"""
import json
import math
import os
import pickle
import sys

import contourpy
import numpy as np
from scipy import ndimage as nd
from scipy.interpolate import LinearNDInterpolator

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "bo-cuc"), os.path.join(HERE, "..", "model")]
import base  # noqa: E402
import lib  # noqa: E402

sys.path.append(os.path.join(HERE, "..", "lop-game"))
import tram  # noqa: E402

LE = 90
TUONG_SAI = 2.0  # sai số khi giản lược đường biên


def gian(p, eps):
    """Douglas-Peucker."""
    if len(p) < 3:
        return p
    a, b = p[0], p[-1]
    d = b - a
    n = np.hypot(*d)
    k = np.abs(d[0] * (p[:, 1] - a[1]) - d[1] * (p[:, 0] - a[0])) / n if n > 1e-6 else np.hypot(*(p - a).T)
    i = int(k.argmax())
    if k[i] <= eps:
        return np.array([a, b])
    return np.concatenate([gian(p[:i + 1], eps)[:-1], gian(p[i:], eps)])


def bien(flat):
    f = np.pad(flat, 3)
    s = nd.gaussian_filter(nd.distance_transform_edt(~f) - nd.distance_transform_edt(f), 2.0)
    g = contourpy.contour_generator(np.arange(f.shape[1]) + base.OX - 2.5, np.arange(f.shape[0]) + base.OZ - 2.5, s)
    ra = []
    for q in g.lines(0.0):
        if len(q) > 10:
            m = len(q) // 2
            r = np.concatenate([gian(q[:m + 1], TUONG_SAI)[:-1], gian(q[m:], TUONG_SAI)])
            ra += [[round(float(v), 2) for v in (*a, *b)] for a, b in zip(r[:-1], r[1:]) if np.hypot(*(b - a)) > 0.05]
    return ra


def bo_mep_nuoc(flat):
    """Bỏ mép bờ đã thấp hơn mặt sàn ra khỏi mặt đi, để không ai bước được ra mặt nước. Bến và cầu (mảng lớn) giữ nguyên."""
    import don
    thap = flat & (don.cao_dat(flat.shape) < -0.6)
    L, n = nd.label(thap)
    lon = np.isin(L, np.nonzero(np.bincount(L.ravel(), minlength=n + 1) > 200)[0]) & thap
    f = flat & ~(nd.binary_dilation(thap & ~nd.binary_dilation(lon, iterations=3)) & ~nd.binary_dilation(lon, iterations=2))
    L, _ = nd.label(f)
    return L == np.bincount(L[L > 0]).argmax()


def tuong_doi(cao, flat):
    """Tường vô hình nằm trong lòng đồi, chạy theo đường đồng mức, để đồi chặn đạn và tầm nhìn; chỉ dải sát vùng chơi."""
    gan = nd.distance_transform_edt(~np.pad(flat, LE))
    L, _ = nd.label(~np.pad(flat, LE) & (cao[:flat.shape[0] + 2 * LE, :flat.shape[1] + 2 * LE] > 1))
    dao = (L > 0) & (L != L[0, 0]) & (L != np.bincount(L[L > 0]).argmax())  # đồi hay đảo nằm gọn trong vùng chơi: lấy cả
    s = nd.gaussian_filter(cao, 2.0)
    g = contourpy.contour_generator(np.arange(s.shape[1]) + base.OX - LE + 0.5, np.arange(s.shape[0]) + base.OZ - LE + 0.5, s)
    ra = []
    for muc, h, sai in ((5.6, 5, 3), (17, 13, 4)):
        for q in g.lines(muc):
            if len(q) < 25:
                continue
            m = len(q) // 2
            r = np.concatenate([gian(q[:m + 1], sai)[:-1], gian(q[m:], sai)])
            for a, b in zip(r[:-1], r[1:]):
                c = (a + b) / 2
                i, j = int(c[1] - base.OZ + LE), int(c[0] - base.OX + LE)
                if (gan[i, j] < 45 or dao[i, j]) and np.hypot(*(b - a)) > 0.5:
                    ra.append([round(float(v), 1) for v in (*a, *b)] + [h])
    return ra


def main(pkl, nen, ra):
    M = pickle.load(open(pkl, "rb"))
    info = json.load(open(os.path.join(nen, "nen.json")))
    D = np.load(os.path.join(nen, "nen.npz"))
    flat = bo_mep_nuoc(M["flat"])
    cho_tram = json.load(open(os.path.join(HERE, "..", "lop-game", "tram.json")))  # trạm rút: cây, đá rời ở đó dọn đi
    # mặt cầu tàu cũng là chỗ đi được: khung map cũ có cầu ngắn hơn, thiếu bước này thì tường giới hạn cắt ngang cầu
    flat |= base.poly_mask(flat.shape, [lib.full_rect(i) for p in M["P"] for i in p.items if i["name"] == "dock_deck"])
    mon = lambda i, y=0.0: [i["name"], round(i["x"], 2), round(i["z"], 2), round(i["rot"] % 360, 1), round(i["y"] + y, 2)]  # noqa: E731
    phan = {p.id: [mon(i) for i in p.items if i["name"] not in lib.LOOT] for p in M["P"] + M["C"]}  # hòm thật do lớp game đặt (cho.hom)
    phan["V"] = [mon(i) for v in M["V"] for i in v["mon"]]
    phan["PHU"] = [mon(i) for i in M["phu"] if not tram.bi_don(cho_tram, i["x"], i["z"])]  # cây thấp không va chạm: dương xỉ, luống cây, lá súng
    gx, gz = base.OX + flat.shape[1] / 2, base.OZ + flat.shape[0] / 2
    for i, h in zip(M["cay"] + M["da"], info["cay_y"]):
        if tram.bi_don(cho_tram, i["x"], i["z"]):
            continue
        k = "R%d" % (1 + (i["x"] > gx) + 2 * (i["z"] > gz))
        phan.setdefault(k, []).append(mon(i, max(0.0, (h if math.isfinite(h) else 0.0) - (0.4 if h > 0.5 else 0))))
    cau = []
    for c in M["B"]["frame"]["cau"]:
        rong = c["long"]
        k = lib.KIT["bridge"]
        for s in (-1, 1):
            cau.append(["bridge", c["x"] + s * 18.5, c["z"], 0, round(0.1 - k["h"], 2), round(rong / (k["y1"] - k["y0"]), 3)])
            for t in (-1, 1):
                cau.append(["bridge_rail", c["x"] + s * 16.9, c["z"] + t * rong / 2, 0, 0.1])
    phan["CAU"] = cau

    V = np.concatenate([D[k[:-2] + "|v"] + D[k[:-2] + "|o"] for k in D.files if k.startswith("dat_") and k.endswith("|v")])
    V = np.unique(V.round(2), axis=0)
    V = V[V[:, 1] != 0.04]
    H = LinearNDInterpolator(V[:, [0, 2]], V[:, 1])
    ha_da = 0  # đá trên sườn dốc: hạ xuống để mép phía thấp không hở đất
    for k in ("R1", "R2", "R3", "R4"):
        for i in phan.get(k, []):
            if not i[0].startswith(("rock_", "cliff_")):
                continue
            q = lib.KIT[i[0]]
            a = math.radians(i[3])
            chan_ = [(u, v) for u in (q["x0"] * 0.75, 0, q["x1"] * 0.75) for v in (q["y0"] * 0.75, 0, q["y1"] * 0.75)]
            thap = H([(i[1] + u * math.cos(a) - v * math.sin(a), i[2] - u * math.sin(a) - v * math.cos(a)) for u, v in chan_])
            y = min(i[4], round(float(np.nanmin(thap)) + 0.3, 2)) if np.isfinite(thap).any() else i[4]
            ha_da += y < i[4]
            i[4] = max(-0.2, y)
    zz, xx = np.mgrid[base.OZ - LE:base.OZ + flat.shape[0] + LE:2, base.OX - LE:base.OX + flat.shape[1] + LE:2] + 1.0
    cao = np.nan_to_num(H(xx, zz)).repeat(2, 0).repeat(2, 1)
    tuong, chan = bien(flat), tuong_doi(cao, flat)

    # tự kiểm: tường kín, vùng trong tường trùng mặt đi được, khối đồi không thò ra khỏi mặt đồi hay lấn mặt đi
    from PIL import Image, ImageDraw
    S = 4
    im = Image.new("L", (flat.shape[1] * S + 40, flat.shape[0] * S + 40), 0)
    d = ImageDraw.Draw(im)
    for a, b, c, e in tuong:
        d.line([((a - base.OX) * S + 20, (b - base.OZ) * S + 20), ((c - base.OX) * S + 20, (e - base.OZ) * S + 20)], fill=1, width=2)
    L, _ = nd.label(np.array(im) == 0)
    trong = L == L[int((-755 - base.OZ) * S + 20), int((1560 - base.OX) * S + 20)]
    f4 = np.pad(flat.repeat(S, 0).repeat(S, 1), 20)
    kc = np.zeros(flat.shape, bool)
    ho = 0
    for a, b, c, e, h in chan:
        t = np.linspace(0, 1, max(2, int(math.dist((a, b), (c, e)))))
        x, z = a + (c - a) * t, b + (e - b) * t
        i, j = (z - base.OZ).astype(int), (x - base.OX).astype(int)
        m = (i >= 0) & (j >= 0) & (i < flat.shape[0]) & (j < flat.shape[1])
        kc[i[m], j[m]] = True
        ho += int((cao[np.clip(i + LE, 0, cao.shape[0] - 1), np.clip(j + LE, 0, cao.shape[1] - 1)] < h - 0.5).sum())
    cach = nd.distance_transform_edt(trong) / S
    # lính đứng hay tuần quá sát tường giới hạn: nhích vào chỗ trống gần nhất
    xa = cach[20 + S // 2:-20:S, 20 + S // 2:-20:S][:flat.shape[0], :flat.shape[1]]
    ho_ = np.argwhere((xa > 2.4) & (nd.distance_transform_edt(~M["occ"])[:xa.shape[0], :xa.shape[1]] > 1.8))
    nhich = 0
    for p in M["P"] + M["C"]:
        for q in p.squads:
            for khoa in ("pts", "route"):
                for n, (x, z) in enumerate(q[khoa] or []):
                    i, j = int(z - base.OZ), int(x - base.OX)
                    if xa[i, j] < 2.2:
                        a, b = ho_[((ho_ - (i, j)) ** 2).sum(1).argmin()]
                        q[khoa][n] = (float(b + base.OX + 0.5), float(a + base.OZ + 0.5))
                        nhich += 1
    sat = [(p.id, x, z) for p in M["P"] + M["C"] for q in p.squads for x, z in q["pts"] if cach[int((z - base.OZ) * S + 20), int((x - base.OX) * S + 20)] < 1.2]
    cho = {p.id: dict(hom=[mon(i) for i in p.items if i["name"].startswith("loot_")], linh=p.squads)
           for p in M["P"] + M["C"]}
    kq = dict(da_ha_xuong=ha_da, mon=sum(len(v) for v in phan.values()), tuong=len(tuong), chan=len(chan), kin=bool(not trong[0, 0]), lech_mat_di=round(float((trong ^ f4).sum() / f4.sum()), 4),
              chan_lan_mat_di=int((kc & flat).sum()), chan_tho_khoi_doi=ho, cho_dat_sat_tuong=sat, linh_nhich=nhich, con_hinh_hom=sum(i[0] in lib.HINH_HOM or i[0].startswith("loot_") for v in phan.values() for i in v), thieu_kit=sorted({i[0] for v in phan.values() for i in v} - set(lib.KIT)))
    san = [base.OX + flat.shape[1] / 2, base.OZ + flat.shape[0] / 2, flat.shape[1] + 40, flat.shape[0] + 40]
    json.dump(dict(style=info["style"], co=lib.CO, tan={k: dict(cao=lib.CAO_DAU - c, r=r, duoi=max(0.2, c - 0.4), tren=max(c + 4.1, 6.6)) for k, (c, r) in lib.TAN.items()}, phan=phan, tuong=tuong, chan=chan, san=san, cho=cho), open(ra, "w"), ensure_ascii=False, separators=(",", ":"), default=float)
    print(json.dumps(kq, ensure_ascii=False), {k: len(v) for k, v in phan.items()})


if __name__ == "__main__":
    main(*sys.argv[1:4])
