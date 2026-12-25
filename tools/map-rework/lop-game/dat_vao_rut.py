"""Chọn 6 điểm vào và 6 điểm rút sau khi đã đặt lính và hòm (câu 47 C). Mọi số ở đây là TẠM.

    python3 lop-game/dat_vao_rut.py TONG.pkl lop-game/lop_game.json lop-game/vao_rut.json

Điểm vào: khuất mắt và xa mọi chỗ lính, quái có thể đứng, gần đường, ba điểm mỗi bờ hồ. Điểm rút: đủ chỗ cho bệ rút,
xa địch, ba điểm mỗi bờ. Mỗi điểm vào mở hai điểm rút ở bờ bên kia: xa nhất và tầm trung theo đường đi bộ (D-103).
"""
import itertools
import json
import math
import pickle
import sys

import numpy as np
from scipy import ndimage as nd
from scipy.sparse.csgraph import dijkstra

import dat_linh as dl
import base
import don
import lib
from loi_di import graph

S = dl.S
XA_VAO, XA_RUT = 150, 110  # cách chỗ lính của POI (trận nào cũng có)
XA_BOC = 80  # cách trại, ổ, toán đường, nhóm rừng (mỗi trận một phần; lúc bốc còn tránh điểm vào 150 stud)
BE = 17  # bán kính trống cho bệ rút 26 x 22 và dốc lên
XA_NHIN = 260  # địch xa hơn thì coi như không thấy


def thay(chan, a, b):
    """Số chỗ địch b nhìn thấy điểm a trong XA_NHIN."""
    n = 0
    for x, z in b:
        L = math.dist(a, (x, z))
        if L < XA_NHIN:
            t = np.linspace(0.02, 0.98, int(L))
            p, q = (a[1] + (z - a[1]) * t - base.OZ).astype(int), (a[0] + (x - a[0]) * t - base.OX).astype(int)
            n += not chan[p, q].any()
    return n


