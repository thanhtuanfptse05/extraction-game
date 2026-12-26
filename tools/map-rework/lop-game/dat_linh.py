"""Chọn chỗ lính, quái và hòm xuất hiện trên map mới (bản yêu cầu Tuán chốt 25/12, câu 51 đến 56).

    python3 lop-game/dat_linh.py TONG.pkl lop-game/lop_game.json

Mỗi nơi có các nhóm toán; mỗi nhóm có nhiều chỗ đứng hơn số toán, mỗi trận các toán bốc chỗ khác nhau trong nhóm
(câu 51 A). Mỗi chỗ đứng có ba điểm, toán ít người dùng các điểm đầu. Chỗ đặt hòm lấy từ mặt bằng (lib.LOOT), mẫu hòm do hom_mau.py chọn.
"""
import json
import math
import os
import pickle
import sys

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "bo-cuc"), os.path.join(HERE, "..", "bo-cuc", "poi")]
import base  # noqa: E402
import don  # noqa: E402
import lib  # noqa: E402

S = 2
HO = 1.6  # nửa bề ngang lối đi tới chỗ đứng (stud)
HO_DUNG = 2.2  # khoảng trống quanh chính chỗ đứng
DUNG = os.path.join(HERE, "..", "dung", "du-lieu", "dung.json")
CACH = 4.5  # hai người trong toán cách nhau ít nhất
NONG = ("P01", "P05", "P07", "P08", "P11", "P14", "P15")  # câu 55
QUAN = {  # số người từng toán: (trong nhà, ngoài sân)
    "P01": ([3, 3], [3, 3, 2]), "P05": ([3, 2], [3, 3, 2]), "P07": ([3, 2], [3, 3, 2]), "P08": ([3, 2, 2], [3, 2, 2]),
    "P11": ([3, 3, 2], [3, 2, 2]), "P14": ([3, 3, 2], [3, 2, 2]), "P15": ([3, 2], [3, 3, 2]),
}
THUONG = ([2, 2], [3, 3])
MO = {"trai": 5, "o": 4, "duong": 4, "rung": 5}  # số nơi có mặt mỗi trận (số tạm)
SO_DUONG, SO_RUNG = 8, 10
QUAN_DUONG = [2, 3, 4, 3, 2, 4, 3, 3]
HOM4 = 10  # số hòm cấp 4 mỗi trận
CAP3_NONG = 4  # POI nóng có ít nhất từng này hòm cấp 3


