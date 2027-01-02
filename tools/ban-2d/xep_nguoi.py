"""Xếp 161 người ngoại cảnh của căn cứ (N12 đến N41) đúng từng stud: chỗ đứng, hướng mặt, tuyến đi lại.

    python3 tools/ban-2d/xep_nguoi.py        ghi docs/design/map-moi/ban-2d/nguoi-can-cu.json và in kết quả kiểm

Ý muốn đặt ở đâu ghi tay trong các bảng dưới; công cụ dời từng người tới ô trống gần nhất không chạm tường, đồ đạc, NPC có chức
năng hay lòng đường, rồi kiểm lại. Tuyến đi là một vòng khép kín: đi bên này đường, về bên kia. Mọi số là TẠM.
Hướng mặt `yaw` như FaceYaw của hợp đồng sảnh: độ, ngược chiều kim đồng hồ, 0 là nhìn về -Z. Cần numpy, scipy, scikit-image.
"""

import json
import math
import os
import sys

import numpy as np
from nguoi_luoi import GOC, O, TANG, doc, luoi, o_cua
from skimage.graph import route_through_array

RA = os.path.join(GOC, "docs/design/map-moi/ban-2d/nguoi-can-cu.json")
TRONG = 1.25  # stud: từ tâm người đứng tới vật chắn gần nhất, ít nhất
TRONG_DI = 1.5  # như trên, cho người đi
LAN = 0.24  # người đi lệch khỏi tim đường ngần này lần bề rộng
CO_B = {32, 33, 34, 35, 38, 39}  # kiểu có bản đổi màu

