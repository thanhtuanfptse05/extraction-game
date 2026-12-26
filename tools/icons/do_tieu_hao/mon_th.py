"""Công thức dựng hình cho các món tiêu hao. Chỉ để chụp icon kiểu B, không phải model dùng trong game.

Mặt trước là -Y, trên là +Z. rz=32 xoay mặt trước thẳng về máy ảnh. Món trong NAM được đặt nằm chéo theo khung hình
(xem chay.py). Nhãn in lấy từ thư mục nhan/ (nhan.py). Ống có nắp kín, không lộ kim; không có viên thuốc; không có
chữ thập đỏ.
"""

import math
import os
import random

import bmesh
from khoi import G, STAND, ball, box, circ, cyl, ext, frombm, item, lathe, pic, rr, torus, tube
from PIL import Image

NHAN = os.path.join(os.path.dirname(os.path.abspath(__file__)), "nhan")
TRANG, THEP, THEP2, TOI, VANG = "E9E6DC", "A9B1BC", "7D8694", "2F343F", "DDA63A"
NAM = {}  # mã: (góc chéo trên khung hình, xoay quanh trục dài)


def nam(ma, goc=45, xoay=18):
    NAM[ma] = (goc, xoay)
    return item(ma)


def dan(ten, w, h, loc, rot=STAND, bend=0, r=0.0):
    """Dán nhãn. bend là bán kính khi dán quanh thân tròn."""
    anh = Image.open(os.path.join(NHAN, ten + ".png")).convert("RGB")
    pic(w, h, lambda d, W, H: d._image.paste(anh.resize((W, H), Image.LANCZOS), (0, 0)), loc, rot, r=r, px=768, bend=bend)


def quanh(ten, r, z, h, goc=150):
    """Nhãn quấn quanh thân tròn bán kính r, tâm ở mặt trước. Hình giữ đúng tỉ lệ; phần thiếu hai bên kéo màu mép ra."""
    anh = Image.open(os.path.join(NHAN, ten + ".png")).convert("RGB")
    rong = math.radians(goc) * r

    def ve(d, W, H):
        w = round(H * anh.width / anh.height)
        nho = anh.resize((w, H), Image.LANCZOS)
        x = (W - w) // 2
        if x > 0:
            d._image.paste(nho.crop((0, 0, 1, H)).resize((x + 1, H)), (0, 0))
            d._image.paste(nho.crop((w - 1, 0, w, H)).resize((W - x - w + 1, H)), (x + w - 1, 0))
        d._image.paste(nho, (x, 0))

    pic(rong, h, ve, (0, -r - 0.006, z), STAND, px=1024, bend=r + 0.006)


def khia(r, z, h, n, c, day=0.05):
    """Khía dọc quanh nắp tròn."""
    for i in range(n):
        a = 2 * math.pi * i / n
        box((day, day, h), (r * math.cos(a), r * math.sin(a), z), c, 0.012, (0, 0, math.degrees(a)), seg=1)


def nan(f, c, seg=64, loc=(0, 0, 0), rot=(0, 0, 0), s=1):
    """Khối cầu nắn hình: f(vectơ đơn vị) trả về vị trí."""
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=seg // 2, radius=1)
    for v in bm.verts:
        v.co = f(v.co.normalized())
    return frombm(bm, c, loc, rot, s, smooth=60)


# ---------------------------------------------------------------- lọ thuốc
def lo(ma, than, nuoc, nut):
    lathe(
        [(0, -1.15), (0.5, -1.15), (0.6, -1.06), (0.6, 0.42), (0.55, 0.56), (0.36, 0.72), (0.33, 0.78), (0.33, 0.9), (0, 0.9)],
        than,
        bands={0: nuoc, 1: nuoc},
    )
    cyl(0.612, 0.05, (0, 0, -0.93), nuoc, b=0.01)
    cyl(0.612, 0.05, (0, 0, 0.44), nuoc, b=0.01)
    quanh(ma, 0.604, -0.25, 1.02, 200)
    lathe([(0.34, 0.82), (0.45, 0.84), (0.46, 0.9), (0.46, 1.1), (0.42, 1.16), (0, 1.16)], THEP)
    khia(0.455, 0.98, 0.16, 26, THEP2, 0.03)
    cyl(0.29, 0.07, (0, 0, 1.18), nut, b=0.02)
    torus(0.2, 0.02, (0, 0, 1.215), "D9DEE5")


@item("ct3", rz=16)
def _():
    lathe([(0, -1.1), (0.56, -1.1), (0.66, -1.0), (0.66, 0.5), (0.58, 0.64), (0.5, 0.68), (0, 0.68)], "C9771F", bands={0: "A65A12", 1: "A65A12"})
    cyl(0.672, 0.05, (0, 0, -0.86), "A65A12", b=0.01)
    quanh("ct3", 0.664, -0.2, 1.08, 210)
    cyl(0.56, 0.08, (0, 0, 0.7), "D8D4C8", b=0.02)
    lathe([(0.0, 0.76), (0.68, 0.76), (0.7, 0.8), (0.7, 1.16), (0.62, 1.24), (0, 1.24)], TRANG)
    khia(0.7, 0.98, 0.32, 30, "CFCBBE", 0.05)
    torus(0.44, 0.025, (0, 0, 1.24), "CFCBBE")


