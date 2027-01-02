"""Hai bảng gửi duyệt của NPC ngoại cảnh: hình 20 kiểu người và chỗ đứng dự kiến trên bản 2D căn cứ.
python tools/models/npc/bang_nen.py THU_MUC_ANH THU_MUC_RA (chạy chup.py n12 ... n31 trước). Chỗ đứng là ước lượng, chưa đặt từng stud."""

import json
import os
import sys
from collections import Counter

import numpy as np
from PIL import Image, ImageDraw, ImageFont

vao, ra = sys.argv[1:3]
GOC = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..")
f = lambda co, dam=True: ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/DejaVuSans{'-Bold' if dam else ''}.ttf", co)
NHOM = [
    ("Chỉ huy và lính của căn cứ", "#2F62B5", [(12, "Chỉ huy"), (13, "Sĩ quan tham mưu"), (14, "Lính thông tin"), (15, "Lính gác cổng"), (16, "Lính tuần tra"), (17, "Lính gác tháp"), (18, "Huấn luyện viên bắn")]),
    ("Người bán trang trí", "#C23B36", [(19, "Đầu bếp"), (20, "Bán rau quả"), (21, "Bán cá"), (22, "Bán vải, đồ đi đường"), (23, "Sửa đồ điện")]),
    ("Dân cư", "#2F8A4C", [(24, "Nông dân"), (25, "Bà cụ"), (26, "Khuân vác"), (27, "Trẻ em"), (28, "Người giặt đồ")]),
    ("Ngoại cảnh", "#8A4FB0", [(29, "Thợ máy"), (30, "Nhạc công"), (31, "Phi công")]),
]
MAU = {n: m for _, m, ds in NHOM for n, _ in ds}
TEN = {n: t for _, _, ds in NHOM for n, t in ds}

# Chỗ đứng (x, z) theo bản 2D
d = json.load(open(os.path.join(GOC, "docs/design/map-moi/ban-2d/can-cu.json"), encoding="utf8"))
CHO = {
    12: [(-236, 96)], 13: [(-228, 108), (-236, 82)], 14: [(-212, 74), (418, 196), (-133, 36)],
    15: [(-14, 350), (14, 350), (-15, 20), (15, 20), (-147, 80), (-147, 97), (373, 24), (407, 24)],
    16: [(0, 240), (230, 112), (-180, 262), (-362, 100)],
    17: [(m["x"], m["z"]) for m in d["moc"] if m["ten"].startswith("Tháp canh")],
    18: [(390, 12)],
    24: [(-434, 62), (-450, 111), (-399, 110), (-396, 214), (-423, 143)], 25: [(43, 139), (-150, 268), (-330, 226)],
    26: [(403, 136), (420, 116), (231, 288), (110, 240), (96, 258)], 27: [(12, 96), (-120, 268), (-230, 246), (-33, 143)],
    28: [(-332, 151), (-315, 131), (-157, 277)], 29: [(122, 300), (152, 308), (25, 245), (327, 250)], 30: [(-80, 122), (-20, 98)], 31: [(272, 272)],
    19: [(-330, 204)], 20: [], 21: [], 22: [], 23: [],
}
DOI = {(109, 39): None, (171, 170): "market2", (146, 41): None, (289, 125): "market6", (137, 85): None, (205, 169): "market2", (171, 84): None, (255, 123): "market6"}
BAN = dict(market1=20, market2=21, market3=19, market4=20, market5=22, market6=20, market7=19, market8=19, market9=19, market10=19, market11=19, market12=21, market13=29, market14=23, market15=22, market16=23, market17=22, market18=22)
quay = 0
for m in d["mon"]:
    if m[0].startswith("market"):
        mau = next((v for (x, z), v in DOI.items() if abs(x - m[1]) < 2 and abs(z - m[2]) < 2), m[0])
        if mau:
            CHO[BAN[mau]].append((m[1], m[2]))
            quay += 1
print("quầy chưa có người", quay, "tổng", sum(map(len, CHO.values())), {TEN[k]: len(v) for k, v in CHO.items()})

# Bảng 1: hình
W, H, DAU, COT = 560, 690, 46, 5
b = Image.new("RGB", (W * COT + 20, 4 * (H + DAU) + 190), "#A9C6D8")
ve = ImageDraw.Draw(b)
ve.text((24, 16), "20 kiểu NPC mới cho căn cứ", font=f(46), fill="#1E2230")
ve.text((24, 78), "N12 đến N17 mặc đồ xanh lam của căn cứ, để không lẫn với lính địch trong trận.", font=f(25, False), fill="#1E2230")
x = 24
for ten, mau, ds in NHOM:
    ve.rounded_rectangle((x, 124, x + 30, 154), 6, fill=mau)
    ve.text((x + 42, 124), ten, font=f(25), fill="#1E2230")
    x += 90 + ve.textlength(ten, font=f(25))
