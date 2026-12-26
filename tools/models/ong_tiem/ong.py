"""Công thức 13 ống tiêm: CN1 đến CN4 (ống cứu thương nhanh) và TS1 đến TS9 (ống tăng sức).

Hình theo icon đã duyệt ở assets/export/icons/do-tieu-hao/. Dùng khối của tools/models/bac7/khoi7.py, đơn vị icon
(ống cao khoảng 3,4), trước mặt -Y, trên +Z. Ba phần: `Than`, `Nut` (nút bấm, thụt vào khi chích) và mảnh sáng
`Than_Sang1` (vòng báo của TS, ruột thuốc của CN) để code làm sáng lên lúc chích. Đầu chạm người luôn đậy kín, không lộ kim.
"""

import math
import os

import bmesh
import khoi7 as k7
import tranh7
from khoi7 import bo_goc, dun, hop, mon, phan, them, tien, tru
from PIL import Image

NHAN = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "icons", "do_tieu_hao", "nhan")
DAI = 1.05  # chiều dài ống (stud): bàn tay R15 rộng 1 stud, ống ngắn hơn thì lọt trong nắm tay
TRANG, KEM, THEP, THEP2, TOI, VANG = "E9E6DC", "C3C0B6", "B4BCC8/k", "8A93A1/k", "2F343F/x", "DDA63A/k"
DUNG = k7.DUNG


