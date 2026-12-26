"""Công thức các món đồ sưu tầm bậc 7, bản chi tiết (Tuán yêu cầu 24/12: đẹp hết mức, có động tác ngắm trọn vẹn).

Phần chuyển động nằm trong `phan(...)`; động tác viết ở dien.js theo đúng tên phần.
"""

import math

import bmesh
from mathutils import Vector
from khoi7 import DUNG, PI, cau, cong, dun, hop, huu_co, khe, man, mon, nhom, oc, phan, quet, tam, them, tien, tranh, tron, tru, vanh, vat, xuyen
from khoi7 import bo_goc

T0, T1, T2, T3 = "262B38", "363D4E", "4B546A", "6E7890"  # than, từ tối tới sáng
TH, TH2, TH3 = "D3DBE6/k", "97A3B5/k", "5F6A7D/k"  # thép
VA, VA2, VA3 = "F4B93A/k", "D08A22/k", "FFD96B/k"  # vàng
TR, TR2 = "F5F2EA/b", "D9DEE6/b"
DO, CAM, VG = "E2483C/b", "F28A2B/b", "FFC93C/b"
XD, XL, OL, OL2 = "3E7FD0/b", "46B36B/b", "6F7B4E", "545F3B"
CS = "1F232D/x"
SX, SL, SD, SV = "49E4FF*", "7DFF6B*", "FF4A3D*", "FFC544*"


def sao(r1, r2, n=5):
    return [((r1 if i % 2 == 0 else r2) * math.cos(PI / 2 + PI * i / n), (r1 if i % 2 == 0 else r2) * math.sin(PI / 2 + PI * i / n)) for i in range(2 * n)]


def quanh(n, r, z=0, lech=0):
    """Đặt n chỗ quanh trục Z, mặt trước của chỗ quay ra ngoài (-Y)."""
    for i in range(n):
        a = 360 * i / n + lech
        x, y = math.sin(math.radians(a)), -math.cos(math.radians(a))
        with nhom((r * x, r * y, z), (0, 0, a)):
            yield i


@mon("mn28", ten="ThoiVang", rong=0.56)
def _():
    bm = bmesh.new()
    n = [(-1, -0.47), (1, -0.47), (1, 0.47), (-1, 0.47)]
    d = [bm.verts.new((x, y, -0.29)) for x, y in n]
    t = [bm.verts.new((x * 0.86, y * 0.7, 0.29)) for x, y in n]
    bm.faces.new(d[::-1])
    bm.faces.new(t)
    for i in range(4):
        bm.faces.new([d[i], d[(i + 1) % 4], t[(i + 1) % 4], t[i]])
    vat(bm, 0.075, 4)
    them(bm, VA)
    # khung nổi mặt trên và nền lõm
    with nhom((0, 0, 0.285)):
        tam(1.46, 0.48, 0.03, VA3, (0, 0, 0), r=0.1, b=0.012, vien=False)
        tam(1.36, 0.38, 0.03, VA2, (0, 0, 0.006), r=0.07, b=0, vien=False)
        # huy hiệu: vòng nguyệt quế và sao
        with nhom((0.42, 0, 0.02)):
            tru(0.15, 0.03, (0, 0, 0), VA, b=0.01, n=32, vien=False)
            xuyen(0.15, 0.014, (0, 0, 0.014), VA3, n=32, m=6, vien=False)
            dun(sao(0.1, 0.042), 0.035, VA3, (0, 0, 0.02), b=0.008, vien=False)
        for i in range(7):
            hop((0.035, [0.2, 0.14, 0.2, 0.1, 0.2, 0.14, 0.2][i], 0.03), (-0.5 + 0.075 * i, 0.02, 0.02), VA3, 0.008, vien=False)
        for i in range(2):
            hop((0.5, 0.028, 0.03), (-0.275, -0.12 - 0.0 * i, 0.02), VA3, 0.008, vien=False)
        for x in (-0.6, 0.63):
            for y in (-0.13, 0.13):
                cau(0.022, (x, y, 0.02), VA3, n=10, vien=False)
    # hoa văn hai đầu và hai bên
    for q in (-1, 1):
        with nhom((q * 0.945, 0, 0.0), (0, q * 76.5, 0)):
            dun([(-0.14, -0.22), (0.14, -0.16), (0.14, 0.16), (-0.14, 0.22)], 0.03, VA2, b=0.008, vien=False)
            dun([(-0.09, 0), (0, -0.12), (0.09, 0), (0, 0.12)], 0.05, VA3, b=0.012, vien=False)
        with nhom((0, q * 0.412, 0.0), (q * -76, 0, 0)):
            tam(1.3, 0.3, 0.03, VA2, (0, 0, 0), r=0.05, b=0.008, vien=False)
            for i in range(9):
                hop((0.05, 0.2, 0.04), (-0.52 + 0.13 * i, 0, 0), VA, 0.012, rot=(0, 0, -20), vien=False)


@mon("tb24", ten="ValiChiHuy", rong=0.8)
def _():
    # vỏ dưới: thân nhôm có gân, đai cao su
    hop((2.06, 1.36, 0.5), (0, 0, -0.27), T1, 0.09, doan=3)
    hop((2.1, 1.4, 0.07), (0, 0, -0.045), TH2, 0.03)
    for i in range(7):
        x = -0.78 + 0.26 * i
        if abs(x) > 0.3:
            hop((0.07, 0.05, 0.3), (x, -0.685, -0.29), T2, 0.02, vien=False)
        hop((0.07, 0.05, 0.3), (x, 0.685, -0.29), T2, 0.02, vien=False)
    for x in (-1, 1):
        for i in range(4):
            hop((0.05, 0.07, 0.3), (x * 1.035, -0.39 + 0.26 * i, -0.29), T2, 0.02, vien=False)
        for y in (-1, 1):
            hop((0.3, 0.3, 0.53), (x * 0.92, y * 0.57, -0.295), VA, 0.09, doan=3)
            oc((x * 0.92, y * 0.73, -0.16), 0.045, (90 if y < 0 else -90, 0, 0), VA3)
            oc((x * 0.92, y * 0.73, -0.4), 0.045, (90 if y < 0 else -90, 0, 0), VA3)
            tru(0.09, 0.05, (x * 0.84, y * 0.5, -0.555), CS, n=16)
    # tay xách
    for x in (-0.3, 0.3):
        hop((0.12, 0.1, 0.18), (x, -0.71, -0.27), TH2, 0.03)
    quet([(-0.3, -0.76, -0.27), (-0.3, -0.86, -0.3), (-0.24, -0.9, -0.31), (0.24, -0.9, -0.31), (0.3, -0.86, -0.3), (0.3, -0.76, -0.27)], 0.045, TH2, m=10)
    tru(0.075, 0.44, (0, -0.9, -0.31), CS, "x", 0.03, n=20)
    for i in range(5):
        xuyen(0.076, 0.012, (-0.16 + 0.08 * i, -0.9, -0.31), T2, "x", n=18, m=5, vien=False)
    # hai khóa
    for i, x in enumerate((-0.58, 0.58)):
        hop((0.26, 0.05, 0.24), (x, -0.695, -0.2), TH3, 0.02)
        with phan(f"Khoa{i + 1}", (x, -0.73, -0.24), (1, 0, 0), 150):
            hop((0.2, 0.05, 0.3), (x, -0.74, -0.07), VA, 0.022)
            hop((0.2, 0.09, 0.05), (x, -0.76, -0.2), VA3, 0.018, vien=False)
            hop((0.1, 0.03, 0.08), (x, -0.77, -0.05), T0, 0.01, vien=False)
    # bảng điều khiển bên trong
    hop((1.9, 1.2, 0.05), (0, 0, -0.02), T0, 0.02, vien=False)
    tam(1.02, 0.72, 0.07, T2, (-0.4, 0.14, 0.01), r=0.06, b=0.02)
    man((0.9, 0.6), "bando", (-0.4, 0.14, 0.047), r=0.04)
    for x in (-0.86, 0.06):
        for y in (-0.17, 0.45):
            oc((x, y, 0.048), 0.025)
    for i in range(6):
        with phan(f"Phim{i + 1}"):
            hop((0.115, 0.1, 0.06), (-0.83 + 0.172 * i, -0.34, 0.025), [TR2, TR2, CAM, TR2, TR2, XD][i], 0.02, vien=False)
    tam(1.06, 0.18, 0.03, T1, (-0.4, -0.34, 0.0), r=0.05, b=0.01, vien=False)
    # cụm phím số
    tam(0.62, 0.5, 0.05, T2, (0.55, -0.27, 0.0), r=0.05, b=0.015)
    for r in range(3):
        for c in range(4):
            q = (r * 4 + c) % 12
            hop((0.1, 0.1, 0.06), (0.355 + 0.13 * c, -0.13 - 0.14 * r, 0.03), {3: SL, 7: SV, 11: SX}.get(q, TR2), 0.0 if q in (3, 7, 11) else 0.02, vien=False)
    # nút đỏ có nắp che
    tru(0.24, 0.05, (0.42, 0.3, 0.0), T2, n=32)
    tranh((0.44, 0.44), "soctron", (0.42, 0.3, 0.02), day=0.02, nen=T2)
    xuyen(0.215, 0.022, (0.42, 0.3, 0.03), VA, n=32, m=6)
    with phan("NutDo", (0.42, 0.3, 0.05)):
        tien([(0.14, 0.0), (0.14, 0.07), (0.1, 0.11), (0.05, 0.125)], DO, (0.42, 0.3, 0.02), n=32)
    with phan("NapNut", (0.42, 0.53, 0.05), (1, 0, 0), 105):
        hop((0.4, 0.4, 0.18), (0.42, 0.31, 0.12), "FF9C8A~", 0.04)
        hop((0.42, 0.05, 0.06), (0.42, 0.53, 0.06), TH2, 0.015)
    # hai công tắc và núm xoay
    for i in range(2):
        tru(0.05, 0.05, (0.75, 0.42 - 0.2 * i, 0.01), TH2, n=16, vien=False)
        with phan(f"Gat{i + 1}", (0.75, 0.42 - 0.2 * i, 0.03), (1, 0, 0), 50):
            with nhom((0.75, 0.42 - 0.2 * i, 0.03), (-25, 0, 0)):
                tru(0.02, 0.12, (0, 0, 0.05), TH, n=10, b=0.005, vien=False)
                cau(0.03, (0, 0, 0.11), TH, n=12, vien=False)
    tru(0.07, 0.08, (0.76, 0.04, 0.02), T3, n=20, b=0.02)
    # nắp
    with phan("Nap", (0, 0.68, 0.0), (1, 0, 0), 105):
        hop((2.06, 1.36, 0.3), (0, 0, 0.15), T1, 0.09, doan=3)
        hop((2.1, 1.4, 0.06), (0, 0, 0.03), TH2, 0.03)
        for x in (-1, 1):
            for y in (-1, 1):
                hop((0.3, 0.3, 0.34), (x * 0.92, y * 0.57, 0.15), VA, 0.09, doan=3)
        for i in range(5):
            hop((0.09, 0.98, 0.05), (-0.52 + 0.26 * i, 0, 0.3), T2, 0.02, vien=False)
        tam(0.62, 0.62, 0.07, T2, (0, 0, 0.31), r=0.12)
        xuyen(0.23, 0.02, (0, 0, 0.35), VA, n=36, m=6, vien=False)
        dun(sao(0.18, 0.078), 0.05, VA, (0, 0, 0.355), b=0.014, vien=False)
        for i, x in enumerate((-0.58, 0.58)):
            hop((0.24, 0.05, 0.12), (x, -0.69, 0.1), TH3, 0.02)
        # mặt trong của nắp
        with nhom((0, 0, 0.0), (180, 0, 0)):
            hop((1.86, 1.16, 0.04), (0, 0, 0.0), T0, 0.015, vien=False)
            tam(1.2, 0.8, 0.05, T2, (-0.24, 0.06, 0.02), r=0.08, vien=False)
            xuyen(0.28, 0.022, (-0.24, 0.06, 0.05), VA, n=40, m=6, vien=False)
            dun(sao(0.22, 0.095), 0.05, VA, (-0.24, 0.06, 0.055), b=0.014, vien=False)
            for i in range(6):
                for q in (-1, 1):
                    with nhom((-0.24, 0.06, 0.05), (0, 0, q * (50 + 22 * i))):
                        dun([(0, 0.32), (0.05, 0.37), (0, 0.46), (-0.05, 0.37)], 0.025, VA3, b=0.006, vien=False)
            # túi tài liệu, thẻ khóa
            tam(0.42, 0.78, 0.07, "6B5A45/x", (0.64, 0.06, 0.02), r=0.05, vien=False)
            hop((0.32, 0.5, 0.05), (0.62, 0.2, 0.055), "F1E6CB/x", 0.0, rot=(0, 0, 4), vien=False)
            hop((0.26, 0.05, 0.02), (0.6, 0.36, 0.09), DO, 0, rot=(0, 0, 4), vien=False)
            for i in range(4):
                hop((0.22, 0.018, 0.01), (0.61, 0.27 - 0.06 * i, 0.085), "9C8F78/x", 0, rot=(0, 0, 4), vien=False)
            tam(0.42, 0.34, 0.05, "57483A/x", (0.64, -0.16, 0.07), r=0.05, vien=False)
            for q in (-1, 1):
                hop((1.7, 0.035, 0.03), (0, q * 0.53, 0.02), SX, 0, vien=False)
    for x in (-0.62, 0.62):
        tru(0.05, 0.34, (x, 0.69, 0.0), TH3, "x", 0.012, n=16)