class Luoi:
    def __init__(self, M):
        khu = [i for p in M["P"] + M["C"] for i in p.items]
        self.mon = khu + [i for v in M["V"] for i in v["mon"]] + M["cay"] + M["da"] + M["phu"]
        flat = M["flat"].copy()
        flat |= base.poly_mask(flat.shape, [lib.full_rect(i) for i in khu if i["name"] == "dock_deck"])
        self.flat = flat
        self.d = don.thong(flat, self.mon, S)
        # tường giới hạn vô hình đã giản lược nên có chỗ lấn vào mặt đi tới 2 stud: tính đúng tường sẽ dựng
        im = Image.new("L", self.d.shape[::-1], 0)
        ve = ImageDraw.Draw(im)
        for x0, z0, x1, z1 in json.load(open(DUNG))["tuong"]:
            ve.line([((x0 - base.OX) * S, (z0 - base.OZ) * S), ((x1 - base.OX) * S, (z1 - base.OZ) * S)], fill=1, width=1)
        self.d = np.minimum(self.d, nd.distance_transform_edt(np.array(im) == 0) / S)
        L, _ = nd.label(self.d > HO)
        n = np.bincount(L.ravel())
        n[0] = 0
        self.toi = L == n.argmax()  # mọi ô đi tới được
        self.di = self.toi & (self.d > HO_DUNG)
        for h in khu:  # không ai đứng đè lên hòm, kể cả túi đồ không va chạm
            if h["name"] in lib.LOOT:
                i, j = self.o(h["x"], h["z"])
                self.di[max(i - 6, 0) : i + 7, max(j - 6, 0) : j + 7] = False
        for p in M["P"]:  # không ai đứng ngay trước hay trong cửa
            for h in p.houses:
                if not h["closed"]:
                    f = lib.Frame(h["x"], h["z"], h["rot"])
                    for c in h["doors"] + h["inner"]:
                        i, j = self.o(*f.pt(c[0], c[1]))
                        r = int(3.2 * S)
                        self.di[max(i - r, 0) : i + r + 1, max(j - r, 0) : j + r + 1] = False
        cao = [i for i in self.mon if lib.KIT[i["name"]]["h"] >= 2.4 and i["name"] not in ("lamp", "pole", "fence_wood", "fence_tre", "fence_metal")]
        self.nap = nd.distance_transform_edt(~base.poly_mask(self.d.shape, [r for i in cao for r in lib.rects(i)], s=S)) / S
        self.trong = base.poly_mask(self.d.shape, [self.nha(h) for p in M["P"] for h in p.houses], s=S)
        self.duong = nd.distance_transform_edt(M["B"]["road"] == 0).repeat(S, 0).repeat(S, 1)

    @staticmethod
    def nha(h, r=None, le=0.0):
        f = lib.Frame(h["x"], h["z"], h["rot"])
        x0, z0, x1, z1 = r or (-h["w"] / 2, -h["d"] / 2, h["w"] / 2, h["d"] / 2)
        return [f.pt(x0 + le, z0 + le), f.pt(x1 - le, z0 + le), f.pt(x1 - le, z1 - le), f.pt(x0 + le, z1 - le)]

    def o(self, x, z):
        return int((z - base.OZ) * S), int((x - base.OX) * S)

    def cua_so(self, poly, le=0):
        xs, zs = [p[0] for p in poly], [p[1] for p in poly]
        a0, b0 = self.o(min(xs) - le, min(zs) - le)
        a1, b1 = self.o(max(xs) + le, max(zs) + le)
        return slice(max(a0, 0), a1 + 1), slice(max(b0, 0), b1 + 1)

    def diem(self, poly, them=None):
        """Các ô đứng được trong đa giác: mảng (x, z, độ hở, cách vật nấp)."""
        w = self.cua_so(poly)
        m = base.poly_mask(self.d[w].shape, [poly], w[1].start / S + base.OX, w[0].start / S + base.OZ, S) & self.di[w]
        if them is not None:
            m &= them[w]
        a, b = np.nonzero(m)
        return np.c_[(b + w[1].start + 0.5) / S + base.OX, (a + w[0].start + 0.5) / S + base.OZ, self.d[w][a, b], self.nap[w][a, b]]


def xa(q, pts):
    return np.min([np.hypot(q[:, 0] - x, q[:, 1] - z) for x, z in pts], axis=0) if len(pts) else np.full(len(q), 999.0)


def toan(q, diem, co=(), tam=None, r=11.0):
    """Ba điểm đứng quanh một chỗ: giữ các điểm vẽ tay còn đứng được, thêm điểm có nhiều điểm `diem` nhất."""
    pts = []
    for x, z in co:
        k = np.hypot(q[:, 0] - x, q[:, 1] - z)
        if len(k) and k.min() < 2.5:
            i = int(k.argmin())
            if not pts or xa(q[i:i + 1], pts)[0] >= CACH:
                pts.append((float(q[i, 0]), float(q[i, 1])))
    pts = pts[:3]
    if not pts:
        cho = np.ones(len(q), bool) if tam is None else np.hypot(q[:, 0] - tam[0], q[:, 1] - tam[1]) < 6
        if not cho.any():
            return None
        i = int(np.where(cho, diem, -1e9).argmax())
        pts.append((float(q[i, 0]), float(q[i, 1])))
    while len(pts) < 3:
        k = xa(q, pts)
        cx, cz = np.mean(pts, axis=0)
        ok = (k >= CACH) & (np.hypot(q[:, 0] - cx, q[:, 1] - cz) < r)
        if not ok.any():
            return None
        i = int(np.where(ok, diem - 0.45 * np.abs(k - 7), -1e9).argmax())
        pts.append((float(q[i, 0]), float(q[i, 1])))
    return [[round(x, 2), round(z, 2)] for x, z in pts]


