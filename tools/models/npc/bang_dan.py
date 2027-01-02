"""Hai bảng gửi duyệt của dân cư (N32 đến N41): hình từng người kèm ba gia đình mẫu, và bản đồ chỗ đứng cùng tuyến đi lại.
python tools/models/npc/bang_dan.py THU_MUC_ANH THU_MUC_RA (chạy chup.py n32 ... n41 và các mã b trước).
Tuyến ngoài trời bám đúng đường đã vẽ trên bản 2D; chỗ đứng là ước lượng, chưa đặt từng stud."""

import json
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFont

vao, ra = sys.argv[1:3]
GOC = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..")
f = lambda co, dam=True: ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/DejaVuSans{'-Bold' if dam else ''}.ttf", co)
TEN = {32: "Bố cõng con", 33: "Mẹ bế em bé", 34: "Bé gái ôm gấu", 35: "Học sinh", 36: "Bé tập đi", 37: "Ông cụ", 38: "Thanh niên", 39: "Cô gái trẻ", 40: "Cô đi chợ", 41: "Chú hàng xóm"}
CU = {24: "Nông dân", 25: "Bà cụ", 26: "Khuân vác", 27: "Trẻ em", 28: "Người giặt đồ", 29: "Thợ máy", 16: "Lính tuần tra", 15: "Lính gác"}
XANH, CAM, MUC_ = "#2F8A4C", "#D2691E", "#1E2230"
d = json.load(open(os.path.join(GOC, "docs/design/map-moi/ban-2d/can-cu.json"), encoding="utf8"))


def hinh(ma, cao=900):
    for p in (os.path.join(vao, f"{ma}-truoc.png"), os.path.join(vao, "..", "day", f"{ma}-truoc.png")):
        if os.path.exists(p):
            t = Image.open(p).convert("RGBA")
            k = cao / 900 * (19.5 / 15.5 if ma.startswith("n32") else 1)
            return t.resize((int(t.width * k), int(t.height * k)), Image.LANCZOS)
    raise FileNotFoundError(ma)


# Bảng 1
W, H, TD = 560, 690, 46
GD = [("Một nhà có em nhỏ", ["n32", "n33", "n34"]), ("Một nhà khác", ["n35b", "n33b", "n32b"]), ("Ba thế hệ", ["n37", "n25", "n36", "n34b"])]
b = Image.new("RGB", (W * 5 + 20, 130 + 2 * (H + TD) + 900), "#A9C6D8")
ve = ImageDraw.Draw(b)
ve.text((24, 14), "10 kiểu dân cư bình thường", font=f(46), fill=MUC_)
ve.text((24, 76), "Ở cả trong hầm và ngoài hầm, có người đứng theo nhóm, có người đi lại.", font=f(25, False), fill=MUC_)
for i, (n, t) in enumerate(TEN.items()):
    x, y = 10 + i % 5 * W, 122 + i // 5 * (H + TD)
    ve.rectangle((x, y, x + W - 8, y + TD), fill=XANH)
    ve.text((x + 14, y + 7), f"N{n}. {t}", font=f(27), fill="white")
    a = Image.open(os.path.join(vao, f"n{n}-truoc.png")).convert("RGBA").crop((20, 60, 680, 860)).resize((569, 690), Image.LANCZOS)
    b.paste(a, (x - 4, y + TD), a)
y = 122 + 2 * (H + TD) + 12
ve.rectangle((10, y, b.width - 18, y + TD), fill="#2F62B5")
ve.text((24, y + 7), "Ví dụ ba gia đình. Sáu kiểu (N32, N33, N34, N35, N38, N39) có thêm bản đổi da, tóc, áo để các nhà không giống hệt nhau.", font=f(27), fill="white")
x = 10
for ten, ds in GD:
    buoc = 245
    for i, ma in enumerate(ds):
        t = hinh(ma, 760)
        chan = {"n32": 0.895, "n32b": 0.895}.get(ma, 0.885)
        b.paste(t, (int(x + i * buoc - (t.width - 591) / 2 - 120), int(y + 850 - t.height * chan)), t)
    ve.text((x + len(ds) * buoc / 2 + 50, y + 74), ten, font=f(27), fill=MUC_, anchor="mm")
    x += len(ds) * buoc + 100