@item("ct5", rz=16)
def _():
    lo("ct5", "6FB2DE", "3E86C0", "2F6FC0")


@item("ct9", rz=16)
def _():
    lo("ct9", "7CC479", "4A9A50", "2E8A47")


@item("ct12", rz=16)
def _():
    lo("ct12", "A98BDC", "7A55BE", "6A3DB4")


@item("ct10", rz=20, tilt=6)
def _():
    o, dam, day = "7A804F", "5B6139", "424A2C"
    box((2.0, 0.8, 1.45), (0, 0, 0), o, 0.18, seg=3)
    for z in (0.72, 0.85):  # miệng cuộn kín
        box((2.06, 0.5, 0.15), (0, 0, z), dam, 0.06)
    box((1.5, 0.12, 0.82), (0, -0.42, -0.2), o, 0.07, seg=3)
    box((1.54, 0.14, 0.12), (0, -0.44, 0.22), dam, 0.03)
    for x in (-0.6, 0.6):
        box((0.2, 0.96, 1.5), (x, 0, 0), dam, 0.04)
        box((0.3, 0.1, 0.3), (x, -0.5, 0.42), TOI, 0.04)
        box((0.17, 0.12, 0.08), (x, -0.51, 0.45), THEP, 0.02)
        box((0.24, 0.05, 0.4), (x, -0.5, 0.08), day, 0.02)
    for z in (-0.42, -0.1, 0.22, 0.5):  # đai gài bên hông
        box((0.06, 0.56, 0.12), (1.0, 0, z), day, 0.02)
    ext(circ(0.38), 0.07, TRANG, (0, -0.5, -0.2), STAND, b=0.02)
    dan("ct10", 0.66, 0.66, (0, -0.54, -0.2), r=0.32)
    tube([(-0.32, 0, 0.88), (-0.26, 0, 1.12), (0.26, 0, 1.12), (0.32, 0, 0.88)], 0.07, day)
    torus(0.09, 0.025, (1.04, -0.1, 0.8), THEP, "y")


# ---------------------------------------------------------------- ống cứu thương nhanh, theo ảnh mẫu của Tuán
def ong_nhanh(ma, mau, dam, ruot, manh=False):
    for i in range(7):  # vỏ khía rãnh, hai đốt trên sơn màu
        z = -1.05 + i * 0.36
        c = mau if i > 4 else TRANG
        ext(rr(0.74, 0.6, 0.15, n=3), 0.28, c, (0, 0, z), b=0.035)
        if i < 6:
            ext(rr(0.62, 0.5, 0.13, n=3), 0.12, dam if i > 4 else "C3C0B6", (0, 0, z + 0.18), b=0.0)
    box((0.52, 0.06, 2.3), (0, -0.29, 0.03), TRANG, 0.02)
    box((0.52, 0.07, 0.62), (0, -0.292, 0.92), mau, 0.02)
    # cửa sổ: khung thép, lòng tối, ruột nhuộm màu
    ext([rr(0.4, 1.36, 0.2), rr(0.27, 1.22, 0.135)], 0.12, THEP, (0, -0.34, 0.42), STAND, b=0.03)
    ext(rr(0.3, 1.26, 0.15), 0.02, "20242D", (0, -0.325, 0.42), STAND, b=0)
    cyl(0.085, 0.74, (0, -0.36, 0.24), ruot, b=0.03)
    cyl(0.095, 0.1, (0, -0.36, 0.3), dam, b=0.01)
    cyl(0.07, 0.12, (0, -0.36, 0.68), "D5DAE1", b=0.01)
    cyl(0.095, 0.07, (0, -0.36, 0.77), THEP, b=0.01)
    dan(ma, 0.4, 0.4, (0, -0.326, -0.66), r=0.03)
    for s in (-1, 1):
        for z in (-1.02, -0.92, -0.82):
            box((0.05, 0.05, 0.05), (s * 0.22, -0.32, z - 0.04), "9A978C", 0.01)
    # đầu trên: ngàm đen có vạch màu
    ext(rr(0.5, 0.4, 0.08, n=3), 0.16, TOI, (0, 0, 1.36), b=0.02)
    for s in (-1, 1):
        box((0.15, 0.42, 0.24), (s * 0.18, 0, 1.54), TOI, 0.03)
    box((0.24, 0.3, 0.14), (0, 0, 1.48), "454C5A", 0.02)
    box((0.52, 0.03, 0.06), (0, -0.2, 1.4), VANG if manh else mau, 0.01)
    # đầu dưới: nút bấm màu, vân chống trượt
    ext(rr(0.5, 0.42, 0.1, n=3), 0.42, mau, (0, 0, -1.42), b=0.05)
    box((0.26, 0.05, 0.2), (0, -0.21, -1.4), dam, 0.02)
    for s in (-1, 1):
        for k in range(3):
            box((0.05, 0.3, 0.045), (s * 0.25, 0, -1.54 + k * 0.1), dam, 0.01)
    if manh:
        for z in (-0.87, 0.57):
            ext(rr(0.78, 0.64, 0.16, n=3), 0.09, VANG, (0, 0, z), b=0.02)


