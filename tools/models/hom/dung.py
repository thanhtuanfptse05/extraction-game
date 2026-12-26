"""Dựng 21 hòm loot: bỏ mặt bị che, thêm viền tối và viền màu cấp, đo, xuất FBX và bảng số.

  python3 dung.py <thư mục ra> [mã,mã...]      (cần gói bpy; đặt BPY_DIR nếu cài riêng)

Mỗi hòm ra <mã>.json (lưới theo stud, cho anh.py) và số đo. Mảnh trong một hòm:
  <Phần>         thân, nắp, cửa... màu theo góc mặt
  <Phần>_Toi     viền tối mảnh (vỏ lật, trong game tắt đổ bóng để không che nắng của thân)
  <Phần>_Sang    phần phát sáng (Neon)          <Phần>_Kinh   kính trong
  VienDong       viền màu cấp khi hòm đóng       <Phần>_Vien   viền màu cấp của từng phần khi hòm mở
  Dong, Dong_Toi, Dong_Sang   cả hòm lúc đóng gộp lại, bỏ hết mặt trong lòng: hòm chưa mở chỉ vẽ mấy mảnh này
"""
import colorsys
import json
import math
import os
import sys

if os.environ.get("BPY_DIR"):
    sys.path.insert(0, os.environ["BPY_DIR"])
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy  # noqa: E402
import bmesh  # noqa: E402
import khoi  # noqa: E402
import hom21  # noqa: E402
import the  # noqa: E402, F401
from mathutils import Matrix, Vector  # noqa: E402
from mathutils.bvhtree import BVHTree  # noqa: E402

STUD = 2.0
MUC = "1E2133"
VIEN_TOI, VIEN_CAP = 0.02, 0.095  # đơn vị món: 0,04 và 0,19 stud
LUN = []  # vỏ viền lún sâu nhất, tính theo bề dày viền; từ 1 trở lên là đâm vào thân
LAP = 0.12  # khe hẹp hơn hai lần số này được viền màu cấp phủ qua
CAP = [None, "FFFFFF", "5BBF62", "4C9BF0", "A66BF0", "F5C518", "FF3B3B", "7"]


def huong(n):
    v = math.pi * (3 - math.sqrt(5))
    return [Vector((math.sqrt(1 - z * z) * math.cos(v * i), math.sqrt(1 - z * z) * math.sin(v * i), z)) for i, z in ((i, 1 - (2 * i + 1) / n) for i in range(n))]


HUONG = huong(48)


def thay_duoc(dinh, mat, cay, ca_cau=False):
    """Mặt nào còn nhìn thấy: có ít nhất một tia từ mặt thoát ra ngoài các khối cùng phần."""
    ra = []
    for t in mat:
        a, b, c = (dinh[j] for j in t)
        n = (b - a).cross(c - a)
        lon = n.length / 2
        n.normalize()
        h = [q for q in HUONG if ca_cau or q.dot(n) > 0.05]
        k = 1 if lon < 0.004 else 3 if lon < 0.05 else 6
        diem = [a + (b - a) * ((i + 0.33) / k) + (c - a) * ((j + 0.33) / k) for i in range(k) for j in range(k - i)]
        # góc và cạnh: mặt lớn bị khối khác che gần hết vẫn có thể lòi ra ở mép
        diem += [a * x + b * y + c * (1 - x - y) for x, y in ((0.96, 0.02), (0.02, 0.96), (0.02, 0.02), (0.49, 0.49), (0.49, 0.02), (0.02, 0.49))]
        ra.append(any(cay.ray_cast(p + n * 2e-4, q)[0] is None for p in diem for q in h))
    return ra


def rgb(h):
    return [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]


def to(m, z, cao):
    """Màu một góc mặt: mép vát sáng hơn, càng gần đất càng sẫm nhẹ."""
    sang = m.endswith("^")
    c = rgb(m)
    if sang:
        c = [min(1, x * 1.18 + 0.13) for x in c]
    if "*" in m:
        return c
    f = 0.84 + 0.16 * min(1, max(0, z / max(0.5 * cao, 0.3)))
    return [x * f for x in c]