b.save(os.path.join(ra, "bang-dan-cu.png"))

# Bảng 2: chỗ đứng (x, z, mã) và tuyến đi
DUNG_NGOAI = [
    ("Nhà 1, xóm", [(-272, 268, 32), (-268, 264, 33), (-264, 269, 34)]), ("Nhà 2, xóm", [(-178, 282, 33), (-173, 286, 35)]),
    ("Nhà 3, xóm", [(-106, 288, 37), (-101, 284, 36)]), ("Đầu ngõ", [(-206, 188, 41), (-200, 191, 40)]),
    ("Quảng trường", [(-27, 90, 38), (-22, 93, 39), (22, 104, 37)]), ("Sân chơi", [(-112, 262, 34), (-108, 258, 36)]),
    ("Chợ", [(192, 138, 40), (262, 154, 32), (266, 150, 34)]), ("Quán rượu", [(-66, 160, 41), (-120, 128, 38)]),
]
TUYEN_NGOAI = [
    ([40], ["Ngõ sân chung:-85,273>-9,264", "Phố Cửa Hầm:-7,192>0,80"]), ([35, 35], ["Phố đầu xóm"]), ([41], ["Ngõ sát tường Nam"]),
    ([39], ["Lối xuyên chợ"]), ([26], ["Lối sau chợ"]), ([32, 34], ["Lối tây chợ"]), ([38], ["Ngõ quán rượu"]),
    ([24], ["Phố sinh hoạt"]), ([28], ["Lối bếp chung"]), ([16, 16], ["Sân hầm – chỉ huy"]), ([16, 16], ["Sân hầm – phố chợ – trường bắn"]),
]
TANG1 = dict(dung=[("Trước phòng ăn", [(-92, -56, 32), (-87, -54, 35), (-60, -54, 40)]), ("Góc ghế nghỉ", [(-42, -47, 37), (-37, -45, 25), (-31, -48, 36)]), ("Phòng chung", [(78, -81, 33), (84, -79, 34), (89, -81, 38)]), ("Dàn rau", [(-150, -52, 24), (-132, -52, 39)]), ("Sảnh giữa", [(-9, -36, 32), (-5, -33, 34), (11, -38, 41)]), ("Kho, xưởng", [(108, -53, 26), (152, -53, 29)])],
             tuyen=[([40, 39], [(-160, -70), (160, -70), (160, -58), (-160, -58)]), ([26], [(4, 20), (4, -54.5), (100, -54.5)]), ([27, 34], [(-40, -67), (40, -67), (40, -61), (-40, -61)])])
TANG2 = dict(dung=[("Trước cửa nhà", [(-138, -84, 33), (-133, -82, 36)]), ("Trước cửa nhà", [(-52, -84, 32), (-47, -82, 35)]), ("Ghế lan can", [(36, -84, 37), (41, -82, 25)]), ("Bàn ăn", [(-43, -49, 41), (-50, -46, 33)]), ("Trước cửa nhà", [(112, -84, 40), (117, -82, 34)]), ("Bàn ăn", [(6, -45, 38), (-6, -42, 39)]), ("Trước cửa nhà", [(92, -44, 32), (97, -42, 36)])],
             tuyen=[([35, 33, 41], [(-163, -79), (163, -79), (163, -49), (-163, -49)])])

T = 2.5
CX = 2600
b = Image.new("RGB", (CX, 2860), "#F4F0E8")
ve = ImageDraw.Draw(b)
dem = {"dung": 0, "di": 0}


def cham(x, y, n, mau):
    r = 17
    ve.ellipse((x - r, y - r, x + r, y + r), fill=mau, outline="white", width=3)
    ve.text((x, y), str(n), font=f(17), fill="white", anchor="mm")