for i, n in enumerate(n for _, _, ds in NHOM for n, _ in ds):
    x, y = 10 + i % COT * W, 180 + i // COT * (H + DAU)
    ve.rectangle((x, y, x + W - 8, y + DAU), fill=MAU[n])
    ve.text((x + 14, y + 7), f"N{n}. {TEN[n]}", font=f(27), fill="white")
    t = Image.open(os.path.join(vao, f"n{n}-truoc.png")).convert("RGBA")
    t = t.crop((20, 60, 680, 860)).resize((569, 690), Image.LANCZOS)
    s = Image.open(os.path.join(vao, f"n{n}-sau.png")).convert("RGBA")
    s = s.resize((700, 900), Image.LANCZOS).crop((20, 60, 680, 860)).resize((165, 200), Image.LANCZOS)
    b.paste(s, (x + W - 172, y + DAU + H - 206), s)
    b.paste(t, (x - 46, y + DAU), t)
b.save(os.path.join(ra, "bang-20-npc.png"))

# Bảng 2: chỗ đứng
T, LX, LZ = 2.3, 530, 118
b = Image.new("RGB", (int(1060 * T), int(500 * T) + 470), "#F4F0E8")
ve = ImageDraw.Draw(b)
P = lambda x, z: (int((x + LX) * T), int((z + LZ) * T) + 110)
v = d["vung"][0]
ve.polygon([P(v[i], v[i + 1]) for i in range(0, len(v), 2)], fill="#DDE3D3")
for v in d["vung"][1:]:
    ve.polygon([P(v[i], v[i + 1]) for i in range(0, len(v), 2)], fill="#D5D6DA")
for q in d["duong"]:
    ds = [P(*p) for p in q["diem"]]
    ve.line(ds, fill="#CDC4AE", width=int(q["rong"] * T), joint="curve")
for m in d["mon"]:
    g = np.radians(m[3])
    c, s = np.cos(g), np.sin(g)
    for h in d["mau"][m[0]]["hinh"]:
        q = [P(m[1] + h[i] * c - h[i + 1] * s, m[2] + h[i] * s + h[i + 1] * c) for i in range(0, len(h), 2)]
        if len(q) > 2:
            ve.polygon(q, fill="#B9B3A6")
ve.rectangle((0, 0, b.width, 112), fill="#F4F0E8")
ve.text((30, 18), "Chỗ đứng dự kiến trong căn cứ", font=f(46), fill="#1E2230")
ve.text((30, 74), "Mỗi chấm là một người. Chỗ trên hình là ước lượng, duyệt xong mới đặt đúng từng stud trên bản 2D. Chấm đen là 11 NPC đã có.", font=f(25, False), fill="#1E2230")
for p in ((34.5, -81), (36.5, -44), (-60.5, -81), (-37.6, -80), (108, 35.5), (168, 87.5), (147, 38), (134, 90.5), (-20, 72), (-110, 143), (-196.6, 35)):
    x, y = P(*p)
    ve.ellipse((x - 9, y - 9, x + 9, y + 9), fill="#20222A", outline="white", width=2)
for n, ds in CHO.items():
    for p in ds:
        x, y = P(*p)
        ve.ellipse((x - 15, y - 15, x + 15, y + 15), fill=MAU[n], outline="white", width=2)
        ve.text((x, y), str(n), font=f(15), fill="white", anchor="mm")
for x, z, t in ((0, -45, "Hầm"), (-222, 158, "Khu chỉ huy"), (-92, 182, "Quán rượu"), (-430, 82, "Vườn, ao cá"), (-330, 178, "Giặt, phơi"), (-390, 262, "Chuồng trại"), (-170, 312, "Xóm dân cư"), (-62, 384, "Cổng Nam"), (134, 335, "Bãi xe"), (230, 148, "Chợ"), (390, -20, "Trường bắn"), (455, 118, "Bến hàng"), (430, 214, "Trinh sát"), (287, 306, "Bãi đáp"), (0, 62, "Quảng trường")):
    a = P(x, z)
    w = ve.textlength(t, font=f(21)) / 2 + 8
    ve.rounded_rectangle((a[0] - w, a[1] - 15, a[0] + w, a[1] + 15), 7, fill="#FFFFFF", outline="#8C8778")
    ve.text(a, t, font=f(21), fill="#1E2230", anchor="mm")
y0, cot = int(500 * T) + 120, b.width // 4
for i, (ten, mau, ds) in enumerate(NHOM):
    x = 30 + i * cot
    ve.text((x, y0), f"{ten}: {sum(len(CHO[n]) for n, _ in ds)}", font=f(25), fill=mau)
    for j, (n, t) in enumerate(ds):
        ve.ellipse((x, y0 + 46 + j * 38, x + 28, y0 + 74 + j * 38), fill=mau)
        ve.text((x + 14, y0 + 60 + j * 38), str(n), font=f(14), fill="white", anchor="mm")
        ve.text((x + 40, y0 + 46 + j * 38), f"{t}: {len(CHO[n])}", font=f(22, False), fill="#1E2230")
b.save(os.path.join(ra, "cho-dung-20-npc.png"))