# ---- đứng một mình: mã -> (x, z, yaw hoặc None là quay ra đường)
MOT = {
    12: [(-168, 88, 270)], 13: [(-170, 81, 250), (-170, 95, 290)], 14: [(-178, 116, 270), (418, 176, 180), (-133, 38, 180)],
    15: [(-11.5, 360, 180), (11.5, 358.5, 180), (-17, 20, 180), (17, 20, 180), (-152, 77, 270), (-152, 100, 270), (376, 26, 180), (404, 26, 180)],
    18: [(390, 16, 180)],
    24: [(-434, 62), (-450, 111), (-399, 110), (-396, 214), (-423, 143)], 25: [(43, 139), (-150, 266), (-330, 226)],
    26: [(400, 134), (420, 110), (231, 288), (110, 240), (96, 250)], 27: [(14, 92), (-120, 266), (-230, 246), (-33, 148)],
    28: [(-332, 151), (-315, 131), (-157, 276)], 29: [(122, 292), (158, 304), (25, 245), (327, 250)], 30: [(-60, 108), (-15, 97)], 31: [(272, 262)],
    19: [(-330, 207)],
}
# ---- quầy chợ: mẫu -> (người bán, x, z trong hệ của quầy); mặt quay ra +z của quầy
QUAY = dict(
    market1=(20, 4.5, -1), market2=(21, 0, -1.6), market3=(19, 0.5, 0.9), market4=(20, 0, -4.6), market5=(22, 1.5, -1.2), market6=(20, 0, -3),
    market7=(19, 6.2, -5.8), market8=(19, 0, -3.2), market9=(19, 0, -4.2), market10=(19, 0, -5), market11=(19, 3, -4.2), market12=(21, 1, -3.6),
    market13=(29, 5, -2.2), market14=(23, 10, -3), market15=(22, -3, -2.8), market16=(23, 0, -3.4), market17=(22, 0, -2.5), market18=(22, 2, -1.2),
)
# ---- đứng theo nhóm: tên, tầng, bộ màu, [(x, z, mã)]; cả nhóm quay vào nhau
NHOM = [
    ("Nhà 1 ở xóm", "dat", "", [(-272, 262, 32), (-268, 259, 33), (-264.5, 262, 34)]), ("Nhà 2 ở xóm", "dat", "b", [(-180, 300, 33), (-176, 303, 35)]),
    ("Nhà 3 ở xóm", "dat", "", [(-132, 292, 37), (-128.5, 289, 36)]), ("Đầu ngõ", "dat", "", [(-206, 189, 41), (-202, 187, 40)]),
    ("Quảng trường", "dat", "", [(-27, 92, 38), (-23.5, 95, 39)]), ("Ghế quảng trường", "dat", "", [(22, 104, 37)]), ("Sân chơi", "dat", "b", [(-82, 262, 34), (-79, 259, 36)]),
    ("Khách chợ", "dat", "", [(192, 136, 40)]), ("Khách chợ", "dat", "b", [(262, 156, 32), (265.5, 153.5, 34)]),
    ("Khách quán rượu", "dat", "", [(-66, 164, 41)]), ("Khách quán rượu", "dat", "b", [(-57, 122, 38)]),
    ("Trước phòng ăn", "ham", "", [(-92, -56.5, 32), (-88, -54.5, 35)]), ("Trước phòng ăn", "ham", "", [(-62, -55, 40)]),
    ("Góc ghế nghỉ", "ham", "", [(-42, -47, 37), (-38, -44.5, 25), (-31, -48, 36)]),
    ("Phòng chung", "ham", "b", [(79, -82, 33), (83.5, -79.5, 34), (88.5, -81.5, 38)]),
    ("Dàn rau", "ham", "", [(-150, -54, 24)]), ("Dàn rau", "ham", "b", [(-132, -54, 39)]),
    ("Sảnh giữa", "ham", "b", [(-9, -36, 32), (-5.5, -33, 34)]), ("Sảnh giữa", "ham", "", [(11, -38, 41)]), ("Kho, xưởng", "ham", "", [(106, -54, 26)]), ("Kho, xưởng", "ham", "", [(154, -54, 29)]),
    ("Trước cửa nhà", "lau", "", [(-138, -82, 33), (-134.5, -80, 36)]), ("Trước cửa nhà", "lau", "b", [(-52, -82, 32), (-48, -80, 35)]),
    ("Ghế lan can", "lau", "", [(37, -82, 37), (41, -80, 25)]), ("Bàn ăn", "lau", "b", [(-41, -47.5, 41), (-50, -44, 33)]),
    ("Trước cửa nhà", "lau", "", [(112, -82, 40), (116, -80, 34)]), ("Bàn ăn", "lau", "b", [(7, -42, 38), (-7, -42, 39)]),
    ("Trước cửa nhà", "lau", "", [(92, -42, 32), (96, -40, 36)]),
]
# ---- tuyến đi: tên, tầng, [(mã, bộ màu, lệch ngang, phần vòng)], tốc độ stud/giây, các đoạn đường của bản 2D hoặc các điểm
CAP = 1.35  # đi đôi: mỗi người lệch ngần này
TUYEN = [
    ("Xóm ra quảng trường", "dat", [(40, "", 0, 0)], 5.5, ["Ngõ sân chung:-85,273>-9,264", "Phố Cửa Hầm:-7,192>0,80"]),
    ("Đi học", "dat", [(35, "", -CAP, 0), (35, "b", CAP, 0)], 6, ["Phố đầu xóm"]),
    ("Dạo ngõ tường Nam", "dat", [(41, "", 0, 0)], 4.5, ["Ngõ sát tường Nam"]),
    ("Dạo chợ", "dat", [(39, "", 0, 0)], 5, ["Lối xuyên chợ"]),
    ("Chở hàng sau chợ", "dat", [(26, "", 0, 0)], 5.5, ["Lối sau chợ"]),
    ("Bố con đi chợ", "dat", [(32, "", -CAP, 0), (34, "", CAP, 0)], 4.5, ["Lối tây chợ"]),
    ("Qua ngõ quán rượu", "dat", [(38, "", 0, 0)], 6, ["Ngõ quán rượu"]),
    ("Ra vườn", "dat", [(24, "", 0, 0)], 5, ["Phố sinh hoạt"]),
    ("Phơi đồ", "dat", [(28, "", 0, 0)], 5, ["Lối bếp chung"]),
    ("Tuần tra phía tây", "dat", [(16, "", -CAP, 0), (16, "", CAP, 0)], 5.5, ["Sân hầm – chỉ huy"]),
    ("Tuần tra phía đông", "dat", [(16, "", -CAP, 0), (16, "", CAP, 0)], 5.5, ["Sân hầm – phố chợ – trường bắn"]),
    ("Dọc hầm", "ham", [(40, "", 0, 0), (39, "", 0, 0.5)], 5, [(-160, -64), (160, -64)]),
    ("Chở hàng vào hầm", "ham", [(26, "", 0, 0)], 5.5, [(0, 22), (0, -44)]),
    ("Trẻ con chạy chơi", "ham", [(27, "", 0, 0), (34, "", 0, 0.5)], 7, [(-34, -63), (34, -63)]),
    ("Hành lang tầng trên", "lau", [(35, "", 0, 0), (33, "b", 0, 0.34), (41, "", 0, 0.67)], 5, "VONG"),
]
# ---- chỗ đứng lại trên tuyến (phần của vòng) và số giây; không ghi thì theo dòng đầu
NGHI = {"": ([0.22, 0.71], 4), "Tuần tra phía tây": ([0, 0.5], 5), "Tuần tra phía đông": ([0, 0.5], 5), "Trẻ con chạy chơi": ([], 0), "Chở hàng vào hầm": ([0, 0.5], 5)}
RONG_RIENG = {"Dọc hầm": 18, "Chở hàng vào hầm": 14, "Trẻ con chạy chơi": 7.5}


