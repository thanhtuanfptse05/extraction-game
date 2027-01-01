"""Xuất bản 2D của Hồ Marlow theo định dạng chung, từ dữ liệu đang dùng để dựng map.

    python3 tools/ban-2d/tao_marlow.py TONG.pkl [đọc-studio.json]

TONG.pkl sinh bằng tools/map-rework/bo-cuc/tomtat.py. Vị trí từng món lấy từ dung.json, tức là đúng thứ đã đưa vào Studio.
Tệp đọc Studio (doc_tep.luau) chỉ dùng để biết món nào thật sự chặn người và đường kính
khối chặn của thân cây; thiếu thì dùng bảng trong lib.py.
"""
import json
import math
import os
import pickle
import sys

import contourpy
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
R = os.path.join(HERE, "..", "map-rework")
sys.path[:0] = [os.path.join(R, "bo-cuc"), os.path.join(R, "bo-cuc", "poi")]
import base  # noqa: E402
import don  # noqa: E402
import lib  # noqa: E402
import ten_mau  # noqa: E402
from chung import NGUOI, gian, ghi, tron  # noqa: E402

CAY = ("tree_", "pine_", "bamboo")
DA = ("rock_", "cliff_")
KHONG_CHAN = "grass_a grass_b flower_a reed rug picture lantern wire cable dash door_leaf waterfall".split()  # mẫu chưa đặt trong map, chỉ là hình


def bao(w, cach):
    """Đường bao các vùng đúng của một mặt nạ 1 stud; vòng lồng nhau là lỗ (tô chẵn lẻ)."""
    g = contourpy.contour_generator(np.arange(w.shape[1] + 2) + base.OX - 0.5, np.arange(w.shape[0] + 2) + base.OZ - 0.5, np.pad(w, 1).astype(float))
    return [tron(gian(q, cach), 1) for q in g.lines(0.5) if len(q) > 40]


