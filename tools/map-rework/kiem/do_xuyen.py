"""Dò món đâm xuyên nhau trên cả map, theo hình thật của model, và đồ trong nhà lún vào sàn.

    MAP_KIT_BLEND=<thư mục .blend> python3 -I do_xuyen.py ra.json

Hòm lấy từ lớp game (lop-game/lop_game.json, theo khối bao kể cả nắp lúc mở, và cả mẫu cấp 4 ở chỗ ứng viên) và có cả đồ của sáu trạm rút (tram.py).

Hai món bị tính là đâm xuyên khi lưới của chúng cắt nhau và phần ăn vào nhau (theo hộp bao đã xoay) sâu từ 0,3 stud trở lên.
Cây với đá chỉ xét gốc cây (tán chạm vách đá là bình thường), món đứng trên ruộng hay đặt trên mặt bàn không tính.
Những cặp vốn phải ghép vào nhau (tường, sàn, mái, rào, cầu, ray, bến) và đá với đá thì bỏ qua.
"""
import collections
import glob
import json
import math
import os
import sys

sys.path.insert(0, os.environ.get("BPY_DIR", "."))
import bpy  # noqa: E402
import numpy as np  # noqa: E402
from mathutils.bvhtree import BVHTree  # noqa: E402
from scipy.spatial import cKDTree  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
LG = os.path.join(HERE, "..", "lop-game")
sys.path.insert(0, LG)
import hom_mau  # noqa: E402
import tram  # noqa: E402

LOP = ("hòm ", "trạm ")
SAU = 0.3
GHEP = ("wall_", "fwall", "post_", "fpost", "floor", "ffloor", "roof", "saw_roof", "truss", "door_leaf", "boards", "fence", "dock_", "bridge", "rail_", "wagon_rail",
        "dam_", "gate", "stall_", "awning", "step", "field_rows", "crop", "gearbig", "lily", "pipe_")
DA = ("rock_", "cliff_")
NHO = ("bush_", "fern", "grass_", "flower_", "reed")  # cây cỏ mềm chạm nhau hay chạm cây là bình thường


def nap():
    s = {}
    for f in sorted(glob.glob(os.path.join(os.environ["MAP_KIT_BLEND"], "*.blend"))):
        with bpy.data.libraries.load(f) as (x, y):
            y.objects = list(x.objects)
        for o in y.objects:
            if o is None or o.type != "MESH" or o.name.startswith("dat_"):
                continue
            n = o.name.split(".")[0]
            if n not in s:
                o.data.calc_loop_triangles()
                s[n] = (np.array([v.co for v in o.data.vertices]), np.array([t.vertices for t in o.data.loop_triangles]))
    for m in hom_mau.MAU:
        s[m] = tuple(map(np.array, hom_mau.khoi(m)))
    return s


def lop_game():
    """Hòm (mỗi hòm một phần: mẫu cấp 3 và mẫu cấp 4 thay nhau ở một chỗ) và đồ hai mặt của từng trạm rút, theo mẫu [tên, x, z, quay, y]."""
    ra = []
    for noi in json.load(open(os.path.join(LG, "lop_game.json")))["noi"]:
        for i, h in enumerate(noi["hom"]):
            ds = [[h["mon"], h["x"], h["z"], h["rot"], h["y"]]]
            if h.get("ket"):
                ds.append([h["ketmon"], *h["ket"], h["rot"], h["y"]])
            ra.append(("hòm %s %d" % (noi["ma"], i), ds))
    for t in json.load(open(os.path.join(LG, "tram.json"))):
        ds = [[m[0], *tram.ra_map(t, m[1], m[2]), m[3] + t["quay"], 0.0] for m in tram.RIENG + tram.KHAC if m[0] not in ("san_dat", "vong_rut")]
        ra.append(("trạm " + t["ma"], ds))
    return ra


def sau_hop(a, b):
    """Độ ăn vào nhau nhỏ nhất của hai hộp xoay quanh trục đứng, cả chiều cao."""
    d = min(a["hi"], b["hi"]) - max(a["lo"], b["lo"])
    for r in (a["r"], a["r"] + math.pi / 2, b["r"], b["r"] + math.pi / 2):
        u = np.array([math.cos(r), math.sin(r)])
        p, q = a["g"] @ u, b["g"] @ u
        d = min(d, min(p.max(), q.max()) - max(p.min(), q.min()))
        if d <= 0:
            return 0.0
    return float(d)