def main(pkl, lop, ra):
    M = pickle.load(open(pkl, "rb"))
    L = dl.Luoi(M)
    G = json.load(open(lop))["noi"]
    E, F = (np.array([d for n in G if (n["loai"] == "poi") == k for g in n["nhom"] for c in g["cho"] for d in c["diem"]]) for k in (True, False))
    roi = M["cay"] + M["da"]
    khu = [i for p in M["P"] + M["C"] for i in p.items] + [i for v in M["V"] for i in v["mon"]]
    chan = don.chan_nhin(L.flat, khu + roi)
    trong = don.thong(L.flat, khu, S)  # khoảng trống nếu dọn cây và đá rời
    X = np.array([(i["x"], i["z"]) for i in roi])
    nuoc = nd.distance_transform_edt(~M["B"]["water"]).repeat(S, 0).repeat(S, 1)
    song = {c["z"] < 0: c["x"] for c in M["B"]["frame"]["cau"]}

    def bo(x, z):  # bờ tây hay đông của sông và hồ
        return "tay" if x < np.interp(z, [-551, -160, 752], [song[True], 2360, song[False]]) else "dong"

    a, b = np.nonzero(L.toi[::6, ::6])
    a, b = a * 6, b * 6
    x, z = (b + 0.5) / S + base.OX, (a + 0.5) / S + base.OZ
    q = np.c_[x, z]
    kd, kf = dl.xa(q, E), dl.xa(q, F)
    dg = L.duong[a, b]
    B = np.array([bo(*p) for p in q])
    Gr, idx = graph(L.toi, S)
    o = np.argwhere(idx >= 0)[:, ::-1] + 0.5 + (base.OX, base.OZ)

    def chon(ok, diem, mat, tranh=()):
        """Mỗi bờ ba điểm khuất mắt địch, bộ ba cách xa nhau nhất cộng điểm từng chỗ."""
        ra_ = []
        for ben in ("tay", "dong"):
            m = np.nonzero(ok & (B == ben) & ((dl.xa(q, list(tranh)) > 200) if len(tranh) else True) & ((dl.xa(q, ra_) > 250) if ra_ else True))[0]
            o_ = {}
            for i in m[np.argsort(-diem[m])]:  # mỗi ô 50 stud giữ chỗ tốt nhất mà không địch nào nhìn thấy
                k = (int(q[i, 0] // 50), int(q[i, 1] // 50))
                if k not in o_ and thay(chan, q[i], mat) == 0:
                    o_[k] = i
            u = np.array(list(o_.values()))
            print(ben, "ô đạt", len(m), "chỗ khuất", len(u), [tuple(map(int, q[i])) for i in u] if len(u) < 30 else "")
            k = np.hypot(q[u, None, 0] - q[None, u, 0], q[u, None, 1] - q[None, u, 1])
            t = max(itertools.combinations(range(len(u)), 3), key=lambda t: min(k[t[0], t[1]], k[t[0], t[2]], k[t[1], t[2]]) + 0.6 * diem[u[list(t)]].sum())
            ra_ += sorted((tuple(map(float, q[u[n]])) for n in t), key=lambda p: p[1])
        return ra_

    dung = L.d[a, b]
    ria = np.abs(z - 0) * 0.02 + np.abs(x - 2390) * 0.03  # ưu tiên gần rìa map
    don_ = np.array([(np.hypot(X[:, 0] - u, X[:, 1] - w) < BE + 2).sum() for u, w in q])
    R = chon((kd >= XA_RUT) & (kf >= XA_BOC) & (trong[a, b] > BE) & (dg > 18) & (dg < 130) & (nuoc[a, b] > BE + 6), ria - don_ * 3 - np.abs(dg - 35) * 0.2, E)  # chỉ cần khuất lính của POI
    V = chon((kd >= XA_VAO) & (kf >= XA_BOC) & (dung > 4) & (dg > 12) & (dg < 70) & (nuoc[a, b] > 14), ria - np.abs(dg - 30) * 0.2 + np.minimum(kf, 150) * 0.2, np.r_[E, F], R)
    duong = np.argwhere(M["B"]["road"] > 0)[:, ::-1] + 0.5 + (base.OX, base.OZ)
    kq = dict(vao=[], rut=[])
    dR = np.array([dijkstra(Gr, directed=False, indices=int(((o - r) ** 2).sum(1).argmin()))[[int(((o - v) ** 2).sum(1).argmin()) for v in V]] for r in R]) / S
    for n, r in enumerate(R):
        i = int(((q - r) ** 2).sum(1).argmin())
        kq["rut"].append(dict(ma="R%d" % (n + 1), x=r[0], z=r[1], bo=bo(*r), dich=round(float(kd[i])), boc=round(float(kf[i])), duong=round(float(dg[i])), trong=round(float(dung[i]), 1), don=int(don_[i])))
    for n, v in enumerate(V):
        i = int(((q - v) ** 2).sum(1).argmin())
        kia = sorted((k for k in range(len(R)) if bo(*R[k]) != bo(*v)), key=lambda k: -dR[k, n])
        kq["vao"].append(dict(ma="V%d" % (n + 1), x=v[0], z=v[1], bo=bo(*v), dich=round(float(kd[i])), boc=round(float(kf[i])), duong=round(float(dg[i])),
                              nhin=[round(float(c), 1) for c in duong[((duong - v) ** 2).sum(1).argmin()]], trong=round(float(dung[i]), 1), mo=[kia[0] + 1, kia[1] + 1], di=[round(float(dR[k, n])) for k in kia]))
    con = [i for i, p in zip(roi, X) if min(math.dist(p, r) for r in R) >= BE + 2]
    chan2 = don.chan_nhin(L.flat, khu + con)  # dọn cây quanh bệ rút rồi vẫn phải khuất
    for m, p in [(E, r) for r in R] + [(np.r_[E, F], v) for v in V]:
        assert thay(chan2, p, m) == 0, ("lộ sau khi dọn", p)
    json.dump(kq, open(ra, "w"), ensure_ascii=False, indent=1)
    for k in kq["vao"] + kq["rut"]:
        print(k)


if __name__ == "__main__":
    main(*sys.argv[1:4])
