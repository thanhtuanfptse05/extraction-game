"""Hình bộ sửa giáp và bộ sửa mũ, chỉ để chụp icon.

Mỗi cấp một kiểu túi hoặc gói nhỏ có quai, cầm tay mang đi được, màu và đồ nghề riêng theo vật liệu của cấp đó. Bộ sửa giáp (sg) và bộ sửa mũ (sm) cùng cấp
dùng chung một hình, chỉ khác miếng dán: nền vàng hình áo giáp, nền xanh hình mũ.
BO[<cấp>] = hàm dựng nhận loại miếng dán. Mặt trước quay -Y, đáy ở z = 0.
"""

import math

from than import *  # noqa: F403  (tools/models/giap/than.py)

DONG, BAC, DEN = "C9953A/k", "B9C0CA/k", "23262D/b"
BO = {}


def cap(so):
    def ghi(f):
        BO[so] = f
        return f

    return ghi


def dan(loai, r=0.25, loc=(0, 0, 0), rot=(0, 0, 0)):
    """Miếng dán phân biệt, mặt quay -Y, tâm ở loc."""
    with nhom(loc, rot):
        dun(bo_goc(r * 2, r * 2, r * 0.3), 0.03, "FFFFFF/x", (0, -0.015, 0), DUNG, 0.006)
        dun(bo_goc(r * 1.8, r * 1.8, r * 0.24), 0.02, "FFC928/x" if loai == "giap" else "3FA9F5/x", (0, -0.034, 0), DUNG, 0, vien=False)
        k = r / 0.17
        if loai == "giap":
            nua = [(0.115, -0.125), (0.115, 0.0), (0.085, 0.045), (0.1, 0.125), (0.05, 0.125), (0.035, 0.07), (0.0, 0.055)]
            p = nua + [(-x, z) for x, z in nua[-2::-1]]
        else:
            p = [(-0.125, -0.075), (-0.06, -0.075), (-0.035, -0.02), (0.14, -0.02), (0.14, 0.012)]
            p += [(0.115 * math.cos(math.radians(a)), 0.015 + 0.105 * math.sin(math.radians(a))) for a in range(5, 181, 16)]
        dun([(a * k, b * k) for a, b in p], 0.02, "1D2029/x", (0, -0.05, 0), DUNG, 0, vien=False)


def cuon_chi(loc, mau, r=0.11, h=0.2, rot=(0, 0, 0)):
    with nhom(loc, rot):
        tru(r, h, (0, 0, 0), mau, b=0.02, n=18)
        for i in range(3):
            tru(r * 1.04, 0.012, (0, 0, (i - 1) * h * 0.28), "FFFFFF/x", b=0, n=18, vien=False)
        for q in (-1, 1):
            tru(r * 1.3, 0.05, (0, 0, q * (h / 2 + 0.02)), "D9B077/x", b=0.012, n=18)


def bua(loc, rot, can, dau, s=1.0):
    with nhom(loc, rot, s):
        tru(0.045, 0.62, (0, 0, 0), can, b=0.015, n=12)
        tru(0.13, 0.36, (0, 0, 0.34), dau, "x", 0.035, n=16)


def tua_vit(loc, rot, mau, s=1.0):
    with nhom(loc, rot, s):
        tru(0.07, 0.3, (0, 0, 0.12), mau, b=0.03, n=10)
        tru(0.045, 0.06, (0, 0, -0.05), DEN, b=0.01, n=10)
        tru(0.025, 0.26, (0, 0, -0.18), BAC, n=8)


def co_le(loc, rot, mau=BAC, s=1.0):
    """Cờ lê hai đầu, đầu trên hở."""
    p = [(-0.045, -0.3), (0.045, -0.3), (0.045, 0.2), (0.12, 0.27), (0.12, 0.42), (0.05, 0.46), (0.05, 0.34), (-0.05, 0.34), (-0.05, 0.46), (-0.12, 0.42), (-0.12, 0.27), (-0.045, 0.2)]
    with nhom(loc, rot, s):
        dun(p, 0.06, mau, (0, 0, 0), DUNG, 0.015)