for _ma, _t in {
    "cn1": ("C8593C", "8A3322", "D88A4A", False),
    "cn2": ("3E9A5C", "24663A", "6FCB86", False),
    "cn3": ("3D78C4", "234F8C", "74B8EC", False),
    "cn4": ("7A4FC0", "4E2F88", "B98FF0", True),
}.items():
    nam(_ma, 52, 20)(lambda ma=_ma, t=_t: ong_nhanh(ma, *t))


# ---------------------------------------------------------------- ống tăng sức: bút thon nhiều khúc, theo ảnh mẫu
def ong_but(ma, mau, dam, manh=False):
    tren = TRANG if manh else mau
    vong = VANG if manh else THEP
    lathe([(0, 1.88), (0.24, 1.88), (0.27, 1.85), (0.27, 1.79), (0.22, 1.76), (0.19, 1.72)], vong)  # nút bấm loe
    cyl(0.17, 0.2, (0, 0, 1.68), dam, b=0.01)
    cyl(0.23, 0.1, (0, 0, 1.56), TOI, b=0.02)
    cyl(0.27, 0.8, (0, 0, 1.12), tren, b=0.04)
    quanh("ts_chu", 0.272, 1.16, 0.44, 130)
    cyl(0.285, 0.06, (0, 0, 0.76), dam, b=0.015)
    for z in (0.7, -0.26):
        cyl(0.31, 0.08, (0, 0, z), vong, b=0.02)
    cyl(0.29, 0.92, (0, 0, 0.22), mau, b=0.04)
    quanh(ma, 0.292, 0.22, 0.6, 118)
    for z in (-0.38, -0.47, -0.56):  # cổ khía
        cyl(0.235, 0.06, (0, 0, z), TOI, b=0.015)
    nap = dam if manh else "C9D0D9"
    lathe([(0.2, -0.6), (0.255, -0.62), (0.255, -1.1), (0.23, -1.34), (0.17, -1.46), (0, -1.48)], nap)  # nắp đậy kín
    for i in range(8):
        a = math.radians(45 * i + 10)
        box((0.07, 0.03, 0.42), (0.248 * math.cos(a), 0.248 * math.sin(a), -0.98), THEP2 if not manh else "2B3040", 0.01, (0, 0, math.degrees(a) + 90))
    cyl(0.262, 0.05, (0, 0, -0.7), vong, b=0.01)
    box((0.09, 0.05, 0.62), (0.2, -0.2, 1.2), THEP, 0.02, (0, 0, 45))  # kẹp cài


for _ma, _t in {
    "ts1": ("D98A3C", "8E4A18", False),
    "ts2": ("CC5A33", "8A2C16", True),
    "ts3": ("4FA9CC", "1F6488", False),
    "ts4": ("3F72C8", "20428C", True),
    "ts5": ("8F6CCB", "553690", False),
    "ts6": ("CF5264", "8C2438", False),
    "ts7": ("3DA08F", "176255", False),
    "ts8": ("5C667C", "2C3344", True),
    "ts9": ("5FAE5A", "276B34", True),
}.items():
    nam(_ma, 50, 16)(lambda ma=_ma, t=_t: ong_but(ma, *t))


# ---------------------------------------------------------------- đồ ăn
@item("da1", rz=20)
def _():
    def f(v):
        a = math.atan2(v.y, v.x)
        k = 1 + 0.035 * math.cos(5 * a) * (1 - v.z) * 0.5
        r = math.hypot(v.x, v.y)
        z = v.z * 1.06
        lom = math.exp(-((r / 0.34) ** 2))
        z += -0.36 * lom if v.z > 0 else 0.2 * lom
        co = 1 - 0.2 * max(0, -v.z) ** 1.3
        return (v.x * k * co * 1.03, v.y * k * co * 1.03, z)

    nan(f, "B8322A", 80)
    ball(0.26, (0, 0, 0.71), "B08A3A", (1, 1, 0.14))
    tube([(0, 0, 0.6), (0.03, 0, 0.98), (0.16, 0.02, 1.32)], 0.05, "6B4526", radii=[0.8, 0.9, 1.3])
    la = [(0, 0), (0.2, 0.16), (0.5, 0.19), (0.86, 0), (0.5, -0.17), (0.2, -0.14)]
    with G((0.06, -0.02, 1.08), (28, -24, -14)):
        ext(la, 0.05, "5C9440", curve=True, b=0.015)
        tube([(0.02, 0, 0.03), (0.4, 0.02, 0.035), (0.76, 0, 0.03)], 0.014, "35602A")
        for x in (0.24, 0.42, 0.58):
            for s in (-1, 1):
                tube([(x, 0, 0.03), (x + 0.1, s * 0.09, 0.03)], 0.01, "35602A", curve=False)
    q = random.Random(2)
    for _i in range(26):  # chấm vỏ táo
        a, z = q.uniform(-2.6, 0.4), q.uniform(-0.5, 0.6)
        r = math.sqrt(1 - z * z) * (1 - 0.2 * max(0, -z) ** 1.3) * 1.03
        ball(0.016, (r * math.cos(a), r * math.sin(a), z * 1.06), "CF6A4A")


