"""Chọn 6 điểm vào và 6 điểm rút sau khi đã đặt lính và hòm (câu 47 C). Mọi số ở đây là TẠM.

    python3 lop-game/dat_vao_rut.py TONG.pkl lop-game/lop_game.json lop-game/vao_rut.json

Bước 1 lọc mọi chỗ đủ an toàn (xa địch, khuất mắt, đủ trống, gần đường). Bước 2 đo đường đi bộ từ từng chỗ tới 17 POI
và qua hai cầu. Bước 3 tìm bộ 3 + 3 điểm mỗi bờ có tổng điểm trừ thấp nhất: xem `diem_tru`. Mỗi điểm vào mở hai điểm
rút ở bờ bên kia: xa nhất và tầm trung theo đường đi bộ (D-103).
"""
import itertools
import json
import math
import pickle
import sys
from concurrent.futures import ProcessPoolExecutor
from functools import partial

import numpy as np
from scipy import ndimage as nd
from scipy.sparse.csgraph import dijkstra

import dat_linh as dl
import base
import don
from loi_di import graph

S = dl.S
XA_VAO, XA_RUT = 150, 110  # cách chỗ lính của POI (trận nào cũng có)
XA_BOC = 80  # cách trại, ổ, toán đường, nhóm rừng (mỗi trận một phần; lúc bốc còn tránh điểm vào 150 stud)
XA_LO = 180  # điểm rút xa lính POI chừng này thì được phép lộ
BE = 17  # bán kính trống cho bệ rút 26 x 22 và dốc lên
XA_NHIN = 260  # địch xa hơn thì coi như không thấy
NONG = ("P01", "P05", "P07", "P08", "P11", "P14", "P15")
VONG = 45  # vòng quanh điểm rút để đo tới được từ mấy phía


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


def tu(Gr, n):
    return dijkstra(Gr, directed=False, indices=n)