@mon("nl26", ten="LoPhanUngMini", rong=0.62)
def _():
    # đế
    tien([(0.7, -1.16), (0.84, -1.1), (0.88, -0.98), (0.88, -0.8), (0.8, -0.7), (0.62, -0.66), (0.6, -0.6)], T1, n=48)
    vanh(0.7, 0.905, -0.95, -0.83, VG, n=48)
    for i in quanh(8, 0.905, -0.89):
        dun([(-0.09, -0.06), (0.0, -0.06), (0.09, 0.06), (0.0, 0.06)], 0.02, T0, rot=DUNG, b=0, vien=False)
    for i in quanh(4, 0.8, -1.12, 45):
        hop((0.3, 0.2, 0.14), (0, 0, 0), T2, 0.04)
        hop((0.24, 0.16, 0.05), (0, 0, -0.08), CS, 0.02, vien=False)
    for i in quanh(8, 0.72, -0.685, 22.5):
        oc((0, 0, 0), 0.04)
    # nắp trên
    tien([(0.6, 0.6), (0.62, 0.66), (0.8, 0.7), (0.88, 0.8), (0.88, 0.96), (0.8, 1.06), (0.5, 1.1)], T1, n=48)
    vanh(0.7, 0.905, 0.8, 0.92, VG, n=48)
    for i in quanh(8, 0.905, 0.86):
        dun([(-0.09, -0.06), (0.0, -0.06), (0.09, 0.06), (0.0, 0.06)], 0.02, T0, rot=DUNG, b=0, vien=False)
    # bốn trụ thép có ống dẫn
    for i in quanh(4, 0.74, 0, 45):
        tru(0.055, 1.42, (0, 0, 0), TH2, n=16, b=0)
        for z in (-0.62, 0.62):
            tru(0.09, 0.12, (0, 0, z), TH, n=16)
        quet(cong([(0.1, 0.02, -0.68), (0.12, -0.03, -0.3), (0.09, -0.03, 0.2), (0.1, 0.02, 0.68)], 4), 0.025, [CAM, XD][i % 2], m=6, vien=False)
    # ống kính và lõi
    vanh(0.41, 0.44, -0.62, 0.62, "BFFFD0~", n=40)
    for z in (-0.6, 0.6):
        vanh(0.36, 0.5, z - 0.05, z + 0.05, TH, n=40)
    with phan("Loi", (0, 0, 0), (0, 0, 1), quay=True):
        tien([(0.05, -0.46), (0.17, -0.34), (0.2, 0), (0.17, 0.34), (0.05, 0.46)], SL, n=12, vien=False)
        for i in range(3):
            xuyen(0.29, 0.022, (0, 0, -0.26 + 0.26 * i), "E9FFD9*", n=30, m=6, vien=False)
        for i in quanh(3, 0.26):
            hop((0.03, 0.03, 0.84), (0, 0, 0), VA, 0.008, vien=False)
    # sáu lá giáp tản nhiệt, mở như cánh hoa
    for i in range(6):
        a = 60 * i
        c, s = math.sin(math.radians(a)), -math.cos(math.radians(a))
        with phan(f"La{i + 1}", (0.58 * c, 0.58 * s, -0.62), (-s, c, 0), 38):
            with nhom((0.6 * c, 0.6 * s, 0), (0, 0, a)):
                hop((0.5, 0.07, 1.2), (0, 0, 0), T2, 0.03)
                hop((0.42, 0.04, 1.08), (0, 0.04, 0), "2F6B45", 0.01, vien=False)
                for j in range(5):
                    hop((0.4, 0.09, 0.09), (0, -0.05, -0.42 + 0.17 * j), TH2, 0.02, vien=False)
                hop((0.26, 0.05, 0.16), (0, -0.05, 0.47), VG, 0.02, vien=False)
                hop((0.12, 0.03, 0.05), (0, -0.08, 0.47), SL, 0, vien=False)
                tru(0.045, 0.44, (0, -0.0, -0.62), TH, "x", 0.01, n=14)
    # tay vặn
    tru(0.4, 0.06, (0, 0, 1.12), TH3, n=40)
    for i in quanh(12, 0.34, 1.155):
        hop((0.03, 0.06, 0.02), (0, 0, 0), SL if i % 3 == 0 else T0, 0, vien=False)
    with phan("ChotNap", (0, 0, 1.15), (0, 0, 1), 90):
        tru(0.27, 0.1, (0, 0, 1.18), T2, n=36, b=0.03)
        tru(0.12, 0.13, (0, 0, 1.22), SL, b=0.03, n=24, vien=False)
        for q in (-1, 1):
            tru(0.05, 0.2, (q * 0.22, 0, 1.28), TH, n=16)
        tru(0.06, 0.62, (0, 0, 1.4), DO, "x", 0.025, n=20)
        for q in (-1, 1):
            tru(0.07, 0.1, (q * 0.28, 0, 1.4), CS, "x", 0.02, n=20)