def cu_khoai(loc, rot, s, hat):
    q = random.Random(hat)
    p = [q.uniform(0, 6) for _i in range(4)]
    f = lambda v: v * (1 + 0.06 * math.sin(2.3 * v.x + p[0]) + 0.05 * math.sin(3.1 * v.y + p[1]) + 0.05 * math.sin(2.7 * v.z + p[2]))  # noqa: E731
    with G(loc, rot, s):
        nan(lambda v: (f(v).x * 1.32, f(v).y * 0.92, f(v).z * 0.86), "B98A4E", 72)
        for _i in range(11):
            a, b = q.uniform(-2.9, 0.2), q.uniform(-0.5, 1.1)
            from mathutils import Vector

            v = Vector((math.cos(a) * math.cos(b), math.sin(a) * math.cos(b), math.sin(b)))
            w = f(v)
            t = q.uniform(0, 180)
            with G((w.x * 1.32, w.y * 0.92, w.z * 0.86), (90 - math.degrees(b), 0, math.degrees(a) + 90)):
                ball(0.085, (0, 0, 0), "8A5E2E", (1.5, 0.6, 0.22), (0, 0, t))
                ball(0.05, (0, 0, 0.012), "5F3D1C", (1.5, 0.5, 0.22), (0, 0, t))


@item("da2", rz=10)
def _():
    cu_khoai((0.42, 0.75, 0.1), (0, -14, 30), 0.86, 5)
    cu_khoai((-0.2, -0.45, 0), (0, 8, -12), 1.0, 9)


def banh_quy(loc, rot, hat, r=0.5):
    q = random.Random(hat)
    with G(loc, rot):
        lathe([(0, -0.09), (r * 0.9, -0.09), (r, -0.03), (r, 0.03), (r * 0.9, 0.09), (r * 0.5, 0.115), (0, 0.12)], "C08C4A")
        for i in range(9):
            a, k = i * 2.4 + q.uniform(-0.3, 0.3), r * 0.8 * math.sqrt((i + 0.4) / 9)
            box((0.13, 0.11, 0.08), (k * math.cos(a), k * math.sin(a), 0.11), "4F2E1A", 0.03, (q.uniform(-15, 15), q.uniform(-15, 15), q.uniform(0, 90)))
        for i in range(8):
            a, k = i * 2.4 + 1.2, r * 0.75 * math.sqrt((i + 0.6) / 8)
            ball(0.045, (k * math.cos(a), k * math.sin(a), 0.1), "9A6A32", (1.4, 1, 0.4))


@item("da3", rz=14)
def _():
    with G((-0.1, 0.35, 0.1), (-6, 0, 0)):
        box((1.3, 0.62, 1.9), (0, 0, 0), "CFA268", 0.08, seg=3)
        dan("da3", 1.18, 1.56, (0, -0.316, -0.08), r=0.02)
        box((1.34, 0.2, 0.3), (0, 0, 1.02), "B98A50", 0.03)
        box((1.36, 0.24, 0.08), (0, 0, 1.0), "8E5A2A", 0.02)
        for i in range(9):
            box((0.04, 0.215, 0.12), (-0.6 + 0.15 * i, 0, 1.12), "A3753E", 0.01)
        box((0.02, 0.3, 1.7), (0.655, 0, -0.05), "B98A50", 0.005)
    banh_quy((0.35, -0.62, -0.72), (0, 0, 0), 1)
    banh_quy((0.3, -0.58, -0.5), (3, -5, 40), 2)
    banh_quy((0.42, -0.6, -0.29), (-4, 4, 100), 3)
    banh_quy((-0.62, -0.62, -0.42), (58, 0, -18), 4)


@item("da4", rz=-8, tilt=16)
def _():
    a, b, c = 1.9, 0.66, 0.56
    k = lambda x: max(0.0, 1 - abs(x) ** 2.6) ** 0.5  # noqa: E731

    def f(v):
        x = math.copysign(abs(v.x) ** 0.8, v.x)
        r = math.hypot(v.y, v.z) or 1
        w = k(x) * (1 + 0.05 * math.cos(x * 9.6))
        z = v.z / r * w * c
        return (x * a, v.y / r * w * b, max(z, -0.32))

    nan(f, "BE7B34", 96)
    for x0 in (-1.24, -0.62, 0.0, 0.62, 1.24):  # vết rạch thấy ruột trắng, hai mép vỏ nhô lên
        for lech, day, mau in ((0, 0.13, "EBCB8C"), (-0.13, 0.05, "9A5A22"), (0.13, 0.05, "9A5A22")):
            pts = []
            for i in range(9):
                t = -1.05 + i * 0.235
                x = x0 + lech - t * 0.26
                w = k(x / a) * (1 + 0.05 * math.cos(x / a * 9.6))
                pts.append((x, math.sin(t) * w * b, math.cos(t) * w * c - (0.05 if mau == "EBCB8C" else 0.01)))
            tube(pts, day, mau, radii=[0.3, 0.7, 0.95, 1, 1, 1, 0.95, 0.7, 0.3])
    q = random.Random(4)
    for _i in range(40):  # bột rắc
        x, t = q.uniform(-1.5, 1.5), q.uniform(-1.3, 0.6)
        w = k(x / a)
        ball(0.02, (x, math.sin(t) * w * b, math.cos(t) * w * c), "F3E4C2")