def vo_ngoai(khoi_, day, dich):
    """Vỏ kín ôm cả nhóm khối, phồng ra `day`, bỏ chi tiết nhỏ; mặt lật vào trong."""
    me = bpy.data.meshes.new("v")
    bm = bmesh.new()
    for dinh, mat in khoi_:
        v = [bm.verts.new(p) for p in dinh]
        for t in mat:
            bm.faces.new([v[i] for i in t])
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new("v", me)
    bpy.context.collection.objects.link(o)
    def bo(kieu, **k):
        m = o.modifiers.new(kieu, kieu)
        for a, b in k.items():
            setattr(m, a, b)
        return m
    lay = lambda: o.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
    bo("REMESH", mode="VOXEL", voxel_size=0.035)
    ky = lay()  # mặt ngoài thật của thân
    that = BVHTree.FromPolygons([v.co.copy() for v in ky.vertices], [list(q.vertices) for q in ky.polygons])
    bo("DISPLACE", strength=day + LAP, mid_level=0)
    bo("REMESH", mode="VOXEL", voxel_size=0.045)
    bo("DISPLACE", strength=-LAP, mid_level=0)
    bo("REMESH", mode="VOXEL", voxel_size=0.045)
    bo("SMOOTH", factor=0.5, iterations=2)
    n = len(lay().polygons) * 2
    bo("DECIMATE", ratio=min(1, dich / max(n, 1)))
    bm = bmesh.new()
    bm.from_mesh(lay())
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.verts.ensure_lookup_table()
    # rút gọn làm vài mặt lún vào: đẩy đỉnh ra dọc hướng thoát, mỗi đỉnh nhiều nhất bằng bề dày viền
    con = {v: day for v in bm.verts}
    for _ in range(12):
        day_ra, lun = {}, 0
        for f in bm.faces:
            a, b, c = (v.co for v in f.verts)
            m = 3 + int(max((a - b).length, (b - c).length, (c - a).length) / 0.12)
            for p in [a * (x / m) + b * (y / m) + c * ((m - x - y) / m) for x in range(m + 1) for y in range(m + 1 - x)]:
                q, n_, _i, xa = that.find_nearest(p)
                xa = xa if (p - q).dot(n_) > 0 else -xa
                if xa < day * 0.6:
                    lun = max(lun, 1 - xa / day)
                    n_ = (p - q).normalized() if xa > 0.01 else n_
                    for v in f.verts:
                        x = min(day * 0.6 - xa, 0.02)
                        if x > day_ra.get(v, (0,))[0]:
                            day_ra[v] = (x, n_)
        con_day = False
        for v, (x, n_) in day_ra.items():
            x = min(x, con[v])
            v.co += n_ * x
            con[v] -= x
            con_day = con_day or x > 0
        if not con_day:
            break
    LUN.append(round(lun, 2))
    # LUN đo ở vòng cuối, trước lần đẩy cuối
    ra = [v.co.copy() for v in bm.verts], [[v.index for v in f.verts][::-1] for f in bm.faces]
    bm.free()
    bpy.data.objects.remove(o)
    return ra


def ma_tran_mo(p):
    g = Vector(p["goc"])
    m = Matrix.Identity(4)
    if p["truc"]:
        m = Matrix.Translation(g) @ Matrix.Rotation(math.radians(p["mo"]), 4, Vector(p["truc"])) @ Matrix.Translation(-g)
    return Matrix.Translation(p["truot"]) @ m if p["truot"] else m