def keo(loc, rot, mau, s=1.0):
    """Kéo cắm mũi xuống, thấy hai vòng tay cầm."""
    with nhom(loc, rot, s):
        for q in (-1, 1):
            xuyen(0.1, 0.034, (q * 0.1, 0, 0.16), mau, "y", n=20)
            hop((0.05, 0.035, 0.36), (q * 0.03, 0, -0.08), BAC, 0.008, rot=(0, q * 9, 0))


def chi(a, b, mau, y):
    """Hàng mũi chỉ từ a tới b trên mặt phẳng XZ tại y."""
    n = max(1, round(math.dist(a, b) / 0.09))
    g = math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))
    for i in range(n):
        t = (i + 0.5) / n
        hop((0.05, 0.014, 0.018), (a[0] + (b[0] - a[0]) * t, y, a[1] + (b[1] - a[1]) * t), mau, 0, rot=(0, -g, 0), vien=False)


def khoa(w, h, loc, mau=BAC):
    """Khóa cài dây đai, mặt quay -Y."""
    with nhom(loc):
        hop((w, 0.05, h), (0, 0, 0), mau, 0.015)
        hop((w * 0.55, 0.06, h * 0.45), (0, 0, 0), DEN, 0.008, vien=False)


def quai(x, z0, z1, mau, y=0.0, r=0.045, tay=None):
    """Quai xách cong ở đỉnh túi, tay là màu đoạn cầm có đệm."""
    q = cong([(-x, y, z0), (-x * 0.92, y, z0 + (z1 - z0) * 0.7), (-x * 0.5, y, z1), (x * 0.5, y, z1), (x * 0.92, y, z0 + (z1 - z0) * 0.7), (x, y, z0)], 5)
    quet(q, r, mau, m=10)
    if tay:
        tru(r * 1.6, x * 0.95, (0, y, z1), tay, "x", 0.025, n=14)


@cap(1)
def _(loai):  # vải: gói vải may tay, nắp mở, quai đeo cổ tay
    X, D, V = "D9604F/x", "A8402F/x", "F6E3C0/x"
    hop((1.06, 0.4, 0.74), (0, 0, 0.39), X, 0.14, doan=4)
    hop((0.9, 0.24, 0.03), (0, 0, 0.75), "6B2A22/x", 0, vien=False)
    with nhom((0, 0.17, 0.7), (-12, 0, 0)):  # nắp lật ra sau
        dun([(-0.5, 0), (0.5, 0), (0.46, 0.26), (0.12, 0.52), (-0.12, 0.52), (-0.46, 0.26)], 0.07, X, (0, 0, 0), DUNG, 0.025)
        dun([(-0.42, 0.04), (0.42, 0.04), (0.38, 0.23), (0.09, 0.44), (-0.09, 0.44), (-0.38, 0.23)], 0.02, V, (0, -0.04, 0), DUNG, 0, vien=False)
    cuon_chi((-0.3, 0.0, 0.82), "3E8FC4/x", 0.12, 0.2, (0, -8, 0))
    cuon_chi((-0.03, -0.02, 0.84), "F2B632/x", 0.12, 0.2, (0, 6, 0))
    keo((0.27, 0.0, 0.86), (0, 14, 0), DEN, 1.05)
    hop((0.3, 0.02, 0.28), (0.35, -0.205, 0.3), "7F9A5A/x", 0.008, rot=(0, 10, 0))  # miếng vá
    for (a, b), (c, e) in (((0.23, 0.16), (0.5, 0.2)), ((0.2, 0.4), (0.47, 0.44))):
        chi((a, b), (c, e), V, -0.222)
    chi((-0.42, 0.67), (0.42, 0.67), V, -0.2)
    quet(cong([(0.5, 0.0, 0.62), (0.74, -0.04, 0.6), (0.86, -0.06, 0.34), (0.72, -0.06, 0.12), (0.62, -0.04, 0.34), (0.52, 0.0, 0.54)], 5), 0.04, D, m=8)
    dan(loai, 0.24, (-0.14, -0.2, 0.33))