@mon("dt30", ten="LoiLuuTruLuongTu", rong=0.62)
def _():
    """Hộp dữ liệu có chân cắm vàng; cửa kính tròn góc, trong buồng là khối qubit phát sáng với ba quỹ đạo electron."""
    IN, IN2 = "2E2A5E", "47408C"
    hop((1.66, 0.62, 2.06), (0, 0.1, 0), IN, 0.12, doan=3)
    # vỏ trắng ôm hai bên và nẹp trên dưới
    for q in (-1, 1):
        hop((0.24, 0.72, 1.84), (q * 0.78, 0.08, 0.02), TR, 0.08, doan=3)
        for i in range(5):
            hop((0.03, 0.5, 0.07), (q * 0.905, 0.1, 0.42 - 0.17 * i), IN2, 0.012, vien=False)
        hop((0.03, 0.3, 0.1), (q * 0.905, 0.1, 0.68), SX, 0, vien=False)
        for z in (-0.78, 0.84):
            oc((q * 0.78, -0.285, z), 0.045, DUNG)
    hop((1.3, 0.74, 0.2), (0, 0.08, 0.98), TR, 0.06, doan=3)
    # buồng lượng tử: khung vàng, nền tối có mạch sáng
    with nhom((0, -0.2, 0.22), DUNG):
        tam(1.3, 1.3, 0.1, IN2, (0, 0, 0), r=0.24, b=0.03)
        xuyen(0.57, 0.05, (0, 0, 0.05), VA, n=48, m=10)
        tru(0.55, 0.03, (0, 0, 0.05), "14122E", b=0, n=44, vien=False)
        for r in (0.24, 0.47):
            xuyen(r, 0.013, (0, 0, 0.066), "6C5CFF*", n=40, m=6, vien=False)
        for i in range(8):
            a = math.radians(45 * i + 22.5)
            c, d = math.cos(a), math.sin(a)
            quet([(0.24 * c, 0.24 * d, 0.066), (0.47 * c, 0.47 * d, 0.066)], 0.01, "6C5CFF*", m=5, vien=False)
        for q in (-1, 1):
            for p in (-1, 1):
                oc((q * 0.55, p * 0.55, 0.05), 0.045)
    TAM = (0, -0.53, 0.22)
    with phan("Loi", TAM, (0, 0, 1), quay=True):
        with nhom(TAM, (45, 35.26, 0)):
            hop((0.25, 0.25, 0.25), (0, 0, 0), "8DF3FF*", 0.03, vien=False)
            for a in (-1, 1):
                for b in (-1, 1):
                    for t in "xyz":
                        p = {"x": (0, a * 0.135, b * 0.135), "y": (a * 0.135, 0, b * 0.135), "z": (a * 0.135, b * 0.135, 0)}[t]
                        tru(0.021, 0.295, p, "FFFFFF*", t, 0, n=6, vien=False)
    for i in range(3):
        with phan(f"V{i + 1}", TAM, (0, 1, 0), quay=True):
            with nhom(TAM, (90, 0, 60 * i)):
                with nhom((0, 0, 0), (58, 0, 0)):
                    xuyen(0.42, 0.024, (0, 0, 0), ["FF7AE0*", "49E4FF*", "FFD84F*"][i], n=44, m=6, vien=False)
    for i in range(3):
        with phan(f"E{i + 1}", TAM):
            cau(0.045, TAM, ["FFB3EE*", "C8F8FF*", "FFF0A8*"][i], n=12, vien=False)
    # chụp kính tròn có bản lề trái
    with phan("Cua", (-0.62, -0.25, 0.22), (0, 0, -1), 118):
        with nhom((0, -0.29, 0.22), DUNG):
            xuyen(0.56, 0.055, (0, 0, 0.02), TR, n=48, m=10)
            tien([(0.54 * math.cos(math.radians(9 * i)), 0.02 + 0.56 * math.sin(math.radians(9 * i))) for i in range(11)], "BFE9FF~", n=48)
            hop((0.12, 0.26, 0.1), (0.63, 0, 0.03), VA, 0.03)
            hop((0.1, 0.34, 0.09), (-0.6, 0, 0.0), TH2, 0.02)
        tru(0.05, 0.5, (-0.64, -0.28, 0.22), TH2, n=16)
    # bảng trạng thái dưới
    with nhom((0, -0.225, -0.62), DUNG):
        tam(1.24, 0.28, 0.06, IN2, (0, 0, 0), r=0.06, b=0.015)
        for i in range(6):
            hop((0.09, 0.12, 0.03), (-0.5 + 0.13 * i, 0, 0.03), SX, 0, vien=False)
    with phan("Chot", (0.42, -0.26, -0.62)):
        with nhom((0.42, -0.26, -0.62), DUNG):
            tru(0.1, 0.09, (0, 0, 0.02), CAM, b=0.025, n=28)
            xuyen(0.115, 0.018, (0, 0, -0.01), VA, n=28, m=6, vien=False)
    # đầu cắm mạ vàng
    hop((1.36, 0.42, 0.2), (0, 0.1, -1.06), T0, 0.03)
    for i in range(9):
        hop((0.1, 0.36, 0.26), (-0.56 + 0.14 * i, 0.1, -1.18), VA3, 0.02, vien=i in (0, 8))
    # quai xách
    for q in (-1, 1):
        hop((0.12, 0.16, 0.2), (q * 0.42, 0.1, 1.1), TH2, 0.03)
    tru(0.065, 0.98, (0, 0.1, 1.22), CS, "x", 0.03, n=20)
    for i in range(6):
        xuyen(0.066, 0.011, (-0.25 + 0.1 * i, 0.1, 1.22), T2, "x", n=16, m=5, vien=False)
    with nhom((0, 0.42, 0), (-90, 0, 0)):
        tam(1.1, 1.5, 0.04, IN2, (0, 0, 0), r=0.12, b=0.01, vien=False)
        khe(7, 0.07, 1.1, 0.13, (0, 0, 0.02), mau=T0)


@mon("dt31", ten="KhoiSieuTinhToan", rong=0.6)
def _():
    """Hộp máy hai quạt lớn, dải đèn năm hàng, ống làm mát phát sáng, đầu chiếu ba chiều trên nóc."""
    hop((2.2, 1.3, 1.16), (0, 0, 0), T1, 0.08, doan=3)
    for q in (-1, 1):
        for p in (-1, 1):
            hop((0.2, 0.24, 1.26), (q * 1.03, p * 0.56, 0), CAM, 0.05)
            hop((0.26, 0.3, 0.12), (q * 1.0, p * 0.54, -0.6), CS, 0.03)
        for x in (-0.24, 0.24):
            hop((0.14, 0.1, 0.1), (q * 1.14, x, 0.12), TH2, 0.02)
        tru(0.05, 0.6, (q * 1.23, 0, 0.12), CS, "y", 0.02, n=16)
        with nhom((q * 1.1, 0, -0.26), (0, q * 90, 0)):
            tam(0.36, 0.7, 0.03, T2, (0, 0, 0), r=0.05, vien=False)
            khe(4, 0.04, 0.56, 0.08, (0, 0, 0.012), mau=T0)
    # mặt trước: hai quạt và cột đèn
    with nhom((0, -0.65, 0), DUNG):
        tam(1.9, 0.98, 0.06, T0, (0, 0, 0), r=0.08, b=0.015)
        for i, x in enumerate((-0.5, 0.5)):
            with nhom((x - 0.0, 0, 0)):
                xuyen(0.4, 0.045, (0, 0, 0.05), TH2, n=44, m=8)
                xuyen(0.345, 0.018, (0, 0, 0.05), SX, n=44, m=6, vien=False)
                tru(0.33, 0.02, (0, 0, 0.035), "10131C", b=0, n=36, vien=False)
                with phan(f"Quat{i + 1}", (0, 0, 0.06), (0, 0, 1), quay=True):
                    tru(0.09, 0.06, (0, 0, 0.07), T3, b=0.02, n=24, vien=False)
                    tru(0.045, 0.03, (0, 0, 0.105), CAM, b=0.01, n=16, vien=False)
                    for j in range(9):
                        with nhom((0, 0, 0.06), (0, 0, 40 * j)):
                            dun([(0.07, -0.03), (0.2, -0.075), (0.315, -0.02), (0.315, 0.05), (0.2, 0.02), (0.07, 0.04)], 0.014, TH3, rot=(18, 0, 0), b=0, vien=False)
                for j in range(4):
                    hop((0.8, 0.022, 0.02), (0, 0, 0.115), TH2, 0.005, rot=(0, 0, 45 * j), vien=False)
                xuyen(0.2, 0.012, (0, 0, 0.115), TH2, n=30, m=5, vien=False)
        for q in (-1, 1):
            for p in (-1, 1):
                oc((q * 0.87, p * 0.42, 0.04), 0.04)
    for r in range(5):
        with phan(f"Den{r + 1}"):
            hop((0.11, 0.05, 0.12), (0, -0.69, -0.32 + 0.16 * r), "7DFF9B*", 0, vien=False)
    # công tắc gạt bên phải mặt trước, trên viền
    hop((0.34, 0.12, 0.13), (0.62, -0.62, 0.55), VG, 0.03)
    with phan("CongTac", (0.62, -0.68, 0.55), (0, 1, 0), -56):
        with nhom((0.62, -0.68, 0.55), (0, 28, 0)):
            tru(0.035, 0.22, (0, -0.03, 0.1), TH, b=0.01, n=14)
            cau(0.06, (0, -0.03, 0.22), DO, n=16)
    # nóc: lá tản nhiệt, ống làm mát, đầu chiếu
    hop((2.0, 1.1, 0.06), (0, 0, 0.6), T2, 0.02, vien=False)
    for i in range(13):
        x = -0.9 + 0.15 * i
        if abs(x) > 0.34:
            hop((0.05, 0.96, 0.2), (x, 0, 0.68), TH3, 0.012, vien=abs(x) > 0.88)
    for q in (-1, 1):
        quet(cong([(-0.98, q * 0.3, 0.7), (-0.6, q * 0.3, 0.84), (0, q * 0.42, 0.84), (0.6, q * 0.3, 0.84), (0.98, q * 0.3, 0.7)], 5), 0.045, ["FF8A3D*", SX][q > 0], m=8, vien=False)
        for x in (-0.6, 0.6):
            tru(0.07, 0.07, (x, q * 0.3, 0.84), TH, "x", 0.015, n=16, vien=False)
    tien([(0.34, 0.58), (0.34, 0.7), (0.27, 0.78), (0.2, 0.8)], T1, n=40)
    xuyen(0.27, 0.025, (0, 0, 0.79), VA, n=40, m=6, vien=False)
    with phan("Mat"):
        tien([(0.2, 0.78), (0.19, 0.83), (0.12, 0.87)], SX, n=32, vien=False)
    # mặt sau
    with nhom((0, 0.66, 0), (-90, 0, 0)):
        khe(10, 0.08, 0.7, 0.16, (0, 0, 0), mau=T0)