def dung(ma):
    tt = khoi.HOM[ma]
    khoi.lam_lai()
    LUN.clear()
    tt["dung"]()
    lap = [v for v in khoi.VO if v["mau"][0].startswith("lap")]
    vo = [v for v in khoi.VO if v not in lap]
    cao = max(p[2] for v in vo for p in v["dinh"])
    manh = {}
    def nhan(ten, loai):
        return manh.setdefault(ten, dict(loai=loai, p=[], f=[], c=[], sac=[]))
    hong = [(v["phan"], v["mau"][0], v["ho"]) for v in vo if v["ho"]]
    phan = {}
    for v in vo:
        phan.setdefault(v["phan"], []).append(v)
    toi = 0
    for ten, ds in phan.items():
        dac, mat = [], []
        for v in ds:
            if "~" not in v["mau"][0]:
                mat += [[len(dac) + i for i in t] for t in v["mat"]]
                dac += v["dinh"]
        cay = BVHTree.FromPolygons(dac, mat)
        for v in ds:
            kinh, sang = "~" in v["mau"][0], "*" in v["mau"][0]
            q = nhan(ten + ("_Kinh" if kinh else "_Sang" if sang else ""), "kinh" if kinh else "sang" if sang else "than")
            giu = [True] * len(v["mat"]) if kinh else thay_duoc(v["dinh"], v["mat"], cay)
            n0 = len(q["p"])
            q["p"] += v["dinh"]
            q["sac"].append((n0, len(v["dinh"]), v["goc"]))
            for t, m, g in zip(v["mat"], v["mau"], giu):
                if g:
                    q["f"].append([n0 + i for i in t])
                    q["c"].append([to(m, v["dinh"][i][2], cao) for i in t])
            if v["vien"] and not kinh and not sang and any(giu):  # viền tối
                if v["vo"]:
                    d0, bm = v["vo"], bmesh.new()
                    f0 = [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]
                else:
                    d0, f0, bm = v["dinh"], v["mat"], bmesh.new()
                vs = [bm.verts.new(p) for p in d0]
                for t in f0:
                    bm.faces.new([vs[i] for i in t])
                bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
                if bm.calc_volume(signed=True) < 0:
                    bmesh.ops.reverse_faces(bm, faces=bm.faces)
                bm.normal_update()
                d2 = [x.co + x.normal * VIEN_TOI * min(1.8, x.calc_shell_factor()) for x in vs]
                bmesh.ops.triangulate(bm, faces=bm.faces)
                bm.verts.index_update()
                f2 = [[x.index for x in f.verts][::-1] for f in bm.faces]
                bm.free()
                f2 = [t for t, g in zip(f2, thay_duoc(d2, f2, cay, True)) if g]
                q = nhan(ten + "_Toi", "toi")
                n0 = len(q["p"])
                q["p"] += d2
                q["sac"].append((n0, len(d2), 180))
                q["f"] += [[n0 + i for i in t] for t in f2]
                q["c"] += [[rgb(MUC)] * 3 for _ in f2]
                toi += len(f2)
    # viền màu cấp
    khoi_phan = {t: [(v["dinh"], v["mat"]) for v in ds + [x for x in lap if x["phan"] == t] if (v["vien"] or "~" in v["mau"][0]) and v["cap"]] for t, ds in phan.items()}
    vien = {"VienDong": ([k for ds in khoi_phan.values() for k in ds], 260 if len(phan) < 6 else 340)}
    for t, ds in khoi_phan.items():
        if ds and not (t.startswith("Ngan") or t.startswith("NapBen") or t.startswith("Kep")):
            vien[t + "_Vien"] = (ds, 70 if t[-1].isdigit() else 170)
    for t, (ds, dich) in vien.items() if tt["cap"] else ():
        d, f = vo_ngoai(ds, VIEN_CAP, dich)
        q = nhan(t, "vien")
        q["p"], q["f"], q["sac"] = d, f, [(0, len(d), 180)]
        for tr in f:
            hang = []
            for i in tr:
                if CAP[tt["cap"]] == "7":
                    hang.append(list(colorsys.hsv_to_rgb((math.atan2(d[i][2] - cao / 2, d[i][0] - 0.6 * d[i][1]) / (2 * math.pi) + 0.6) % 1, 0.8, 1)))
                else:
                    hang.append(rgb(CAP[tt["cap"]]))
            q["c"].append(hang)
    if tt["cap"]:  # bản đóng gộp
        dac, mat = [], []
        for v in vo:
            if "~" not in v["mau"][0]:
                mat += [[len(dac) + i for i in t] for t in v["mat"]]
                dac += v["dinh"]
        cay = BVHTree.FromPolygons(dac, mat)
        for loai, ten in (("than", "Dong"), ("toi", "Dong_Toi"), ("sang", "Dong_Sang")):
            gop = dict(loai=loai, p=[], f=[], c=[], sac=[])
            for q in [q for q in manh.values() if q["loai"] == loai]:
                n0 = len(gop["p"])
                gop["p"] += q["p"]
                gop["sac"] += [(n0 + a, b, g) for a, b, g in q["sac"]]
                for t, c, g in zip(q["f"], q["c"], thay_duoc(q["p"], q["f"], cay, loai == "toi")):
                    if g:
                        gop["f"].append([n0 + i for i in t])
                        gop["c"].append(c)
            manh[ten] = gop
    # gọn đỉnh thừa
    for q in manh.values():
        dung_ = sorted({i for t in q["f"] for i in t})
        moi = {a: b for b, a in enumerate(dung_)}
        q["nhan"] = []
        for i in dung_:
            q["nhan"].append(next(s[2] for s in q["sac"] if s[0] <= i < s[0] + s[1]))
        q["p"] = [[x * STUD for x in q["p"][i]] for i in dung_]
        q["f"] = [[moi[i] for i in t] for t in q["f"]]
        del q["sac"]
    manh = {t: q for t, q in manh.items() if q["f"]}
    dong_that = sum(len(q["f"]) for t, q in manh.items() if t.startswith("Dong") or t == "VienDong")
    P = [p for t, q in manh.items() if q["loai"] not in ("vien", "toi") for p in q["p"]]
    so = dict(ma=ma, ten=tt["ten"], cap=tt["cap"], than=sum(len(q["f"]) for t, q in manh.items() if q["loai"] in ("than", "sang", "kinh") and not t.startswith("Dong")), vien_toi=toi, vien_dong=len(manh["VienDong"]["f"]) if tt["cap"] else 0,
              vien_mo=sum(len(q["f"]) for t, q in manh.items() if t.endswith("_Vien")), manh=len(manh), hong=hong, lun=max(LUN, default=0),
              co=[round(max(p[k] for p in P) - min(p[k] for p in P), 2) for k in (0, 1, 2)], day=round(min(p[2] for p in P), 3))
    so["dong"], so["mo"] = dong_that, so["than"] + toi + so["vien_mo"]
    khop = {t: dict(goc=[x * STUD for x in p["goc"]], truc=p["truc"], mo=p["mo"], truot=[x * STUD for x in p["truot"]] if p["truot"] else None,
                    ma_tran=[list(r) for r in ma_tran_mo(p)]) for t, p in khoi.PHAN.items()}
    cho = None
    if ma in hom21.CHO_THE:
        ten, loc, xoay, s = hom21.CHO_THE[ma]
        cho = dict(phan=ten, goc=[x * STUD for x in loc], xoay=xoay, s=s)
    return dict(ma=ma, ten=tt["ten"], cap=tt["cap"], khop=khop, cho_the=cho, manh=manh, so=so)


def main():
    ra, chi = sys.argv[1], sys.argv[2:]
    os.makedirs(ra, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for ma in chi[0].split(",") if chi else khoi.HOM:
        d = dung(ma)
        with open(os.path.join(ra, ma + ".json"), "w", encoding="utf-8") as f:
            json.dump(d, f, ensure_ascii=False)
        print("@", json.dumps(d["so"], ensure_ascii=False), flush=True)


main()