def nhin(dx, dz):
    return round(math.degrees(math.atan2(-dx, -dz)) % 360, 1)


def main():
    d = doc()
    L = {"dat": luoi(d, "dat"), "lau": luoi(d, "lau")}
    L["ham"] = L["dat"]
    duong = {q["ten"]: q for q in d["duong"]}
    # khoảng cách tới tim đường, trừ nửa bề rộng: âm là trong lòng đường
    k = L["dat"][0]
    X, Z = np.meshgrid(k[0] + (np.arange(k[2]) + 0.5) * O, k[1] + (np.arange(k[3]) + 0.5) * O)
    long, huong = np.full(X.shape, 99.0), np.zeros((*X.shape, 2))
    for q in d["duong"]:
        for (x1, z1), (x2, z2) in zip(q["diem"], q["diem"][1:]):
            t = np.clip(((X - x1) * (x2 - x1) + (Z - z1) * (z2 - z1)) / max(1e-6, (x2 - x1) ** 2 + (z2 - z1) ** 2), 0, 1)
            px, pz = x1 + t * (x2 - x1) - X, z1 + t * (z2 - z1) - Z
            e = np.hypot(px, pz) - q["rong"] / 2
            gan = e < long
            long[gan] = e[gan]
            huong[gan] = np.stack([px, pz], -1)[gan]
    da, dung, loi = [], [], []

    def dat(ma, x, z, tang, ghi, trong=TRONG, xa=9, tranh_duong=True, gian=2.6):
        kk, san, kc = L[tang]
        i0, j0 = o_cua(kk, x, z)
        r = int((xa + 2) / O)
        o = np.s_[max(0, i0 - r) : i0 + r, max(0, j0 - r) : j0 + r]
        xo, zo = X[o], Z[o]
        ok = kc[o] >= trong
        if tang == "dat" and tranh_duong:
            ok &= long[o] >= -0.8
        for xx, zz, t in da:
            if t == ("lau" if tang == "lau" else "dat") and math.dist((xx, zz), (x, z)) < xa + gian + 4:
                ok &= np.hypot(xo - xx, zo - zz) >= gian
        e = np.where(ok, np.hypot(xo - x, zo - z) - 0.25 * np.minimum(kc[o], 2.5), np.inf)
        j = np.unravel_index(np.argmin(e), e.shape)
        xx, zz, ej = float(xo[j]), float(zo[j]), e[j]
        j = (j[0] + o[0].start, j[1] + o[1].start)
        if not np.isfinite(ej) or math.dist((xx, zz), (x, z)) > xa:
            loi.append(f"{ghi}: N{ma} ở {x}, {z} không có chỗ trống trong {xa} stud")
            return None
        da.append((xx, zz, "lau" if tang == "lau" else "dat"))
        return {"ma": ma, "x": round(xx, 2), "y": round(float(san[j]), 2), "z": round(zz, 2), "trong": round(float(kc[j]), 2), "doi": round(math.dist((xx, zz), (x, z)), 1)}

    dem = {}

    def mau(ma, bo=None):
        if ma not in CO_B:
            return f"n{ma}"
        dem[ma] = dem.get(ma, 0) + 1
        return f"n{ma}" + (bo if bo is not None else "b" if dem[ma] % 2 == 0 else "")

    # NPC có chức năng đứng trước
    for n in d["npc"]:
        da.append((n["x"], n["z"], "dat"))
    # người bán
    for m in d["mon"]:
        if m[0].startswith("market"):
            g = math.radians(m[3])
            c, s = math.cos(g), math.sin(g)
            if any(math.dist((n["x"], n["z"]), (m[1], m[2])) < 9 for n in d["npc"]):
                continue
            ma, x, z = QUAY[m[0]]
            p = dat(ma, m[1] + x * c - z * s, m[2] + x * s + z * c, "dat", m[0], trong=0.9, xa=3.5, tranh_duong=False)
            if p:
                dung.append({**p, "mau": f"n{ma}", "yaw": nhin(-s, c), "khu": d["mau"][m[0]]["ten"], "tang": "dat"})
    # lính tháp canh: sàn tháp cao 15,9, nhìn ra ngoài
    for m in d["mon"]:
        if m[0] == "tower":
            g = math.radians(m[3])
            c, s = math.cos(g), math.sin(g)
            x, z = 1.6, 2.2
            dung.append({"ma": 17, "mau": "n17", "x": round(m[1] + x * c - z * s, 2), "y": 15.9, "z": round(m[2] + x * s + z * c, 2), "yaw": nhin(-s, c), "trong": 1.4, "doi": 0, "khu": "Tháp canh", "tang": "thap"})
    for ma, ds in MOT.items():
        for q in ds:
            p = dat(ma, q[0], q[1], "dat", "một mình", tranh_duong=ma != 15)
            if not p:
                continue
            if len(q) > 2:
                yaw = q[2]
            else:
                yaw = nhin(*huong[o_cua(k, p["x"], p["z"])])
            dung.append({**p, "mau": mau(ma), "yaw": yaw, "khu": "", "tang": "dat"})
    for ten, tang, bo, ds in NHOM:
        cho = [dat(n, x, z, tang, ten, trong=1.3) for x, z, n in ds]
        cho = [p for p in cho if p]
        cx, cz = sum(p["x"] for p in cho) / len(cho), sum(p["z"] for p in cho) / len(cho)
        for p in cho:
            if len(cho) > 1:  # nhìn vào nhau, hơi mở về phía lối đi
                hx, hz = (cx - p["x"], cz - p["z"])
            else:
                hx, hz = (0, -63 - p["z"]) if tang != "dat" else huong[o_cua(k, p["x"], p["z"])]
            lx, lz = (0, -63 - cz) if tang != "dat" else huong[o_cua(k, cx, cz)]
            a, b = math.hypot(hx, hz) or 1, math.hypot(lx, lz) or 1
            dung.append({**p, "mau": mau(p["ma"], bo), "yaw": nhin(hx / a + 0.6 * lx / b, hz / a + 0.6 * lz / b), "khu": ten, "tang": tang})

    # tuyến
    di, vong_tranh = [], []
    for ten, tang, nguoi, toc, ds in TUYEN:
        kk, san, kc = L[tang]
        can = TRONG_DI + max(abs(q[2]) for q in nguoi)
        if ds == "VONG":
            vong = [(-163, -79), (163, -79), (163, -48.5), (-163, -48.5)]
            rong = 0
        else:
            D = []
            rong = RONG_RIENG.get(ten, 99)
            for t in ds:
                if isinstance(t, tuple):
                    D.append(t)
                    continue
                n, _, cat = t.partition(":")
                q = duong[n]["diem"]
                rong = min(rong, duong[n]["rong"])
                if cat:
                    a, c = (tuple(map(float, x.split(","))) for x in cat.split(">"))
                    i, j = (min(range(len(q)), key=lambda e: math.dist(q[e], w)) for w in (a, c))
                    q = q[i : j + 1] if i <= j else q[j : i + 1][::-1]
                D += [tuple(p) for p in q if not D or math.dist(D[-1], p) > 1]
            lech = max(can * 0.75, rong * LAN)

            def ben(ds, e):
                ra = []
                for i, p in enumerate(ds):
                    a, b = ds[max(0, i - 1)], ds[min(len(ds) - 1, i + 1)]
                    x, z = b[0] - a[0], b[1] - a[1]
                    n = math.hypot(x, z)
                    ra.append((p[0] - z / n * e, p[1] + x / n * e))
                return ra

            vong = ben(D, lech) + ben(D[::-1], lech)
        cam = np.zeros(X.shape, bool)
        for xx, zz, t in da:
            if t == ("lau" if tang == "lau" else "dat"):
                cam |= np.hypot(X - xx, Z - zz) < can + 0.8
        gia = np.where((kc >= can) & ~cam, 1 + 2.5 / np.maximum(kc, 0.3), 1e6)
        diem = []
        for a, c in zip(vong, vong[1:] + vong[:1]):
            if trong_suot(gia, kk, a, c):
                diem.append(a)
                continue
            vong_tranh.append(ten)  # đoạn thẳng bị chắn, phải đi vòng
            u, w = (snap(gia, kk, q) for q in (a, c))
            i0, j0 = max(0, min(u[0], w[0]) - 60), max(0, min(u[1], w[1]) - 60)
            o = gia[i0 : max(u[0], w[0]) + 60, j0 : max(u[1], w[1]) + 60]
            p, gia_duong = route_through_array(o, (u[0] - i0, u[1] - j0), (w[0] - i0, w[1] - j0), fully_connected=True, geometric=True)
            p = [(e[0] + i0, e[1] + j0) for e in p]
            if gia_duong > 1e5:
                loi.append(f"tuyến {ten}: bị chắn giữa {a} và {c}")
            diem += [(float(X[j]), float(Z[j])) for j in map(tuple, p)][:-1]
        diem = gon(diem, lambda a, c: trong_suot(gia, kk, a, c))
        dai = sum(math.dist(a, c) for a, c in zip(diem, diem[1:] + diem[:1]))
        nho = min(float(kc[o_cua(kk, *p)]) for a, c in zip(diem, diem[1:] + diem[:1]) for p in chia(a, c))
        di.append({"ten": ten, "tang": tang, "y": round(float(np.median([san[o_cua(kk, *p)] for p in diem])), 2), "toc": toc, "dai": round(dai, 1), "trong": round(nho, 2), "diem": [[round(a, 2), round(c, 2)] for a, c in diem], "nghi": NGHI.get(ten, NGHI[""])[0], "giay": NGHI.get(ten, NGHI[""])[1],
                   "nguoi": [{"ma": n, "mau": f"n{n}{b}", "lech": e, "tai": t} for n, b, e, t in nguoi]})

    ra = {"phien_ban": 1, "ghi": "SINH BỞI tools/ban-2d/xep_nguoi.py, không sửa tay. Số TẠM.", "dung": dung, "di": di}
    with open(RA, "w", encoding="utf8") as f:
        f.write(json.dumps(ra, ensure_ascii=False, indent=None, separators=(",", ":")).replace('{"ma"', '\n{"ma"').replace('{"ten"', '\n{"ten"') + "\n")
    ghi_luau(ra)
    print("đứng", len(dung), "đi", sum(len(q["nguoi"]) for q in di), "tổng", len(dung) + sum(len(q["nguoi"]) for q in di))
    print("chỗ trống nhỏ nhất quanh người đứng", min(p["trong"] for p in dung), "; dời xa nhất", max((p["doi"], p["mau"], p["khu"]) for p in dung))
    for q in di:
        print(f"  tuyến {q['ten']}: {q['dai']} stud, {q['dai'] / q['toc']:.0f} giây một vòng, {len(q['diem'])} điểm, hẹp nhất {q['trong']}, cao {q['y']}")
    print("đoạn phải vòng tránh:", vong_tranh)
    print("\n".join("LỖI " + e for e in loi) or "không lỗi")
    return 1 if loi else 0