@cap(2)
def _(loai):  # da: cuộn đồ nghề da buộc hai đai, xách ngang
    L, S, V = "B0703F/x", "70421F/x", "F0CE98/x"
    r = 0.36
    tru(r, 1.12, (0, 0, r), L, "x", 0.05, n=36)
    for q in (-1, 1):  # vòng cuộn ở hai đầu
        for k in (0.8, 0.54, 0.28):
            tru(r * k, 0.012 + (0.8 - k) * 0.03, (q * 0.562, 0, r), S if k != 0.54 else L, "x", 0, n=30, vien=False)
        tru(r + 0.03, 0.13, (q * 0.36, 0, r), S, "x", 0.02, n=36)
        khoa(0.17, 0.17, (q * 0.36, -r - 0.03, r + 0.03), DONG)
        cau(0.03, (q * 0.36, -r * 0.8 - 0.02, r - 0.22), DONG, n=8, vien=False)
    quai(0.36, 2 * r - 0.02, 2 * r + 0.3, S, r=0.045, tay=L)
    for y, z, m, d in ((-0.13, 0.52, "D9A45E/x", 0.3), (0.12, 0.5, "C2452F/x", 0.24), (-0.06, 0.24, "E0B064/x", 0.26)):  # cán đồ nghề thò ra
        tru(0.07, d, (0.56 + d / 2, y, z), m, "x", 0.03, n=14)
        tru(0.075, 0.05, (0.6, y, z), BAC, "x", 0.008, n=14, vien=False)
    dan(loai, 0.22, (0, -r - 0.01, r - 0.02))


@cap(3)
def _(loai):  # tấm chắn: túi vải bạt có quai dệt, dụng cụ cắm đứng, móc khóa
    X, D, N = "7C9A52/x", "53692F/x", "E3C27C/x"
    hop((0.92, 0.12, 1.0), (0, 0.2, 0.53), D, 0.05, doan=3)
    with nhom((0, 0.2, 0)):  # quai dây dệt
        bang(cong([(-0.3, 0, 0.95), (-0.3, 0, 1.16), (-0.18, 0, 1.33), (0.18, 0, 1.33), (0.3, 0, 1.16), (0.3, 0, 0.95)], 5), 0.17, 0.05, N, ngang=(0, 1, 0))
        hop((0.34, 0.2, 0.09), (0, 0, 1.34), D, 0.03)
    hop((0.86, 0.4, 0.62), (0, 0, 0.34), X, 0.09, doan=4)
    hop((0.88, 0.42, 0.08), (0, 0, 0.62), D, 0.025)
    hop((0.62, 0.12, 0.46), (0, -0.22, 0.3), X, 0.05, doan=3)
    hop((0.64, 0.13, 0.05), (0, -0.22, 0.53), D, 0.015)
    chi((-0.36, 0.08), (0.36, 0.08), N, -0.205)
    with nhom((-0.2, 0.0, 0.9), (-4, -8, 0)):  # tấm chắn nhỏ
        dun([(-0.19, -0.3), (0.19, -0.3), (0.19, 0.14), (0.1, 0.28), (-0.1, 0.28), (-0.19, 0.14)], 0.07, "8A97A5/k", (0, 0, 0), DUNG, 0.02)
        for x in (-0.11, 0.11):
            tru(0.028, 0.03, (x, -0.045, 0.1), DEN, "y", 0.006, n=10, vien=False)
    co_le((0.1, -0.02, 0.92), (0, 4, 0), BAC, 0.85)
    tua_vit((0.31, -0.02, 0.86), (0, 9, 0), "F07F2A/x", 1.0)
    for x in (0.1, 0.31):
        hop((0.16, 0.05, 0.08), (x, -0.12, 0.7), N, 0.015)
    xuyen(0.1, 0.026, (0.58, 0.16, 0.86), DONG, "y", n=22)  # móc khóa
    hop((0.1, 0.05, 0.16), (0.5, 0.18, 0.94), N, 0.015, rot=(0, -40, 0))
    dan(loai, 0.22, (0, -0.285, 0.3))


