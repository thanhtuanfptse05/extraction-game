"""Bảy thẻ loại gắn lên thân hòm: tấm lục giác tối, viền kim loại, hình màu kem. Không có chữ, mặt thẻ quay lên +Z."""
import math

from khoi import cong, dun, hom, nhom, quet, tam, tru

NEN, KIM, KEM, CAM = "2F3648", "C9D2DE", "F6EFDC", "FFB23E"


def cung(r, a0, a1, x=0, y=0, n=8):
    return [(x + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)), y + r * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]


def the(ma, ten):
    def ghi(ve):
        def dung():
            luc = lambda r: [(r * math.cos(math.radians(60 * i + 30)), r * math.sin(math.radians(60 * i + 30))) for i in range(6)]
            dun(luc(0.62), 0.1, KIM)
            dun(luc(0.53), 0.04, NEN, (0, 0, 0.05), vien=False)
            with nhom((0, 0, 0.08)):
                ve()
        hom(ma, ten, 0)(dung)
        return ve
    return ghi


def hinh(diem, mau=KEM, z=0, day=0.05):
    dun(diem, day, mau, (0, 0, z), vien=False)


def o(w, h, x, y, mau=KEM, z=0, xoay=0, day=0.05, r=None):
    if r == 0:
        dun([(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)], day, mau, (x, y, z), (0, 0, xoay), vien=False)
    else:
        tam(w, h, day, mau, (x, y, z), (0, 0, xoay), r=r or min(w, h) * 0.22, vien=False)


@the("T1", "Điện tử")
def _():
    o(0.42, 0.42, 0, 0)
    for i in (-0.12, 0, 0.12):
        o(0.05, 0.64, i, 0, z=-0.01, r=0)
        o(0.64, 0.05, 0, i, z=-0.01, r=0)
    o(0.2, 0.2, 0, 0, CAM, 0.03)


@the("T2", "Y tế")
def _():
    o(0.22, 0.62, 0, 0)
    o(0.62, 0.22, 0, 0, z=0.002)
    quet([(-0.27, 0, 0.03), (-0.1, 0, 0.03), (-0.05, 0.1, 0.03), (0.03, -0.11, 0.03), (0.08, 0, 0.03), (0.27, 0, 0.03)], 0.026, "3FBF7F", m=4, vien=False)


@the("T3", "Dụng cụ")
def _():
    with nhom(rot=(0, 0, -45)):
        o(0.13, 0.5, 0, -0.04)
        hinh(cung(0.18, 125, 415, 0, 0.27, 12) + [(0.06, 0.27), (-0.06, 0.27)], z=0.002)
    with nhom((0, 0, 0.03), (0, 0, 45)):
        o(0.1, 0.42, 0, -0.1, CAM)
        o(0.36, 0.16, 0, 0.2, KEM, 0.01)


@the("T4", "Gia dụng")
def _():
    hinh([(-0.2, -0.24), (0.2, -0.24), (0.24, -0.05), (0.17, 0.12), (-0.17, 0.12), (-0.24, -0.05)])
    hinh([(-0.15, 0.13), (0.15, 0.13), (0.08, 0.2), (-0.08, 0.2)], CAM)
    tru(0.045, 0.05, (0, 0.23, 0), CAM, vien=False)
    hinh([(0.2, -0.12), (0.24, 0.0), (0.38, 0.14), (0.33, 0.19), (0.18, 0.06)], z=0.002)
    quet(cong([(-0.2, 0.06, 0), (-0.36, 0.06, 0), (-0.38, -0.1, 0), (-0.23, -0.14, 0)], 2), 0.034, KEM, m=4, vien=False)


@the("T5", "Mỹ nghệ")
def _():
    nua = [(0.11, -0.3), (0.2, -0.1), (0.22, 0.02), (0.16, 0.14), (0.08, 0.2), (0.13, 0.3)]
    hinh(nua + [(-x, y) for x, y in nua[::-1]])
    o(0.41, 0.05, 0, -0.06, CAM, 0.03, r=0, day=0.04)
    o(0.41, 0.05, 0, 0.05, CAM, 0.03, r=0, day=0.04)
    for q in (-1, 1):
        quet(cong([(q * 0.1, 0.2, 0), (q * 0.25, 0.2, 0), (q * 0.28, 0.08, 0), (q * 0.19, 0.04, 0)], 2), 0.03, KEM, m=4, vien=False)


@the("T6", "Tình báo")
def _():
    hinh([(-0.34, -0.24), (0.34, -0.24), (0.34, 0.17), (0.0, 0.17), (-0.06, 0.25), (-0.34, 0.25)])
    mat = cung(0.23, 30, 150, 0, -0.15)
    hinh(mat + [(x, -y - 0.07) for x, y in mat[::-1]], NEN, 0.02)
    tru(0.075, 0.05, (0, -0.035, 0.04), CAM, vien=False)


@the("T7", "Nhiên liệu")
def _():
    giot = [(0, 0.36)] + cung(0.24, 35, -215, 0, -0.08, 10)
    hinh(giot)
    hinh([(x * 0.52, y * 0.52 - 0.06) for x, y in giot], CAM, 0.03)