def do(M, G):
    """Bước 1 và 2: trả về số đo của mọi chỗ đạt điều kiện (V: điểm vào, R: điểm rút)."""
    L = dl.Luoi(M)
    E, F = (np.array([d for n in G if (n["loai"] == "poi") == k for g in n["nhom"] for c in g["cho"] for d in c["diem"]]) for k in (True, False))
    roi = M["cay"] + M["da"]
    khu = [i for p in M["P"] + M["C"] for i in p.items] + [i for v in M["V"] for i in v["mon"]]
    chan = don.chan_nhin(L.flat, khu + roi)
    trong = don.thong(L.flat, khu, S)  # khoảng trống nếu dọn cây và đá rời
    X = np.array([(i["x"], i["z"]) for i in roi])
    nuoc = nd.distance_transform_edt(~M["B"]["water"]).repeat(S, 0).repeat(S, 1)
    cau = M["B"]["frame"]["cau"]
    song = {c["z"] < 0: c["x"] for c in cau}
    a, b = np.nonzero(L.toi[::6, ::6])
    a, b = a * 6, b * 6
    q = np.c_[(b + 0.5) / S + base.OX, (a + 0.5) / S + base.OZ]
    kd, kf, dg, dung = dl.xa(q, E), dl.xa(q, F), L.duong[a, b], L.d[a, b]
    cay = np.array([(np.hypot(X[:, 0] - u, X[:, 1] - w) < BE + 2).sum() for u, w in q])
    ok_r = (kd >= XA_RUT) & (kf >= XA_BOC) & (trong[a, b] > BE) & (dg > 18) & (dg < 130) & (nuoc[a, b] > BE + 6)
    ok_v = (kd >= XA_VAO) & (kf >= XA_BOC) & (dung > 4) & (dg > 12) & (dg < 70) & (nuoc[a, b] > 14)

    def loc(ok, diem, mat, lo=1e9):  # mỗi ô 60 stud giữ chỗ tốt nhất mà không địch nào nhìn thấy
        r = {}
        for i in np.nonzero(ok)[0][np.argsort(-diem[ok])]:
            k = tuple((q[i] // 60).astype(int))
            if k not in r and (kd[i] >= lo or thay(chan, q[i], mat) == 0):
                r[k] = i
        return np.array(list(r.values()))

    R = loc(ok_r, -cay * 3 - np.abs(dg - 35) * 0.2, E, XA_LO)
    V = loc(ok_v, np.minimum(kf, 150) * 0.2 - np.abs(dg - 30) * 0.2, np.r_[E, F])
    Gr, idx = graph(L.toi, S)
    o = np.argwhere(idx >= 0)[:, ::-1] + 0.5 + (base.OX, base.OZ)

    def nut(p):
        return int(((o - p) ** 2).sum(1).argmin())

    # quãng tới POI: tới mép khu gần nhất; mọi đường sang bờ kia đều qua một trong hai cầu
    khu_nut = [np.unique([nut(c) for z in p.zones for c in z["poly"]]) for p in M["P"]]
    toi_poi = np.array([dijkstra(Gr, directed=False, indices=n, min_only=True) for n in khu_nut]) / S
    qua = [dijkstra(Gr, directed=False, indices=nut((c["x"], c["z"])), return_predecessors=True) for c in cau]
    mat_poi = [nd.distance_transform_edt(~base.poly_mask(M["flat"].shape, [z["poly"] for z in p.zones])) for p in M["P"]]

    def duong(k, n):
        w = [n]
        while qua[k][1][w[-1]] >= 0:
            w.append(qua[k][1][w[-1]])
        return o[w]

    def ghe(p):  # các POI nằm trong 60 stud quanh đường đi
        r, c = (p[:, 1] - base.OZ).astype(int), (p[:, 0] - base.OX).astype(int)
        return {i for i, g in enumerate(mat_poi) if g[r, c].min() < 60}

    ra = {}
    for t, id_ in (("V", V), ("R", R)):
        n_ = [nut(q[i]) for i in id_]
        di = [[duong(k, n) for k in (0, 1)] for n in n_]
        goc = np.linspace(0, 2 * np.pi, 72, endpoint=False)
        vong = np.array([L.toi[((q[i, 1] + VONG * np.sin(goc) - base.OZ) * S).astype(int), ((q[i, 0] + VONG * np.cos(goc) - base.OX) * S).astype(int)].mean() for i in id_])
        if t == "R":
            with ProcessPoolExecutor(4) as ex:  # quãng giữa các điểm rút với nhau
                kho = np.array(list(ex.map(partial(tu, Gr), n_, chunksize=4)))[:, n_] / S
        ra[t] = dict(q=q[id_], bo=(q[id_, 0] > np.interp(q[id_, 1], [-551, -160, 752], [song[True], 2360, song[False]])).astype(int), kd=kd[id_], kf=kf[id_], dg=dg[id_],
                     trong=dung[id_], cay=cay[id_], vong=vong, cau=np.array([[qua[k][0][n] for k in (0, 1)] for n in n_]) / S, poi=toi_poi[:, n_].T, di=di, ghe=[[ghe(p) for p in u] for u in di])
    ra["R"]["giua"] = kho
    # dọn cây và đá quanh bệ rút xong thì các điểm vào có còn khuất không
    ra["khuat"] = lambda r, v: [thay(don.chan_nhin(L.flat, khu + [i for i, p in zip(roi, X) if min(math.dist(p, c) for c in r) >= BE + 2]), p, np.r_[E, F]) for p in v]
    ra["duong"] = np.argwhere(M["B"]["road"] > 0)[:, ::-1] + 0.5 + (base.OX, base.OZ)
    return ra


def ngoai(x, lo, hi=1e9):
    """x nằm ngoài khoảng [lo, hi] bao nhiêu."""
    return np.maximum(0, lo - x) + np.maximum(0, x - hi)


class Cham:
    """Điểm trừ của một bộ (3 tây + 3 đông) điểm vào và điểm rút."""

    def __init__(self, V, R, ma):
        self.V, self.R, self.ma = V, R, ma
        nong = np.array([m in NONG for m in ma])
        d = V["cau"][:, None] + R["cau"][None]
        self.D, self.K = d.min(2), d.argmin(2)
        gan = np.sort(V["poi"], 1)
        # điểm vào: POI đầu tiên cách 180 đến 420, POI thứ hai trong 750, không sát POI nóng
        self.pV = ngoai(gan[:, 0], 180, 420) / 60 + ngoai(gan[:, 1], 0, 750) / 100 + ngoai(V["poi"][:, nong].min(1), 280) / 60 + (V["kf"] < 110)
        # điểm rút: gần đường, tới được từ nhiều phía, ít phải dọn cây, không sát POI, không sát cầu
        self.pR = ngoai(R["dg"], 18, 50) / 15 + ngoai(R["vong"], 0.6) * 10 + R["cay"] * 0.4 + ngoai(R["poi"].min(1), 150, 450) / 60 + ngoai(R["cau"].min(1), 220) / 40
        self.so = np.array([[len(self.qua(v, r)) for r in range(len(R["kd"]))] for v in range(len(V["kd"]))])
        self.lech = V["poi"][:, None] + R["poi"][None] - self.D[..., None]  # đi lệch bao nhiêu stud để ghé từng POI
        self.muc = np.where(nong, 500, 900)
        xa = lambda A, B: np.hypot(*(A["q"][:, None] - B["q"][None]).transpose(2, 0, 1))  # noqa: E731
        self.vv, self.rr, self.vr = xa(V, V), xa(R, R), xa(V, R)
        self.kho = [[np.nonzero(A["bo"] == b)[0] for b in (0, 1)] for A in (V, R)]

    def qua(self, v, r):
        k = self.K[v, r]
        return self.V["ghe"][v][k] | self.R["ghe"][r][k]

    def mo(self, v, rs):
        return sorted(rs, key=lambda r: -self.D[v, r])[:2]

    def chung(self, v, a, b):
        """Phần đường tới b nằm trên đường tới a: 1 là tiện đường hoàn toàn, chọn điểm rút nào cũng như nhau."""
        if self.K[v, a] != self.K[v, b]:
            return 0.0
        return float(np.clip((self.D[v, a] + self.D[v, b] - self.R["giua"][a, b]) / 2 / self.D[v, b], 0, 1))

    def diem_tru(self, vs, rs):
        c = self.pV[vs].sum() + self.pR[rs].sum()
        lan, xa, vua, lech = np.zeros(6), [], [], np.full(len(self.ma), 1e9)
        for n, v in enumerate(vs):
            a, b = self.mo(v, rs[3:] if n < 3 else rs[:3])
            lan[rs.index(a)] += 1
            lan[rs.index(b)] += 1
            xa.append(self.D[v, a])
            vua.append(self.D[v, b])
            lech = np.minimum(lech, np.minimum(self.lech[v, a], self.lech[v, b]))
            c += 8 * self.chung(v, a, b)  # hai đường ra phải là hai lựa chọn khác nhau
            # tầm trung bằng 50 đến 78% quãng xa nhất; hai điểm rút cách nhau; đường ra đi qua vài POI
            c += ngoai(vua[-1] / xa[-1], 0.5, 0.78) * 20 + ngoai(self.rr[a, b], 650) / 80 + ngoai(self.so[v, a], 3, 6) + ngoai(self.so[v, b], 2, 5)
        xa, vua = np.array(xa), np.array(vua)
        c += (np.std(xa) + np.std(vua)) / 80 + ngoai(xa, 2300, 3000).sum() / 100 + ngoai(vua, 1350, 2000).sum() / 100  # công bằng giữa các điểm vào
        c += np.maximum(0, lech - self.muc).sum() / 100  # POI nào cũng có trận ghé được
        c += ((lan == 0) * 6 + (lan == 1) * 0.5 + (lan == 3) * 0.7 + (lan > 3) * 3).sum()
        for A, W, lo in ((vs, self.vv, 650), (rs, self.rr, 600)):  # rải đều
            for i, j in itertools.combinations(range(6), 2):
                c += max(0, (lo if (i < 3) == (j < 3) else 420) - W[A[i], A[j]]) / 60
        return c + np.maximum(0, 300 - self.vr[np.ix_(vs, rs)]).sum() / 60

    def tim(self, hat, buoc=9000):
        """Luyện kim mô phỏng: đổi từng điểm một, nguội dần."""
        g = np.random.default_rng(hat)
        st = [[int(x) for b in (0, 1) for x in g.choice(self.kho[t][b], 3, replace=False)] for t in (0, 1)]
        c = self.diem_tru(*st)
        nhat = (c, st)
        for n in range(buoc):
            t, i = int(g.integers(2)), int(g.integers(6))
            x = int(g.choice(self.kho[t][i // 3]))
            if x in st[t]:
                continue
            moi = [list(st[0]), list(st[1])]
            moi[t][i] = x
            c2 = self.diem_tru(*moi)
            if c2 < c or g.random() < np.exp((c - c2) / (4 * (1 - n / buoc) + 0.05)):
                st, c = moi, c2
                nhat = min(nhat, (c, st), key=lambda k: k[0])
        return nhat


def main(pkl, lop, ra):
    M = pickle.load(open(pkl, "rb"))
    T = do(M, json.load(open(lop))["noi"])
    V, R = T["V"], T["R"]
    C = Cham(V, R, [p.id for p in M["P"]])
    print("chỗ đạt:", len(V["kd"]), "điểm vào,", len(R["kd"]), "điểm rút")
    with ProcessPoolExecutor(4) as ex:
        kq = sorted(ex.map(C.tim, range(16)), key=lambda t: t[0])
    print("điểm trừ các lần tìm:", [round(float(k[0]), 1) for k in kq])
    xep = lambda A, s: [i for b in (s[:3], s[3:]) for i in sorted(b, key=lambda i: A["q"][i][1])]  # noqa: E731
    vs, rs = xep(V, kq[0][1][0]), xep(R, kq[0][1][1])
    lo = T["khuat"](R["q"][rs], V["q"][vs])
    assert not any(lo), ("điểm vào lộ sau khi dọn cây", lo)
    ten = lambda s: [C.ma[i] for i in sorted(s)]  # noqa: E731
    f = lambda x: round(float(x), 2)  # noqa: E731
    ra_ = dict(vao=[], rut=[])
    for n, v in enumerate(vs):
        mo = C.mo(v, rs[3:] if n < 3 else rs[:3])
        gan = V["poi"][v].argsort()[:2]
        ra_["vao"].append(dict(ma="V%d" % (n + 1), x=f(V["q"][v][0]), z=f(V["q"][v][1]), nhin=[f(c) for c in T["duong"][((T["duong"] - V["q"][v]) ** 2).sum(1).argmin()]],
                               dich=round(float(V["kd"][v])), boc=round(float(V["kf"][v])), gan=[[C.ma[i], round(float(V["poi"][v][i]))] for i in gan],
                               mo=[rs.index(r) + 1 for r in mo], chung=f(C.chung(v, *mo)), di=[round(float(C.D[v, r])) for r in mo], qua=[ten(C.qua(v, r)) for r in mo],
                               duong=[[[round(float(c)) for c in p] for p in np.r_[V["di"][v][C.K[v, r]], R["di"][r][C.K[v, r]][::-1]][::12]] for r in mo]))
    for n, r in enumerate(rs):
        ra_["rut"].append(dict(ma="R%d" % (n + 1), x=f(R["q"][r][0]), z=f(R["q"][r][1]), dich=round(float(R["kd"][r])), boc=round(float(R["kf"][r])), duong=round(float(R["dg"][r])),
                               vong=f(R["vong"][r]), don=int(R["cay"][r]), gan=[C.ma[R["poi"][r].argmin()], round(float(R["poi"][r].min()))]))
    with open(ra, "w") as t:
        t.write('{"vao": [\n' + ",\n".join(json.dumps(k, ensure_ascii=False) for k in ra_["vao"]) + '\n], "rut": [\n' + ",\n".join(json.dumps(k, ensure_ascii=False) for k in ra_["rut"]) + "\n]}\n")
    for k in ra_["vao"] + ra_["rut"]:
        print({a: b for a, b in k.items() if a != "duong" or k["ma"][0] == "R"})


if __name__ == "__main__":
    main(*sys.argv[1:4])