@nam("da7", 48, -8)
def _():
    box((0.84, 0.42, 1.0), (0, 0, 1.06), "A56E34", 0.1, seg=3)
    q = random.Random(3)
    for _i in range(34):
        x, z = q.uniform(-0.34, 0.34), q.uniform(0.7, 1.5)
        c = q.choice(["D9AC68", "7A4A22", "E7CB98", "B4453A", "D9AC68"])
        ball(q.uniform(0.07, 0.11), (x, -0.2, z), c, (1.35, 0.6, 1), (0, q.uniform(0, 180), 0))
    for _i in range(8):
        ball(q.uniform(0.07, 0.1), (q.uniform(-0.3, 0.3), q.uniform(-0.15, 0.12), 1.55), q.choice(["D9AC68", "7A4A22", "E7CB98"]), (1.3, 1, 0.6))
    box((1.0, 0.54, 2.0), (0, 0, -0.42), "3F8A55", 0.12, seg=3)
    for i in range(7):  # mép xé
        ext([(-0.09, 0), (0.09, 0), (0.02, 0.24)], 0.03, "3F8A55", (-0.42 + 0.14 * i, -0.262, 0.54), STAND, b=0.005)
        ext([(-0.09, 0), (0.09, 0), (0.02, 0.2)], 0.03, "D9DEE5", (-0.36 + 0.14 * i, -0.235, 0.56), STAND, b=0.005)
    with G((0, -0.276, -0.42), (90, 90, 0)):
        dan("da7", 1.5, 0.84, (0, 0, 0), (0, 0, 180), r=0.02)
    box((1.12, 0.12, 0.3), (0, 0, -1.52), "2F6B40", 0.02)
    for i in range(9):
        box((0.04, 0.15, 0.26), (-0.48 + 0.12 * i, 0, -1.52), "3F8A55", 0.01)


@item("da11", rz=24, tilt=12)
def _():
    def f(v):
        x = v.x
        w = (1 - abs(x) ** 2.3) ** 0.5 if abs(x) < 1 else 0
        r = math.hypot(v.y, v.z) or 1
        g = 1 + 0.05 * math.sin(4 * x + 1) + 0.03 * math.sin(3 * math.atan2(v.z, v.y))
        return (x * 1.12, v.y / r * w * 0.84 * g, v.z / r * w * 0.8 * g)

    nan(f, "9A4E24", 80)
    for x0 in (-0.66, -0.3, 0.06, 0.42, 0.78):  # vân nướng chéo
        pts = []
        for i in range(11):
            t = -2.5 + i * 0.32
            x = max(-0.98, min(0.98, x0 / 1.12 + 0.1 * t + 0.1))
            w = (1 - abs(x) ** 2.3) ** 0.5
            g = 1 + 0.05 * math.sin(4 * x + 1) + 0.03 * math.sin(3 * math.atan2(math.cos(t), math.sin(t)))
            pts.append((x * 1.12, math.sin(t) * w * 0.84 * g, math.cos(t) * w * 0.8 * g))
        tube(pts, 0.045, "4A2412", radii=[0.3, 0.8, 1, 1, 1, 1, 1, 1, 1, 0.8, 0.3])
    for s in (-1, 1):
        lathe([(0.3, 0), (0.24, 0.1), (0.15, 0.16)], "C98A5A", (s * 1.0, 0, 0), (0, 90 * s, 0))
        cyl(0.13, 0.62, (s * 1.3, 0, 0), "E6DAC0", "x", b=0.03)
        for y in (-1, 1):
            ball(0.19, (s * 1.62, y * 0.13, y * 0.09), "E6DAC0", (1.05, 1, 1))
    for x, t in ((-0.45, -0.75), (0.1, -0.5), (0.5, -0.9), (-0.1, -1.15), (0.3, 0.1)):  # mỡ bóng
        w = (1 - abs(x / 1.12) ** 2.3) ** 0.5
        ball(0.09, (x, math.sin(t) * w * 0.85, math.cos(t) * w * 0.81), "D9954E", (1.7, 1, 0.4), (math.degrees(-t), 0, 10))


