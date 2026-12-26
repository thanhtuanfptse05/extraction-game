"""Quãng đi bộ giữa mọi cặp POI trước và sau khi khép vạt cụt, đi trên đất phẳng có vật chặn. python3 loi_di.py TONG.pkl"""
import pickle
import sys

import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra

import base
import trai


def graph(free, k=4):
    h, w = free.shape[0] // k, free.shape[1] // k
    f = free[:h * k, :w * k].reshape(h, k, w, k).mean((1, 3)) > 0.6
    idx = -np.ones(f.shape, int)
    idx[f] = np.arange(f.sum())
    r, c, v = [], [], []
    for di, dj, L in ((0, 1, k), (1, 0, k), (1, 1, k * 1.4142), (1, -1, k * 1.4142)):
        a = idx[:h - di, max(0, -dj):w - max(0, dj)]
        b = idx[di:, max(0, dj):w - max(0, -dj)]
        m = (a >= 0) & (b >= 0)
        r.append(a[m]); c.append(b[m]); v.append(np.full(m.sum(), L))
    n = int(f.sum())
    return coo_matrix((np.concatenate(v), (np.concatenate(r), np.concatenate(c))), (n, n)).tocsr(), idx


def dist(free, pts, k=4):
    G, idx = graph(free, k)
    ij = np.argwhere(idx >= 0)
    near = [int(((ij * k - (z - base.OZ, x - base.OX)) ** 2).sum(1).argmin()) for x, z in pts]
    return dijkstra(G, directed=False, indices=near)[:, near]


if __name__ == "__main__":
    M = pickle.load(open(sys.argv[1], "rb"))
    B = M["B"]
    P = M["P"]
    ctr = [tuple(np.mean([q for z in p.zones for q in z["poly"]], 0)) for p in P] + [(p.zones[0]["poly"][0]) for p in M["C"]]
    a = dist(B["flat"], ctr)
    b = dist(M["flat"], ctr)
    c = dist(M["flat"] & ~M["occ"], ctr)
    n = len(P)
    ten = [p.id for p in P + M["C"]]
    iu = np.triu_indices(n, 1)
    print("tới được mọi nơi:", np.isfinite(c).all())
    print("quãng đi tăng do khép: trung bình %.1f%%, lớn nhất %.1f%%" % (100 * (b[iu] / a[iu] - 1).mean(), 100 * (b[iu] / a[iu] - 1).max()))
    k = (b / np.maximum(a, 1))[:n, :n]
    for i, j in zip(*np.where(np.triu(k, 1) > 1.08)):
        print(ten[i], ten[j], round(a[i, j]), round(b[i, j]))
    print("đi bộ giữa hai POI gần nhất, tốc độ 16:", {ten[i]: "%s %.0f giây" % (ten[min((j for j in range(n) if j != i), key=lambda j: c[i, j])], min(c[i, j] for j in range(n) if j != i) / 16) for i in range(n)})
    print("P01 tới P15: %.0f stud, %.0f giây đi bộ" % (c[0, 14], c[0, 14] / 16))