def main(ra):
    s = nap()
    j = json.load(open(os.path.join(HERE, "..", "dung", "du-lieu", "dung.json")))
    co = j["co"]
    mon = []
    for phan, ds in list(j["phan"].items()) + lop_game():
        for m in ds:
            n, x, z, rot, y = m[:5]
            v = s[n][0] * co.get(n, 1)
            r = math.radians(rot)
            c, k = math.cos(r), math.sin(r)
            x0, y0, z0 = v.min(0)
            x1, y1, z1 = v.max(0)
            g = np.array([(x + a * c - b * k, -z + a * k + b * c) for a in (x0, x1) for b in (y0, y1)])
            mon.append(dict(p=phan, m=m[:5], n=n, r=r, g=g, lo=y + z0, hi=y + z1, c=g.mean(0), R=float(np.hypot(*(g - g.mean(0)).T).max())))
    cay = {}

    def bvh(i):
        if i not in cay:
            q = mon[i]
            v, t = s[q["n"]]
            v = v * co.get(q["n"], 1)
            c, k = math.cos(q["r"]), math.sin(q["r"])
            w = np.stack([q["m"][1] + v[:, 0] * c - v[:, 1] * k, -q["m"][2] + v[:, 0] * k + v[:, 1] * c, q["m"][4] + v[:, 2]], 1)
            cay[i] = BVHTree.FromPolygons(w.tolist(), t.tolist())
        return cay[i]

    kd = cKDTree(np.array([q["c"] for q in mon]))
    lon = max(q["R"] for q in mon)
    ket = []
    for a, b in sorted(kd.query_pairs(2 * lon)):
        p, q = mon[a], mon[b]
        if np.hypot(*(p["c"] - q["c"])) > p["R"] + q["R"]:
            continue
        if p["p"] == q["p"] and p["p"].startswith(LOP):
            continue  # hai bản thay nhau ở cùng một chỗ, đồ trong một trạm
        gp, gq = p["n"].startswith(GHEP), q["n"].startswith(GHEP)
        if (gp and gq) or (p["n"].startswith(DA) and q["n"].startswith(DA)):
            continue
        if p["n"].startswith(NHO) or q["n"].startswith(NHO):
            if not (p["n"].startswith(DA) or q["n"].startswith(DA)):
                continue
        tan = ("tree_", "pine_", "bamboo")
        if p["n"].startswith(tan) and q["n"].startswith(tan):
            continue
        if "field_rows" in (p["n"], q["n"]) or (("workbench" in (p["n"], q["n"])) and max(p["lo"], q["lo"]) > 2.5):
            continue
        for u, w in ((a, b), (b, a)):
            if mon[u]["n"].startswith(tan) and mon[w]["n"].startswith(DA):
                m = mon[u]["m"]
                if not bvh(w).ray_cast((m[1], -m[2], 60), (0, 0, -1), 60 - m[4])[0]:
                    break
        else:
            u = None
        if u is not None:
            continue
        d = sau_hop(p, q)
        if d < SAU or not bvh(a).overlap(bvh(b)):
            continue
        ket.append(dict(a=p["n"], b=q["n"], pa=p["p"], pb=q["p"], sau=round(d, 2), ta=p["m"][1:3], tb=q["m"][1:3]))
    ket.sort(key=lambda k: -k["sau"])
    json.dump(ket, open(ra, "w"), ensure_ascii=False)
    dem = collections.Counter(tuple(sorted((k["a"], k["b"]))) for k in ket)
    print("đâm xuyên:", len(ket), "cặp,", len(dem), "loại")
    for k, n in dem.most_common():
        e = next(q for q in ket if tuple(sorted((q["a"], q["b"]))) == k)
        print("  %3d  %s x %s  sâu %.1f  %s %s" % (n, *k, e["sau"], e["pa"], e["ta"]))


if __name__ == "__main__":
    main(sys.argv[-1])