@item("da12", tilt=24, rz=16)
def _():
    do, den = "A83A30", "2E2A2C"
    box((2.5, 1.7, 0.5), (0, 0, -0.2), do, 0.14, seg=3)
    box((2.3, 1.5, 0.08), (0, 0, 0.03), den, 0.05)
    for a, b in (((2.5, 0.1, 0.16), (0, -0.8, 0.09)), ((2.5, 0.1, 0.16), (0, 0.8, 0.09)), ((0.1, 1.7, 0.16), (-1.2, 0, 0.09)), ((0.1, 1.7, 0.16), (1.2, 0, 0.09)),
                 ((0.08, 1.5, 0.15), (0.08, 0, 0.08)), ((1.1, 0.08, 0.15), (0.64, 0.02, 0.08))):
        box(a, b, do, 0.03)
    q = random.Random(5)
    box((1.12, 1.4, 0.26), (-0.56, 0, 0.12), "EDE8DA", 0.1, seg=3)
    for _i in range(120):
        x, y = q.uniform(-0.5, 0.5), q.uniform(-0.64, 0.64)
        ball(0.036, (-0.56 + x, y, 0.255), q.choice(["F7F4EA", "FFFFFF", "DDD6C4"]), (1.8, 1, 0.8), (0, 0, q.uniform(0, 180)))
    ball(0.17, (-0.56, 0.02, 0.32), "B8322A", (1, 1, 0.8))
    for _i in range(16):
        a, r = q.uniform(0, 6.3), q.uniform(0.24, 0.42)
        ball(0.022, (-0.56 + r * math.cos(a), r * math.sin(a), 0.285), "2E2A2C", (1.6, 1, 0.6), (0, 0, q.uniform(0, 180)))
    for i in range(5):  # thịt nướng thái lát
        with G((0.27 + 0.185 * i, 0.4, 0.2), (0, 24, 0)):
            box((0.1, 0.62, 0.34), (0, 0, 0), "8A4A26", 0.04)
            box((0.104, 0.5, 0.2), (0, 0, -0.02), "C98A5E", 0.02)
    for x, y in ((0.3, -0.2), (0.3, -0.5), (0.52, -0.36)):  # bông cải
        cyl(0.06, 0.16, (x, y, 0.12), "9CBF6A", b=0.01)
        for i in range(7):
            a = i * 0.9
            ball(0.085, (x + (0.09 if i else 0) * math.cos(a), y + (0.09 if i else 0) * math.sin(a), 0.24 + (0 if i else 0.05)), "4A8A3C" if i % 2 else "5C9E48")
    ball(0.25, (0.88, -0.36, 0.1), "F3EFE4", (1, 1.15, 0.62))  # nửa quả trứng
    cyl(0.225, 0.02, (0.88, -0.36, 0.24), "FFFFFF", b=0.005)
    ball(0.13, (0.88, -0.36, 0.24), "E8A02E", (1, 1, 0.4))
    for x, y in ((-0.8, 0.3), (-0.3, 0.4), (0.7, 0.45)):  # hơi nóng
        hoi = tube([(x, y, 0.62), (x + 0.1, y, 0.8), (x - 0.06, y, 1.0), (x + 0.06, y, 1.22), (x - 0.02, y, 1.4)], 0.05, "DCE3EA", radii=[0.4, 1, 1.15, 1, 0.3])
        hoi.visible_shadow = False


@item("da13", rz=16, tilt=6)
def _():
    o, dam = "7D7850", "5F5B38"
    with G((-0.15, 0.3, 0.12), (-8, 0, 0)):
        nan(lambda v: (math.copysign(abs(v.x) ** 0.45, v.x) * 0.86, v.y * 0.34, math.copysign(abs(v.z) ** 0.5, v.z) * 1.0), o, 72)
        for z in (1.0, -0.98):
            box((1.72, 0.09, 0.26), (0, 0, z), dam, 0.02)
            for i in range(14):
                box((0.04, 0.12, 0.2), (-0.78 + 0.12 * i, 0, z), o, 0.01)
        for s in (-1, 1):
            box((0.05, 0.07, 1.9), (s * 0.85, 0, 0), dam, 0.02)
        for x in (-0.8, 0.8):
            ext([(0, 0), (0.09, 0.05), (0, 0.1)], 0.1, "C9543B", (x, -0.02, 0.82), STAND, b=0.005)
        dan("da13", 1.14, 0.84, (0, -0.35, 0.12), r=0.03)
    with G((0.72, -0.62, -0.62)):
        lathe([(0, -0.34), (0.46, -0.34), (0.5, -0.3), (0.46, -0.26), (0.46, 0.26), (0.5, 0.3), (0.46, 0.34), (0.42, 0.29), (0, 0.29)], "C9543B", bands={0: THEP, 1: THEP, 2: THEP, 4: THEP, 5: THEP, 6: THEP, 7: "C5CBD4"})
        quanh("da13hop", 0.462, 0, 0.48, 170)
        torus(0.34, 0.015, (0, 0, 0.295), THEP2)
        torus(0.1, 0.03, (0.02, -0.14, 0.32), THEP2, s=(1, 1.3, 1))
        cyl(0.05, 0.03, (0.02, 0.0, 0.31), THEP2, b=0.01)
    with G((-0.6, -0.66, -0.8), (0, 0, -10)):
        for i in range(4):
            box((0.72, 0.56, 0.1), (0.02 * (i % 2), 0, -0.1 + 0.115 * i), "C99A52" if i % 2 else "B98540", 0.03)
        for x in (-0.24, 0, 0.24):
            for y in (-0.16, 0.0, 0.16):
                cyl(0.028, 0.02, (x + 0.02, y, 0.3), "7A4E20", b=0.0, seg=10)


# ---------------------------------------------------------------- nước uống
def nap_van(z, r, h, c, dam, n=22):
    lathe([(0, z), (r, z), (r + 0.02, z + 0.03), (r + 0.02, z + h - 0.05), (r - 0.04, z + h), (0, z + h)], c)
    khia(r + 0.015, z + h / 2, h * 0.66, n, dam, 0.035)


@item("nu1", rz=12)
def _():
    xanh, dam = "A5D3E8", "6FAFD0"
    lathe(
        [(0, -1.0), (0.54, -1.0), (0.66, -0.9), (0.66, -0.62), (0.61, -0.57), (0.66, -0.52), (0.66, 0.2), (0.61, 0.25), (0.66, 0.3), (0.62, 0.5), (0.32, 0.74), (0.29, 0.86), (0, 0.86)],
        xanh, bands={0: dam, 1: dam, 3: dam, 4: dam, 6: dam, 7: dam},
    )
    quanh("nu1", 0.662, -0.16, 0.66, 200)
    cyl(0.36, 0.05, (0, 0, 0.8), "D8D4C8", b=0.01)
    nap_van(0.84, 0.33, 0.28, TRANG, "C3C0B6")