@mon("yt27", ten="MayThoDiDong", rong=0.74)
def _():
    """Máy thở: màn hình nhịp tim, ống xếp phập phồng trong lồng kính, dây thở nối mặt nạ."""
    XN = "2FA7A0/b"
    hop((1.9, 0.86, 1.3), (0, 0, 0), TR, 0.14, doan=4)
    hop((1.94, 0.9, 0.26), (0, 0, -0.5), XN, 0.09, doan=3)
    for x in (-0.7, 0.7):
        for y in (-0.28, 0.28):
            tru(0.1, 0.08, (x, y, -0.67), CS, n=18)
    with nhom((-0.34, -0.44, 0.12), DUNG):
        tam(1.04, 0.78, 0.08, T1, (0, 0, 0), r=0.1, b=0.025)
        man((0.9, 0.64), "nhip", (0, 0, 0.0415), r=0.06)
    with nhom((-0.34, -0.45, -0.5), DUNG):
        for i in range(4):
            with phan(f"Phim{i + 1}"):
                tam(0.17, 0.1, 0.05, [TR2, TR2, VG, TR2][i], (-0.38 + 0.22 * i, 0, 0.015), r=0.035, b=0.012, vien=False)
    with phan("Nguon", (0.6, -0.47, -0.5)):
        with nhom((0.6, -0.46, -0.5), DUNG):
            tru(0.105, 0.09, (0, 0, 0.02), XL, b=0.03, n=30)
    with nhom((0.6, -0.455, -0.5), DUNG):
        xuyen(0.125, 0.024, (0, 0, 0), TH, n=32, m=8)
    with phan("DenNguon"):
        with nhom((0.84, -0.455, -0.5), DUNG):
            tru(0.03, 0.03, (0, 0, 0), SL, b=0, n=14, vien=False)
    # lồng kính và ống xếp
    with nhom((0.6, -0.46, 0)):
        tien([(0.3, -0.22), (0.31, -0.16), (0.27, -0.12)], TH2, n=36)
        vanh(0.245, 0.265, -0.12, 0.62, "D5F5FF~", n=36)
        tien([(0.27, 0.6), (0.31, 0.63), (0.31, 0.7), (0.2, 0.8), (0.1, 0.82)], XN, n=36)
        for i in range(3):
            a = math.radians(120 * i + 90)
            tru(0.018, 0.76, (0.285 * math.cos(a), 0.285 * math.sin(a), 0.24), TH, n=10, b=0, vien=False)
    with phan("Bong", (0.6, -0.46, -0.12)):
        with nhom((0.6, -0.46, -0.12)):
            b = [(0.12, 0.0)]
            for i in range(6):
                b += [(0.22, 0.045 + 0.1 * i), (0.13, 0.095 + 0.1 * i)]
            tien(b + [(0.12, 0.62)], "FF8A4D/b", n=32, vien=False)
            tien([(0.2, 0.6), (0.2, 0.64), (0.06, 0.66)], TH2, n=28, vien=False)
    # quai xách, dải nhãn
    for x in (-0.62, 0.42):
        hop((0.14, 0.2, 0.22), (x, 0.08, 0.74), XN, 0.04)
    tru(0.075, 1.2, (-0.1, 0.08, 0.88), CS, "x", 0.03, n=20)
    tranh((0.3, 0.3), "thap", (-0.955, 0, 0.1), (90, 0, -90), day=0.03, nen=TR)
    with nhom((0, 0.44, 0.0), (-90, 0, 0)):
        khe(8, 0.07, 0.6, 0.15, (0, 0, 0), mau=T0)
    # dây thở và mặt nạ gài bên phải
    d = cong([(0.6, -0.46, 0.8), (0.66, -0.44, 1.02), (0.95, -0.34, 1.02), (1.2, -0.28, 0.7), (1.26, -0.2, 0.36)], 6)
    quet(d, 0.062, "BFE6F2/b", m=12)
    for i in range(1, len(d) - 1):
        t = (d[i + 1] - d[i - 1]).normalized()
        g = t.to_track_quat("Z", "Y").to_euler()
        xuyen(0.064, 0.012, tuple(d[i]), XN, rot=[math.degrees(x) for x in g], n=16, m=5, vien=False)
    with nhom((1.26, -0.2, 0.08), (0, 14, 0)):
        tien([(0.075, 0.3), (0.085, 0.2), (0.07, 0.16)], TH2, n=20)
        tien([(0.25, -0.2), (0.27, -0.16), (0.24, -0.02), (0.15, 0.12), (0.08, 0.17)], "BFE6F2/b", n=30)
        xuyen(0.25, 0.04, (0, 0, -0.19), XN, n=32, m=8)


TIM = [((0.0, 0, -0.08), 0.56, (1, 0.86, 1.02)), ((-0.24, 0, 0.26), 0.42, (1, 0.9, 0.95)), ((0.27, 0.0, 0.24), 0.4, (1, 0.9, 1)), ((0.12, 0, -0.48), 0.33, (1, 0.9, 1.15)), ((0.17, 0, -0.72), 0.17, (1, 0.95, 1.1))]


def bam(x, z, sau=0):
    """Điểm trên mặt trước (hoặc sau) quả tim tại x, z."""
    y = 0
    for (a, b, c), r, (sx, sy, sz) in TIM:
        k = 1 - ((x - a) / (r * sx)) ** 2 - ((z - c) / (r * sz)) ** 2
        if k > 0:
            y = max(y, r * sy * math.sqrt(k) + b)
    return (x, y * (1 if sau else -1) * 0.995, z)


@mon("yt28", ten="TimNhanTao", rong=0.66)
def _():
    """Tim nhân tạo: nửa mô đỏ, nửa vỏ titan, cửa kính có tuabin, mạch phát sáng."""
    with phan("Tim", (0, 0, -0.1)):
        huu_co(TIM, "D8383F/b", o=0.045, lam_min=5, tam_giac=3200)
        # mạch phát sáng bám mặt tim
        for m in (
            [(-0.5, 0.42), (-0.44, 0.2), (-0.36, 0.02), (-0.26, -0.2), (-0.1, -0.42), (0.04, -0.62)],
            [(-0.44, 0.2), (-0.52, 0.04), (-0.46, -0.14)],
            [(-0.3, -0.12), (-0.4, -0.26), (-0.3, -0.42)],
            [(0.56, 0.36), (0.55, 0.12), (0.5, -0.1), (0.4, -0.32), (0.32, -0.54), (0.24, -0.72)],
            [(0.52, -0.05), (0.42, -0.14), (0.36, -0.24)],
        ):
            quet(cong([bam(x, z) for x, z in m], 4), 0.024, "FF6A4D*", m=6, vien=False)
        for m in ([(-0.42, 0.3), (-0.2, 0.05), (0.05, -0.1), (0.2, -0.4)], [(0.45, 0.3), (0.2, 0.1), (0.05, -0.1), (-0.05, -0.4)]):
            quet(cong([bam(x, z, 1) for x, z in m], 4), 0.024, "FF6A4D*", m=6, vien=False)
        # cửa kính tuabin
        with nhom((0.08, -0.47, 0.08), (90, 0, 0)):
            tien([(0.33, -0.12), (0.35, 0.0), (0.31, 0.07), (0.27, 0.08)], TH, n=44)
            tru(0.255, 0.02, (0, 0, 0.085), "1B1A2A", b=0, n=36, vien=False)
            xuyen(0.24, 0.018, (0, 0, 0.1), "FFB04D*", n=40, m=6, vien=False)
            for i in range(8):
                a = math.radians(45 * i)
                oc((0.305 * math.cos(a), 0.305 * math.sin(a), 0.078), 0.028)
            with phan("Tuabin", (0, 0, 0.1), (0, 0, 1), quay=True):
                for j in range(7):
                    with nhom((0, 0, 0.11), (0, 0, 360 / 7 * j)):
                        dun([(0.03, -0.02), (0.13, -0.07), (0.215, -0.02), (0.2, 0.05), (0.11, 0.01), (0.03, 0.04)], 0.02, VA, rot=(16, 0, 0), b=0.004, vien=False)
                tien([(0.065, 0.09), (0.06, 0.15), (0.02, 0.175)], DO, n=20, vien=False)
            tien([(0.26, 0.09), (0.22, 0.15), (0.12, 0.2), (0.0, 0.215)], "FFD9C8~", n=36)
    # ống mạch: động mạch chủ đỏ, tĩnh mạch xanh, đầu nối titan
    def ong(p, r, m, n=5):
        c = cong(p, n)
        quet(c, r, m, m=16)
        d = (c[-1] - c[-2]).normalized()
        g = [math.degrees(x) for x in d.to_track_quat("Z", "Y").to_euler()]
        with nhom(tuple(c[-1]), g):
            tien([(r * 0.7, -0.12), (r * 1.22, -0.1), (r * 1.22, 0.02), (r * 1.05, 0.05), (r * 1.05, 0.09)], TH, n=24)
            tru(r * 0.75, 0.03, (0, 0, 0.09), T0, b=0, n=20, vien=False)
            xuyen(r * 1.2, 0.02, (0, 0, -0.04), VA, n=24, m=6, vien=False)

    ong([(0.05, 0.02, 0.4), (0.06, 0.02, 0.78), (0.2, 0.02, 1.02), (0.44, 0.02, 1.02), (0.62, 0.02, 0.86)], 0.15, "E85A50/b")
    ong([(-0.22, 0.06, 0.4), (-0.26, 0.06, 0.74), (-0.3, 0.06, 1.0)], 0.14, XD)
    ong([(0.02, -0.12, 0.42), (-0.02, -0.2, 0.68), (-0.06, -0.24, 0.9)], 0.1, "E85A50/b")
    ong([(-0.5, 0.05, 0.3), (-0.72, 0.05, 0.4), (-0.86, 0.05, 0.56)], 0.09, XD)
    for x, y, r in ((0.05, 0.02, 0.2), (-0.24, 0.06, 0.19)):
        xuyen(r, 0.035, (x, y, 0.62), TH2, n=28, m=8)
    # hộp điều khiển nhỏ sau lưng
    with nhom((0.02, 0.5, 0.05), (-90, 0, 0)):
        tam(0.56, 0.5, 0.16, TR, (0, 0, 0), r=0.1, b=0.04)
        for i in range(3):
            tru(0.035, 0.03, (-0.14 + 0.14 * i, -0.1, 0.09), [SL, SV, SX][i], b=0, n=12, vien=False)
        khe(4, 0.05, 0.2, 0.1, (0, 0.08, 0.08), mau=T0)