def tuyen(ds, ma, kin=False):
    if kin:
        ds = ds + ds[:1]
    L = [0]
    for p, q in zip(ds, ds[1:]):
        L.append(L[-1] + math.dist(p, q))

    def tai(s):
        i = max(k for k in range(len(ds) - 1) if L[k] <= s)
        k = (s - L[i]) / max(1e-6, L[i + 1] - L[i])
        p, q = ds[i], ds[i + 1]
        return p[0] + (q[0] - p[0]) * k, p[1] + (q[1] - p[1]) * k, math.atan2(q[1] - p[1], q[0] - p[0])

    s = 0
    while s < L[-1]:
        a, c = tai(s), tai(min(L[-1], s + 14))
        ve.line((a[0], a[1], c[0], c[1]), fill=CAM, width=7)
        s += 24
    nhom = len(ma)
    for s in ([L[-1]] if kin else [0.1, L[-1] - 0.1]):  # mũi tên hai đầu
        x, y, g = tai(min(s, L[-1] - 0.1))
        if not kin and s < 1:
            g += math.pi
        ve.polygon([(x + 20 * math.cos(g), y + 20 * math.sin(g)), (x + 15 * math.cos(g + 2.3), y + 15 * math.sin(g + 2.3)), (x + 15 * math.cos(g - 2.3), y + 15 * math.sin(g - 2.3))], fill=CAM)
    for i, n in enumerate(ma):
        x, y, _ = tai(L[-1] * ((i + 0.3) / nhom if kin else 0.45) + (0 if kin else i * 38))
        cham(x, y, n, CAM)
        dem["di"] += 1


def nhan(x, y, t, co=20):
    w = ve.textlength(t, font=f(co)) / 2 + 8
    ve.rounded_rectangle((x - w, y - co * 0.72, x + w, y + co * 0.72), 7, fill="#FFFFFF", outline="#8C8778")
    ve.text((x, y), t, font=f(co), fill=MUC_, anchor="mm")


# ngoài hầm
OY = 130
P = lambda x, z: (int((x + 505) * T) + 20, int((z + 105) * T) + OY)
v = d["vung"][0]
ve.polygon([P(v[i], v[i + 1]) for i in range(0, len(v), 2)], fill="#DDE3D3")
for v in d["vung"][1:]:
    ve.polygon([P(v[i], v[i + 1]) for i in range(0, len(v), 2)], fill="#D5D6DA")
for q in d["duong"]:
    ve.line([P(*p) for p in q["diem"]], fill="#CDC4AE", width=int(q["rong"] * T), joint="curve")
for m in d["mon"]:
    g = math.radians(m[3])
    c, s = math.cos(g), math.sin(g)
    for h in d["mau"][m[0]]["hinh"]:
        q = [P(m[1] + h[i] * c - h[i + 1] * s, m[2] + h[i] * s + h[i + 1] * c) for i in range(0, len(h), 2)]
        if len(q) > 2:
            ve.polygon(q, fill="#B9B3A6")
ve.rectangle((0, 0, CX, OY - 6), fill="#F4F0E8")
ve.rectangle((0, P(0, 372)[1], CX, 2860), fill="#F4F0E8")
ve.text((30, 16), "Dân cư trong căn cứ: chỗ đứng và tuyến đi lại", font=f(46), fill=MUC_)
ve.ellipse((34, 84, 62, 112), fill=XANH)
ve.text((72, 84), "đứng theo nhóm", font=f(24), fill=MUC_)
ve.ellipse((340, 84, 368, 112), fill=CAM)
ve.text((378, 84), "đi lại theo nét đứt", font=f(24), fill=MUC_)
ve.text((680, 84), "Chỉ vẽ dân cư và người đi lại. Lính gác, người bán xem bản đồ trước. Chỗ đứng là ước lượng.", font=f(24, False), fill=MUC_)
ve.text((30, OY + 4), "Ngoài hầm", font=f(34), fill=MUC_)
DUONG = {q["ten"]: q["diem"] for q in d["duong"]}
for ma, ds in TUYEN_NGOAI:
    D = []
    for t in ds:
        ten, _, cat = t.partition(":")
        q = DUONG[ten]
        if cat:
            a, c = (tuple(map(float, k.split(","))) for k in cat.split(">"))
            i, j = (min(range(len(q)), key=lambda n: math.dist(q[n], k)) for k in (a, c))
            q = q[i: j + 1] if i <= j else q[j: i + 1][::-1]
        D += [P(*k) for k in q]
    tuyen(D, ma)