def phong(L, p, can):
    """Mỗi phòng (phòng lớn chia hai) một chỗ, đứng nép vật chắn và không đứng ngay cửa."""
    for nguong in (1000, 700):  # phòng ít quá thì chia đôi cả phòng vừa
        ra = _phong(L, p, nguong)
        if len(ra) > can:
            break
    return ra


def _phong(L, p, nguong):
    ra = []
    tay = [q for s in p.squads if s["where"] == "trong" for q in s["pts"]]
    for h in p.houses:
        if h["closed"]:
            continue
        f = lib.Frame(h["x"], h["z"], h["rot"])
        cua = [f.pt(d[0], d[1]) for d in h["doors"] + h["inner"]]
        for ten, x0, z0, x1, z1 in h["rooms"]:
            n = 2 if (x1 - x0) * (z1 - z0) >= nguong else 1
            for i in range(n):
                a, b = x0 + (x1 - x0) * i / n, x0 + (x1 - x0) * (i + 1) / n
                q = L.diem(L.nha(h, (a, z0, b, z1), 0.8))
                if not len(q):
                    continue
                kc = xa(q, cua)
                diem = np.minimum(kc, 11) - np.abs(q[:, 3] - 2.2) * 0.5
                giu = (kc > 3.4) & (xa(q, [d for r in ra for d in r["diem"]]) > 6)  # hai toán không đứng lẫn vào nhau
                q, diem = q[giu], diem[giu]
                if not len(q):
                    continue
                co = [t for t in tay if xa(q, [t]).min() < 0.8]
                t = toan(q, diem, co)
                if t:
                    ra.append(dict(ten="%s, %s" % (h["name"], ten.lower()) if ten != h["name"] else h["name"] + (["", " tây", " đông"][i + 1] if n == 2 else ""), diem=t))
    return ra


def san(L, p, can):
    """Chỗ ngoài sân: các toán gác và tuần đã vẽ tay, thêm các góc sân có vật nấp cho đủ `can` chỗ."""
    ngoai = ~L.trong
    zs = [L.diem(z["poly"], ngoai) for z in p.zones]
    q = np.concatenate([a for a in zs if len(a)])
    khu = np.concatenate([np.full(len(a), i) for i, a in enumerate(zs) if len(a)])
    ra = []
    for s in p.squads:
        if s["where"] == "trong":
            continue
        rong = L.diem([(min(x for x, _ in s["pts"]) - 14, min(z for _, z in s["pts"]) - 14), (max(x for x, _ in s["pts"]) + 14, min(z for _, z in s["pts"]) - 14),
                       (max(x for x, _ in s["pts"]) + 14, max(z for _, z in s["pts"]) + 14), (min(x for x, _ in s["pts"]) - 14, max(z for _, z in s["pts"]) + 14)], ngoai)
        t = toan(rong, -np.abs(rong[:, 3] - 2.5), s["pts"], r=16)
        if t:
            ra.append(dict(ten=s["role"], diem=t, tuan=s["route"]))
    dem = {}
    diem = -np.abs(q[:, 3] - 2.5) * 0.8
    while len(ra) < can:
        k = xa(q, [d for r in ra for d in r["diem"]])
        diem2 = diem + np.minimum(k, 45) * 0.25 - np.array([dem.get(int(i), 0) for i in khu]) * 3
        if (k > 15).sum() == 0:
            break
        i = int(np.where(k > 15, diem2, -1e9).argmax())
        t = toan(q, diem, tam=(q[i, 0], q[i, 1]))
        if t is None or any(math.dist(a, b) < 12 for a in t for r in ra for b in r["diem"]):
            q, diem, khu = np.delete(q, i, 0), np.delete(diem, i), np.delete(khu, i)
            continue
        dem[int(khu[i])] = dem.get(int(khu[i]), 0) + 1
        ra.append(dict(ten="Góc " + p.zones[int(khu[i])]["name"].lower(), diem=t))
    return ra


