"""Đo lại mặt bằng đã xuất: túi đất kín, đồ lún sàn, đường nhìn dài, đồi có chặn đạn không, số khối. Có lỗi thì thoát với mã 1.

    python3 kiem/do_bo_cuc.py TONG.pkl
"""
import json
import math
import os
import pickle
import sys

import numpy as np
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "bo-cuc"), os.path.join(HERE, "..", "bo-cuc", "poi")]
import base  # noqa: E402
import don  # noqa: E402
import lib  # noqa: E402

HIEN, AN = 8500, 5500  # ngân sách khối nhìn thấy và khối vô hình, số tạm


def main(pkl):
    M = pickle.load(open(pkl, "rb"))
    d = json.load(open(os.path.join(HERE, "..", "dung", "du-lieu", "dung.json")))
    flat, loi = M["flat"], []
    khu = [i for p in M["P"] + M["C"] for i in p.items]
    mon = khu + [i for v in M["V"] for i in v["mon"]] + M["cay"] + M["da"]

    _, _, tui = don.tui(don.thong(flat, mon))
    print("túi đất kín từ %d stud vuông:" % don.TUI, len(tui), [q[2:] for q in tui])
    loi += ["túi đất kín"] * len(tui)

    lun = 0
    for p in M["P"]:
        san = [i for i in p.items if i["name"] in lib.MAT_SAN]
        for i in p.items:
            if i["name"].startswith(lib.KHONG_NANG) or i["y"] > 4 or i["y"] < 0 or i in san:
                continue
            can = max([s["y"] + lib.MAT_SAN[s["name"]] for s in san if lib.trong_hop(s, i["x"], i["z"])], default=0)
            lun += i["y"] < can - (0.4 if i["name"] == "bed" else 0.1)  # gốc model giường nằm dưới chân giường 0,3
    print("đồ lún vào sàn:", lun)
    loi += ["đồ lún sàn"] * lun

    r = don.tia(M["B"], don.chan_nhin(flat, mon))
    xa = {}
    for x, z, _, L in r:
        xa[x, z] = max(xa.get((x, z), 0), L)
    v = np.array(list(xa.values()))
    print("đường nhìn dọc đường: %d điểm, xa nhất mỗi điểm trung vị %d, dài nhất %d, trên %d: %d" % (len(v), np.median(v), v.max(), don.XA, (r[:, 3] > don.XA).sum()))
    if (r[:, 3] > don.XA).sum() > 3 or v.max() > don.XA + 50:  # một hai khe hẹp qua đầu cầu không còn chỗ đặt vật chắn
        loi.append("đường nhìn quá dài")

    cao = don.cao_dat(flat.shape)
    khoi = np.zeros(flat.shape, bool)
    for a, b, c, e, _ in d["chan"]:
        t = np.linspace(0, 1, max(2, int(math.dist((a, b), (c, e)) * 2)))
        i, j = (b + (e - b) * t - base.OZ).astype(int), (a + (c - a) * t - base.OX).astype(int)
        m = (i >= 0) & (j >= 0) & (i < flat.shape[0]) & (j < flat.shape[1])
        khoi[i[m], j[m]] = True
    khoi = nd.binary_dilation(khoi)
    rng = np.random.default_rng(3)
    q = np.argwhere(flat)[rng.integers(0, flat.sum(), 6000)]
    tong, lot = 0, []
    for (a, b), (c, e) in zip(q[::2], q[1::2]):
        L = math.hypot(c - a, e - b)
        if 40 < L < 400:
            t = np.linspace(0, 1, int(L))
            i, j = (a + (c - a) * t).astype(int), (b + (e - b) * t).astype(int)
            if (cao[i, j] > 6).any():
                tong += 1
                if not khoi[i, j].any():
                    lot.append((int(b + base.OX), int(a + base.OZ), int(e + base.OX), int(c + base.OZ)))
    print("phát bắn thử qua đồi cao hơn 6: %d, lọt: %d" % (tong, len(lot)), lot[:6])
    loi += ["đạn xuyên đồi"] * len(lot)

    n = [i for k in d["phan"].values() for i in k]
    goc = sum(1 for i in n if i[4] < 0.5 and i[0].startswith(("tree_", "pine_", "bamboo")) and not d["tan"].get(i[0], {"duoi": 9})["duoi"] < 1)
    tan = sum(1 for i in n if i[0] in d["tan"] and i[4] < d["tan"][i[0]]["cao"])
    an = len(d["tuong"]) + len(d["chan"]) + goc + tan + 4
    print("khối nhìn thấy %d (ngân sách %d), vô hình %d (ngân sách %d): biên %d, đồi %d, gốc cây %d, tán %d" % (len(n), HIEN, an, AN, len(d["tuong"]), len(d["chan"]), goc, tan))
    loi += ["quá số khối"] * ((len(n) > HIEN) + (an > AN))
    print("TỔNG LỖI", len(loi))
    return bool(loi)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