@mon("dc30", ten="CanhTayMay", rong=0.72)
def _():
    """Bàn tay máy dựng đứng, lòng tay quay về người xem; ngón gập về phía -Y."""
    # cẳng tay: vỏ trắng, xương thép, xy lanh
    tien([(0.5, -1.5), (0.54, -1.44), (0.54, -1.3), (0.46, -1.24)], T1, n=44)
    vanh(0.4, 0.555, -1.41, -1.33, CAM, n=44)
    tien([(0.4, -1.26), (0.42, -1.1), (0.36, -0.66), (0.3, -0.58)], TR, n=40)
    for i in quanh(3, 0.4, -0.95, 60):
        hop((0.2, 0.07, 0.4), (0, 0.03, 0), T0, 0.03, rot=(-8, 0, 0), vien=False)
        hop((0.07, 0.05, 0.3), (0, -0.005, 0), SX, 0, rot=(-8, 0, 0), vien=False)
    for i in quanh(3, 0.4, -0.95, 0):
        hop((0.18, 0.1, 0.34), (0, 0.03, 0.02), TH3, 0.03, rot=(-8, 0, 0), vien=False)
        for z in (-0.1, 0.0, 0.1):
            hop((0.12, 0.05, 0.035), (0, -0.025, z), T0, 0.008, rot=(-8, 0, 0), vien=False)
    for q in (-1, 1):
        tru(0.045, 0.7, (q * 0.36, 0.24, -0.7), TH, n=14)
        tru(0.065, 0.34, (q * 0.36, 0.24, -0.92), CAM, n=16)
    with phan("CoTay", (0, 0, -0.5), (0, 0, 1), 180, quay=True):
        cau(0.26, (0, 0, -0.52), T2, n=28)
        xuyen(0.27, 0.035, (0, 0, -0.52), VA, n=36, m=8, vien=False)
        # bàn tay
        hop((0.94, 0.34, 0.86), (0, 0.02, 0.08), T1, 0.12, doan=3)
        hop((0.86, 0.16, 0.7), (0, 0.16, 0.1), TR, 0.07, doan=3)
        with nhom((0, 0.245, 0.12), (-90, 0, 0)):
            tam(0.5, 0.34, 0.03, CAM, (0, 0, 0), r=0.08, b=0.01, vien=False)
            for i in range(3):
                hop((0.09, 0.2, 0.03), (-0.13 + 0.13 * i, 0, 0.012), SX, 0, vien=False)
        with nhom((0, -0.155, 0.06), DUNG):
            tam(0.68, 0.6, 0.05, T2, (0, 0, 0), r=0.14, b=0.02, vien=False)
            xuyen(0.17, 0.028, (0, 0, 0.03), TH, n=32, m=8, vien=False)
            for q in (-1, 1):
                for p in (-1, 1):
                    oc((q * 0.26, p * 0.22, 0.025), 0.03)
        with phan("Tam"):
            with nhom((0, -0.17, 0.06), DUNG):
                tien([(0.15, 0.0), (0.12, 0.05), (0.05, 0.07)], SX, n=28, vien=False)
        for i in range(4):
            x = -0.345 + 0.23 * i
            z = [0.53, 0.58, 0.57, 0.5][i]
            a, b, c = [(0.34, 0.27, 0.24), (0.38, 0.3, 0.26), (0.36, 0.28, 0.25), (0.28, 0.22, 0.21)][i]
            tru(0.085, 0.2, (x, 0, z), TH3, "x", 0.02, n=20)
            with phan(f"G{i + 1}a", (x, 0, z), (1, 0, 0), 85):
                hop((0.13, 0.14, a), (x, 0, z + a / 2), TH2, 0.03)
                hop((0.17, 0.12, a * 0.66), (x, 0.055, z + a * 0.52), TR, 0.045, doan=3)
                tru(0.075, 0.19, (x, 0, z + a), T1, "x", 0.015, n=18)
                tru(0.035, 0.2, (x, 0, z + a), CAM, "x", 0.005, n=12, vien=False)
                with phan(f"G{i + 1}b", (x, 0, z + a), (1, 0, 0), 90):
                    hop((0.115, 0.12, b), (x, 0, z + a + b / 2), TH2, 0.03)
                    hop((0.155, 0.11, b * 0.62), (x, 0.05, z + a + b * 0.52), TR, 0.04, doan=3)
                    tru(0.066, 0.17, (x, 0, z + a + b), T1, "x", 0.015, n=18)
                    with phan(f"G{i + 1}c", (x, 0, z + a + b), (1, 0, 0), 60):
                        hop((0.125, 0.13, c), (x, 0.005, z + a + b + c * 0.52), T1, 0.05, doan=3)
                        hop((0.09, 0.03, c * 0.55), (x, -0.06, z + a + b + c * 0.56), CS, 0.012, vien=False)
                        hop((0.06, 0.03, 0.1), (x, 0.066, z + a + b + c * 0.55), SX, 0, vien=False)
        # ngón cái ở phía trái người xem
        tru(0.11, 0.26, (-0.5, -0.02, -0.1), TH3, "y", 0.03, n=20)
        with phan("Ca", (-0.5, -0.02, -0.1), (0.35, 0.94, 0), 45):
            with nhom((-0.5, -0.02, -0.1), (0, -48, 0)):
                hop((0.15, 0.17, 0.38), (0, 0, 0.17), TH2, 0.03)
                hop((0.14, 0.2, 0.24), (-0.05, 0, 0.19), TR, 0.045, doan=3)
                tru(0.08, 0.21, (0, 0, 0.38), T1, "y", 0.015, n=18)
                with phan("Cb", (0, 0, 0.38), (0, 1, 0), 60):
                    hop((0.14, 0.15, 0.3), (0, 0, 0.53), T1, 0.05, doan=3)
                    hop((0.03, 0.1, 0.16), (0.066, 0, 0.55), CS, 0.012, vien=False)
                    hop((0.03, 0.06, 0.1), (-0.07, 0, 0.54), SX, 0, vien=False)


@mon("dc31", ten="MayCatLaser", rong=0.74)
def _():
    """Súng cắt laser hai tay cầm; nòng quay về -X."""
    # thân
    dun([(-0.5, -0.24), (0.7, -0.24), (0.84, -0.08), (0.84, 0.2), (0.68, 0.34), (-0.42, 0.34), (-0.56, 0.22), (-0.56, -0.16)], 0.52, VG, rot=DUNG, b=0.07, doan=3)
    dun([(-0.36, -0.16), (0.5, -0.16), (0.62, -0.04), (0.62, 0.14), (0.5, 0.22), (-0.36, 0.22)], 0.58, T1, rot=DUNG, b=0.03)
    for q in (-1, 1):
        with nhom((0.08, q * 0.29, 0.03), DUNG if q < 0 else (-90, 0, 0)):
            khe(6, 0.055, 0.2, 0.1, (-0.1, 0, 0.005), mau=T0)
            tru(0.09, 0.04, (0.34, 0, 0.0), TH, b=0.012, n=24, vien=False)
            tru(0.05, 0.05, (0.34, 0, 0.01), SD, b=0, n=20, vien=False)
        for x, z in ((-0.44, 0.26), (0.68, 0.24), (-0.42, -0.17)):
            oc((x, q * 0.265, z), 0.04, DUNG if q < 0 else (-90, 0, 0))
    # nòng: vòng làm mát, thấu kính
    tru(0.21, 0.24, (-0.66, 0, 0.04), T1, "x", 0.03, n=32)
    tru(0.13, 0.62, (-0.96, 0, 0.04), TH3, "x", 0.01, n=28)
    for i in range(5):
        tru(0.19, 0.05, (-0.84 - 0.1 * i, 0, 0.04), TH, "x", 0.012, n=32, vien=i in (0, 4))
    tien([(0.2, 0.0), (0.22, 0.06), (0.16, 0.24), (0.1, 0.3)], T1, (-1.27, 0, 0.04), (0, -90, 0), n=32)
    with phan("Mong"):
        tien([(0.085, 0.28), (0.085, 0.32), (0.04, 0.35)], SD, (-1.27, 0, 0.04), (0, -90, 0), n=24, vien=False)
    for i in range(4):
        a = math.radians(45 + 90 * i)
        quet([(-0.56, 0.24 * math.cos(a), 0.04 + 0.24 * math.sin(a)), (-1.3, 0.2 * math.cos(a), 0.04 + 0.2 * math.sin(a))], 0.022, VA, m=8)
    # bình năng lượng trong lồng kính trên lưng
    for x in (-0.3, 0.42):
        tru(0.16, 0.09, (x, 0, 0.44), TH2, "x", 0.02, n=28)
    with phan("Binh"):
        tru(0.075, 0.64, (0.06, 0, 0.46), SD, "x", 0, n=20, vien=False)
    tien([(0.135, -0.33), (0.135, 0.33)], "FFC9C0~", (0.06, 0, 0.46), (0, 90, 0), n=28)
    for i in range(3):
        xuyen(0.14, 0.012, (-0.12 + 0.18 * i, 0, 0.46), TH, "x", n=28, m=6, vien=False)
    # màn nhỏ phía sau và công tắc an toàn
    with nhom((0.72, 0, 0.42), (0, 32, 0)):
        tam(0.26, 0.44, 0.08, T1, (0, 0, 0), r=0.05)
        man((0.36, 0.2), "muc", (0, 0, 0.0415), (0, 0, 90), r=0.03)
    with phan("Chot", (-0.2, -0.28, 0.28), (0, 1, 0), 70):
        tru(0.055, 0.1, (-0.2, -0.29, 0.28), TH, "y", 0.012, n=18, vien=False)
        with nhom((-0.2, -0.33, 0.28), (0, -35, 0)):
            hop((0.06, 0.05, 0.2), (0, 0, 0.08), DO, 0.018)
    # tay cầm sau, cò, tay cầm trước
    with nhom((0.42, 0, -0.24), (0, -14, 0)):
        hop((0.26, 0.24, 0.66), (0, 0, -0.3), CS, 0.07, doan=3)
        for i in range(4):
            hop((0.27, 0.25, 0.03), (0, 0, -0.18 - 0.1 * i), T2, 0.01, vien=False)
        hop((0.32, 0.28, 0.08), (0, 0, -0.64), VG, 0.03)
    quet(cong([(0.28, 0, -0.26), (0.26, 0, -0.46), (0.12, 0, -0.52), (0.0, 0, -0.44), (0.0, 0, -0.26)], 4), 0.026, TH2, m=8)
    with phan("Co", (0.16, 0, -0.26), (0, 1, 0), 18):
        hop((0.06, 0.1, 0.18), (0.16, 0, -0.33), CAM, 0.022)
    tru(0.05, 0.14, (-0.36, 0, -0.29), TH3, n=16)
    with nhom((-0.36, 0, -0.5), (0, 6, 0)):
        tien([(0.08, -0.22), (0.1, -0.16), (0.085, 0.0), (0.1, 0.14), (0.08, 0.18)], CS, n=24)
        for i in range(4):
            xuyen(0.095, 0.012, (0, 0, -0.12 + 0.08 * i), T2, n=20, m=5, vien=False)
    # ống cấp
    quet(cong([(0.82, 0.12, 0.08), (1.0, 0.14, 0.02), (0.98, 0.14, -0.3), (0.72, 0.1, -0.42), (0.58, 0.06, -0.5)], 5), 0.045, "2A2F3D/x", m=10)