def vua(L, name, h, bo, khe=0.05):
    """Món `name` đặt thay ở chỗ hòm h có đè món nào khác không."""
    it = dict(name=name, x=h["x"], z=h["z"], rot=h["rot"], y=h["y"])
    w = L.cua_so(lib.full_rect(it), 6)
    x0, z0 = w[1].start / S + base.OX, w[0].start / S + base.OZ
    sh = (int((w[0].stop - w[0].start) / S * 8), int((w[1].stop - w[1].start) / S * 8))
    m = nd.binary_erosion(base.poly_mask(sh, [lib.full_rect(it)], x0, z0, 8), iterations=2)
    kh = [r for i in L.mon if i is not bo and abs(i["x"] - h["x"]) < 40 and abs(i["z"] - h["z"]) < 40 for r in lib.rects(i)]
    zz, xx = np.mgrid[:sh[0], :sh[1]] / 8 + 1 / 16
    tan = np.zeros(sh, bool)  # khối va chạm của tán thông thấp
    for i in L.mon:
        if i["name"] in lib.TAN and abs(i["x"] - h["x"]) < 20 and abs(i["z"] - h["z"]) < 20:
            tan |= np.hypot(xx + x0 - i["x"], zz + z0 - i["z"]) < lib.TAN[i["name"]][1] + 0.3
    return not (m & (tan | base.poly_mask(sh, kh, x0, z0, 8))).any()


def hom(L, p, nong):
    ra = []
    for i in p.items:
        if i["name"] in lib.LOOT:
            ra.append(dict(mon=i["name"], x=i["x"], z=i["z"], rot=i["rot"], y=i["y"], cap=lib.LOOT[i["name"]], trong=bool(i.get("trong")), _it=i))
    if p.id[0] != "P":
        return ra
    # chỗ ứng viên hòm cấp 4: két sẵn có, POI nóng thêm một chỗ trong nhà ở xa két
    for h in ra:
        if h["cap"] == 4:
            h["ung"], h["cap"] = True, 3
            h["ket"] = [h["x"], h["z"]]  # hai món khác bề ngang: hòm thường có thể phải xê dọc tường một chút
            f = lib.Frame(h["x"], h["z"], h["rot"])
            for m, le in sorted(((m, le) for m in ("loot_cabinet", "loot_crate_mil") for le in np.arange(-4, 4.1, 0.25)), key=lambda q: abs(q[1])):
                x, z = f.pt(le, 0)
                if vua(L, m, dict(h, x=x, z=z), h["_it"]):
                    h.update(mon=m, x=round(x, 2), z=round(z, 2))
                    break
            else:
                h["mon"], h["chat"] = "loot_safe", True
    for h in [h for h in ra if h.get("chat")]:  # chỗ két không vừa hòm thường nào: đổi vai với một hòm khác trong nhà
        for k in ra:
            moi = {"loot_chest": "loot_crate_mil", "loot_locker": "loot_cabinet", "loot_ammo": "loot_crate_mil"}.get(k["mon"], k["mon"])
            cu = "loot_toolbox" if k["cap"] >= 2 else None
            if k["trong"] and k is not h and cu and not k.get("ung") and vua(L, "loot_safe", k, k["_it"]) and vua(L, moi, k, k["_it"]) and vua(L, cu, h, h["_it"]):
                k.update(ung=True, cap=3, mon=moi, ket=[k["x"], k["z"]])
                h.update(cap=1, mon=cu)
                for bo in ("ung", "chat", "ket"):
                    h.pop(bo)
                break
    if nong:
        ket = [h for h in ra if h.get("ung")]
        uv = sorted((h for h in ra if h["trong"] and not h.get("ung") and h["cap"] >= 2), key=lambda h: (-min(math.dist((h["x"], h["z"]), (k["x"], k["z"])) for k in ket)))
        for h in uv:
            moi = {2: {"loot_chest": "loot_crate_mil", "loot_locker": "loot_cabinet", "loot_ammo": "loot_crate_mil"}}.get(h["cap"], {}).get(h["mon"], h["mon"])
            if vua(L, "loot_safe", h, h["_it"]) and vua(L, moi, h, h["_it"]):
                h.update(ung=True, cap=3, mon=moi, ket=[h["x"], h["z"]])
                break
        for h in sorted(ra, key=lambda h: (not h["trong"], h["x"])):  # nâng hòm cấp 2 lên cấp 3
            if sum(k["cap"] == 3 and not k.get("ung") for k in ra) >= CAP3_NONG:
                break
            moi = {"loot_chest": "loot_crate_mil", "loot_locker": "loot_cabinet", "loot_ammo": "loot_crate_mil"}.get(h["mon"])
            if h["cap"] == 2 and moi and vua(L, moi, h, h["_it"]):
                h.update(cap=3, mon=moi)
    return ra