def main(pkl, doc=None):
    M = pickle.load(open(pkl, "rb"))
    d = json.load(open(os.path.join(R, "dung", "du-lieu", "dung.json"), encoding="utf-8"))
    kiem = json.load(open(os.path.join(R, "dung", "du-lieu", "kiem.json"), encoding="utf-8"))
    lop = json.load(open(os.path.join(R, "lop-game", "lop_game.json"), encoding="utf-8"))
    vr = json.load(open(os.path.join(R, "lop-game", "vao_rut.json"), encoding="utf-8"))

    va = {}  # món: Studio có cho va chạm không. Cây tính theo khối chặn riêng ở thân.
    than = {}  # cây: đường kính khối chặn thật trong Studio, tìm theo vị trí trùng gốc cây
    if doc:
        kh = json.load(open(doc))["khoi"]
        tam = {(round(k[3], 1), round(k[5], 1)): k[7] for k in kh if k[2] == "VaCham"}
        for k in kh:
            va[k[2]] = va.get(k[2], False) or bool(k[10])
            if k[2].startswith(CAY) and (round(k[3], 1), round(k[5], 1)) in tam:
                than[k[2]] = tam[round(k[3], 1), round(k[5], 1)]

    mau = {}
    dang_dung = {i[0] for v in d["phan"].values() for i in v}
    for n in sorted(dang_dung | {k for k in lib.KIT if ten_mau.ten(k)}):  # mẫu chưa đặt trong map vẫn có để thêm trên bàn
        k, co = lib.KIT[n], lib.CO.get(n, 1)
        q = dict(khung=tron([k["x0"] * co, -k["y1"] * co, k["x1"] * co, -k["y0"] * co], 3), cao=round(k["h"] * co, 2))
        q["nhom"] = "cay" if n.startswith(CAY) else "da" if n.startswith(DA) else "nha" if n.startswith(("wall_", "fwall", "post_", "fpost", "roof", "saw_roof", "floor", "ffloor", "truss")) else "do"
        chan = []
        goc = dict(name=n, x=0.0, z=0.0, rot=0.0, y=0.0)
        if n in lib.TAN:
            r = lib.TAN[n][1]
            chan = [[tron([v for i in range(16) for v in (r * math.cos(i * math.pi / 8), r * math.sin(i * math.pi / 8))], 3), 0, d["tan"][n]["tren"]]]
        elif n in than:
            r = than[n] / 2
            chan = [[tron([v for i in range(12) for v in (r * math.cos(i * math.pi / 6), r * math.sin(i * math.pi / 6))], 3), 0, 7.65]]
        elif va.get(n, n not in KHONG_CHAN):
            # đá thấp: bố cục coi là bước qua được nhưng Studio cho va chạm, cao quá bước chân nên vẫn cản
            for p in lib.rects(goc) or ([lib.full_rect(goc)] if n == "rock_flat" else []):
                chan.append([tron([v * co for c in p for v in c], 3), 0, q["cao"]])
        q["chan"] = chan
        q["ten"] = ten_mau.ten(n)[0]
        mau[n] = q

    cum = [dict(ma=p.id, ten=p.name, loai={"P": "khu", "T": "trai", "O": "hang"}[p.id[0]], moc=p.moc, vung=[tron([v for c in z["poly"] for v in c], 1) for z in p.zones]) for p in M["P"] + M["C"]]
    cum += [dict(ma="V", ten="Chỗ nấp ven đường", loai="duong"), dict(ma="CAU", ten="Hai cầu", loai="duong"), dict(ma="PHU", ten="Cây thấp", loai="rung")]
    cum += [dict(ma="R%d" % i, ten="Rừng " + t, loai="rung") for i, t in enumerate(("tây bắc", "đông bắc", "tây nam", "đông nam"), 1)]
    so = {c["ma"]: i for i, c in enumerate(cum)}

    # xuat_dung nâng đồ trên sàn bằng y; món có y trên 2,4 (mái, biển treo) không chặn người, như lib.rects
    mon = []
    for ph, ds in d["phan"].items():
        for i in ds:
            mon.append([i[0], i[1], i[2], round(-i[3] % 360, 1), i[4], so[ph]] + ([i[5]] if len(i) > 5 else []))

    # lớp chơi: hòm, chỗ đứng của lính và quái, điểm vào, điểm rút. Nối vào sau các món của vỏ map, mục thứ tám là dữ liệu riêng.
    # Bộ đo và bước so với Studio bỏ qua các món này (mau.lop).
    hinh = json.load(open(os.path.join(HERE, "..", "..", "docs", "design", "map-moi", "ban-2d", "ho-marlow-mau.json"), encoding="utf-8"))
    for n, h in hinh.items():
        if n.startswith("hom_"):
            mau[n] = dict(khung=h["khung"], cao=h["cao"], nhom="hom", chan=[], ten=h["ten"], lop=1, cap=h["cap"])
    for n, c in (("linh", 1.6), ("quai", 1.6), ("vao", 5), ("rut", 6)):
        mau[n] = dict(khung=[-c, -c, c, c], cao=0, nhom=n, chan=[], ten=ten_mau.ten(n)[0], lop=1)
    for n in lop["noi"]:
        if n["ma"] not in so:
            so[n["ma"]] = len(cum)
            cum.append(dict(ma=n["ma"], ten=n["ten"], loai="toan"))
    for v in vr["vao"]:
        mon.append(["vao", v["x"], v["z"], round(math.degrees(math.atan2(v["nhin"][0] - v["x"], v["z"] - v["nhin"][1])) % 360, 1), 0, -1, None, dict(ma=v["ma"])])
    for v in vr["rut"]:
        mon.append(["rut", v["x"], v["z"], 0, 0, -1, None, dict(ma=v["ma"])])
    tuan = []
    for n in lop["noi"]:
        loai = "quai" if n["loai"] in ("o", "rung") else "linh"
        for h in n.get("hom") or []:
            mon.append([h["mon"], h["x"], h["z"], round(-h["rot"] % 360, 1), h["y"], so[n["ma"]], None, dict(cap=h["cap"], **({"cap4": h["ketmon"]} if h.get("ketmon") else {}))])
        for g in n["nhom"]:
            for c in g["cho"]:
                mon += [[loai, x, z, 0, 0, so[n["ma"]], None, dict(toan=c["ten"])] for x, z in c["diem"]]
                if c.get("tuan"):
                    tuan.append(dict(ten="%s %s" % (n["ma"], c["ten"]), diem=c["tuan"]))

    noi = {n["ma"]: n for n in lop["noi"]}
    diem, moc = [], []
    for v in vr["vao"]:
        diem.append(dict(ma=v["ma"], ten="Điểm vào " + v["ma"][1:], loai="vao", x=v["x"], z=v["z"], mo=["R%d" % e for e in v["mo"]]))
    for v in vr["rut"]:
        diem.append(dict(ma=v["ma"], ten="Điểm rút " + v["ma"][1:], loai="rut", x=v["x"], z=v["z"]))
    dem = {k: sum(n["loai"] == k for n in lop["noi"]) for k in lop["mo"]}
    for n in lop["noi"]:
        linh = [[round(float(t), 1) for t in np.mean(c["diem"], 0)] for g in n["nhom"] for c in g["cho"]]
        diem.append(dict(ma=n["ma"], ten=n["ten"], loai={"poi": "khu", "trai": "trai", "o": "hang"}.get(n["loai"], "toan"), x=n["x"], z=n["z"],
                         hom=[[h["x"], h["z"], h["cap"]] for h in n.get("hom") or []], linh=linh,
                         so_linh=sum(sum(g["toan"]) for g in n["nhom"]), mo=round(lop["mo"].get(n["loai"], 1) / dem.get(n["loai"], 1), 3)))
    for p in M["P"] + M["C"]:
        i = max(p.items, key=lambda q: q["y"] + lib.KIT[q["name"]]["h"] - (99 if q["name"].startswith(CAY) else 0))
        moc.append(dict(ten=p.name, mo_ta=p.moc, x=i["x"], z=i["z"], cao=round(i["y"] + lib.KIT[i["name"]]["h"], 1), chinh=p.id[0] == "P"))

    phong = []
    for p in M["P"]:
        for h in p.houses:
            if h["closed"]:
                continue
            f = lib.Frame(h["x"], h["z"], h["rot"])
            for ten, a, b, c, e in h["rooms"]:
                phong.append(dict(ten="%s %s / %s" % (p.id, h["name"], ten), vong=tron([v for q in ((a, b), (c, b), (c, e), (a, e)) for v in f.pt(*q)], 2), rong=c - a, sau=e - b))
    fr = M["B"]["frame"]
    duong = [dict(ten=q["label"], loai="main" if q["width"] >= 12 else "walk", rong=q["width"], diem=tron(gian(np.array(q["points"], float), 0.4), 1)) for q in fr["duong"]]
    for n, (_, r) in lib.TAN.items():  # tán sát đất: mắt không nhìn xuyên qua được, dù khối chặn người nhỏ hơn
        if n in mau:
            mau[n]["nhin"] = tron([v for k in range(12) for v in ((r - 1) * math.cos(k * math.pi / 6), (r - 1) * math.sin(k * math.pi / 6))], 2)
    ra = dict(
        phien_ban=1, ma="ho-marlow", ten="Hồ Marlow", vai="tran", goc_map="Map08", khung=[base.OX, base.OZ, base.OX + M["flat"].shape[1], base.OZ + M["flat"].shape[0]],
        san=-0.11, o=1, nguoi=NGUOI, goc=[1560, -755], mau=mau, cum=cum, mon=mon,
        bien=d["tuong"], doi=d["chan"], doi_vung=bao(don.cao_dat(M["flat"].shape) > NGUOI["mat"] + 0.5, 0.5), nuoc=bao(M["B"]["water"], 1.0), duong=duong, tuan=tuan,
        cau=[dict(ten=c["ten"], x=c["x"], z=c["z"], dai=c["dai"], rong=c["long"]) for c in fr["cau"]],
        cua=[dict(ten=c[0], a=c[1:3], b=c[3:5]) for c in kiem["cua"]], phong=phong, diem=diem, moc=moc,
        nguong=dict(
            cua=[5, "Tuán chốt 25/12/2026, câu 36: cửa từ 5 stud"], phong=[16, "Tuán chốt 25/12/2026, câu 36: phòng nhỏ nhất 16 × 16"],
            trong=[12, "Tuán chốt 25/12/2026, câu 36: mỗi phòng có khoảng trống 12 × 12"], hanh_lang=[6, "Tuán chốt 25/12/2026, câu 36: hành lang từ 6 stud"],
            nhin=[300, "Tuán chốt 25/12/2026, câu 48: cắt đường nhìn dọc đường dài quá 300 stud"],
            vao_linh=[150, "tools/map-rework/lop-game/dat_vao_rut.py, số TẠM: điểm vào cách chỗ lính của khu từ 150 stud"]),
        cach_phan_tich=dict(tuyen="vao_rut", ghe=3, lap=150, hat=1, xa_diem=110, suc_vong=500),
        nguon="tools/map-rework: dung.json, khung.json, lop_game.json, vao_rut.json",
    )
    assert sum(not mau[m[0]].get("lop") for m in mon) == sum(len(v) for v in d["phan"].values()) and set(noi)
    ghi("ho-marlow", ra)
    print("món", len(mon), "mẫu", len(mau), "thân cây đo được", than)


if __name__ == "__main__":
    main(*sys.argv[1:3])