def dang_ky(ten):
    """Nhãn PNG của bộ icon thành hình nướng được."""
    im = Image.open(os.path.join(NHAN, ten + ".png")).convert("RGBA")
    nen = Image.new("RGBA", im.size, im.getpixel((im.width // 2, 6)))
    nen.alpha_composite(im)

    def ve(d, w, h):
        d._image.paste(nen.convert("RGB").resize((w, h), Image.LANCZOS))

    tranh7.HINH[ten] = (ve, im.width, im.height)
    return im.width / im.height


def quanh(ten, r, z, cao, nen, doan=4):
    """Nhãn ôm quanh thân tròn, giữ đúng tỉ lệ ảnh, tâm ở mặt trước."""
    rong = cao * dang_ky(ten)
    bm = bmesh.new()
    luoi = [[[bm.verts.new((rong * (i / doan - 0.5), cao * (j - 0.5), lop)) for j in range(2)] for i in range(doan + 1)] for lop in (0.0, 0.012)]
    duoi, tren = luoi
    for i in range(doan):
        bm.faces.new([tren[i][0], tren[i + 1][0], tren[i + 1][1], tren[i][1]]).material_index = 1
        bm.faces.new([duoi[i][0], duoi[i][1], duoi[i + 1][1], duoi[i + 1][0]])
        for j in range(2):
            a = [tren[i][j], tren[i + 1][j], duoi[i + 1][j], duoi[i][j]]
            bm.faces.new(a if j else a[::-1])
    for i in (0, doan):
        bm.faces.new([tren[i][0], tren[i][1], duoi[i][1], duoi[i][0]])
    for v in bm.verts:  # uốn phẳng thành cung: x là độ dài cung, y là chiều cao, z là độ nhô
        g, rr = v.co.x / r, r + v.co.z
        v.co = (rr * math.sin(g), -rr * math.cos(g), z + v.co.y)
    them(bm, [nen, f"@{ten}|{rong}|{cao}"], vien=False)
    vo = k7.VO[-1]
    vo["cuc"] = [(math.atan2(x, -y) * r, q - z, 0) for x, y, q in vo["cuc"]]


# ---- TS: bút thon nhiều khúc, thân là một khối tròn xoay liền ----
def ong_but(ma, mau, dam, manh):
    tren, vong, nap = (TRANG, VANG, dam) if manh else (mau, THEP, "C9D0D9/b")
    bien = [
        (0.10, -1.48, nap), (0.19, -1.42, nap), (0.235, -1.26, nap), (0.262, -1.04, nap), (0.262, -0.76, vong), (0.285, -0.75, vong),
        (0.285, -0.67, TOI), (0.225, -0.66, TOI), (0.245, -0.57, TOI), (0.22, -0.5, TOI), (0.245, -0.43, TOI), (0.225, -0.34, vong),
        (0.318, -0.32, vong), (0.318, -0.21, mau), (0.29, -0.2, mau), (0.29, 0.66, vong), (0.318, 0.67, vong), (0.318, 0.75, tren),
        (0.27, 0.8, tren), (0.27, 1.48, tren), (0.235, 1.53, TOI), (0.235, 1.63, TOI), (0.13, 1.64, TOI),
    ]  # mỗi hàng: bán kính, độ cao, màu của mặt nối lên hàng sau
    tien([(r, z) for r, z, _ in bien], nap, dai={i + 1: c for i, (_, _, c) in enumerate(bien[:-1])} | {0: nap, len(bien): TOI}, n=14, goc_min=40)
    tien([(0.262, 0.79), (0.292, 0.79), (0.292, 0.88), (0.262, 0.88)], mau + "*", vong=True, n=14, vien=False)  # vòng báo
    quanh(ma, 0.292, 0.23, 0.62, "F4EDDF")
    quanh("ts_chu", 0.272, 1.17, 0.4, "E8E6DB")
    for i in range(6):  # gân nắp, chống trượt
        a = math.radians(60 * i)
        hop((0.075, 0.05, 0.44), (0.252 * math.cos(a), 0.252 * math.sin(a), -1.0), "2B3040" if manh else THEP2, 0, (0, 0, 60 * i + 90), vien=False)
    hop((0.1, 0.06, 0.66), (0.215, 0.215, 1.2), THEP, 0.015, (0, 0, -45))  # kẹp cài
    with phan("Nut", (0, 0, 1.6), (0, 0, 1)):
        tien([(0.16, 1.58), (0.16, 1.74), (0.27, 1.79), (0.27, 1.86), (0.22, 1.91)], dam, dai={0: dam, 1: dam, 2: vong, 3: vong, 4: vong, 5: vong}, n=14, goc_min=40)


# ---- CN: vỏ dẹt khía rãnh, cửa sổ thấy ruột thuốc ----
def ong_nhanh(ma, mau, dam, ruot, manh):
    def dot(w, h, r, day, z, c, b=0.03, **k):
        dun(bo_goc(w, h, r, 2), day, c, (0, 0, z), b=b, doan=1, **k)

    for i in range(7):
        z = -1.05 + i * 0.36
        dot(0.76, 0.62, 0.16, 0.27, z, mau if i > 4 else TRANG)
    dot(0.64, 0.5, 0.13, 1.9, -0.27, KEM, 0, vien=False)
    dot(0.64, 0.5, 0.13, 0.62, 0.95, dam, 0, vien=False)
    hop((0.52, 0.06, 1.75), (0, -0.295, -0.27), TRANG, 0.02, vien=False)
    dun(bo_goc(0.42, 1.36, 0.2, 3), 0.1, THEP, (0, -0.33, 0.42), DUNG, b=0.025, doan=1)
    dun(bo_goc(0.28, 1.2, 0.135, 3), 0.02, "20242D", (0, -0.385, 0.42), DUNG, b=0, vien=False)
    tru(0.09, 0.74, (0, -0.39, 0.24), ruot + "*", b=0.03, n=10, vien=False)
    tru(0.1, 0.2, (0, -0.39, 0.72), "D5DAE1/k", b=0.02, n=10, vien=False)
    dang_ky(ma)
    k7.tranh((0.42, 0.42), ma, (0, -0.332, -0.68), DUNG, 0.02, TRANG)
    dot(0.52, 0.42, 0.09, 0.16, 1.32, TOI, 0.02)
    for s in (-1, 1):  # ngàm đen ôm quanh đầu đậy kín
        hop((0.16, 0.44, 0.3), (s * 0.18, 0, 1.52), TOI, 0.035)
    hop((0.24, 0.32, 0.16), (0, 0, 1.46), "5A6273/k", 0.03, vien=False)
    if manh:
        for z in (-0.87, 0.57):
            dot(0.8, 0.66, 0.17, 0.09, z, VANG, 0.02, vien=False)
    with phan("Nut", (0, 0, -1.2), (0, 0, 1)):
        dot(0.52, 0.44, 0.11, 0.46, -1.42, mau, 0.05)
        hop((0.28, 0.05, 0.2), (0, -0.215, -1.42), dam, 0.015, vien=False)
        for s in (-1, 1):
            hop((0.05, 0.3, 0.24), (s * 0.255, 0, -1.44), dam, 0.01, vien=False)


BANG = {
    "cn1": ("OngCamMauNhanh", "C8593C", "8A3322", "E8954A", False),
    "cn2": ("OngHoiMauNhanh", "3E9A5C", "24663A", "6FE08E", False),
    "cn3": ("OngCapCuu", "3D78C4", "234F8C", "74C4FF", False),
    "cn4": ("OngCapCuuDacBiet", "7A4FC0", "4E2F88", "C58FFF", True),
    "ts1": ("OngTroLuc", "D98A3C", "8E4A18", False),
    "ts2": ("OngTroLucManh", "CC5A33", "8A2C16", True),
    "ts3": ("OngBenSuc", "4FA9CC", "1F6488", False),
    "ts4": ("OngBenSucManh", "3F72C8", "20428C", True),
    "ts5": ("OngChiuDau", "8F6CCB", "553690", False),
    "ts6": ("OngChongChayMau", "CF5264", "8C2438", False),
    "ts7": ("OngTapTrung", "3DA08F", "176255", False),
    "ts8": ("OngChienDau", "5C667C", "2C3344", True),
    "ts9": ("OngTaiTao", "5FAE5A", "276B34", True),
}
for _ma, (_ten, *_q) in BANG.items():
    _cao = 3.39 if _ma[0] == "t" else 3.32
    mon(_ma, ten=_ten, rong=DAI / _cao, sai=0.012)(lambda ma=_ma, q=_q: (ong_nhanh if ma[0] == "c" else ong_but)(ma, *q))