def ghi_luau(ra):
    """Cùng dữ liệu, dạng bảng cho game đọc."""
    so = lambda v: f"{v:.2f}".rstrip("0").rstrip(".")
    g = ["--!strict\n-- Chỗ đứng và tuyến đi của người ngoại cảnh ở căn cứ (stud, trục của BaseMap). Hướng mặt như FaceYaw.\n-- SINH BỞI tools/ban-2d/xep_nguoi.py, không sửa tay.\n"]
    g.append("export type Stand = { id: string, x: number, y: number, z: number, yaw: number }\n")
    g.append("export type Walker = { id: string, side: number, share: number }\n")
    g.append("export type Walk = { y: number, speed: number, stops: { number }, rest: number, walkers: { Walker }, points: { { number } } }\n\nreturn {\n\tstands = {\n")
    for p in ra["dung"]:
        g.append(f'\t\t{{ id = "{p["mau"]}", x = {so(p["x"])}, y = {so(p["y"])}, z = {so(p["z"])}, yaw = {so(p["yaw"])} }},\n')
    g.append("\t} :: { Stand },\n\twalks = {\n")
    for q in ra["di"]:
        g.append(f'\t\t{{ -- {q["ten"]}\n\t\t\ty = {so(q["y"])},\n\t\t\tspeed = {so(q["toc"])},\n\t\t\tstops = {{ {", ".join(map(so, q["nghi"]))} }},\n\t\t\trest = {so(q["giay"])},\n\t\t\twalkers = {{\n')
        for n in q["nguoi"]:
            g.append(f'\t\t\t\t{{ id = "{n["mau"]}", side = {so(n["lech"])}, share = {so(n["tai"])} }},\n')
        g.append("\t\t\t},\n\t\t\tpoints = {\n" + "".join(f"\t\t\t\t{{ {so(a)}, {so(c)} }},\n" for a, c in q["diem"]) + "\t\t\t},\n\t\t},\n")
    g.append("\t} :: { Walk },\n}\n")
    with open(os.path.join(GOC, "src/Shared/Data/NpcCrowdPlaces.luau"), "w", encoding="utf8") as f:
        f.write("".join(g))