@item("nu2", rz=12)
def _():
    xanh, dam = "9CCBE6", "5F9FCB"
    p, bands = [(0, -1.5), (0.36, -1.5), (0.44, -1.42)], {0: dam, 1: dam}
    for i in range(4):
        z = -1.36 + i * 0.24
        p += [(0.46, z), (0.46, z + 0.15), (0.4, z + 0.19)]
        bands[len(p) - 2] = dam
    p += [(0.46, -0.4), (0.46, 0.4), (0.41, 0.45), (0.46, 0.5), (0.44, 0.74), (0.2, 1.14), (0.17, 1.2), (0.17, 1.3), (0, 1.3)]
    lathe(p, xanh, bands=bands)
    quanh("nu2", 0.462, 0.02, 0.68, 210)
    cyl(0.23, 0.04, (0, 0, 1.24), "2E70C2", b=0.01)
    nap_van(1.28, 0.19, 0.24, "2E70C2", "1C4F92", 18)


def lon(ten, r, z0, z1, nen):
    k = r / 0.58
    lathe(
        [(0, z0), (0.42 * k, z0), (0.48 * k, z0 + 0.05), (r, z0 + 0.17), (r, z1 - 0.2), (0.47 * k, z1 - 0.03), (0.49 * k, z1), (0.49 * k, z1 + 0.04), (0.45 * k, z1 + 0.04), (0.43 * k, z1 - 0.03), (0, z1 - 0.03)],
        nen, bands={0: THEP, 1: THEP, 2: THEP, 4: THEP, 5: THEP, 6: "D5DAE1", 7: "D5DAE1", 8: THEP2, 9: "C5CBD4"},
    )
    quanh(ten, r, (z0 + z1) / 2 - 0.015, z1 - z0 - 0.39, 190)
    zz = z1 - 0.01
    torus(0.33 * k, 0.014, (0, 0, z1 - 0.03), THEP2)
    ball(0.13 * k, (0, -0.2 * k, z1 - 0.03), THEP2, (1.15, 1, 0.12))
    torus(0.085 * k, 0.028 * k, (0, 0.12 * k, zz + 0.02), "8D96A3", s=(1, 1.25, 1))
    box((0.13 * k, 0.16 * k, 0.03), (0, -0.04 * k, zz + 0.02), "8D96A3", 0.012)
    cyl(0.035 * k, 0.05, (0, -0.02, zz + 0.03), "5E6775", b=0.01)


@item("nu3", rz=14)
def _():
    lon("nu3", 0.6, -1.12, 1.06, "E8702A")


@item("nu7", rz=14)
def _():
    lon("nu7", 0.5, -1.2, 1.12, "5A3520")


@item("nu5", rz=10)
def _():
    box((1.24, 0.84, 1.8), (0, 0, -0.1), "F08F24", 0.035)
    dan("nu5", 1.2, 1.74, (0, -0.424, -0.1), r=0.01)
    dan("nu5", 0.8, 1.74, (0.624, 0, -0.1), (90, 0, 90), r=0.01)
    box((1.24, 0.84, 0.06), (0, 0, 0.82), "F2D9A0", 0.02)
    box((1.24, 0.05, 0.1), (0, 0, 0.88), "D9B870", 0.01)
    for s in (-1, 1):
        ext([(-0.18, 0), (0.18, 0), (0, 0.3)], 0.03, "D9B870", (s * 0.5, 0, 0.86), (0, 0, 90 * s), b=0.005)
    cyl(0.12, 0.02, (0.24, -0.2, 0.86), THEP, b=0.005)
    tube([(0.24, -0.2, 0.7), (0.24, -0.2, 1.32), (0.27, -0.22, 1.42), (0.6, -0.36, 1.58)], 0.068, "EDE8DA", curve=False)
    for z in (0.96, 1.1, 1.24):
        cyl(0.073, 0.05, (0.24, -0.2, z), "C8453A", b=0)
    for z in (1.33, 1.37, 1.41):
        torus(0.066, 0.014, (0.25, -0.205, z), "CFCBBE")


@item("nu8", rz=12)
def _():
    xanh, dam = "4C9DCB", "2C6E9C"
    lathe(
        [(0, -1.2), (0.5, -1.2), (0.6, -1.1), (0.6, -0.42), (0.55, -0.36), (0.47, -0.26), (0.44, -0.14), (0.47, -0.08), (0.44, -0.02), (0.47, 0.04), (0.44, 0.1), (0.48, 0.2), (0.6, 0.38), (0.6, 0.56), (0.5, 0.74), (0, 0.74)],
        xanh, bands={0: dam, 1: dam, 5: dam, 6: dam, 7: dam, 8: dam, 9: dam, 10: dam},
    )
    quanh("nu8", 0.602, -0.76, 0.6, 200)
    nap_van(0.7, 0.5, 0.26, "D8662A", "9E4214", 28)
    lathe([(0.42, 0.95), (0.3, 1.04), (0.2, 1.12), (0.18, 1.24), (0.23, 1.27), (0.23, 1.38), (0.15, 1.46), (0, 1.46)], TRANG)
    cyl(0.06, 0.02, (0, 0, 1.47), "5E6775", b=0)