@cap(4)
def _(loai):  # gốm: túi khóa kéo bán cứng, gạch gốm và tuýp keo gài mặt trước
    X, D, W = "7F5ABA/x", "553A86/x", "F4F1E8/b"
    hop((1.14, 0.44, 1.0), (0, 0, 0.51), X, 0.17, doan=5)
    p = [(a, 0.0, b + 0.51) for a, b in bo_goc(1.17, 1.03, 0.19, 6)]  # khóa kéo chạy quanh thân
    quet(p, 0.035, DEN, kin=True, m=8)
    for i in range(0, len(p), 1):
        cau(0.02, (p[i][0] * 1.03, 0, 0.51 + (p[i][2] - 0.51) * 1.03), BAC, n=6, vien=False)
    with nhom((0.6, -0.02, 0.62)):  # đầu khóa
        hop((0.06, 0.1, 0.1), (0, 0, 0), BAC, 0.012)
        hop((0.04, 0.07, 0.2), (0.03, -0.01, -0.13), "F2B632/x", 0.015)
    quai(0.24, 0.99, 1.22, D, r=0.045, tay="3B2860/x")
    hx = [(0.17 * math.cos(math.radians(a)), 0.17 * math.sin(math.radians(a))) for a in range(30, 390, 60)]
    for x, z, g in ((-0.32, 0.72, -8), (0.0, 0.76, 6), (0.3, 0.7, -4)):  # gạch gốm trong ngăn trước
        with nhom((x, -0.27, z), (0, g, 0)):
            dun(hx, 0.08, W, (0, 0, 0), DUNG, 0.02)
            dun([(a * 0.6, b * 0.6) for a, b in hx], 0.02, "BFD6E8/b", (0, -0.045, 0), DUNG, 0, vien=False)
    hop((1.0, 0.14, 0.5), (0, -0.25, 0.36), D, 0.06, doan=3)
    hop((1.02, 0.15, 0.05), (0, -0.25, 0.59), "3B2860/x", 0.015)
    dan(loai, 0.23, (0, -0.325, 0.33))


@cap(5)
def _(loai):  # thép: túi xách mở miệng khung thép
    X, D, K = "EDB722/x", "B37F10/x", "31353F/x"
    hop((1.24, 0.6, 0.6), (0, 0, 0.36), X, 0.1, doan=4)
    hop((1.27, 0.63, 0.18), (0, 0, 0.12), K, 0.06, doan=3)
    for q in (-1, 1):
        hop((0.12, 0.62, 0.62), (q * 0.4, 0, 0.36), K, 0.03)
    hop((1.12, 0.48, 0.03), (0, 0, 0.665), "2A2320/x", 0, vien=False)
    p = [(a, b, 0.7) for a, b in bo_goc(1.24, 0.62, 0.14, 5)]  # khung miệng thép
    quet(p, 0.04, BAC, kin=True, m=8)
    quet(cong([(-0.42, 0.31, 0.6), (-0.4, 0.31, 0.98), (-0.22, 0.28, 1.2), (0.22, 0.28, 1.2), (0.4, 0.31, 0.98), (0.42, 0.31, 0.6)], 5), 0.045, K, m=8)
    tru(0.07, 0.36, (0, 0.28, 1.21), "D23B2E/x", "x", 0.025, n=14)
    bua((-0.36, 0.04, 0.84), (0, -10, 0), "D9A45E/x", "7B8794/k", 0.85)
    co_le((-0.02, 0.06, 0.92), (0, 6, 0), BAC, 0.9)
    tua_vit((0.2, 0.0, 0.88), (0, 10, 0), "D23B2E/x", 0.95)
    tru(0.1, 0.34, (0.42, 0.04, 0.8), "3E8FC4/x", b=0.03, n=18)  # chai dầu
    tru(0.045, 0.1, (0.42, 0.04, 1.01), DEN, b=0.012, n=12)
    dan(loai, 0.24, (0, -0.31, 0.36))