def snap(gia, k, p):
    i, j = o_cua(k, *p)
    r = 16
    o = gia[max(0, i - r) : i + r, max(0, j - r) : j + r]
    a, c = np.nonzero(o < 1e5)
    if len(a) == 0:
        return i, j
    n = np.argmin((a + max(0, i - r) - i) ** 2 + (c + max(0, j - r) - j) ** 2)
    return a[n] + max(0, i - r), c[n] + max(0, j - r)


def chia(a, c, buoc=0.5):
    n = max(1, int(math.dist(a, c) / buoc))
    return [(a[0] + (c[0] - a[0]) * i / n, a[1] + (c[1] - a[1]) * i / n) for i in range(n + 1)]


def trong_suot(gia, k, a, c):
    return all(gia[o_cua(k, *p)] < 1e5 for p in chia(a, c))


def gon(ds, thong, sai=1.2):
    """Bỏ bớt điểm (Douglas-Peucker khép kín), nhưng chỉ nối thẳng khi đoạn thẳng không chạm gì."""
    def f(a, b):
        p, q = ds[a], ds[b % len(ds)]
        n = math.dist(p, q) or 1e-9
        xa, vt = -1, None
        for i in range(a + 1, b):
            r = ds[i]
            e = abs((q[0] - p[0]) * (p[1] - r[1]) - (p[0] - r[0]) * (q[1] - p[1])) / n
            if e > xa:
                xa, vt = e, i
        if vt is None or (xa <= sai and thong(p, q)):
            return []
        return f(a, vt) + [vt] + f(vt, b)

    sys.setrecursionlimit(10000)
    n = len(ds)
    moc = [0, n // 3, 2 * n // 3, n]
    ra = []
    for a, b in zip(moc, moc[1:]):
        ra += [a] + f(a, b)
    return [ds[i] for i in ra]


if __name__ == "__main__":
    sys.exit(main())