@item("nu9", rz=14)
def _():
    o, dam, vai = "6F7748", "4C5330", "5A5F3A"

    def than(k, duoi=-9.0, tren=9.0):
        """Thân bầu dẹt; k phóng ra ngoài, duoi và tren cắt bớt theo chiều cao."""
        mu = lambda t, e: math.copysign(abs(t) ** e, t)  # noqa: E731
        return lambda v: (mu(v.x, 0.55) * 0.86 * k * (1 + 0.04 * v.z), mu(v.y, 0.7) * 0.44 * k, max(duoi, min(tren, mu(v.z, 0.62) * 0.98 * k)))

    nan(than(1), o, 80)
    nan(than(1.035, tren=-0.16), vai, 80)
    nan(than(1.07, -0.34, -0.16), dam, 80)
    box((0.24, 0.05, 0.62), (0, -0.44, 0.14), dam, 0.02)
    box((0.3, 0.07, 0.22), (0, -0.46, 0.3), TOI, 0.03)
    cyl(0.06, 0.05, (0, -0.51, 0.3), THEP, "y", b=0.01)
    for z in (-0.48, -0.6):
        tube([(-0.6, -0.36, z), (-0.3, -0.42, z), (0, -0.435, z), (0.3, -0.42, z), (0.6, -0.36, z)], 0.02, dam)
    cyl(0.26, 0.12, (0, 0, 0.9), dam, b=0.02)
    nap_van(0.94, 0.28, 0.32, "3B4048", "23272F", 20)
    torus(0.28, 0.03, (0, 0, 0.93), THEP2)
    tube([(0.28, 0, 1.0), (0.56, -0.06, 1.12), (0.72, -0.05, 0.92), (0.62, 0, 0.7)], 0.035, "3B4048")


@item("nu10", rz=12)
def _():
    lathe(
        [(0, -1.25), (0.5, -1.25), (0.56, -1.18), (0.56, -1.0), (0.53, -0.97), (0.53, 0.5), (0.56, 0.53), (0.56, 0.62), (0.44, 0.72), (0.42, 0.76)],
        "35704A", bands={0: THEP, 1: THEP, 2: THEP, 3: THEP2, 5: THEP2, 6: THEP, 7: THEP, 8: THEP2},
    )
    quanh("nu10", 0.532, -0.23, 1.3, 175)
    lathe([(0.42, 0.74), (0.5, 0.76), (0.5, 1.2), (0.44, 1.3), (0, 1.3)], "C5CBD4")
    for z in (0.84, 0.9):
        torus(0.5, 0.012, (0, 0, z), THEP2)
    cyl(0.32, 0.03, (0, 0, 1.31), THEP2, b=0.01)
    for z in (0.34, -0.72):
        cyl(0.55, 0.09, (0, 0, z), TOI, b=0.02)
    tube([(0.52, 0, 0.34), (0.86, 0, 0.3), (0.95, 0, -0.1), (0.86, 0, -0.66), (0.52, 0, -0.72)], 0.085, TOI)
    for z in (-0.02, -0.14, -0.26, -0.38):
        torus(0.088, 0.014, (0.945, 0, z), "4A505C")


@item("nu11", rz=10)
def _():
    P = [(-0.7, -1.05), (0.7, -1.05), (0.86, -0.6), (0.84, 0.5), (0.6, 0.94), (-0.6, 0.94), (-0.84, 0.5), (-0.86, -0.6)]
    ext(P, 0.52, "3E86B4", rot=STAND, b=0.2, curve=True)
    ext([(x * 1.07, y * 1.05) for x, y in P], 0.05, "28587C", rot=STAND, b=0.01, curve=True)  # mép ép
    dan("nu11", 1.06, 1.22, (0.02, -0.268, -0.36), r=0.08)
    box((1.36, 0.36, 0.2), (0, 0, 1.0), "5A5F3A", 0.04)
    box((1.4, 0.4, 0.06), (0, 0, 1.0), "424A2C", 0.02)
    tube([(-0.28, 0, 1.08), (-0.2, 0, 1.36), (0.2, 0, 1.36), (0.28, 0, 1.08)], 0.06, "424A2C")
    cyl(0.33, 0.14, (0, -0.3, 0.55), "28587C", "y", b=0.03)
    with G((0, -0.4, 0.55), (90, 0, 0)):
        cyl(0.26, 0.1, (0, 0, 0), "2F3A52", b=0.03)
        khia(0.26, 0, 0.09, 16, "495776", 0.05)
        torus(0.16, 0.02, (0, 0, 0.05), "495776")
    cyl(0.1, 0.14, (0.42, -0.28, -0.98), TOI, "y", b=0.02)
    tube([(0.42, -0.34, -0.98), (0.8, -0.4, -1.18), (1.16, -0.36, -0.86), (1.1, -0.34, -0.2), (1.14, -0.34, 0.42)], 0.075, "2F3A52")
    cyl(0.11, 0.24, (1.14, -0.34, 0.54), "D8662A", b=0.03)
    box((0.1, 0.3, 0.1), (1.14, -0.36, 0.5), "9E4214", 0.02)
    lathe([(0.09, 0), (0.09, 0.1), (0.12, 0.13), (0.12, 0.22), (0.07, 0.28), (0, 0.28)], TRANG, (1.14, -0.34, 0.64))
