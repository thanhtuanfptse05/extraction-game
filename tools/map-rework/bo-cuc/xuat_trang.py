"""Xuất dữ liệu cho trang mặt bằng tổng: nen.jpg, noi.json (mỗi dòng một nơi), rung.csv, khung-ve.json.

python3 xuat_trang.py TONG.pkl THU_MUC_RA
"""
import json
import math
import os
import pickle
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as nd

import base
import check
import lib
import trai

M = pickle.load(open(sys.argv[1], "rb"))
RA = sys.argv[2]
os.makedirs(RA, exist_ok=True)
B, flat = M["B"], M["flat"]
VUNG = {"P01": "Tây bắc", "P02": "Tây bắc", "P03": "Tây bắc", "P06": "Tây bắc", "P07": "Quanh hồ", "P08": "Quanh hồ", "P10": "Quanh hồ", "P16": "Quanh hồ",
        "P04": "Đông", "P05": "Đông", "P09": "Đông", "P17": "Đông", "P14": "Đông", "P11": "Nam", "P12": "Nam", "P13": "Nam", "P15": "Nam"}


def nen():
    K = 1.5
    z = lambda a: nd.zoom(nd.gaussian_filter(a.astype(np.float32), 1.3), K, order=1)  # noqa: E731
    hill = ~(flat | B["water"])
    d = nd.distance_transform_edt(hill)
    rng = np.random.default_rng(3)
    n = nd.zoom(rng.random((flat.shape[0] // 24 + 2, flat.shape[1] // 24 + 2)), 24, order=1)[:flat.shape[0], :flat.shape[1]]
    h = nd.gaussian_filter(np.minimum(34, d * 0.75) * (0.7 + 0.6 * n), 2)
    gy, gx = np.gradient(h)
    sh = np.clip(1 + (-gx * 0.7 - gy * 0.7) * -0.35, 0.72, 1.22)
    c = lambda r: np.array(r, np.float32)  # noqa: E731
    a = np.ones(z(flat).shape + (3,), np.float32) * c((186, 208, 138))
    w = np.clip((z(hill) - 0.5) * 6 + 0.5, 0, 1)[..., None]
    top = np.clip(z(h) / 40, 0, 1)[..., None]
    a = a * (1 - w) + w * (c((126, 160, 98)) * (1 - top) + c((92, 132, 86)) * top) * z(sh)[..., None]
    w = np.clip((z(B["water"]) - 0.5) * 6 + 0.5, 0, 1)[..., None]
    bo = np.clip(1 - nd.distance_transform_edt(B["water"]) / 14, 0, 1)
    a = a * (1 - w) + w * (c((74, 158, 186)) * (1 - z(bo)[..., None] * .35) + c((190, 226, 226)) * z(bo)[..., None] * .35)
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(os.path.join(RA, "nen.jpg"), quality=82)


def r1(q):
    return [[round(x, 1), round(z, 1)] for x, z in q]


def mon(it):
    r = lib.rects(it) or ([lib.full_rect(it)] if it["name"] in ("dock_deck", "rail_track", "rail_bed", "field_rows", "pallet", "rug", "nest", "bones", "loot_bag", "crop") and it["y"] < 1 else [])
    return [it["name"], round(it["x"], 1), round(it["z"], 1), [[v for q in p for v in (round(q[0], 1), round(q[1], 1))] for p in r]]


def noi(p):
    if p.id[0] == "P":
        err, info = check.check(p, B)
        vung = VUNG[p.id]
    else:
        err, info = trai.check_camp(p, B, [(r[3], r[4]) for r in trai.CHO if r[0] != p.id])
        vung = p.vung
    q = [v for z in p.zones for v in z["poly"]]
    xs, zs = [v[0] for v in q], [v[1] for v in q]
    nha = []
    for h in p.houses:
        f = lib.Frame(h["x"], h["z"], h["rot"])
        w, d = h["w"] / 2, h["d"] / 2
        nha.append(dict(ten=h["name"], o=r1([f.pt(-w, -d), f.pt(w, -d), f.pt(w, d), f.pt(-w, d)]), rong=h["w"], sau=h["d"], cua=[r1([f.pt(a, b)])[0] for a, b, *_ in h["doors"]],
                        phong=[dict(ten=r[0], o=r1([f.pt((r[1] + r[3]) / 2, (r[2] + r[4]) / 2)])[0], rong=r[3] - r[1], sau=r[4] - r[2],
                                    trong=next(c["trong"] for c in info["phong_ct"] if c["nha"] == h["name"] and c["phong"] == r[0])) for r in h["rooms"]]))
    out = dict(id=p.id, ten=p.name, vung=vung, loai={"P": "poi", "T": "trai", "O": "o"}[p.id[0]], moc=p.moc, mo_ta=p.mo_ta, tam=[(min(xs) + max(xs)) / 2, (min(zs) + max(zs)) / 2],
               ban=max(max(xs) - min(xs), max(zs) - min(zs)) / 2, khu=[dict(ma=z["code"], ten=z["name"], nen=z["mat"], o=r1(z["poly"])) for z in p.zones], nha=nha,
               mon=[mon(it) for it in p.items if not it["name"].startswith(("roof", "saw_roof", "truss", "ffloor", "floor", "awning", "gearbig"))],
               linh=[dict(vai=s["role"], o=s["where"], diem=r1(s["pts"]), tuan=r1(s["route"]) if s["route"] else None) for s in p.squads],
               hom=[[round(s["x"], 1), round(s["z"], 1), s["tier"]] for s in p.slots()], loi=len(err),
               nap_xa=info["nap_xa"], che=float(info.get("che", 0)), cach_duong=info.get("cach_duong"), vao=info.get("vao"), mon_vao=r1(p.mon) if getattr(p, "mon", None) else None,
               so=dict(mon=info["mon"], tam_giac=info["tam_giac"], phong=info["phong"], linh=info["linh"], linh_trong=info["linh_trong"], hom=info["cho_hom"]))
    for e in err:
        print(p.id, e)
    return out


def vien(mask):
    """Đường viền từng mảng của mặt nạ, đơn giản hóa, để tô chéo trên bản đồ."""
    out = []
    lab, n = nd.label(mask)
    for i in range(1, n + 1):
        m = lab == i
        if m.sum() < 300:
            continue
        runs = []
        zs = np.nonzero(m.any(1))[0]
        for z in range(zs[0], zs[-1] + 1, 5):
            xs = np.nonzero(m[z])[0]
            if len(xs) == 0:
                continue
            cut = np.nonzero(np.diff(xs) > 1)[0]
            s = [xs[0], *xs[cut + 1]]
            e = [*xs[cut], xs[-1]]
            runs += [[int(z + base.OZ), int(a + base.OX), int(b + base.OX)] for a, b in zip(s, e)]
        out += runs
    return out


nen()
N = [noi(p) for p in M["P"] + M["C"]]
with open(os.path.join(RA, "noi.json"), "w", encoding="utf-8") as f:
    f.write("[\n" + ",\n".join(json.dumps(n, ensure_ascii=False, separators=(",", ":"), default=float) for n in N) + "\n]")
with open(os.path.join(RA, "rung.csv"), "w") as f:
    f.write("loai,x,z\n")
    for it in M["cay"] + M["da"]:
        k = {"p": "thong", "t": "cay", "b": "bui", "r": "da", "c": "da", "l": "bui"}[it["name"][0]]
        f.write("%s,%.0f,%.0f\n" % (k, it["x"], it["z"]))
K = dict(duong=[dict(ten=r["label"], nen=r["surface"], rong=r["width"], d=[[round(a, 1), round(b, 1)] for a, b in r["points"]]) for r in B["frame"]["duong"]], cau=B["frame"]["cau"],
         khep=M["khep_ds"], khep_ke=vien(M["khep"]), nap=[dict(ma=v["ma"], x=v["x"], z=v["z"], cau=v["cau"], mon=[mon(i) for i in v["mon"]]) for v in M["V"]], vao=trai.VAO, rut=trai.RUT)
json.dump(K, open(os.path.join(RA, "khung-ve.json"), "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"), default=float)
print("nơi", len(N), "lỗi", sum(n["loi"] for n in N), "mọi loại món", sorted({m[0] for n in N for m in n["mon"]}))