@mon("gd29", ten="RobotHutBui", rong=0.8)
def _():
    """Robot tròn; mặt trước có màn mắt, bụng có chổi và bánh xe."""
    tien([(0.9, -0.17), (0.98, -0.12), (1.0, 0.02), (0.97, 0.12), (0.88, 0.18)], TR, n=64)
    vanh(0.9, 1.012, -0.11, -0.02, T1, n=64)
    tien([(0.8, 0.17), (0.79, 0.2), (0.7, 0.212)], T1, n=56, vien=False)
    # vòng đèn 12 đoạn
    for i in range(12):
        with phan(f"D{i + 1}"):
            quet([(0.83 * math.sin(math.radians(a)), -0.83 * math.cos(math.radians(a)), 0.187) for a in [30 * i - 13 + 5.2 * j for j in range(6)]], 0.025, "4DA3FF*", m=6, vien=False)
    # tháp cảm biến và nút
    tien([(0.3, 0.2), (0.3, 0.3), (0.26, 0.35), (0.2, 0.365)], TR, (0, 0.28, 0), n=44)
    vanh(0.27, 0.306, 0.235, 0.29, "1A1D28/b", loc=(0, 0.28, 0), n=44, vien=False)
    with phan("QuetTia", (0, 0.28, 0), (0, 0, 1), quay=True):
        hop((0.12, 0.02, 0.035), (0, 0.28 - 0.305, 0.262), SD, 0, vien=False)
    xuyen(0.2, 0.014, (0, 0.28, 0.365), VA, n=36, m=6, vien=False)
    with phan("Nut"):
        tru(0.13, 0.06, (0, -0.32, 0.215), TR2, b=0.02, n=30)
        tru(0.045, 0.02, (0, -0.32, 0.25), SX, b=0, n=18, vien=False)
    xuyen(0.15, 0.018, (0, -0.32, 0.205), TH, n=32, m=7, vien=False)
    for q in (-1, 1):
        tru(0.055, 0.04, (q * 0.27, -0.32, 0.205), T3, b=0.012, n=18, vien=False)
        quet(cong([(q * 0.6, -0.4, 0.206), (q * 0.66, 0, 0.206), (q * 0.6, 0.4, 0.206)], 5), 0.016, T3, m=6, vien=False)
    # mặt trước: màn mắt cong, coi như tấm phẳng nhô
    hop((0.96, 0.3, 0.27), (0, -0.88, 0.02), T1, 0.08, doan=3)
    man((0.8, 0.2), "mat", (0, -1.0305, 0.02), DUNG, r=0.07)
    for q in (-1, 1):
        cau(0.05, (q * 0.62, -0.79, 0.03), "1A1D28/b", n=14, vien=False)
        # tai cản
        hop((0.1, 0.34, 0.12), (q * 0.985, 0, 0.02), CAM, 0.04)
    # bụng
    tru(0.88, 0.05, (0, 0, -0.175), T1, b=0.015, n=56, vien=False)
    for q in (-1, 1):
        hop((0.2, 0.46, 0.05), (q * 0.55, 0.05, -0.2), T0, 0.015, vien=False)
        with phan(f"Banh{1 if q < 0 else 2}", (q * 0.55, 0.05, -0.2), (1, 0, 0), quay=True):
            tru(0.16, 0.13, (q * 0.55, 0.05, -0.2), CS, "x", 0.03, n=26)
            for i in range(10):
                a = math.radians(36 * i)
                hop((0.14, 0.04, 0.04), (q * 0.55, 0.05 + 0.16 * math.cos(a), -0.2 + 0.16 * math.sin(a)), T2, 0.01, rot=(36 * i, 0, 0), vien=False)
        with phan(f"Choi{1 if q < 0 else 2}", (q * 0.62, -0.6, -0.22), (0, 0, 1), quay=True):
            tru(0.09, 0.05, (q * 0.62, -0.6, -0.225), CAM, b=0.015, n=22)
            for i in range(3):
                for j in (-9, 0, 9):
                    a = math.radians(120 * i + j)
                    quet([(q * 0.62 + r * math.cos(a), -0.6 + r * math.sin(a), -0.24 - 0.05 * (r > 0.3)) for r in (0.06, 0.22, 0.38)], 0.014, "F5F2EA/x", m=5, vien=False)
    hop((0.72, 0.26, 0.05), (0, 0.45, -0.2), T0, 0.02, vien=False)
    with phan("ChoiLon", (0, 0.45, -0.21), (1, 0, 0), quay=True):
        tru(0.09, 0.62, (0, 0.45, -0.21), "E2483C/x", "x", 0.02, n=18)
        for i in range(4):
            quet([(-0.29 + 0.058 * j, 0.45 + 0.1 * math.cos(math.radians(90 * i + 14 * j)), -0.21 + 0.1 * math.sin(math.radians(90 * i + 14 * j))) for j in range(11)], 0.02, "FFC93C/x", m=5, vien=False)
    cau(0.09, (0, -0.52, -0.2), TH, n=18, vien=False)
    tam(0.46, 0.3, 0.03, T2, (0, 0.02, -0.195), (180, 0, 0), r=0.05, b=0.01, vien=False)
    for q in (-1, 1):
        for p in (-1, 1):
            oc((q * 0.3, p * 0.3 - 0.0, -0.205), 0.03, (180, 0, 0))


@mon("mn29", ten="KimCuong", rong=0.42)
def _():
    """Kim cương giác cắt tròn: mặt bàn tám cạnh, mặt sao, mặt diều, đai và phần đáy."""
    CV = ["FFFFFF/b", "DDF3FF/b", "A9DCFF/b", "7CC0F7/b", "5AA2EC/b", "D9CCFF/b", "FFE3F4/b"]
    bm = bmesh.new()

    def v(r, z, a):
        return bm.verts.new((r * math.cos(math.radians(a)), r * math.sin(math.radians(a)), z))

    ban = [v(0.56, 0.42, 45 * i) for i in range(8)]
    sao_ = [v(0.8, 0.27, 45 * i + 22.5) for i in range(8)]
    dt = [v(1.0, 0.05, 22.5 * i) for i in range(16)]
    dd = [v(1.0, -0.04, 22.5 * i) for i in range(16)]
    day = [v(0.36, -0.62, 45 * i + 22.5) for i in range(8)]
    choc = bm.verts.new((0, 0, -0.92))

    def mat(ds, m):
        bm.faces.new(ds).material_index = m

    mat(ban, 1)
    for i in range(8):
        j = (i + 1) % 8
        mat([ban[i], sao_[i], ban[j]], [0, 2, 5, 1][i % 4])
        mat([ban[i], sao_[i - 1], dt[2 * i], sao_[i]], [2, 0, 3, 6, 1, 3, 0, 2][i])
        mat([sao_[i], dt[2 * i], dt[2 * i + 1]], [3, 1, 4, 2][i % 4])
        mat([sao_[i], dt[2 * i + 1], dt[(2 * i + 2) % 16]], [1, 3, 0, 5][i % 4])
        mat([dd[2 * i], day[i], dd[2 * i + 1]], [2, 4, 1, 3][i % 4])
        mat([dd[2 * i + 1], day[i], dd[(2 * i + 2) % 16]], [4, 0, 3, 2][i % 4])
        mat([dd[2 * i], day[i - 1], day[i]], [5, 3, 1, 4][i % 4])
        mat([day[i - 1], choc, day[i]], [0, 4, 2, 3][i % 4])
    for i in range(16):
        mat([dt[i], dd[i], dd[(i + 1) % 16], dt[(i + 1) % 16]], 0 if i % 2 else 2)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    them(bm, CV, goc_min=2)


