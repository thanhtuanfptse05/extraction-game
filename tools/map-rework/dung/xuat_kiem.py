"""Danh sách đường đi để đo lại trong Studio bằng thân người thật. python3 xuat_kiem.py TONG.pkl kiem.json

kiem.json: {cua: [[nhà, x1, z1, x2, z2]], tuyen: [[tên, [[x, z], ...]]], tia: [[x1, z1, x2, z2]]}
  cua    đi thẳng qua từng cửa, 5 stud mỗi bên
  tuyen  từ ngã đường giữa map tới từng phòng, từng nhóm lính, từng trại và ổ quái
"""
import json
import os
import pickle
import sys

import numpy as np
from scipy import ndimage as nd
from scipy.sparse.csgraph import dijkstra

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "bo-cuc"))
import base  # noqa: E402
import lib  # noqa: E402
from loi_di import graph  # noqa: E402

HUONG = {"N": (0, -1), "S": (0, 1), "W": (-1, 0), "E": (1, 0)}


def rut(q, thong):
    """Bỏ các điểm giữa khi đi thẳng vẫn thoáng."""
    ra, i = [q[0]], 0
    while i < len(q) - 1:
        j = min(len(q) - 1, i + 60)
        while j > i + 1:
            t = np.linspace(q[i], q[j], int(np.hypot(*(q[j] - q[i])) * 2) + 2)
            a = (t - (base.OX, base.OZ)).astype(int)
            if thong[a[:, 1], a[:, 0]].all():
                break
            j -= 1
        ra.append(q[j])
        i = j
    return [[round(float(v), 1) for v in p] for p in ra]


M = pickle.load(open(sys.argv[1], "rb"))
vat = [i for v in M["V"] for i in v["mon"]] + M["cay"] + M["da"]
cau = [dict(name="bridge_rail", x=c["x"] + s * 16.9, z=c["z"] + t * c["long"] / 2, rot=0, y=0.0) for c in M["B"]["frame"]["cau"] for s in (-1, 1) for t in (-1, 1)]
di = M["flat"] & ~M["occ"] & ~base.poly_mask(M["flat"].shape, [r for i in vat + cau for r in lib.rects(i)])
zz, xx = np.mgrid[:di.shape[0], :di.shape[1]] + 0.5
for i in M["cay"]:  # tán thông thấp cũng chặn người
    if i["name"] in lib.TAN:
        r = lib.TAN[i["name"]][1] + 0.6  # lưới 1 stud và góc người hộp 2 x 1
        a, b = int(i["z"] - base.OZ), int(i["x"] - base.OX)
        o = (slice(max(0, a - 9), a + 10), slice(max(0, b - 9), b + 10))
        di[o] &= np.hypot(xx[o] + base.OX - i["x"], zz[o] + base.OZ - i["z"]) > r
thong = nd.distance_transform_edt(np.pad(di, 1))[1:-1, 1:-1] > 1.6
thong &= nd.distance_transform_edt(M["flat"]) > 3.2  # tường giới hạn đi tắt qua các góc nhỏ của mép đồi
G, idx = graph(np.repeat(np.repeat(thong, 2, 0), 2, 1), 2)
G.data = G.data / 2
ij = np.argwhere(idx >= 0)
diem = ij[:, ::-1] + (base.OX + 0.5, base.OZ + 0.5)

cua, dich = [], []
for p in M["P"]:
    for h in p.houses:
        f = lib.Frame(h["x"], h["z"], h["rot"])
        for dx, dz, side, _ in h["doors"]:
            n = HUONG[side]
            cua.append([p.id + " " + h["name"]] + [round(float(v), 1) for s in (5, -5) for v in f.pt(dx + n[0] * s, dz + n[1] * s)])
        for ten, a, b, c, d in h["rooms"]:
            dich.append((p.id + " " + h["name"] + " / " + ten, f.pt((a + c) / 2, (b + d) / 2)))
for p in M["P"] + M["C"]:
    for q in p.squads:
        dich.append((p.id + " " + q["role"], q["pts"][0]))

goc = int(((diem - np.mean([d for _, d in dich], 0)) ** 2).sum(1).argmin())
xa, truoc = dijkstra(G, directed=False, indices=goc, return_predecessors=True)
con = np.isfinite(xa)
tuyen, hut = [], []
for ten, d in dich:
    k = np.where(con, ((diem - d) ** 2).sum(1), 1e12)
    e = int(k.argmin())
    if k[e] > 16:
        hut.append([ten, round(float(k[e] ** 0.5), 1)])
    q = [e]
    while q[-1] != goc and len(q) < 220:  # đủ dài để ra tới đường, không lặp lại cả quãng về giữa map
        q.append(int(truoc[q[-1]]))
    tuyen.append([ten, rut(diem[q][::-1], thong)])
json.dump(dict(cua=cua, tuyen=tuyen), open(sys.argv[2], "w"), ensure_ascii=False, separators=(",", ":"))
print("cửa", len(cua), "tuyến", len(tuyen), "không tới:", hut)