@cap(6)
def _(loai):  # composite: hộp xách vỏ cứng dựng đứng, cuộn sợi than buộc trên lưng hộp
    G, K = "C4392F/x", "2B2E36/x"
    hop((1.12, 0.42, 0.78), (0, 0, 0.42), G, 0.1, doan=4)
    hop((1.15, 0.06, 0.81), (0, 0, 0.42), K, 0.03)
    for q in (-1, 1):
        for z in (0.12, 0.72):
            hop((0.22, 0.46, 0.2), (q * 0.48, 0, z), K, 0.07, doan=3)
        for x in (0.08,):
            hop((0.045, 0.03, 0.44), (q * (0.29 + x), -0.215, 0.42), "8E241D/x", 0.01, vien=False)
    tru(0.17, 0.92, (0, 0.03, 0.96), "1F2229/b", "x", 0.03, n=26)  # cuộn sợi than
    for q in (-1, 1):
        tru(0.09, 0.02, (q * 0.465, 0.03, 0.96), "D9B077/x", "x", 0, n=16, vien=False)
        tru(0.183, 0.1, (q * 0.28, 0.03, 0.96), "F2B632/x", "x", 0.012, n=26)
        hop((0.1, 0.03, 0.2), (q * 0.28, -0.2, 0.8), "F2B632/x", 0.01)
        khoa(0.15, 0.12, (q * 0.28, -0.225, 0.74), BAC)
    quai(0.3, 1.02, 1.36, K, y=0.03, r=0.045, tay="F2B632/x")
    with nhom((0.62, -0.02, 0.42)):  # chai nhựa gài bên hông
        tru(0.11, 0.4, (0.06, 0, 0), "4FC1D9/b", b=0.04, n=18)
        tru(0.05, 0.1, (0.06, 0, 0.24), DEN, b=0.015, n=12)
        tru(0.118, 0.08, (0.06, 0, -0.06), K, b=0.015, n=18)
    dan(loai, 0.24, (0, -0.215, 0.38))


@cap(7)
def _(loai):  # hợp kim: bộ hàn cầm tay, súng hàn cài hông, dây xoắn, phôi hợp kim
    K, G, V = "2A2D35/x", "4A4F5C/x", "D8A437/k"
    dun([(-0.5, 0.0), (0.42, 0.0), (0.5, 0.1), (0.5, 0.62), (0.34, 0.8), (-0.4, 0.8), (-0.5, 0.68)], 0.5, K, (0, 0, 0), DUNG, 0.05)
    dun([(-0.52, 0.56), (0.52, 0.56), (0.52, 0.62), (-0.52, 0.62)], 0.53, V, (0, 0, 0), DUNG, 0.012, vien=False)
    for q in (-1, 1):
        hop((0.16, 0.54, 0.16), (q * 0.43, 0, 0.08), G, 0.05)
    quet(cong([(-0.38, 0, 0.76), (-0.36, 0, 1.0), (-0.24, 0, 1.08), (0.16, 0, 1.08), (0.28, 0, 1.0), (0.32, 0, 0.76)], 5), 0.06, G, m=10)
    tru(0.085, 0.34, (-0.04, 0, 1.08), V, "x", 0.025, n=16)
    for i, m in enumerate(("C6D3E0/k", "9FB3C6/k", "DCE6EF/k")):  # phôi hợp kim gài trên mặt máy
        hop((0.1, 0.3, 0.12), (-0.2 + i * 0.15, 0.0, 0.85), m, 0.025)
    tru(0.1, 0.05, (0.32, -0.26, 0.42), "E9EDF2/b", "y", 0.012, n=22)  # đồng hồ
    hop((0.018, 0.02, 0.09), (0.34, -0.29, 0.44), "E2503A/b", 0, rot=(0, 35, 0), vien=False)
    for i, m in enumerate(("6FE36A/b", "F2C230/b")):
        tru(0.03, 0.03, (0.27 + i * 0.1, -0.26, 0.23), m, "y", 0.008, n=12, vien=False)
    with nhom((0.66, -0.06, 0.52), (0, 0, 0)):  # súng hàn cài hông
        hop((0.12, 0.3, 0.3), (-0.09, 0.02, -0.14), G, 0.03)
        tru(0.085, 0.42, (0.02, 0, 0.16), V, b=0.03, n=18)
        tru(0.055, 0.16, (0.02, 0, 0.43), BAC, b=0.01, n=16)
        tru(0.03, 0.12, (0.02, 0, 0.56), DEN, b=0.006, n=12)
        hop((0.12, 0.3, 0.13), (0.02, -0.12, 0.04), K, 0.04, rot=(28, 0, 0))
    xo = [(0.7 + 0.05 * math.cos(i * 0.9), -0.06 + 0.05 * math.sin(i * 0.9), 0.42 - i * 0.012) for i in range(26)]  # dây xoắn
    quet([*xo, (0.62, 0.0, 0.1), (0.48, 0.02, 0.1)], 0.024, "F07F2A/x", m=6)
    dan(loai, 0.23, (-0.16, -0.26, 0.31))