for ten, ds in DUNG_NGOAI:
    for i, (x, z, n) in enumerate(ds):
        p = P(x, z)
        cham(p[0] + (i - (len(ds) - 1) / 2) * 14, p[1] + (i % 2) * 10, n, XANH)
        dem["dung"] += 1
for x, z, t in ((-222, 158, "Khu chỉ huy"), (-62, 384, ""), (-430, 110, "Vườn, ao cá"), (-400, 250, "Chuồng trại"), (-222, 328, "Xóm dân cư"), (134, 335, "Bãi xe"), (190, 100, "Chợ"), (420, 20, "Trường bắn"), (455, 118, "Bến hàng"), (0, 52, "Quảng trường"), (0, -45, "Hầm (xem hình dưới)"), (-88, 112, "Quán rượu")):
    if t:
        nhan(*P(x, z), t)

# trong hầm
k = next(i for i, m in enumerate(d["mon"]) if m[0] == "shelter")
S = 7.2


def tang(ten, y0, lo0, du):
    Q = lambda x, z: ((x + 180) * S, (z + 100) * S + y0)
    ve.text((30, y0 - 44), ten, font=f(34), fill=MUC_)
    for h in sorted(d["khoi"][k], key=lambda h: h[6]):
        x, z, w, l, g, lo, hi = h
        if lo > lo0 + 4 or hi < lo0 + 0.1 or lo < lo0 - 0.8 or z < -101 or z > -27 or abs(x) > 176 or (abs(z) > 300):
            continue
        g = math.radians(g)
        c, s = math.cos(g), math.sin(g)
        o = [(x + a * w / 2 * c - e * l / 2 * s, z + a * w / 2 * s + e * l / 2 * c) for a, e in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        o = [Q(min(176, max(-176, p[0])), min(-27, max(-101, p[1]))) for p in o]
        r = min(1, max(0, (hi - lo0) / 8))
        ve.polygon(o, fill=tuple(int(a + (e - a) * r) for a, e in zip((226, 223, 216), (110, 116, 138))))
    for ma, ds in du["tuyen"]:
        kin = ds[0][0] != 4
        tuyen([Q(*p) for p in ds if p[1] < -26] if kin else [Q(4, -28)] + [Q(*p) for p in ds[1:]], ma, kin)
    for ten, ds in du["dung"]:
        for x, z, n in ds:
            cham(*Q(x, z), n, XANH)
            dem["dung"] += 1
        x = sum(p[0] for p in ds) / len(ds)
        z = ds[0][1]
        nhan(Q(x, 0)[0], Q(0, z)[1] + (44 if -56 < z < -50 else -38), ten, 18)


y = P(0, 372)[1] + 70
tang("Trong hầm, tầng dưới", y, 0, TANG1)
y += int(74 * S) + 80
tang("Trong hầm, tầng trên (trước cửa các căn nhà)", y, 14.2, TANG2)
y += int(74 * S) + 26
ve.rectangle((0, y, CX, 2860), fill="#F4F0E8")
ve.text((30, y), "Số trong chấm là số của người:", font=f(24), fill=MUC_)
for i, (n, t) in enumerate(list(TEN.items()) + [(a, c) for a, c in CU.items() if a != 15]):
    x, yy = 30 + i % 6 * 425, y + 44 + i // 6 * 36
    ve.text((x, yy), f"{n}  {t}", font=f(23, False), fill=MUC_)
b = b.crop((0, 0, CX, y + 44 + 3 * 36 + 20))
b.save(os.path.join(ra, "cho-dung-dan-cu.png"))
print(dem)
