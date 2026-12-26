"""Tự kiểm lớp game: chỗ đứng, hòm, và bốc thử nhiều trận. Có lỗi thì thoát với mã 1.

    python3 lop-game/kiem.py TONG.pkl lop_game.json
"""
import json
import math
import pickle
import random
import sys

import numpy as np

import dat_linh as dl
import base
import lib


def main(pkl, f):
    M = pickle.load(open(pkl, "rb"))
    G = json.load(open(f))
    L = dl.Luoi(M)
    loi = []
    cua = []
    for p in M["P"]:
        for h in p.houses:
            if not h["closed"]:
                fr = lib.Frame(h["x"], h["z"], h["rot"])
                cua += [(fr.pt(c[0], c[1]), p.id) for c in h["doors"] + h["inner"]]
    moi = [(n["ma"], g, c, d) for n in G["noi"] for g in range(len(n["nhom"])) for c in range(len(n["nhom"][g]["cho"])) for d in n["nhom"][g]["cho"][c]["diem"]]
    P = np.array([m[3] for m in moi])
    for (ma, _, _, (x, z)) in moi:
        a, b = L.o(x, z)
        if not L.di[a, b]:
            loi.append("%s (%.1f, %.1f) không tới được hay vướng đồ" % (ma, x, z))
        if min(math.dist(c, (x, z)) for c, _ in cua) < 2.6:
            loi.append("%s (%.1f, %.1f) đứng ngay cửa" % (ma, x, z))
    k = np.hypot(P[:, None, 0] - P[None, :, 0], P[:, None, 1] - P[None, :, 1])
    np.fill_diagonal(k, 99)
    for a, b in np.argwhere(np.triu(k < 4)):
        loi.append("%s và %s đứng cách nhau %.1f" % (moi[a][:3], moi[b][:3], k[a, b]))
    # đo thẳng bằng hình học thật sẽ dựng, không qua lưới: tường giới hạn và tán thông thấp
    D = json.load(open(dl.DUNG))
    T = np.array(D["tuong"])
    tan = np.array([(m[1], m[2], D["tan"][m[0]]["r"]) for v in D["phan"].values() for m in v if m[0] in D["tan"] and m[4] < D["tan"][m[0]]["cao"]], float).reshape(-1, 3)

    def cach(x, z):
        a, v = T[:, :2], T[:, 2:] - T[:, :2]
        u = np.clip((((x, z) - a) * v).sum(1) / np.maximum((v * v).sum(1), 1e-9), 0, 1)[:, None]
        return float(np.hypot(*(a + u * v - (x, z)).T).min()), float((np.hypot(tan[:, 0] - x, tan[:, 1] - z) - tan[:, 2]).min(initial=99.0))

    for ma, _, _, (x, z) in moi:
        t, c = cach(x, z)
        if t < 1.5 or c < 1.5:
            loi.append("%s (%.1f, %.1f) cách tường giới hạn %.1f, cách tán cây %.1f" % (ma, x, z, t, c))
    for n in G["noi"]:
        for h in n["hom"]:
            t, c = cach(h["x"], h["z"])
            if t < 1.2 or c < 1.2:
                loi.append("hòm %s (%.1f, %.1f) cách tường giới hạn %.1f, cách tán cây %.1f" % (n["ma"], h["x"], h["z"], t, c))
    H = [(n["ma"], h) for n in G["noi"] for h in n["hom"]]
    for ma, h in H:
        for x, z in {(h["x"], h["z"]), tuple(h.get("ket", (h["x"], h["z"])))}:
            a, b = L.o(x, z)
            w = (slice(max(a - 9, 0), a + 10), slice(max(b - 9, 0), b + 10))
            if not (L.toi[w]).any():
                loi.append("hòm %s %s (%.1f, %.1f) không với tới" % (ma, h["mon"], x, z))
            if min(np.hypot(P[:, 0] - x, P[:, 1] - z)) < 2.4:
                loi.append("hòm %s (%.1f, %.1f) đè chỗ đứng %.1f" % (ma, x, z, min(np.hypot(P[:, 0] - x, P[:, 1] - z))))
            if min(math.dist(c, (x, z)) for c, _ in cua) < 3.2:
                loi.append("hòm %s (%.1f, %.1f) sát cửa" % (ma, x, z))
    for i in range(len(H)):
        for j in range(i):
            if math.dist((H[i][1]["x"], H[i][1]["z"]), (H[j][1]["x"], H[j][1]["z"])) < 2.6:
                loi.append("hai hòm sát nhau %s %s" % (H[i], H[j]))
    ung = [(ma, h) for ma, h in H if h.get("ung")]
    nong = {n["ma"] for n in G["noi"] if n.get("nong")}
    print("chỗ đứng %d, hòm %d, ứng viên cấp 4: %d (POI nóng %d)" % (len(moi), len(H), len(ung), sum(m in nong for m, _ in ung)))
    # bốc thử
    rng = random.Random(1)
    so, hs, nn, tr = [], [], [], []
    truoc = None
    for _ in range(500):
        co = [n for n in G["noi"] if n["loai"] == "poi"]
        for lo, m in G["mo"].items():
            co += rng.sample([n for n in G["noi"] if n["loai"] == lo], m)
        so.append(sum(sum(g["toan"]) for n in co for g in n["nhom"]))
        hs.append(sum(len(n["hom"]) for n in co))
        q = sorted(ung, key=lambda u: -(rng.random() ** (1 / (2 if u[0] in nong else 1))))[:G["hom4"]]
        nn.append(sum(m in nong for m, _ in q))
        cho = {(n["ma"], g["ten"], i) for n in co for g in n["nhom"] for i in rng.sample(range(len(g["cho"])), len(g["toan"]))}
        if truoc:
            tr.append(len(cho & truoc) / len(cho))
        truoc = cho
    print("500 trận thử: địch %d đến %d, hòm %d đến %d, cấp 4 ở POI nóng trung bình %.1f trong %d, chỗ trùng trận trước %d%%" % (min(so), max(so), min(hs), max(hs), np.mean(nn), G["hom4"], 100 * np.mean(tr)))
    print("LỖI", len(loi), *loi[:40], sep="\n  ")
    return bool(loi)


if __name__ == "__main__":
    sys.exit(main(*sys.argv[1:3]))