@mon("mn30", ten="VuongMien", sai=0.01, rong=0.66)
def _():
    """Vương miện: đai lông trắng, tám múi hoa huệ, bốn vòm ngọc trai, mũ nhung đỏ, viên lam lớn phía trước."""
    NG = "FFF4E4/b"
    vanh(0.86, 0.98, -0.5, -0.12, VA, n=64)
    xuyen(0.985, 0.04, (0, 0, -0.14), VA3, n=64, m=8)
    xuyen(0.985, 0.04, (0, 0, -0.36), VA3, n=64, m=8, vien=False)
    # viền lông trắng đốm đen
    p = [(0.95 * math.cos(2 * PI * i / 60), 0.95 * math.sin(2 * PI * i / 60), -0.52) for i in range(60)]
    quet(p, 0.13, "FFFDF7/x", True, m=12, bk=[1.0 if i % 3 else 1.1 for i in range(60)])
    for i in quanh(16, 1.075, -0.5):
        cau(0.032, (0, 0.0, 0.02 if i % 2 else -0.05), "1F232D", (0.8, 0.5, 1.5), n=10, vien=False)
    # mũ nhung
    tien([(0.84, -0.3), (0.86, 0.0), (0.8, 0.3), (0.62, 0.52), (0.3, 0.62), (0.06, 0.6)], "A31F38/x", n=48, vien=False)
    # hoa huệ và cánh nhọn
    for i in quanh(4, 0.95, -0.1):
        with nhom((0, 0, 0), DUNG):
            dun([(-0.1, 0), (0.1, 0), (0.07, 0.12), (0.16, 0.2), (0.24, 0.17), (0.25, 0.3), (0.13, 0.36), (0.07, 0.32), (0.09, 0.46), (0, 0.6), (-0.09, 0.46), (-0.07, 0.32), (-0.13, 0.36), (-0.25, 0.3), (-0.24, 0.17), (-0.16, 0.2), (-0.07, 0.12)], 0.09, VA, b=0.025)
            tien([(0.075, 0.03), (0.055, 0.075), (0.03, 0.085)], ["E0303F/b", "2FA766/b"][i % 2], (0, 0.3, 0), n=10, vien=False)
        cau(0.05, (0, 0, 0.64), NG, n=16)
    for i in quanh(4, 0.95, -0.1, 45):
        with nhom((0, 0, 0), DUNG):
            dun([(-0.13, 0), (0.13, 0), (0.05, 0.16), (0.03, 0.3), (0, 0.36), (-0.03, 0.3), (-0.05, 0.16)], 0.08, VA, b=0.025)
        cau(0.06, (0, 0, 0.4), NG, n=16)
    # bốn vòm
    for i in quanh(4, 0.0, 0):
        c = cong([(0, -0.93, 0.3), (0, -0.86, 0.6), (0, -0.55, 0.86), (0, -0.24, 0.88), (0, -0.04, 0.8)], 5)
        quet(c, 0.05, VA, m=8)
        for q in c[2:-3:2]:
            r = (Vector(q) - Vector((0, 0, 0.1))).normalized()
            cau(0.045, tuple(Vector(q) + r * 0.05), NG, n=12, vien=False)
    # đỉnh: quả cầu và ngôi sao đá
    tien([(0.16, 0.76), (0.13, 0.84), (0.07, 0.88)], VA, n=28)
    cau(0.13, (0, 0, 0.98), VA3, n=24)
    xuyen(0.13, 0.02, (0, 0, 0.98), VA2, n=28, m=6, vien=False)
    with nhom((0, 0, 1.2), DUNG):
        dun(sao(0.16, 0.07), 0.07, VA3, b=0.02)
        tien([(0.045, 0.03), (0.03, 0.06)], "E0303F/b", n=10, vien=False)
    # đá quanh đai
    for i in quanh(16, 0.99, -0.25):
        if i == 0:
            continue
        with nhom((0, 0, 0), DUNG):
            if i % 2:
                cau(0.05, (0, 0, 0.0), NG, n=14, vien=False)
            else:
                tien([(0.1, -0.02), (0.1, 0.02)], VA3, n=20, vien=False)
                tien([(0.08, 0.0), (0.078, 0.045), (0.045, 0.075)], ["E0303F/b", "2FA766/b"][i // 2 % 2], n=8, vien=False, rot=(0, 0, 22.5))
    # viên chính phía trước
    with phan("NgocChinh"):
        with nhom((0, -1.0, -0.2), DUNG):
            tien([(0.24, -0.04), (0.24, 0.05), (0.2, 0.07)], VA3, n=32, s=(0.86, 1.1, 1))
            for i in range(14):
                a = 2 * PI * i / 14
                cau(0.026, (0.2 * math.cos(a), 0.255 * math.sin(a), 0.06), NG, n=10, vien=False)
            tien([(0.19, 0.05), (0.185, 0.09), (0.12, 0.15), (0.0, 0.151)], "3C7BFF/b", n=10, s=(0.84, 1.1, 1), vien=False)
            tien([(0.115, 0.15), (0.1, 0.156)], "A9CCFF/b", n=10, s=(0.84, 1.1, 1), vien=False)


@mon("tb25", ten="RadarXachTay", rong=0.72)
def _():
    """Hộp quân sự màu ô liu, nắp trước là màn quét, chảo lưới gập ở trên nóc."""
    hop((1.7, 1.1, 0.9), (0, 0, -0.4), OL, 0.1, doan=3)
    for q in (-1, 1):
        for p in (-1, 1):
            hop((0.24, 0.24, 0.96), (q * 0.77, p * 0.47, -0.4), OL2, 0.06)
            hop((0.26, 0.26, 0.12), (q * 0.77, p * 0.47, -0.86), CS, 0.04)
        for i in range(3):
            hop((0.05, 0.5, 0.06), (q * 0.86, 0, -0.62 + 0.14 * i), OL2, 0.015, vien=False)
        tru(0.045, 0.46, (q * 1.0, 0, -0.14), CS, "y", 0.015, n=14)
        for y in (-0.24, 0.24):
            hop((0.16, 0.07, 0.08), (q * 0.93, y, -0.14), TH3, 0.02)
    # mặt trước
    with nhom((-0.28, -0.56, -0.4), DUNG):
        tru(0.38, 0.08, (0, 0, 0), T1, n=44, b=0.025)
        xuyen(0.35, 0.03, (0, 0, 0.04), VA2, n=44, m=8, vien=False)
        man((0.64, 0.64), "quet", (0, 0, 0.0425), r=0.319)
    with nhom((0.42, -0.555, -0.4), DUNG):
        tam(0.48, 0.66, 0.06, T1, (0, 0, 0), r=0.06, b=0.015)
        for i in range(3):
            tru(0.055, 0.07, (-0.14 + 0.14 * i, -0.2, 0.04), T3, b=0.015, n=18, vien=False)
            hop((0.012, 0.05, 0.02), (-0.14 + 0.14 * i, -0.18, 0.08), SV, 0, vien=False)
        for i in range(2):
            hop((0.34, 0.05, 0.03), (0, 0.0 - 0.08 * i, 0.03), T2, 0.01, vien=False)
    with phan("NutMo", (0.42, -0.6, -0.2)):
        with nhom((0.42, -0.6, -0.22), DUNG):
            tam(0.3, 0.13, 0.06, CAM, (0, 0, 0.0), r=0.04, b=0.018)
    for q in (-1, 1):
        oc((0.42 + q * 0.2, -0.59, -0.68), 0.028, DUNG)
    # đèn báo
    with nhom((-0.66, -0.3, 0.05)):
        tru(0.1, 0.06, (0, 0, 0.02), T1, n=22)
        with phan("Den"):
            tien([(0.075, 0.05), (0.075, 0.13), (0.04, 0.18)], SL, n=20, vien=False)
        for i in range(3):
            tru(0.01, 0.16, (0.085 * math.cos(2.1 * i), 0.085 * math.sin(2.1 * i), 0.12), TH, n=8, b=0, vien=False)
    # ăng ten que
    tru(0.05, 0.1, (0.66, 0.34, 0.08), T1, n=16)
    with phan("QueAng", (0.66, 0.34, 0.12)):
        tru(0.018, 0.7, (0.66, 0.34, 0.45), TH, n=10, b=0)
        cau(0.035, (0.66, 0.34, 0.82), DO, n=12)
    # mâm xoay và chảo
    tru(0.36, 0.08, (0.04, 0.02, 0.08), T1, n=44, b=0.025)
    xuyen(0.32, 0.02, (0.04, 0.02, 0.12), VA2, n=40, m=6, vien=False)
    with phan("Mam", (0.04, 0.02, 0.1), (0, 0, 1), quay=True):
        tru(0.26, 0.08, (0.04, 0.02, 0.15), T2, n=36, b=0.02)
        for q in (-1, 1):
            hop((0.08, 0.2, 0.3), (0.04 + q * 0.2, 0.02, 0.28), TH3, 0.025)
        tru(0.05, 0.54, (0.04, 0.02, 0.36), TH, "x", 0.012, n=18)
        with phan("Chao", (0.04, 0.02, 0.36), (1, 0, 0), 80):
            # chảo nhìn về -Y khi dựng; lúc gập ngửa lên trời
            with nhom((0.04, -0.06, 0.62), DUNG):
                hop((0.2, 0.42, 0.1), (0, -0.14, -0.12), TH3, 0.03)
                b = [(r, 0.62 * r * r) for r in (0.0, 0.14, 0.28, 0.42, 0.56, 0.7)]
                tien([(r, z - 0.03) for r, z in b[1:]] + [(r, z) for r, z in b[::-1][:-1]], "C7D0BE", s=(1, 0.74, 1), n=44)
                g = [(0.7 * math.cos(2 * PI * i / 48), 0.518 * math.sin(2 * PI * i / 48), 0.3) for i in range(48)]
                quet(g, 0.032, OL2, True, m=8)
                for r in (0.24, 0.46):
                    quet([(r * math.cos(2 * PI * i / 40), 0.74 * r * math.sin(2 * PI * i / 40), 0.62 * r * r + 0.008) for i in range(40)], 0.011, OL2, True, m=5, vien=False)
                for i in range(12):
                    a = math.radians(30 * i)
                    quet([(r * math.cos(a), 0.74 * r * math.sin(a), 0.62 * r * r + 0.008) for r in (0.08, 0.3, 0.5, 0.69)], 0.011, OL2, m=5, vien=False)
                for i in range(3):
                    a = math.radians(120 * i + 90)
                    quet([(0.6 * math.cos(a), 0.444 * math.sin(a), 0.24), (0.05 * math.cos(a), 0.05 * math.sin(a), 0.52)], 0.018, TH, m=6)
                tien([(0.05, 0.42), (0.085, 0.5), (0.085, 0.58), (0.05, 0.62)], CAM, n=20)
                tru(0.03, 0.03, (0, 0, 0.625), SL, b=0, n=14, vien=False)


@mon("nl25", ten="BinhNhienLieuTenLua", rong=0.62)
def _():
    """Bình chịu áp trắng đỏ trong lồng thép, đồng hồ áp suất có nắp gạt, van tay và họng xả."""
    tien([(0.2, -1.2), (0.46, -1.1), (0.6, -0.92), (0.64, -0.7), (0.64, 0.5), (0.6, 0.72), (0.46, 0.9), (0.24, 1.0)], TR, n=52)
    vanh(0.6, 0.66, 0.28, 0.5, DO, n=52, vien=False)
    vanh(0.6, 0.66, -0.92 + 0.12, -0.6, DO, n=52, vien=False)
    for z in (0.24, -0.56):
        vanh(0.6, 0.675, z - 0.02, z + 0.02, TH, n=52, vien=False)
    # lồng thép
    for z in (-1.12, 0.98):
        xuyen(0.7, 0.06, (0, 0, z), T1, n=52, m=10)
    for i in quanh(4, 0.72, 0, 45):
        tru(0.055, 2.1, (0, 0, -0.07), TH2, n=14, b=0)
        for z in (-1.12, 0.98):
            hop((0.17, 0.17, 0.17), (0, 0, z), CAM, 0.045)
        if i % 2:
            tru(0.075, 0.5, (0, 0, -0.1), CS, n=16, b=0.02)
    # họng vòi dưới đáy như động cơ
    tien([(0.34, -1.44), (0.36, -1.42), (0.24, -1.24), (0.2, -1.16)], TH3, n=36)
    tru(0.29, 0.02, (0, 0, -1.435), T0, b=0, n=32, vien=False)
    # nhãn cảnh báo và ống ngắm mức
    tranh((0.4, 0.4), "lua", (0, -0.655, -0.22), DUNG, day=0.03, nen=TR)
    with nhom((0.42, -0.5, -0.15), (0, 0, 40)):
        tam(0.2, 0.68, 0.06, T1, (0, 0, 0), DUNG, r=0.07)
        with phan("Muc", (0, -0.04, -0.25)):
            hop((0.07, 0.03, 0.5), (0, -0.04, 0), "4FD4FF*", 0, vien=False)
        for i in range(4):
            hop((0.05, 0.02, 0.015), (0.065, -0.035, -0.18 + 0.12 * i), TR2, 0, vien=False)
    # đồng hồ áp suất phía trước trên, có nắp gạt
    tru(0.07, 0.3, (0, -0.56, 0.66), TH2, "y", 0.01, n=16)
    with nhom((0, -0.74, 0.66), (76, 0, 0)):
        tru(0.27, 0.12, (0, 0, 0), VA, n=40, b=0.03)
        tranh((0.4, 0.4), "dongho", (0, 0, 0.056), day=0.012, nen="F8F4E8")
        xuyen(0.235, 0.035, (0, 0, 0.06), VA3, n=40, m=8, vien=False)
        with phan("Kim", (0, 0, 0.075), (0, 0, -1), 200):
            with nhom((0, 0, 0.075), (0, 0, 220)):
                dun([(-0.04, -0.018), (0.16, -0.006), (0.16, 0.006), (-0.04, 0.018)], 0.012, DO, b=0, vien=False)
            tru(0.026, 0.03, (0, 0, 0.078), T0, b=0.006, n=14, vien=False)
        with phan("NapDongHo", (0, 0.27, 0.07), (1, 0, 0), 118):
            tru(0.27, 0.05, (0, 0, 0.12), T1, n=40, b=0.018)
            dun(sao(0.13, 0.055), 0.03, VA, (0, 0, 0.15), b=0.008, vien=False)
            hop((0.12, 0.07, 0.05), (0, -0.28, 0.12), CAM, 0.018)
        tru(0.035, 0.24, (0, 0.28, 0.07), TH, "x", 0.008, n=14, vien=False)
    # cụm van trên đỉnh
    tien([(0.26, 0.98), (0.26, 1.06), (0.16, 1.1), (0.14, 1.26)], TH3, n=32)
    tru(0.035, 0.2, (0, 0, 1.32), TH, n=14)
    with phan("Van", (0, 0, 1.38), (0, 0, 1), quay=True):
        xuyen(0.27, 0.045, (0, 0, 1.38), DO, n=40, m=10)
        for i in range(3):
            hop((0.52, 0.05, 0.035), (0, 0, 1.38), DO, 0.012, rot=(0, 0, 60 * i), vien=False)
        cau(0.07, (0, 0, 1.39), VA, (1, 1, 0.7), n=18, vien=False)
    for q in (-1, 1):
        tru(0.075, 0.3, (q * 0.26, 0, 1.17), TH2, "x", 0.015, n=18)
        tien([(0.09, 0.0), (0.12, 0.04), (0.13, 0.16), (0.1, 0.18)], VG, (q * 0.36, 0, 1.17), (0, q * 90, 0), n=22)
        tru(0.085, 0.02, (q * 0.54, 0, 1.17), T0, "x", 0, n=18, vien=False)


@mon("tay", ten="TayGang", rong=1.0, giua=(0, 0, 0))
def _():
    """Tay phải đeo găng cho góc nhìn cận cảnh: ngón về +Y, lòng tay về +Z, ngón cái về +X. Tay trái là bản lật."""
    g, g2, g3 = "4A4238/x", "5E5446/x", "33302E/x"
    hop((0.42, 0.44, 0.17), (0, 0, 0), g, 0.07, doan=4)
    tam(0.34, 0.34, 0.03, g2, (0, -0.01, 0.083), r=0.09, vien=False)
    cau(0.1, (0.13, -0.09, 0.07), g2, (1, 1.3, 0.45), vien=False)
    with nhom((0, 0.02, -0.085), (180, 0, 0)):
        tam(0.32, 0.26, 0.05, g3, (0, -0.02, 0), r=0.06, b=0.018, vien=False)
        for i in range(4):
            hop((0.082, 0.1, 0.06), (0.141 - 0.094 * i, -0.16, 0.01), CAM, 0.022, vien=False)
    for i in range(4):
        x = 0.144 - 0.096 * i
        y0, a, b = [0.2, 0.215, 0.205, 0.185][i], [0.21, 0.23, 0.21, 0.17][i], [0.19, 0.2, 0.19, 0.16][i]
        with phan(f"N{i + 1}a", (x, y0, 0), (1, 0, 0)):
            hop((0.1, a + 0.06, 0.12), (x, y0 + a / 2, 0), g, 0.04, doan=3)
            hop((0.07, 0.08, 0.03), (x, y0 + a * 0.55, -0.06), g3, 0.012, vien=False)
            with phan(f"N{i + 1}b", (x, y0 + a, 0), (1, 0, 0)):
                hop((0.094, b + 0.05, 0.11), (x, y0 + a + b / 2, 0), g, 0.042, doan=3)
                hop((0.07, 0.1, 0.02), (x, y0 + a + b * 0.62, 0.055), g2, 0.008, vien=False)
    with phan("CaiA", (0.17, -0.1, 0.01), (0.55, -0.83, 0)):
        with nhom((0.17, -0.1, 0.01), (0, 0, -48)):
            hop((0.13, 0.28, 0.14), (0, 0.11, 0), g, 0.05, doan=3)
            with phan("CaiB", (0, 0.22, 0), (1, 0, 0)):
                hop((0.115, 0.23, 0.125), (0, 0.32, 0), g, 0.05, doan=3)
                hop((0.085, 0.11, 0.02), (0, 0.35, 0.062), g2, 0.008, vien=False)
    with phan("CangTay", (0, -0.22, 0), (1, 0, 0)):
        tien([(0.15, 0.0), (0.17, 0.05), (0.165, 0.2), (0.18, 0.24)], g3, (0, -0.2, 0), (90, 0, 0), n=28)
        hop((0.24, 0.1, 0.06), (0, -0.32, -0.15), CAM, 0.02, vien=False)
        tien([(0.2, 0.0), (0.225, 0.04), (0.235, 0.3), (0.27, 0.9), (0.3, 2.4)], "4C5637/x", (0, -0.4, 0), (90, 0, 0), n=28)
        vanh(0.19, 0.24, 0.0, 0.1, "39412A/x", loc=(0, -0.41, 0), rot=(90, 0, 0), n=28)
        for i in range(3):
            xuyen(0.24 + 0.012 * i, 0.016, (0, -0.62 - 0.28 * i, 0), "39412A/x", "y", n=28, m=5, vien=False)