def rai(L, M, noi, dieu_kien, so, cach, diem, buoc=3):
    """Rải `so` chỗ xa nhau nhất trong các ô thỏa điều kiện, chỗ đầu là chỗ có điểm cao nhất."""
    a, b = np.nonzero(dieu_kien[::buoc, ::buoc])
    a, b = a * buoc, b * buoc
    x, z = (b + 0.5) / S + base.OX, (a + 0.5) / S + base.OZ
    q = np.c_[x, z]
    d0 = np.minimum(xa(q, noi), 260)
    s = diem[a, b]
    ra = []
    while len(ra) < so:
        k = np.minimum(xa(q, ra), 330) if ra else np.full(len(q), 330.0)
        ok = k >= cach
        if not ok.any():
            break
        i = int(np.where(ok, k + 0.35 * d0 + 12 * s, -1e9).argmax())
        ra.append((float(q[i, 0]), float(q[i, 1])))
    return ra


def main(pkl, ra_file):
    M = pickle.load(open(pkl, "rb"))
    L = Luoi(M)
    noi, loi = [], []
    for p in M["P"]:
        nong = p.id in NONG
        t, n = QUAN.get(p.id, THUONG)
        P, N = phong(L, p, len(t)), san(L, p, max(5, len(n) * 2))
        if len(P) <= len(t):
            loi.append("%s: %d chỗ trong nhà cho %d toán" % (p.id, len(P), len(t)))
        if len(N) <= len(n):
            loi.append("%s: %d chỗ ngoài sân cho %d toán" % (p.id, len(N), len(n)))
        noi.append(dict(ma=p.id, ten=p.name, loai="poi", nong=nong, x=p_tam(P + N)[0], z=p_tam(P + N)[1], nhom=[dict(ten="trong", toan=t, cho=P), dict(ten="ngoai", toan=n, cho=N)], hom=hom(L, p, nong)))
    for p in M["C"]:
        q = L.diem([(p_x - r, p_z - r) if k == 0 else (p_x + r, p_z - r) if k == 1 else (p_x + r, p_z + r) if k == 2 else (p_x - r, p_z + r) for p_x, p_z, r in [(*p_tam([dict(diem=s["pts"]) for s in p.squads]), 34)] for k in range(4)])
        pts, cho = [], []
        for s in p.squads:
            c = []
            for x, z in s["pts"]:
                kc = np.hypot(q[:, 0] - x, q[:, 1] - z) + np.where(xa(q, pts) < 4, 99, 0)
                i = int(kc.argmin())
                if kc[i] > 6:
                    loi.append("%s: chỗ đứng (%.0f, %.0f) phải dời %.1f" % (p.id, x, z, kc[i]))
                pts.append((float(q[i, 0]), float(q[i, 1])))
                c.append([round(q[i, 0], 2), round(q[i, 1], 2)])
            cho.append(dict(ten=s["role"], diem=c, tuan=s["route"]))
        x, z = p_tam(cho)
        noi.append(dict(ma=p.id, ten=p.name, loai="trai" if p.id[0] == "T" else "o", x=x, z=z, nhom=[dict(ten=c["ten"], toan=[len(c["diem"])], cho=[c]) for c in cho], hom=hom(L, p, False)))

    # toán trên đường và nhóm quái trong rừng: cách mọi nơi khác, rải đều phần còn trống của map
    co = [d for n in noi for g in n["nhom"] for c in g["cho"] for d in c["diem"]] + [(h["x"], h["z"]) for n in noi for h in n["hom"]]
    kn = np.ones(L.d.shape, bool)
    for x, z in co:
        a, b = L.o(x, z)
        kn[min(max(a, 0), kn.shape[0] - 1), min(max(b, 0), kn.shape[1] - 1)] = False
    kn = nd.distance_transform_edt(kn) / S
    # điểm vào, điểm rút đã duyệt (câu 57): cả toán đứng cách ít nhất 80
    with open(os.path.join(HERE, "vao_rut.json")) as f:
        vr = json.load(f)
    zz, xx = np.ogrid[:kn.shape[0], :kn.shape[1]]
    xa_vr = np.min([np.hypot(xx / S + base.OX - p["x"], zz / S + base.OZ - p["z"]) for p in vr["vao"] + vr["rut"]], 0) > 98
    vat = [i for p in M["P"] + M["C"] for i in p.items] + [i for v in M["V"] for i in v["mon"]] + M["cay"] + M["da"]
    vat = [i for i in vat if all(math.dist((i["x"], i["z"]), (r["x"], r["z"])) > 30 for r in vr["rut"])]
    chan = don.chan_nhin(M["flat"], vat)
    lo = np.zeros(chan.shape, bool)  # nơi nhìn thấy một điểm vào: không rải toán nào ở đó
    t = np.arange(2, don.XA_NHIN, 0.5)
    for v in vr["vao"]:
        for g in np.arange(0, 2 * math.pi, 0.003):
            i, j = (v["z"] - base.OZ + t * math.sin(g)).astype(int), (v["x"] - base.OX + t * math.cos(g)).astype(int)
            o = (i >= 0) & (j >= 0) & (i < lo.shape[0]) & (j < lo.shape[1])
            n = int(np.append(chan[i[o], j[o]], True).argmax())
            lo[i[o][:n], j[o][:n]] = True
    xa_vr &= (nd.distance_transform_edt(~lo) > 14).repeat(S, 0).repeat(S, 1)
    nuoc = nd.distance_transform_edt(~M["B"]["water"]).repeat(S, 0).repeat(S, 1)
    cau = [(c["x"], c["z"]) for c in M["B"]["frame"]["cau"]]
    vien = nd.distance_transform_edt(L.flat).repeat(S, 0).repeat(S, 1)
    D = L.di & xa_vr & (L.duong > 1) & (L.duong < 9) & (kn > 85) & (L.nap > 1.6) & (L.nap < 9)
    duong = rai(L, M, [(n["x"], n["z"]) for n in noi] + cau, D, SO_DUONG, 150, -np.abs(L.nap - 3) / 3)
    for k, ((x, z), n) in enumerate(zip(duong, QUAN_DUONG), 1):
        q = L.diem([(x - 16, z - 16), (x + 16, z - 16), (x + 16, z + 16), (x - 16, z + 16)])
        t = toan(q, -np.abs(q[:, 3] - 2.5) - np.abs(L.duong[[L.o(a, b)[0] for a, b in q[:, :2]], [L.o(a, b)[1] for a, b in q[:, :2]]] - 3) * 0.5, tam=(x, z))
        if n == 4:
            i = int(np.where((xa(q, t) >= CACH) & (np.hypot(q[:, 0] - x, q[:, 1] - z) < 14), -q[:, 3], -99).argmax())
            t.append([round(q[i, 0], 2), round(q[i, 1], 2)])
        noi.append(dict(ma="D%d" % k, ten="Toán trên đường %d" % k, loai="duong", x=x, z=z, nhom=[dict(ten="duong", toan=[n], cho=[dict(ten="Ven đường", diem=t[:n])])], hom=[]))
    for n in noi[-len(duong):]:
        a, b = L.o(n["x"], n["z"])
    R = L.di & xa_vr & (L.duong > 38) & (kn > 80) & (nuoc > 12) & (vien > 14)
    for x, z in duong:
        a, b = L.o(x, z)
        R[max(0, a - 80 * S):a + 80 * S, max(0, b - 80 * S):b + 80 * S] = False
    rung = rai(L, M, [(n["x"], n["z"]) for n in noi], R, SO_RUNG, 130, np.minimum(vien, 40) / 20)
    for k, (x, z) in enumerate(rung, 1):
        q = L.diem([(x - 20, z - 20), (x + 20, z - 20), (x + 20, z + 20), (x - 20, z + 20)])
        t = toan(q, -np.abs(q[:, 3] - 3), tam=(x, z))
        # hòm cấp 2 kề một vật, không đè gì, cách chỗ đứng ít nhất 5
        h = None
        for i in np.argsort(np.where((xa(q, t) > 5) & (q[:, 2] > 2.4), np.hypot(q[:, 0] - x, q[:, 1] - z) + q[:, 3] * 3, 1e6))[:400:7]:
            for rot in (0, 45, 90, 135):
                it = dict(name="loot_chest", x=round(float(q[i, 0]), 2), z=round(float(q[i, 1]), 2), rot=float(rot), y=0.0)
                if vua(L, "loot_chest", it, None):
                    h = dict(mon="loot_chest", x=it["x"], z=it["z"], rot=it["rot"], y=0.0, cap=2, trong=False, _it=it)
                    break
            if h:
                break
        if h is None:
            loi.append("Q%d: không có chỗ đặt hòm" % k)
        noi.append(dict(ma="Q%d" % k, ten="Nhóm quái trong rừng %d" % k, loai="rung", x=x, z=z, nhom=[dict(ten="rung", toan=[3], cho=[dict(ten="Trong rừng", diem=t)])], hom=[h] if h else []))
    for n in noi:
        n["x"], n["z"] = round(n["x"], 1), round(n["z"], 1)
        for h in n["hom"]:
            h.pop("_it", None)
    if len(duong) < SO_DUONG or len(rung) < SO_RUNG:
        loi.append("rải được %d/%d chỗ trên đường, %d/%d nhóm rừng" % (len(duong), SO_DUONG, len(rung), SO_RUNG))
    json.dump(dict(mo=MO, hom4=HOM4, noi=noi), open(ra_file, "w"), ensure_ascii=False, separators=(",", ":"), default=float)
    for n in noi:
        c = [sum(h["cap"] == k for h in n["hom"]) for k in (3, 2, 1)]
        print(n["ma"], "nóng" if n.get("nong") else "", [(g["ten"], g["toan"], len(g["cho"])) for g in n["nhom"]] if n["loai"] == "poi" else sum(sum(g["toan"]) for g in n["nhom"]), "hòm", len(n["hom"]), c, "ứng viên 4:", sum(bool(h.get("ung")) for h in n["hom"]), "chật" if any(h.get("chat") for h in n["hom"]) else "")
    print("LỖI", len(loi), *loi, sep="\n  ")


def p_tam(cho):
    a = np.array([d for c in cho for d in c["diem"]], float)
    return float(a[:, 0].mean()), float(a[:, 1].mean())


if __name__ == "__main__":
    main(*sys.argv[1:3])
