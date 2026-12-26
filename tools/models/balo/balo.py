"""Hình 21 balo độc lập: mỗi cái một dáng, trang trí, màu riêng. Không theo bộ giáp nào.

Mỗi balo gồm phần đeo (quai, đai, vẽ quanh thân người) và phần túi (vẽ trong hệ lung(): gốc sau lưng, mặt ngoài quay -Y).
BO[<mã>] = {ten, anh, bac, kieu, quai, tui}; mã bl01 đến bl21 khớp BL1 đến BL21 trong danh mục.
"""

import math
import random
from contextlib import contextmanager

from than import *  # noqa: F403  (bộ khối dựng quanh thân người của giáp)

DEN, BAC = "22252B/b", "B9C0CA/k"
BO = {}
RIENG = [False]  # đang dựng bản để riêng (ảnh icon), quai cong ra sau thay vì ôm người


@contextmanager
def lung(y=0.53):
    """Hệ gốc sau lưng: mặt ngoài quay -Y, z giữ nguyên."""
    with nhom((0, y, 0), (0, 0, 180)):
        yield


def ran(h, maus, n, seed, u, z, w, ht, o, co=(0.09, 0.17)):
    """Mảng rằn ri dán trên thân, trong ô w x ht quanh (u, z)."""
    g = random.Random(seed)
    for i in range(n):
        a = [(g.uniform(*co) * math.cos(q * 1.05) * 1.25, g.uniform(co[0] * 0.7, co[1] * 0.7) * math.sin(q * 1.05)) for q in range(6)]
        t = g.uniform(0, 3.14)
        c, s = math.cos(t), math.sin(t)
        h.om([(x * c - y * s, x * s + y * c) for x, y in a], 0.012, maus[i % len(maus)], u + g.uniform(-w / 2, w / 2), z + g.uniform(-ht / 2, ht / 2), o, 0, vien=False)


def bao_ngoai(H, w, d, z0, z1, mau, u=0, **k):
    """Ngăn phụ mềm gắn ở mặt trước balo; trả về hình để dán chi tiết (dùng trong hệ lung)."""
    y = H.diem(u, (z0 + z1) / 2, 0).y
    x = H.diem(u, (z0 + z1) / 2, 0).x
    h = z1 - z0
    P = Hinh(w / 2, d, 4, (x, y + 0.02), [(z0, 0.92, 0.85, 0), (z0 + 0.3 * h, 1, 1, 0), (z1 - 0.3 * h, 1, 1, 0), (z1, 0.88, 0.7, 0)])
    r = 0.07
    P.khoi([(z0, -r), (z0 + r * 0.35, -r * 0.3), (z0 + r, 0), ((z0 + z1) / 2, 0), (z1 - r, 0), (z1 - r * 0.35, -r * 0.3), (z1, -r)], mau, n=40, **k)
    P.z0, P.z1, P.w, P.d = z0, z1, w, d
    return P


def cuon(w, r, z, y, mau, day, n=2, ruot="C9BFA5/x"):
    """Tấm lót cuộn tròn nằm ngang."""
    tru(r, w, (0, y, z), mau, "x", r * 0.25, n=18)
    for q in (-1, 1):
        tru(r * 0.62, 0.03, (q * w / 2, y, z), ruot, "x", 0.008, n=14, vien=False)
        tru(r * 0.3, 0.05, (q * w / 2, y, z), mau, "x", 0.008, n=10, vien=False)
    for i in range(n):
        x = (i - (n - 1) / 2) * w * 0.52
        tru(r + 0.022, 0.09, (x, y, z), day, "x", 0.012, n=18, vien=False)
        with nhom((x, y - r - 0.02, z)):
            khoa(0.14, 0.12)


def khung(w, z0, z1, mau, y=-0.02):
    """Khung ống ngoài hai bên và thanh ngang."""
    p = [(-w / 2, y, z0), (-w / 2, y, z1 - 0.14), (-w / 2 + 0.14, y, z1), (w / 2 - 0.14, y, z1), (w / 2, y, z1 - 0.14), (w / 2, y, z0)]
    quet(cong(p, 5), 0.045, mau, m=8)
    for z in (z0 + 0.12, (z0 + z1) / 2):
        quet([(-w / 2, y, z), (w / 2, y, z)], 0.035, mau, m=8)


def mieng(w, h, mau, v=None):
    """Miếng dán trơn; v = màu chữ V cấp bậc."""
    hop((w, 0.02, h), (0, -0.01, 0), mau, 0.006)
    if v:
        dun([(-w * 0.3, -h * 0.2), (0, h * 0.22), (w * 0.3, -h * 0.2), (w * 0.17, -h * 0.2), (0, 0.0), (-w * 0.17, -h * 0.2)], 0.012, v, (0, -0.022, 0), DUNG, 0, vien=False)


class Bao(Hinh):
    """Thân túi mềm: lưng phẳng ở y=0, hai đầu bo tròn (ht, hb = chiều cao đoạn bo; pt, pb = độ vuông), thon tp / bt."""

    def __init__(s, w, d, z0, z1, ht=0.2, hb=0.15, pt=2.4, pb=2.4, tp=1.0, bt=1.0, n=4, nho=0.4, y=0.0):
        super().__init__(w / 2, d / 2, n, (0, -d / 2 + y))
        s.w, s.d, s.z0, s.z1, s.k = w, d, z0, z1, (ht, hb, pt, pb, tp, bt, nho)

    def cosz(s, z):
        ht, hb, pt, pb, tp, bt, nho = s.k
        t = max(0, min(1, (z - s.z0) / (s.z1 - s.z0)))
        q = bt + (1 - bt) * min(1, t / 0.4) if t < 0.4 else 1 + (tp - 1) * ((t - 0.4) / 0.6) ** 1.5
        c = 1
        for a, h, p in (((z - s.z1 + ht) / ht, ht, pt), ((s.z0 + hb - z) / hb, hb, pb)):
            if a > 0:
                c *= max(nho, (1 - min(1, a) ** p) ** (1 / p))
        kb = min(1, q * 0.5 + 0.5) * c
        return q * c, kb, (1 - kb) * s.d / 2

    def than(s, mau, n=56, m=26, **k):
        zs = [s.z0 + (s.z1 - s.z0) * (1 - math.cos(math.pi * i / m)) / 2 for i in range(m + 1)]
        if K.NHE[0]:  # chỉ giữ vòng ở chỗ dáng túi cong thật
            d = [[s.diem(u, z) for z in zs] for u in (0, s.ben)]
            zs = [zs[i] for i in [0, *cho_be(d, m, K.SAI), m]]
        s.khoi([(z, 0) for z in zs], mau, n=n, goc_min=55, **k)
        return s


def quai_roi(mau, x=0.34, w=0.24, z0=2.4, z1=3.8, dem=None, day=0.07, hong=None, thung=False, mot=False, sat=1.0):
    """Quai của balo khi để riêng: hai vòng cong phía lưng, có đai hông nếu có."""
    h = z1 - z0
    p = [(x, 0.55, z1 - 0.08), (x, 0.55 - 0.25 * sat, z1 + 0.05), (x * 1.08, 0.55 - 0.49 * sat, z1 - 0.14), (x * 1.2, 0.55 - 0.59 * sat, z1 - h * 0.4), (x * 1.25, 0.55 - 0.49 * sat, z1 - h * 0.66)]
    q = [p[-1], (x * 1.3, 0.55 - 0.31 * sat, z1 - h * 0.84), (x * 1.25, 0.55, z0 + 0.12)]

    def f():
        if thung:
            quet(cong([(0.1, 0.5, z1 - 0.06), (x * 0.95, 0.5, z1 - 0.1), (x * 1.5, 0.49, z1 - 0.42), (x * 2.0, 0.48, z0 + 0.42), (x * 2.15, 0.52, z0 + 0.1), (x * 1.75, 0.62, z0 + 0.03)], 7), 0.034, mau, m=8)
            return
        bang(cong(p, 6), w, day, mau, ngang=(1, 0, 0))
        if dem:
            bang(cong([(a, b - day * 0.6, c) for a, b, c in p[1:]], 6), w * 0.5, 0.025, dem, ngang=(1, 0, 0), vien=False)
        bang(cong(q, 6), w * 0.4, 0.035, DEN, ngang=(1, 0, 0))
        with nhom((x * 1.25, 0.52 - 0.49 * sat, z1 - h * 0.66)):
            khoa(w * 0.75, 0.13)
        if hong:
            bang(cong([(0.4, 0.55, z0 + 0.25), (0.78, 0.4, z0 + 0.24), (0.9, 0.08, z0 + 0.22), (0.72, -0.22, z0 + 0.2)], 6), 0.24, 0.08, hong, ngang=(0, 0, 1))

    f() if mot else hai_ben(f)


def deo(mau, w=0.26, khoa_mau="2A2E38/b", hong=None, nguc=True, thung=False, xs=0.5):
    """Quai khi đeo lên người. xs: chỗ quai chui vào sau túi, túi hẹp thì số nhỏ."""
    if thung:
        p = [(xs, 0.56, 3.5), (0.5, 0.5, 3.98), (0.52, 0, 4.06), (0.52, -0.5, 3.98), (0.54, -0.56, 3.5), (0.72, -0.56, 2.9), (1.0, -0.4, 2.55), (1.03, 0.3, 2.48), (0.86, 0.55, 2.5), (xs, 0.56, 2.54)]
        hai_ben(lambda: quet(cong(p, 5), 0.05, mau, m=8))
        return
    p = [(0.52, -0.56, 2.95), (0.52, -0.56, 3.8), (0.52, -0.54, 3.98), (0.52, -0.36, 4.06), (0.52, 0, 4.08), (0.52, 0.36, 4.06), ((0.52 + xs) / 2, 0.54, 3.98), (xs, 0.56, 3.8), (xs, 0.56, 3.5)]
    hai_ben(lambda: bang(cong(p, 3), w, 0.07, mau, ngang=(1, 0, 0)))

    def f():
        with THAN.tai(0.52, 3.3, 0.1):
            khoa(w * 0.8, 0.13, khoa_mau)
        THAN.dai([(0.52, 2.98), (0.72, 2.7), (0.98, 2.5), (1.5, 2.44), (2.0, 2.48), (THAN.sau - xs * 0.9, 2.56)], 0.08, mau, 0.03, 0.02)

    hai_ben(f)
    if nguc:
        THAN.tam(0.86, 0.06, 0.03, mau, 0, 3.52, 0.07, 0.02)
        with THAN.tai(0, 3.52, 0.1):
            khoa(0.18, 0.11, khoa_mau)
    if hong:
        THAN.vong(2.1, 2.36, 0, 0.07, hong)
        with THAN.tai(0, 2.23, 0.08):
            khoa(0.28, 0.18, khoa_mau)


def balo(so, ten, anh, bac, kieu, quai):
    """quai: tham số cho quai_roi và deo, hoặc f_roi, f_deo là hàm riêng."""

    def ghi(f):
        def ve_quai():
            if RIENG[0]:
                quai["f_roi"]() if "f_roi" in quai else quai_roi(**{k: v for k, v in quai.items() if k not in ("nguc", "khoa_mau", "xs")})
            else:
                quai["f_deo"]() if "f_deo" in quai else deo(**{k: v for k, v in quai.items() if k in ("mau", "w", "hong", "nguc", "thung", "khoa_mau", "xs")})

        def ve_tui():
            with lung():
                f()

        BO[f"bl{so:02d}"] = {"ten": ten, "anh": anh, "bac": bac, "kieu": kieu, "quai": ve_quai, "tui": ve_tui}
        return f

    return ghi


# ---- khối nhỏ dùng lại ----
def quai_tay(z, mau, r=0.14, y=-0.12, cao=0.16, day=0.036):
    quet(cong([(-r, y, z - 0.05), (-r * 0.9, y, z + cao * 0.7), (0, y, z + cao), (r * 0.9, y, z + cao * 0.7), (r, y, z - 0.05)], 5), day, mau, m=8)


def chi(H, ds, mau, o=0.0, w=0.025):
    """Đường may hay khóa kéo."""
    H.dai(ds, w, mau, 0.018, o, 0.004, vien=False)


def cung(w, h, z, n=14, u=0):
    """Đường khóa kéo hình vòm: hai chân thẳng, đỉnh tròn."""
    p = [(u - w / 2, z)]
    p += [(u - w / 2 * math.cos(math.pi * i / n), z + h - w * 0.42 + w * 0.42 * math.sin(math.pi * i / n)) for i in range(n + 1)]
    return p + [(u + w / 2, z)]


def keo_khoa(H, u, z, mau, o=0.02):
    """Tay kéo khóa."""
    with H.tai(u, z, o):
        hop((0.05, 0.03, 0.06), (0, -0.015, 0), BAC, 0.008, vien=False)
        hop((0.045, 0.03, 0.15), (0, -0.02, -0.1), mau, 0.012, vien=False)


def binh_nuoc(x, y, z, r, h, mau, nap_="2A2E38/b"):
    tru(r, h, (x, y, z), mau, b=r * 0.35, n=18)
    tru(r * 0.62, h * 0.18, (x, y, z + h * 0.58), nap_, b=0.02, n=14)


def xich(H, u, z0, z1, n, mau, o=0.0, w=0.12):
    """Dải khuyên dọc: đai phồng từng nấc."""
    b = (z1 - z0) / n
    for i in range(n):
        with H.tai(u, z0 + b * (i + 0.5), o):
            hop((w, 0.055, b * 0.62), (0, -0.02, 0), mau, 0.022)
    H.dai([(u, z0 - 0.03), (u, z1 + 0.03)], w * 0.8, mau, 0.02, o, vien=False)


def vong_net(tam, a, b, r, mau, n=28, net=None, truc="y"):
    """Vành elip (vợt tuyết) có lưới."""
    p = [(tam[0], tam[1] + a * math.cos(2 * math.pi * i / n), tam[2] + b * math.sin(2 * math.pi * i / n)) for i in range(n)]
    quet(p, r, mau, True, m=8)
    if net:
        for t in (-0.6, -0.3, 0, 0.3, 0.6):
            k = math.sqrt(1 - t * t)
            quet([(tam[0], tam[1] - a * k, tam[2] + b * t), (tam[0], tam[1] + a * k, tam[2] + b * t)], r * 0.5, net, m=6, vien=False)
        quet([(tam[0], tam[1], tam[2] - b), (tam[0], tam[1], tam[2] + b)], r * 0.6, net, m=6, vien=False)


# ============ BẬC 1 ============
@balo(1, "Túi rút vải bố", "Canvas drawstring sack", 1, "Gọn", dict(xs=0.36, mau="8A6B45/x", thung=True, x=0.3, z0=2.5, z1=3.62))
def _():
    V, N, D = "E2D2AC/x", "8A6B45/x", "BFAA7E/x"
    H = Hinh(0.6, 0.28, 3.0, (0, -0.29), [(2.42, 0.86, 0.8, 0), (2.62, 1, 1, 0), (3.2, 0.95, 0.96, 0), (3.52, 0.62, 0.6, 0), (3.6, 0.56, 0.5, 0), (3.78, 0.74, 0.72, 0)])
    H.khoi([(2.42, -0.03)] + [(2.44 + 1.38 * i / 22, 0) for i in range(23)] + [(3.8, -0.05)], V, n=48)
    for q in (-1, 1):  # khoen góc đáy luồn dây
        with H.tai(q * 0.52, 2.5, 0.0):
            tru(0.055, 0.04, (0, -0.02, 0), "D9B45A/k", "y", 0.012, n=12)
    for i in range(-3, 4):  # nếp dồn vải dưới dây rút
        chi(H, [(i * 0.13, 3.56), (i * 0.15, 3.3 - (i % 2) * 0.08)], D, 0.0, 0.03)
    vanh_day(H, 3.57, 0.04, N, 0.02)
    y = -0.46
    for q in (-1, 1):
        quet(cong([(0, y - 0.02, 3.56), (q * 0.14, y - 0.1, 3.44), (q * 0.12, y - 0.13, 3.22), (q * 0.17, y - 0.13, 3.06)], 5), 0.028, N, m=8)
        cau(0.055, (q * 0.17, y - 0.13, 3.04), N, n=10)
    cau(0.075, (0, y - 0.05, 3.55), N, n=12)
    for u, z, w, h, m, r in ((-0.24, 2.76, 0.34, 0.3, "5F7FA6/x", 8), (0.3, 3.0, 0.24, 0.26, "B4573F/x", -10)):  # miếng vá
        c, s = math.cos(math.radians(r)), math.sin(math.radians(r))
        H.om([(x * c - t * s, x * s + t * c) for x, t in bo_goc(w, h, 0.03)], 0.025, m, u, z, 0.0, 0.006)
        for x, t in ((-0.4, 0.5), (0, 0.5), (0.4, 0.5), (-0.4, -0.5), (0, -0.5), (0.4, -0.5), (-0.5, 0), (0.5, 0)):
            a, b = x * w, t * h
            H.tam(0.02 if abs(t) == 0.5 else 0.06, 0.06 if abs(t) == 0.5 else 0.02, 0.012, "F6EDD6/x", u + a * c - b * s, z + a * s + b * c, 0.02, 0.005, 0, vien=False)


@balo(2, "Balo đi học", "School daypack", 1, "Cân bằng", dict(xs=0.4, mau="5A2B33/x", dem="C9595A/x", z0=2.35, z1=3.8))
def _():
    A, B, C = "B5443F/x", "5A2B33/x", "F0D9A8/x"
    H = Bao(1.2, 0.5, 2.3, 3.95, ht=0.62, hb=0.14, pt=2.1, n=3.6).than(A)
    H.khoi([(2.33, 0.012), (2.36, 0.03), (2.62, 0.03), (2.64, 0.0)], B, n=48)
    chi(H, cung(0.98, 1.12, 2.7), C, 0.0, 0.04)
    keo_khoa(H, 0.32, 3.6, C)
    P = bao_ngoai(H, 0.86, 0.17, 2.42, 3.12, "C9595A/x")
    P.vong(2.94, 2.98, 0, 0.018, B, 0.005, vien=False)
    keo_khoa(P, -0.2, 2.95, C, 0.02)
    with H.tai(0, 3.4, 0.0):
        dun(bo_goc(0.3, 0.2, 0.05), 0.04, B, (0, -0.02, 0), DUNG, 0.012)
        for q in (-0.06, 0.06):
            hop((0.03, 0.02, 0.11), (q, -0.045, 0), C, 0, vien=False)
    for u, z, m in ((-0.26, 2.72, "4F9BC4/b"), (-0.06, 2.62, "F0C23C/b")):  # huy hiệu cài
        with P.tai(u, z, 0):
            tru(0.075, 0.035, (0, -0.02, 0), m, "y", 0.012, n=16)
    for q in (-1, 1):
        with H.tai(q * H.ben, 2.62, 0):
            tui(0.3, 0.42, 0.1, B, None, None)
    binh_nuoc(0.71, -0.25, 2.86, 0.105, 0.6, "6FB7D6/b", "F0D9A8/b")
    quai_tay(3.93, B, y=-0.2)
    with P.tai(0.34, 2.93, 0.02):  # móc khóa
        xuyen(0.05, 0.014, (0, -0.02, -0.04), BAC, "y", n=12)
        cau(0.07, (0, -0.05, -0.16), "F0C23C/b", n=12)


@balo(3, "Gùi mây", "Rattan basket", 1, "Tải nặng", dict(mau="7A4B2A/x", x=0.4, w=0.2, z0=2.2, z1=3.8, nguc=False))
def _():
    A, B, N = "DDB367/x", "B98540/x", "7A4B2A/x"
    H = Hinh(0.78, 0.5, 2.8, (0, -0.52), [(2.0, 0.66, 0.68, 0), (3.95, 1, 1, 0)])
    H.khoi([(2.0, -0.02)] + [(2.02 + 1.9 * i / 12, 0) for i in range(13)], B, n=48)
    nz, b = 13, 0.142
    for j in range(nz):  # nan đan so le
        z = 2.13 + j * b
        k = H.cosz(z)[0]
        nu = 15
        for i in range(-nu, nu + 1):
            u = i * H.L / 2 / nu * 0.98
            if (i + j) % 2 == 0:
                H.tam(0.17 * k, 0.105, 0.03, A if j % 4 else "E9C982/x", u, z, 0.0, 0.03, 0.01, vien=False)
    vanh_day(H, 3.94, 0.065, N, 0.0)
    vanh_day(H, 2.05, 0.055, N, 0.0)
    vanh_day(H, 3.0, 0.03, N, 0.02)
    cau(0.68, (0, -0.52, 3.86), "3F5A8C/x", s=(1.02, 0.64, 0.5), n=28)  # khăn phủ
    for x, y, m in ((-0.36, -0.78, "F0E6CC/x"), (0.12, -0.84, "F0E6CC/x"), (-0.08, -0.62, "F0E6CC/x"), (0.38, -0.66, "F0E6CC/x"), (0.1, -0.4, "F0E6CC/x"), (-0.4, -0.46, "F0E6CC/x")):
        rx, ry, rz = 0.694, 0.435, 0.34
        t = 1 - (x / rx) ** 2 - ((y + 0.52) / ry) ** 2
        cau(0.035, (x, y, 3.86 + rz * math.sqrt(max(0, t))), m, n=8, vien=False)
    for a, s in ((20, 1), (-24, -1)):  # hai bó rau, củi thò ra
        with nhom((s * 0.5, -0.45, 4.05), (0, a, 0)):
            for i in range(3):
                tru(0.045, 0.7, ((i - 1) * 0.08, (i % 2) * 0.08, 0.05 * i), "8A5A34/x", b=0.01, n=8)
    with H.tai(0.0, 3.0, 0.05):
        tru(0.1, 0.05, (0, -0.02, 0), N, "y", 0.015, n=14)
    with nhom((-0.72, -0.72, 3.0)):  # bầu nước
        cau(0.17, (0, 0, -0.14), "C98B3C/b", n=18)
        cau(0.11, (0, 0, 0.08), "C98B3C/b", n=16)
        tru(0.035, 0.1, (0, 0, 0.21), N, n=8)
        quet(cong([(0, 0, 0.2), (0.05, 0.05, 0.5), (0.06, 0.1, 0.92)], 5), 0.018, N, m=6)


# ============ BẬC 2 ============
def _cheo_roi():
    p = [(0.36, 0.55, 3.72), (0.4, 0.28, 3.98), (0.3, 0.02, 3.8), (0.0, -0.1, 3.3), (-0.34, 0.04, 2.76), (-0.5, 0.52, 2.5)]
    bang(cong(p, 7), 0.22, 0.07, "3B4049/x", ngang=(0.75, 0, -0.5))
    with nhom((0.0, -0.14, 3.3), (0, -32, 0)):
        khoa(0.22, 0.2, "2A2E38/b")


def _cheo_deo():
    THAN.dai([(-0.6, 3.92), (0.2, 3.0), (0.98, 2.3)], 0.22, "3B4049/x", 0.06, 0.0)
    bang(cong([(-0.6, -0.53, 3.8), (-0.6, -0.36, 4.03), (-0.6, 0, 4.05), (-0.6, 0.36, 4.03), (-0.58, 0.56, 3.8)], 5), 0.22, 0.06, "3B4049/x", ngang=(1, 0, 0))
    THAN.dai([(0.98, 2.3), (1.6, 2.2), (2.5, 2.4)], 0.16, "3B4049/x", 0.05, 0.0)
    with THAN.tai(0.1, 3.12, 0.07):
        with nhom(rot=(0, -42, 0)):
            khoa(0.24, 0.2)


@balo(4, "Túi đeo chéo", "Sling bag", 2, "Gọn", dict(f_roi=_cheo_roi, f_deo=_cheo_deo))
def _():
    A, B, C = "4A505B/x", "E0A230/x", "2C3038/x"
    with nhom((0, 0, 3.1), (0, -24, 0)):
        with nhom((0, 0, -3.1)):
            H = Bao(0.88, 0.42, 2.48, 3.8, ht=0.72, hb=0.18, pt=1.7, tp=0.8, n=3.6).than(A)
            H.khoi([(2.5, 0.0), (2.54, 0.03), (2.68, 0.03), (2.7, 0)], C, n=40)
            H.om([(-0.36, 0.3), (0.36, 0.3), (0.38, -0.1), (0.2, -0.34), (-0.2, -0.34), (-0.38, -0.1)], 0.07, B, 0, 3.18, 0.0, 0.03)
            H.dai([(0, 3.5), (0, 2.68)], 0.1, C, 0.03, 0.07, vien=False)
            with H.tai(0, 2.94, 0.09):
                khoa(0.24, 0.2, "2A2E38/b")
            chi(H, [(-0.3, 3.56), (0, 3.64), (0.3, 3.56)], B, 0.0, 0.035)
            with H.tai(H.ben, 2.98, 0):
                tui(0.26, 0.4, 0.13, C, B)
            with H.tai(-H.ben, 3.0, 0):
                xuyen(0.075, 0.02, (0, -0.03, 0), BAC, "y", n=14)
            with H.tai(-0.22, 3.3, 0.07):
                mieng(0.18, 0.12, C)
            H.tam(0.2, 0.16, 0.03, C, 0, 3.68, 0, 0.03, 0.01)


@balo(5, "Balo con cóc", "Toad rucksack", 2, "Cân bằng", dict(xs=0.46, mau="8C7346/x", z0=2.3, z1=3.75))
def _():
    A, B, T = "78854A/x", "5F6B38/x", "A98B54/x"
    H = Bao(1.32, 0.56, 2.2, 3.78, ht=0.16, hb=0.2, tp=0.82, n=3.2).than(A)
    N = Bao(1.26, 0.62, 3.42, 3.98, ht=0.3, hb=0.04, pt=2.1, n=3.2, y=0.03).than(B)
    for u in (-0.34, 0, 0.34):
        N.dai([(u, 3.84), (u, 3.44)], 0.08, T, 0.03, 0.0, vien=False)
        H.dai([(u, 3.45), (u, 3.2)], 0.08, T, 0.03, 0.0, vien=False)
        with H.tai(u, 3.3, 0.03):
            hop((0.15, 0.03, 0.12), (0, -0.015, 0), "D9B45A/k", 0.01)
            hop((0.08, 0.035, 0.05), (0, -0.02, 0), B, 0, vien=False)
    for u in (-0.43, 0, 0.43):  # ba túi cóc phồng
        P = bao_ngoai(H, 0.41, 0.17 if u else 0.21, 2.28, 2.92, A, u)
        with nhom(tuple(H.diem(u, 2.82, 0)), (0, 0, math.degrees(math.atan2(H.phap(u, 2.82).x, -H.phap(u, 2.82).y)))):
            hop((0.4, 0.24 if u else 0.28, 0.2), (0, -0.1, 0.03), B, 0.06, doan=2)
            hop((0.07, 0.03, 0.2), (0, -0.225 if u else -0.245, -0.06), T, 0.008, vien=False)
            cau(0.03, (0, -0.25 if u else -0.27, -0.1), "D9B45A/k", n=8, vien=False)
    with nhom((-0.76, -0.34, 2.92)):  # ca sắt treo hông
        tru(0.15, 0.24, (0, 0, 0), "D8DEE2/k", b=0.02, n=20)
        tru(0.125, 0.02, (0, 0, 0.12), "5A616C/k", n=18, vien=False)
        xuyen(0.075, 0.02, (0.0, -0.17, 0), "4C6FA8/k", rot=(0, 90, 0), n=14)
        tru(0.156, 0.03, (0, 0, 0.11), "4C6FA8/k", b=0.005, n=20, vien=False)
        quet([(0, 0, 0.12), (0.06, 0.05, 0.45)], 0.02, T, m=6)
    quai_tay(3.95, T, y=-0.2, cao=0.12)


@balo(6, "Túi trống", "Barrel duffel", 2, "Tải nặng", dict(mau="E9DCBE/x", x=0.42, w=0.2, z0=2.6, z1=3.8))
def _():
    A, B, C = "34507F/x", "24375A/x", "EADFC2/x"
    y, z, r = -0.56, 3.2, 0.55
    tru(r, 2.1, (0, y, z), A, "x", 0.09, n=40)
    for q in (-1, 1):
        tru(r + 0.02, 0.24, (q * 0.86, y, z), B, "x", 0.04, n=40)
        tru(r * 0.72, 0.05, (q * 1.05, y, z), C, "x", 0.015, n=32)
        tru(r * 0.6, 0.06, (q * 1.06, y, z), B, "x", 0.015, n=32, vien=False)
        quet(cong([(q * 1.08, y - 0.18, z), (q * 1.18, y - 0.12, z), (q * 1.2, y, z), (q * 1.18, y + 0.12, z), (q * 1.08, y + 0.18, z)], 4), 0.035, C, m=8)
        tru(r + 0.028, 0.12, (q * 0.46, y, z), C, "x", 0.012, n=40, vien=False)
        with nhom((q * 0.46, y - r - 0.03, z + 0.08)):
            khoa(0.2, 0.16, "C9A24A/k")
    # quai xách chụm trên
    for t in (-0.12, 0.1):
        quet(cong([(-0.46, y - 0.2 + t, z + r - 0.04), (-0.3, y + t * 0.6, z + r + 0.2), (0, y + t * 0.3, z + r + 0.27), (0.3, y + t * 0.6, z + r + 0.2), (0.46, y - 0.2 + t, z + r - 0.04)], 6), 0.04, C, m=8)
    hop((0.24, 0.17, 0.1), (0, y, z + r + 0.27), B, 0.03)
    hop((1.5, 0.05, 0.025), (0, y - 0.17, z + r - 0.03), "D9DEE4/k", 0.005, rot=(18, 0, 0), vien=False)
    # túi trước
    H = Hinh(0.28, 0.1, 4, (0, y - r - 0.0))
    hop((0.7, 0.16, 0.52), (0, y - r + 0.01, z - 0.06), B, 0.06)
    hop((0.72, 0.18, 0.14), (0, y - r + 0.005, z + 0.16), C, 0.04)
    with nhom((0, y - r - 0.07, z - 0.12)):
        dun(sao(0.13, 0.5, 5), 0.03, C, (0, -0.01, 0), DUNG, 0.006, vien=False)


# ============ BẬC 3 ============
@balo(7, "Túi khô cuộn miệng", "Roll-top dry bag", 3, "Gọn", dict(xs=0.36, mau="2B2F38/x", dem="F2BC2E/x", x=0.3, w=0.26, z0=2.2, z1=3.66, sat=0.5))
def _():
    A, B, D = "F2BC2E/b", "D9941F/b", "2B2F38/x"
    H = Bao(1.0, 0.72, 2.1, 3.72, ht=0.34, hb=0.12, tp=0.86, pt=2.2, n=2.6, nho=0.5).than(A)
    H.khoi([(2.09, -0.12), (2.12, 0.0), (2.16, 0.025), (2.5, 0.025), (2.53, 0.0)], B, n=48)
    # miệng cuộn gập, hai đầu kéo chụm lên thành quai
    dun([(-0.42, -0.16), (0.42, -0.16), (0.5, 0.14), (-0.5, 0.14)], 0.16, A, (0, -0.36, 3.74), DUNG, 0.05)
    for k, m in ((0.0, B), (0.1, A)):
        hop((0.98, 0.17, 0.1), (0, -0.36, 3.86 + k), m, 0.045)
    quet(cong([(-0.47, -0.36, 3.9), (-0.52, -0.36, 4.06), (-0.26, -0.36, 4.22), (0, -0.36, 4.26), (0.26, -0.36, 4.22), (0.52, -0.36, 4.06), (0.47, -0.36, 3.9)], 5), 0.045, D, m=8)
    hop((0.26, 0.1, 0.15), (0, -0.36, 4.26), "4A505B/b", 0.03)
    for q in (-1, 1):
        H.dai([(q * H.ben, 3.6), (q * H.ben, 2.4)], 0.1, D, 0.03, 0.0, vien=False)
        with H.tai(q * H.ben, 3.2, 0.03):
            khoa(0.16, 0.2, "4A505B/b")
    for z in (2.76, 3.24):
        H.vong(z, z + 0.08, 0, 0.03, D, 0.01, vien=False)
    xich(H, 0, 2.5, 3.5, 6, D, 0.03, 0.13)
    with H.tai(0.16, 3.3, 0.05):  # móc leo núi
        dun(bo_goc(0.16, 0.3, 0.075), 0.035, "D8452F/k", (0, -0.05, -0.12), DUNG, 0.01)
        dun(bo_goc(0.09, 0.2, 0.04), 0.04, A, (0, -0.052, -0.12), DUNG, 0, vien=False)
    with H.tai(-0.3, 3.08, 0.0):
        dun(bo_goc(0.24, 0.3, 0.04), 0.02, "FFF3D0/b", (0, -0.01, 0), DUNG, 0, vien=False)
        for i in range(3):
            hop((0.16, 0.012, 0.03), (0, -0.026, 0.08 - i * 0.08), D, 0, vien=False)


@balo(8, "Balo dây chun", "Bungee trail pack", 3, "Cân bằng", dict(xs=0.42, mau="22565B/x", dem="F07F3C/x", z0=2.25, z1=3.85, hong="22565B/x"))
def _():
    A, B, C, G = "2E9490/x", "22565B/x", "F07F3C/x", "59626C/x"
    H = Bao(1.24, 0.62, 2.1, 4.0, ht=0.6, hb=0.24, pt=2.2, n=3.0).than(A)
    H.khoi([(2.12, -0.1), (2.2, 0.0), (2.3, 0.03), (2.44, 0.03), (2.47, 0)], G, n=48)
    H.om([(-0.44, 0.24), (0.44, 0.24), (0.4, 0.0), (0, -0.42), (-0.4, 0.0)], 0.06, B, 0, 3.62, 0.0, 0.025)  # nắp tam giác
    H.dai([(0, 3.4), (0, 3.08)], 0.09, C, 0.03, 0.05, vien=False)
    with H.tai(0, 3.2, 0.06):
        khoa(0.2, 0.18)
    tr, ph = [(-0.36, z) for z in (3.1, 2.86, 2.62)], [(0.36, z) for z in (3.1, 2.86, 2.62)]
    for i in range(3):  # dây chun chéo
        for a, b in ((tr[i], ph[min(2, i + 1)]), (ph[i], tr[min(2, i + 1)])):
            if a[1] != b[1]:
                H.dai([a, (0, (a[1] + b[1]) / 2), b], 0.045, C, 0.035, 0.02)
    H.dai([tr[2], (0, 2.62), ph[2]], 0.045, C, 0.035, 0.02)
    for u, z in tr + ph:
        with H.tai(u, z, 0.0):
            tru(0.05, 0.06, (0, -0.03, 0), "2A2E38/b", "y", 0.012, n=12)
    for q in (-1, 1):  # túi hông lệch, màu cam
        H.om([(-0.24, -0.34), (0.24, -0.34), (0.26, 0.1), (-0.22, 0.34)] if q > 0 else [(-0.24, -0.34), (0.24, -0.34), (0.22, 0.34), (-0.26, 0.1)], 0.1, C, q * H.ben, 2.74, 0.0, 0.035)
        H.dai([(q * (H.ben - 0.2), 3.5), (q * (H.ben + 0.15), 3.3)], 0.07, B, 0.03, 0, vien=False)
    binh_nuoc(-0.72, -0.32, 3.1, 0.12, 0.62, "D7E7EA/b", "F07F3C/b")
    tru(0.028, 1.6, (0.74, -0.36, 3.2), BAC, n=10)  # gậy leo núi
    tru(0.05, 0.3, (0.74, -0.36, 4.05), "2A2E38/x", b=0.02, n=12)
    tru(0.06, 0.05, (0.74, -0.36, 2.46), "2A2E38/x", b=0.01, n=12)
    quai_tay(3.98, C, y=-0.2)
    H.tam(0.2, 0.1, 0.02, C, 0.0, 3.72, 0.06, 0.03, 0, vien=False)


@balo(9, "Balo khung nhôm", "Aluminium frame pack", 3, "Tải nặng", dict(mau="A9763F/x", x=0.42, z0=2.2, z1=3.9, w=0.26, hong="A9763F/x"))
def _():
    A, B, L, K = "4C7A4E/x", "35583A/x", "A9763F/x", "D5DCE2/k"
    khung(1.56, 1.96, 4.62, K, y=-0.05)
    H = Bao(1.3, 0.62, 3.0, 4.2, ht=0.12, hb=0.14, n=3.8, y=-0.08).than(A)
    N = Bao(1.36, 0.7, 3.92, 4.4, ht=0.24, hb=0.04, n=3.6, y=-0.06).than(B)
    D = Bao(1.3, 0.56, 2.4, 2.98, ht=0.14, hb=0.14, n=3.8, y=-0.08).than(B)
    for u in (-0.32, 0.32):
        N.dai([(u, 4.26), (u, 3.94)], 0.1, L, 0.03, 0, vien=False)
        H.dai([(u, 3.95), (u, 3.55)], 0.1, L, 0.03, 0.0, vien=False)
        with H.tai(u, 3.68, 0.03):
            hop((0.17, 0.03, 0.14), (0, -0.015, 0), "E0BC5E/k", 0.01)
            hop((0.09, 0.035, 0.06), (0, -0.02, 0), L, 0, vien=False)
    P = bao_ngoai(H, 0.8, 0.16, 3.06, 3.5, A)
    P.vong(3.4, 3.43, 0, 0.015, "E8D9B0/x", 0.004, vien=False)
    with P.tai(0, 3.24, 0):
        dun(bo_goc(0.28, 0.18, 0.04), 0.03, L, (0, -0.01, 0), DUNG, 0.008)
    chi(D, [(-0.5, 2.8), (0, 2.8), (0.5, 2.8)], "E8D9B0/x", 0, 0.035)
    keo_khoa(D, 0.36, 2.8, L)
    for q in (-1, 1):
        for z, h in ((3.62, 0.5), (3.18, 0.32)):
            with H.tai(q * H.ben, z, 0):
                tui(0.36, h, 0.17, B if h > 0.4 else A, L, "E0BC5E/k")
    cuon(1.5, 0.21, 2.16, -0.36, "E3C88F/x", L, 2, "F3E6C4/x")
    cuon(1.2, 0.14, 4.52, -0.36, "C65B3C/x", L, 2, "E8A07E/x")
    with nhom((0.0, -0.7, 2.68)):  # chảo treo
        tru(0.2, 0.05, (0.36, 0.0, -0.04), "4A4F58/k", "y", 0.015, n=22)
        tru(0.16, 0.02, (0.36, -0.03, -0.04), "2F333B/k", "y", 0.005, n=20, vien=False)
        hop((0.06, 0.04, 0.34), (0.36, 0, 0.3), "4A4F58/k", 0.012)


# ============ BẬC 4 ============
@balo(10, "Túi nước chạy bộ", "Hydration runner", 4, "Gọn", dict(xs=0.3, mau="4A525E/x", dem="C6E23F/x", x=0.26, w=0.2, z0=2.5, z1=3.8))
def _():
    A, B, W = "B4D334/x", "4A525E/x", "8FD0EE/b"
    H = Bao(0.84, 0.3, 2.32, 3.96, ht=0.42, hb=0.5, pt=2.0, pb=1.7, n=3.0).than(B)
    for q in (-1, 1):  # cánh ôm hông
        H.om([(-0.02, 0.3), (0.3, 0.12), (0.34, -0.1), (-0.02, -0.24)] if q > 0 else [(0.02, 0.3), (0.02, -0.24), (-0.34, -0.1), (-0.3, 0.12)], 0.07, A, q * 0.3, 2.78, 0.0, 0.025)
    H.om(bo_goc(0.46, 0.92, 0.2), 0.1, W, 0, 3.32, 0.0, 0.045)  # túi nước trong
    for z in (3.06, 3.24, 3.42):
        H.tam(0.12, 0.022, 0.012, "3C7FA8/b", 0.12, z, 0.1, 0.005, 0, vien=False)
    H.tam(0.05, 0.4, 0.012, "E6F7FF/b", -0.14, 3.4, 0.1, 0.02, 0, vien=False)
    for s in (1, -1):
        H.dai([(s * 0.32, 3.68), (0, 3.3), (-s * 0.32, 2.92)], 0.06, A, 0.03, 0.1)
    with H.tai(0, 3.3, 0.13):
        tru(0.075, 0.05, (0, -0.02, 0), "2A2E38/b", "y", 0.015, n=16)
    with nhom((0, -0.2, 3.9)):  # nắp vặn
        tru(0.15, 0.1, (0, 0, 0.04), "3C7FA8/b", b=0.025, n=20)
        for i in range(8):
            g = i * math.pi / 4
            tru(0.022, 0.09, (0.15 * math.cos(g), 0.15 * math.sin(g), 0.04), "2F6485/b", n=6, vien=False)
    if RIENG[0]:
        p = [(-0.1, -0.28, 3.78), (-0.24, -0.14, 4.02), (-0.3, 0.2, 4.0), (-0.36, 0.46, 3.72), (-0.42, 0.5, 3.36)]
    else:
        p = [(0.1, -0.28, 3.78), (0.36, -0.22, 3.98), (0.52, 0.0, 4.12), (0.58, 0.45, 4.1), (0.56, 0.98, 3.86), (0.54, 1.12, 3.46)]
    quet(cong(p, 7), 0.035, "3C7FA8/b", m=8)  # ống dẫn
    tru(0.055, 0.18, (p[-1][0], p[-1][1], p[-1][2] - 0.04), A, b=0.02, n=10)
    P = bao_ngoai(H, 0.46, 0.1, 2.44, 2.76, A)
    chi(P, [(-0.2, 2.68), (0, 2.68), (0.2, 2.68)], B, 0, 0.03)
    for q in (-1, 1):
        H.tam(0.05, 0.34, 0.012, "F2F6F8/b", q * 0.36, 3.34, 0, 0.02, 0, vien=False)


@balo(11, "Balo hai ngăn", "Twin-pocket assault pack", 4, "Cân bằng", dict(mau="8A6A40/x", dem="B98F57/x", w=0.3, z0=2.3, z1=3.85, hong="8A6A40/x"))
def _():
    A, B, T = "D3AE73/x", "BF965A/x", "8A6A40/x"
    H = Bao(1.34, 0.52, 2.12, 4.02, ht=0.26, hb=0.16, pt=2.6, n=5).than(A)
    ran(H, ["B08850/x", "E5CB97/x", "8F7A55/x"], 16, 31, H.ben, 3.1, 0.7, 1.5, 0.0, (0.08, 0.14))
    ran(H, ["B08850/x", "E5CB97/x", "8F7A55/x"], 16, 32, -H.ben, 3.1, 0.7, 1.5, 0.0, (0.08, 0.14))
    H.dai([(-0.62, 2.4), (-0.62, 3.5), (-0.5, 3.8), (0, 3.86), (0.5, 3.8), (0.62, 3.5), (0.62, 2.4)], 0.035, "3A3226/x", 0.02, 0.0, vien=False)
    P = bao_ngoai(H, 1.06, 0.26, 2.2, 3.02, B)
    Q = bao_ngoai(H, 0.88, 0.18, 3.12, 3.72, B)
    for z in (2.36, 2.5, 2.64, 2.78):  # hàng đai gài đồ
        P.tam(0.8, 0.065, 0.03, T, 0, z, 0.0, 0.01, 0.006, vien=False)
        for u in (-0.26, 0, 0.26):
            P.tam(0.025, 0.075, 0.012, "5C4527/x", u, z, 0.028, 0.004, 0, vien=False)
    P.vong(2.9, 2.93, 0, 0.018, "3A3226/x", 0.004, vien=False)
    keo_khoa(P, 0.3, 2.9, T)
    Q.vong(3.58, 3.61, 0, 0.018, "3A3226/x", 0.004, vien=False)
    keo_khoa(Q, -0.24, 3.59, T)
    with Q.tai(0, 3.34, 0):
        dun(bo_goc(0.44, 0.24, 0.03), 0.03, "5E6B3F/x", (0, -0.012, 0), DUNG, 0.008)
        dun([(-0.12, -0.06), (0, 0.06), (0.12, -0.06), (0.07, -0.06), (0, 0.005), (-0.07, -0.06)], 0.015, A, (0, -0.032, 0), DUNG, 0, vien=False)
    for q in (-1, 1):
        for z in (2.62, 3.32):
            H.dai([(q * (H.ben + 0.12), z), (q * 0.52, z)], 0.075, T, 0.035, 0.0, vien=False)
            with H.tai(q * 0.66, z, 0.03):
                khoa(0.16, 0.14)
    with H.tai(H.ben, 2.62, 0.02):  # túi hộp đôi
        for z in (-0.16, 0.5):
            with nhom((0, 0, z)):
                tui(0.38, 0.5, 0.17, B, A)
    with H.tai(-H.ben, 2.5, 0.0):
        tui(0.36, 0.5, 0.2, B, None, None)
    binh_nuoc(-0.79, -0.26, 2.92, 0.12, 0.66, "5E6B3F/b")
    quai_tay(4.0, T, y=-0.2, r=0.18, day=0.045)


@balo(12, "Balo leo núi tuyết", "Alpine climbing pack", 4, "Tải nặng", dict(mau="3A2B55/x", dem="8E6FC0/x", w=0.3, z0=2.1, z1=3.95, hong="3A2B55/x"))
def _():
    A, B, C, D = "7450A8/x", "3A2B55/x", "F29A3A/x", "A98AD6/x"
    H = Bao(1.26, 0.74, 1.95, 4.2, ht=0.2, hb=0.3, bt=0.92, n=3.2).than(A)
    H.khoi([(1.98, -0.16), (2.08, -0.04), (2.24, 0.03), (2.5, 0.03), (2.53, 0)], B, n=48)
    Bao(1.12, 0.64, 3.98, 4.42, ht=0.05, hb=0.03, n=3.2, y=-0.05).than(D)  # cổ tuyết
    # cuộn dây leo núi vắt trên cổ, dưới nắp
    for i in range(4):
        with nhom((0, -0.38, 4.3 + i * 0.055)):
            quet([(0.67 * math.cos(g * math.pi / 14) * (1 - 0.02 * (i % 2)), 0.41 * math.sin(g * math.pi / 14), 0) for g in range(28)], 0.045, C if i % 2 == 0 else "D97B22/x", True, m=8)
    N = Bao(1.22, 0.78, 4.44, 4.8, ht=0.17, hb=0.08, pt=2.6, n=3.4, y=0.02).than(B)
    N.vong(4.56, 4.6, 0, 0.018, C, 0.005, vien=False)
    keo_khoa(N, 0.3, 4.58, C)
    for u in (-0.36, 0.36):
        H.dai([(u, 4.18), (u * 0.94, 3.2), (u * 0.8, 2.5)], 0.08, B, 0.03, 0.0, vien=False)
        with nhom((u, -0.8, 4.36)):
            hop((0.08, 0.04, 0.5), (0, 0, 0), B, 0.01, vien=False)
            khoa(0.18, 0.18, C)
    for q in (-1, 1):  # hai ống túi hông
        with H.tai(q * H.ben, 3.05, 0.0):
            tru(0.22, 1.2, (0, -0.19, 0), A, b=0.12, n=22)
            for z in (-0.3, 0.3):
                tru(0.235, 0.08, (0, -0.19, z), B, b=0.012, n=22, vien=False)
                with nhom((0, -0.43, z)):
                    khoa(0.15, 0.13)
            tru(0.226, 0.03, (0, -0.19, 0.46), C, b=0.004, n=22, vien=False)
    # rìu băng chéo mặt trước
    with nhom((0.02, -0.86, 3.3), (0, 14, 0)):
        tru(0.04, 1.3, (0, 0, -0.05), "D8DEE4/k", b=0.012, n=12)
        tru(0.055, 0.34, (0, 0, -0.55), C, b=0.02, n=12)
        dun([(-0.44, -0.1), (-0.2, 0.06), (0.1, 0.08), (0.28, 0.05), (0.3, -0.08), (0.1, -0.03), (-0.18, -0.04)], 0.06, "AEB7C2/k", (0, 0, 0.64), DUNG, 0.012)
        tru(0.022, 0.16, (0, 0, -0.78), "AEB7C2/k", r2=0.05, n=10)
        for z in (0.3, -0.3):
            hop((0.2, 0.1, 0.07), (0, 0.02, z), B, 0.012)
    for x in (-0.3, 0.42):
        with H.tai(x, 2.72, 0.02):
            dun(bo_goc(0.13, 0.24, 0.06), 0.03, "D8DEE4/k", (0, -0.04, -0.06), DUNG, 0.008)
            dun(bo_goc(0.07, 0.16, 0.03), 0.035, A, (0, -0.042, -0.06), DUNG, 0, vien=False)


# ============ BẬC 5 ============
@balo(13, "Mai rùa", "Turtle shell pack", 5, "Gọn", dict(xs=0.4, mau="28343C/x", x=0.32, z0=2.45, z1=3.75))
def _():
    A, B, C, G = "4F7F93/b", "28343C/x", "76A9BC/b", "D9B45A/k"
    dun([(0.68 * mu(math.cos(t * math.pi / 24), 0.86), 0.86 * mu(math.sin(t * math.pi / 24), 0.86)) for t in range(48)], 0.16, B, (0, -0.1, 3.18), DUNG, 0.05)
    H = Bao(1.18, 0.52, 2.42, 3.94, ht=0.7, hb=0.66, pt=2.0, pb=2.0, n=2.5, nho=0.3, y=-0.1).than("35505E/x")
    hx = lambda r, k=1.0: [(r * math.sin(i * math.pi / 3), r * k * math.cos(i * math.pi / 3)) for i in range(6)]
    o = [(0, 3.18, 0.29, C), (0, 3.62, 0.22, A), (0, 2.74, 0.22, A)]
    for q in (-1, 1):
        o += [(q * 0.42, 3.42, 0.2, A), (q * 0.42, 2.94, 0.2, A), (q * 0.7, 3.18, 0.17, "3F6878/b")]
    for u, z, r, m in o:
        r *= 1.13
        H.om(hx(r), 0.08, m, u, z, 0.0, 0.03)
        H.om(hx(r * 0.55), 0.03, "8FC1D1/b" if m == C else C if m == A else A, u, z, 0.075, 0.01, vien=False)
    for t in range(12):  # đinh tán quanh vành
        g = (t + 0.5) * math.pi / 6
        tru(0.035, 0.04, (0.62 * mu(math.cos(g), 0.86), -0.19, 3.18 + 0.79 * mu(math.sin(g), 0.86)), G, "y", 0.01, n=10, vien=False)
    quai_tay(3.98, B, y=-0.1, cao=0.14)


@balo(14, "Balo cứu hộ", "Rescue pack", 5, "Cân bằng", dict(mau="2B2F38/x", dem="F1592E/x", w=0.32, z0=2.3, z1=3.9, hong="2B2F38/x"))
def _():
    A, B, Y, S = "E9532B/x", "2B2F38/x", "DDEB3E/b", "E4E9ED/b"
    H = Bao(1.5, 0.6, 2.08, 4.06, ht=0.2, hb=0.14, pt=3, n=5.5).than(A)
    H.khoi([(2.07, -0.06), (2.1, 0.01), (2.14, 0.03), (2.34, 0.03), (2.36, 0)], B, n=48)
    for z in (3.7,):  # dải phản quang
        H.vong(z, z + 0.2, 0, 0.02, Y, 0.005, vien=False)
        H.vong(z + 0.055, z + 0.145, 0.015, 0.032, S, 0.005, vien=False)
    # ba ngăn cửa sổ trong, thấy túi màu bên trong
    for i, m in enumerate(("3FA66B/x", "3E86C6/x", "F0C23C/x")):
        x = (i - 1) * 0.44
        with nhom((x, -0.6, 3.36)):
            hop((0.4, 0.2, 0.46), (0, -0.09, 0), B, 0.05)
            hop((0.3, 0.03, 0.32), (0, -0.19, -0.01), m, 0.015, vien=False)
            hop((0.3, 0.012, 0.05), (0, -0.21, 0.08), "FFFFFF/b", 0, vien=False)
            hop((0.05, 0.012, 0.18), (-0.09, -0.21, -0.06), "FFFFFF/b", 0, rot=(0, 25, 0), vien=False)
    P = bao_ngoai(H, 1.2, 0.24, 2.2, 3.02, A)
    P.vong(2.74, 2.88, 0, 0.02, Y, 0.005, vien=False)
    P.vong(2.78, 2.84, 0.015, 0.03, S, 0.004, vien=False)
    P.vong(2.94, 2.97, 0, 0.018, B, 0.004, vien=False)
    keo_khoa(P, 0.4, 2.95, Y)
    keo_khoa(P, -0.4, 2.95, Y)
    with P.tai(0, 2.5, 0):  # tay nắm lớn
        for q in (-1, 1):
            hop((0.1, 0.05, 0.16), (q * 0.2, -0.02, 0), B, 0.015)
        quet(cong([(-0.2, -0.04, 0), (-0.14, -0.12, 0), (0.14, -0.12, 0), (0.2, -0.04, 0)], 4), 0.04, B, m=8)
    with H.tai(-H.ben, 2.95, 0.0):  # bình dưỡng khí nhỏ
        tru(0.16, 1.0, (0, -0.16, -0.05), S, b=0.1, n=20)
        tru(0.166, 0.14, (0, -0.16, 0.18), "3FA66B/b", b=0.01, n=20, vien=False)
        tru(0.06, 0.12, (0, -0.16, 0.5), BAC, b=0.02, n=12)
        xuyen(0.08, 0.02, (0, -0.16, 0.6), "F1592E/b", n=14)
        for z in (-0.3, 0.02):
            tru(0.175, 0.07, (0, -0.16, z), B, b=0.01, n=20, vien=False)
    with H.tai(H.ben, 3.0, 0.0):  # đèn pin và kéo cắt
        tui(0.4, 0.6, 0.14, B, A, Y)
    cuon(1.4, 0.15, 4.17, -0.32, "F0C23C/x", B, 2, "FBE49A/x")
    for q in (-1, 1):
        quet(cong([(q * 0.55, -0.62, 3.95), (q * 0.55, -0.74, 3.9), (q * 0.55, -0.74, 3.72), (q * 0.55, -0.62, 3.66)], 4), 0.03, B, m=8)


@balo(15, "Balo vùng cực", "Polar expedition pack", 5, "Tải nặng", dict(mau="8FB4CC/x", dem="F2F6F8/x", w=0.34, z0=2.1, z1=3.95, hong="8FB4CC/x"))
def _():
    A, B, R, N = "EEF2F5/x", "8FB4CC/x", "D9473B/x", "4E6A80/x"
    H = Bao(1.4, 0.76, 2.0, 4.3, ht=0.16, hb=0.2, n=3.6).than(A)
    for z in (3.14, 3.4, 3.66, 3.92):  # đường chần
        H.vong(z, z + 0.025, 0.0, 0.012, B, 0.003, vien=False)
    H.khoi([(2.02, -0.08), (2.08, 0.01), (2.14, 0.03), (2.34, 0.03), (2.36, 0)], N, n=48)
    N2 = Bao(1.5, 0.88, 4.12, 4.6, ht=0.28, hb=0.06, n=3.2, y=0.05).than(B)
    for i in range(30):  # viền lông
        u = -N2.L / 2 * 0.62 + N2.L * 0.62 * i / 29
        p = N2.diem(u, 4.14, 0.02)
        cau(0.085 + 0.02 * (i % 3), tuple(p), "FBFCFD/x", s=(1, 1, 1.15), n=10)
    for u in (-0.4, 0.4):
        N2.dai([(u, 4.46), (u, 4.2)], 0.1, R, 0.03, 0.0, vien=False)
        H.dai([(u, 4.05), (u, 2.9)], 0.1, R, 0.03, 0.05, vien=False)
        with H.tai(u, 3.86, 0.08):
            khoa(0.2, 0.18, N)
    P = bao_ngoai(H, 1.0, 0.22, 2.16, 2.96, B)
    P.vong(2.82, 2.85, 0, 0.018, N, 0.004, vien=False)
    keo_khoa(P, 0.3, 2.83, R)
    with P.tai(0, 2.5, 0):  # bông tuyết
        for g in (0, 60, 120):
            hop((0.34, 0.025, 0.035), (0, -0.012, 0), A, 0, rot=(0, g, 0), vien=False)
        for g in range(6):
            a = math.radians(g * 60)
            for s in (-1, 1):
                hop((0.09, 0.022, 0.028), (0.12 * math.cos(a), -0.012, -0.12 * math.sin(a)), A, 0, rot=(0, g * 60 + s * 50, 0), vien=False)
    for q in (-1, 1):  # vợt đi tuyết hai hông
        vong_net((q * 0.86, -0.4, 3.12), 0.3, 0.86, 0.045, "C08A4E/x", net="5A4632/x")
        for z in (2.72, 3.5):
            with H.tai(q * H.ben, z, 0.1):
                hop((0.7, 0.05, 0.08), (0, -0.05, 0), N, 0.012)
    cuon(1.5, 0.2, 4.72, -0.42, R, N, 2, "F2A79E/x")
    # xẻng tuyết
    with nhom((0.0, -0.9, 3.52)):
        tru(0.045, 0.62, (0, 0, 0.1), "C08A4E/x", b=0.01, n=10)
        hop((0.32, 0.08, 0.08), (0, 0, 0.42), N, 0.025)
        dun([(-0.24, 0.12), (0.24, 0.12), (0.25, -0.18), (0.14, -0.34), (-0.14, -0.34), (-0.25, -0.18)], 0.06, "B9C4CE/k", (0, -0.01, -0.3), DUNG, 0.018)
        hop((0.05, 0.03, 0.3), (0, -0.05, -0.3), "8E9BA8/k", 0.008, vien=False)
        hop((0.3, 0.12, 0.07), (0, 0.02, 0.2), R, 0.012)


# ============ BẬC 6 ============
@balo(16, "Lưỡi vát", "Razor hardshell", 6, "Gọn", dict(xs=0.42, mau="1F2229/x", dem="D8352C/x", x=0.3, z0=2.4, z1=3.8))
def _():
    K, G, R = "2A2E37/b", "555D6B/b", "D8352C/b"
    than_ = [(-0.34, -0.86), (0.34, -0.86), (0.6, -0.4), (0.64, 0.42), (0.36, 0.84), (-0.36, 0.84), (-0.64, 0.42), (-0.6, -0.4)]
    z = 3.2
    dun(than_, 0.22, "1F2229/x", (0, -0.12, z), DUNG, 0.04)
    dun([(a * 0.93, b * 0.94) for a, b in than_], 0.16, K, (0, -0.29, z), DUNG, 0.07)
    # hai tấm vát lớn chụm giữa
    for q in (-1, 1):
        p = [(0.04, 0.66), (0.3, 0.68), (0.5, 0.38), (0.48, -0.04), (0.04, -0.34)]
        dun([(q * a, b) for a, b in (p if q > 0 else p[::-1])], 0.12, G, (0, -0.42, z), DUNG, 0.05)
        p = [(0.29, 0.63), (0.33, 0.6), (0.455, 0.37), (0.44, -0.01), (0.09, -0.27), (0.09, -0.215), (0.395, 0.015), (0.41, 0.355)]
        dun([(q * a, b) for a, b in (p if q > 0 else p[::-1])], 0.03, R, (0, -0.485, z), DUNG, 0.006, vien=False)
        p = [(0.04, -0.42), (0.47, -0.14), (0.45, -0.38), (0.26, -0.7), (0.04, -0.7)]
        dun([(q * a, b) for a, b in (p if q > 0 else p[::-1])], 0.09, "3B414D/b", (0, -0.4, z), DUNG, 0.035)
        for i in range(3):
            hop((0.2, 0.03, 0.03), (q * 0.22, -0.45, z - 0.5 - i * 0.07 + 0.02), K, 0, rot=(0, -q * 32, 0), vien=False)
        # vây hông
        p = [(0.58, 0.5), (0.76, 0.62), (0.74, 0.0), (0.6, -0.34)]
        dun([(q * a, b) for a, b in (p if q > 0 else p[::-1])], 0.1, R, (0, -0.16, z), DUNG, 0.03)
        for zz in (0.42, -0.3):
            tru(0.035, 0.04, (q * 0.54, -0.375, z + zz), BAC, "y", 0.01, n=8, vien=False)
    hop((0.05, 0.05, 1.3), (0, -0.39, z), R, 0.01, vien=False)
    hop((0.3, 0.12, 0.07), (0, -0.14, z + 0.92), "1F2229/x", 0.03)
    for q in (-1, 1):
        hop((0.06, 0.1, 0.12), (q * 0.13, -0.14, z + 0.87), "1F2229/x", 0.02)


@balo(17, "Balo điện đài", "Radio operator pack", 6, "Cân bằng", dict(mau="4C4F3A/x", w=0.3, z0=2.3, z1=3.85, hong="4C4F3A/x"))
def _():
    A, B, K, G = "8B9470/k", "5E6349/x", "23262C/b", "D9B45A/k"
    hop((1.24, 0.56, 1.1), (0, -0.32, 3.5), A, 0.07)
    hop((1.3, 0.6, 0.1), (0, -0.32, 4.04), "6F7758/k", 0.03)
    # mặt máy
    hop((1.08, 0.05, 0.84), (0, -0.61, 3.5), "4A5040/k", 0.02)
    with nhom((-0.27, -0.64, 3.68)):  # đồng hồ kim
        hop((0.42, 0.05, 0.32), (0, 0, 0), K, 0.03)
        hop((0.34, 0.02, 0.23), (0, -0.03, 0.01), "F3E9C6/b", 0.01, vien=False)
        for i in range(5):
            hop((0.015, 0.01, 0.05), (-0.12 + i * 0.06, -0.044, 0.07), K, 0, vien=False)
        hop((0.018, 0.012, 0.18), (0.03, -0.046, 0.0), "C4392F/b", 0, rot=(0, 28, 0), vien=False)
    for x, z, r in ((0.16, 3.74, 0.09), (0.4, 3.74, 0.09), (0.28, 3.48, 0.12)):  # núm
        tru(r, 0.1, (x, -0.67, z), K, "y", 0.02, n=18)
        hop((0.02, 0.02, r * 0.9), (x, -0.725, z + r * 0.35), "F3E9C6/b", 0, vien=False)
    for i in range(4):
        hop((0.4, 0.02, 0.035), (-0.27, -0.64, 3.42 - i * 0.065), K, 0, vien=False)
    for i, m in enumerate(("C4392F/b", "E0B23A/b", "5AA05A/b")):
        cau(0.032, (0.08 + i * 0.1, -0.645, 3.25), m, n=10, vien=False)
    for x in (-0.48, 0.5):
        for z in (3.14, 3.87):
            tru(0.028, 0.03, (x, -0.64, z), G, "y", 0.006, n=8, vien=False)
    # phần dưới bằng vải bạt
    H = Bao(1.34, 0.62, 2.1, 3.02, ht=0.08, hb=0.16, n=5, y=0.0).than(B)
    for u in (-0.33, 0.33):
        with H.tai(u, 2.52, 0):
            tui(0.56, 0.62, 0.2, B, "4C4F3A/x", G)
    for q in (-1, 1):
        hop((0.1, 0.64, 0.08), (q * 0.5, -0.33, 4.1), "4C4F3A/x", 0.015)
        hop((0.1, 0.03, 0.3), (q * 0.5, -0.65, 3.98), "4C4F3A/x", 0.01)
        with nhom((q * 0.5, -0.67, 3.92)):
            khoa(0.16, 0.12, G)
    # ống nghe có dây xoắn
    with nhom((-0.76, -0.4, 3.56)):
        hop((0.12, 0.13, 0.5), (0, 0, 0), K, 0.04)
        for z in (0.24, -0.24):
            hop((0.16, 0.24, 0.18), (0.0, -0.04, z), K, 0.05)
        hop((0.2, 0.2, 0.07), (0.05, 0, 0.0), "4C4F3A/x", 0.015)
    p = [(-0.76 + 0.05 * math.cos(t * 0.9), -0.44 + 0.05 * math.sin(t * 0.9), 3.2 - 0.011 * t) for t in range(60)]
    quet(p, 0.02, K, m=6)
    quet(cong([p[-1], (-0.74, -0.5, 2.46), (-0.72, -0.6, 2.44), (-0.6, -0.66, 2.6)], 4), 0.02, K, m=6)
    # hai ăng ten: cần dài và vòng định hướng
    tru(0.07, 0.16, (0.46, -0.2, 4.16), K, b=0.02, n=14)
    for i, (r, h, z) in enumerate(((0.032, 0.5, 4.45), (0.024, 0.45, 4.9), (0.016, 0.4, 5.3))):
        tru(r, h, (0.46, -0.2, z), BAC, b=0.004, n=10)
    cau(0.04, (0.46, -0.2, 5.52), "C4392F/b", n=10)
    tru(0.06, 0.2, (-0.34, -0.22, 4.16), K, b=0.02, n=14)
    xuyen(0.24, 0.03, (-0.34, -0.22, 4.5), G, "y", n=28)
    tru(0.02, 0.48, (-0.34, -0.22, 4.5), G, n=8)


@balo(18, "Giá thồ hàng", "Cargo pack board", 6, "Tải nặng", dict(mau="6B4A2C/x", dem="C98D4E/x", x=0.42, w=0.32, z0=2.1, z1=3.95, hong="6B4A2C/x"))
def _():
    W, W2, S, O = "C08A4E/x", "9A6A38/x", "3B4048/k", "F0862E/x"
    khung(1.66, 1.92, 4.86, S, y=-0.05)
    hop((1.5, 0.07, 2.5), (0, -0.07, 3.3), "8A5E34/x", 0.02)
    hop((1.66, 0.86, 0.08), (0, -0.5, 1.98), S, 0.02)
    # thùng cứng dưới cùng
    with nhom((0, -0.5, 2.36)):
        hop((1.54, 0.78, 0.64), (0, 0, 0), "4F5966/b", 0.06)
        hop((1.57, 0.81, 0.05), (0, 0, 0.12), "2B3038/b", 0.01, vien=False)
        for x in (-0.7, 0.7):
            for z in (-0.25, 0.25):
                hop((0.2, 0.84, 0.18), (x, 0, z), "E8B93A/b", 0.03)
        for x in (-0.34, 0.34):
            hop((0.16, 0.06, 0.2), (x, -0.41, 0.12), BAC, 0.015)
        quet(cong([(-0.16, -0.4, -0.06), (-0.12, -0.5, -0.06), (0.12, -0.5, -0.06), (0.16, -0.4, -0.06)], 4), 0.03, "2B3038/b", m=8)
    # thùng gỗ
    with nhom((-0.2, -0.48, 3.08)):
        hop((1.06, 0.7, 0.72), (0, 0, 0), W2, 0.02)
        for i in range(4):
            hop((1.08, 0.74, 0.14), (0, 0, -0.27 + i * 0.18), W if i % 2 else "CF9A5C/x", 0.012, vien=False)
        for x in (-0.46, 0.46):
            hop((0.14, 0.8, 0.74), (x, 0, 0), W2, 0.015)
        hop((0.12, 0.05, 0.98), (0, -0.385, 0), W2, 0.012, rot=(0, 52, 0))
        for x in (-0.46, 0.46):
            for z in (-0.27, 0.27):
                tru(0.022, 0.03, (x, -0.41, z), "3B4048/k", "y", 0, n=8, vien=False)
    # can dầu đỏ
    with nhom((0.58, -0.46, 3.06)):
        hop((0.4, 0.62, 0.68), (0, 0, 0), "C63D32/b", 0.07)
        for s in (-1, 1):
            hop((0.045, 0.03, 0.5), (0, -0.315, 0), "8F2A23/b", 0, rot=(0, s * 32, 0), vien=False)
        tru(0.07, 0.1, (0, -0.16, 0.38), "2B3038/b", b=0.02, n=12)
        quet(cong([(0, -0.02, 0.33), (0, 0.02, 0.44), (0, 0.2, 0.44), (0, 0.24, 0.33)], 4), 0.035, "8F2A23/b", m=8)
    # hai hộp đạn
    for x, m in ((-0.42, "66734A/k"), (0.3, "7E8C5C/k")):
        with nhom((x, -0.46, 3.72)):
            hop((0.68, 0.56, 0.48), (0, 0, 0), m, 0.03)
            hop((0.72, 0.6, 0.1), (0, 0, 0.23), "4B5636/k", 0.02)
            hop((0.12, 0.05, 0.24), (0, -0.31, 0.12), BAC, 0.012)
            for i in range(3):
                hop((0.09, 0.012, 0.04), (-0.18 + i * 0.12, -0.286, -0.1), "E8D9A6/x", 0, vien=False)
    cuon(1.5, 0.27, 4.28, -0.44, "3E7FB0/x", O, 2, "A9D0E8/x")
    for x in (-0.52, 0.52):  # dây tăng đơ cam
        hop((0.1, 0.03, 2.2), (x, -0.925, 3.1), O, 0.008)
        with nhom((x, -0.94, 3.42)):
            hop((0.2, 0.09, 0.26), (0, -0.02, 0), S, 0.025)
            hop((0.12, 0.1, 0.07), (0, -0.04, 0.05), BAC, 0.015, vien=False)
        hop((0.1, 0.46, 0.03), (x, -0.7, 4.19), O, 0.008)


# ============ BẬC 7 ============
@balo(19, "Cánh ưng", "Black eagle pack", 7, "Gọn", dict(xs=0.28, mau="1C1E26/x", dem="D6A93F/x", x=0.3, z0=2.45, z1=3.8, khoa_mau="D6A93F/k"))
def _():
    K, N, G, L = "1C1E26/x", "343A4C/b", "D6A93F/k", "F1D27A/k"
    H = Bao(0.78, 0.4, 2.36, 3.86, ht=0.3, hb=0.7, pt=2.4, pb=1.6, n=3.2).than(K)
    # lông cánh: mỗi bên năm phiến xòe lên, chồng lớp
    for q in (-1, 1):
        for i in range(5):
            a = 22 + i * 17
            d = 1.36 - i * 0.17
            with nhom((q * 0.16, -0.1 - i * 0.055, 2.92 - i * 0.08), (0, q * a, 0)):
                p = [(-0.12, 0.0), (-0.17, d * 0.6), (-0.04, d + 0.06), (0.13, d * 0.78), (0.15, 0.0)]
                if q < 0:
                    p = [(-x, y) for x, y in p][::-1]
                dun([(x * 1.2, y + 0.03 if y else y) for x, y in p], 0.05, G, (0, 0.012, 0), DUNG, 0.012)
                dun(p, 0.075, N if i % 2 == 0 else "262A38/b", (0, -0.01, 0), DUNG, 0.02)
    # thân giữa: khiên vát, sống vàng
    H.om([(-0.23, 0.32), (0, 0.45), (0.23, 0.32), (0.19, -0.16), (0, -0.5), (-0.19, -0.16)], 0.1, G, 0, 3.14, 0.02, 0.03)
    H.om([(-0.18, 0.28), (0, 0.38), (0.18, 0.28), (0.15, -0.13), (0, -0.41), (-0.15, -0.13)], 0.06, K, 0, 3.14, 0.1, 0.025)
    for k in range(3):  # ba vạch lông vàng
        w = 0.12 - k * 0.025
        z = 0.14 - k * 0.15
        H.om([(-w, z + 0.05), (0, z - 0.05), (w, z + 0.05), (w, z - 0.02), (0, z - 0.12), (-w, z - 0.02)], 0.035, L, 0, 3.14, 0.15, 0.01)
    # lông đuôi
    for x, a in ((-0.2, 16), (0, 0), (0.2, -16)):
        with nhom((x, -0.26, 2.42), (0, a, 0)):
            dun([(-0.09, 0.2), (0.09, 0.2), (0.07, -0.16), (0, -0.28), (-0.07, -0.16)], 0.06, G if x == 0 else N, (0, 0, 0), DUNG, 0.018)
    quai_tay(3.9, G, y=-0.14, cao=0.13)


@balo(20, "Vảy tê tê", "Pangolin pack", 7, "Cân bằng", dict(xs=0.44, mau="4A2C1E/x", dem="C98A3C/x", w=0.3, z0=2.3, z1=3.85, hong="4A2C1E/x", khoa_mau="E5BE62/k"))
def _():
    N, V = "4A2C1E/x", "E5BE62/k"
    M = ["9C5A2A/b", "BC7434/b", "D59244/b", "E8B25E/b"]
    H = Bao(1.3, 0.68, 2.05, 4.2, ht=0.66, hb=0.34, pt=2.0, n=2.9).than(N)

    def vay(u, z, w, h, m, o):
        d = [(-w / 2, h * 0.42), (w / 2, h * 0.42), (w * 0.52, -h * 0.05), (w * 0.3, -h * 0.4), (0, -h * 0.6), (-w * 0.3, -h * 0.4), (-w * 0.52, -h * 0.05)]
        bm = phien(d, 0.05, 0.016)
        uon(bm, lambda x, y, t: H.diem(u + x, z + y, o + t + 0.085 * (0.42 - y / h)))
        them(bm, m, goc_min=42)
        bm = phien([(-0.014, h * 0.2), (0.014, h * 0.2), (0.006, -h * 0.42), (-0.006, -h * 0.42)], 0.012, 0)
        uon(bm, lambda x, y, t: H.diem(u + x, z + y, o + 0.048 + t + 0.085 * (0.42 - y / h)))
        them(bm, "6B3A1C/b", vien=False)

    for j in range(8):
        z = 2.34 + j * 0.215
        n = 4 if j % 2 == 0 else 5
        k = H.cosz(z)[0]
        for i in range(-n, n + 1):
            u = (i + (0.5 if j % 2 else 0)) * 0.27
            if abs(u) > H.ben + 0.3 or (j % 2 and i == n):
                continue
            vay(u, z, 0.3, 0.36, M[min(3, (j + (abs(i) % 2)) // 2 if j < 7 else 3)], 0.0)
    # sống lưng vàng và nắp da
    N2 = Bao(0.98, 0.56, 3.98, 4.34, ht=0.24, hb=0.05, pt=2.0, n=2.8, y=-0.02).than(N)
    N2.vong(4.02, 4.07, 0, 0.03, V, 0.01)
    with N2.tai(0, 4.05, 0.03):
        dun([(-0.12, 0.08), (0.12, 0.08), (0.09, -0.2), (0, -0.3), (-0.09, -0.2)], 0.06, N, (0, -0.02, 0), DUNG, 0.015)
        tru(0.055, 0.05, (0, -0.06, -0.14), V, "y", 0.015, n=14)
    H.khoi([(2.03, -0.2), (2.08, -0.06), (2.14, 0.04), (2.22, 0.05), (2.26, 0.0)], N, n=48)
    H.vong(2.2, 2.25, 0.03, 0.075, V, 0.01)
    # đuôi vảy cuộn làm móc giữ ở hông
    for q in (-1, 1):
        with H.tai(q * H.ben, 2.62, 0.1):
            tui(0.3, 0.46, 0.13, N, "6B3F28/x", V)
    quai_tay(4.32, V, y=-0.22, r=0.13, cao=0.12)


@balo(21, "Nhà di động", "Walking camp", 7, "Tải nặng", dict(mau="8A6B42/x", dem="4F5B3C/x", x=0.42, w=0.36, z0=2.05, z1=4.0, hong="8A6B42/x", khoa_mau="E0B64F/k"))
def _():
    A, B, C, G, T = "5E6B45/x", "3F4A31/x", "C3A46C/x", "E0B64F/k", "8A6B42/x"
    CM = ["3F4A31/x", "8A7A4C/x", "C3A46C/x", "2D3327/x"]
    khung(1.72, 1.9, 4.74, "7A6A48/k", y=-0.04)
    H = Bao(1.46, 0.84, 1.98, 4.36, ht=0.14, hb=0.2, n=3.8).than(A)
    ran(H, CM, 34, 81, 0, 3.5, 2.4, 1.3, 0.0)
    N = Bao(1.54, 0.94, 4.14, 4.62, ht=0.24, hb=0.06, n=3.6, y=0.04).than(C)
    ran(N, [A, CM[1], CM[0]], 10, 82, 0, 4.3, 1.5, 0.12, 0.0, (0.07, 0.12))
    for u in (-0.4, 0.4):
        N.dai([(u, 4.48), (u, 4.16)], 0.1, T, 0.035, 0.0, vien=False)
        H.dai([(u, 4.18), (u, 3.0)], 0.1, T, 0.035, 0.0, vien=False)
        with H.tai(u, 3.98, 0.04):
            khoa(0.2, 0.18, G)
    for u in (-0.42, 0, 0.42):  # ba túi đứng
        with H.tai(u, 2.5, 0):
            tui(0.38, 0.62, 0.22, C if u == 0 else A, B, G)
    P = bao_ngoai(H, 0.7, 0.2, 3.0, 3.66, B)
    for z in (3.1, 3.22, 3.34):
        P.tam(0.5, 0.06, 0.025, T, 0, z, 0, 0.01, 0.005, vien=False)
    P.vong(3.5, 3.53, 0, 0.018, G, 0.004, vien=False)
    for q in (-1, 1):
        with H.tai(q * H.ben, 2.56, 0):
            tui(0.5, 0.66, 0.2, A, C, G)
    with H.tai(H.ben, 3.5, 0.0):  # lều cuộn dựng đứng
        tru(0.2, 1.05, (0, -0.2, 0), "D06A35/x", b=0.05, n=20)
        tru(0.12, 1.08, (0, -0.2, 0), "F2B48A/x", b=0.01, n=16, vien=False)
        for z in (-0.28, 0.28):
            tru(0.212, 0.08, (0, -0.2, z), T, b=0.012, n=20, vien=False)
        for x in (-0.06, 0.06):
            tru(0.022, 1.4, (x, -0.42, 0.05), BAC, n=8)
    with H.tai(-H.ben, 3.62, 0.0):  # đèn bão treo hông
        tru(0.15, 0.08, (0, -0.24, -0.22), G, b=0.02, n=20)
        tru(0.12, 0.3, (0, -0.24, -0.03), "FCE7A2/b", b=0.03, n=18)
        tru(0.15, 0.06, (0, -0.24, 0.15), G, b=0.02, n=20)
        tru(0.08, 0.09, (0, -0.24, 0.22), G, r2=0.04, b=0.01, n=16)
        for g in range(4):
            tru(0.013, 0.34, (0.135 * math.cos(g * math.pi / 2 + 0.7), -0.24 + 0.135 * math.sin(g * math.pi / 2 + 0.7), -0.03), G, n=6, vien=False)
        xuyen(0.12, 0.018, (0, -0.24, 0.3), G, "y", n=18)
        hop((0.09, 0.3, 0.05), (0, -0.13, 0.42), T, 0.01)
    cuon(1.66, 0.23, 4.84, -0.48, A, T, 3, C)
    cuon(1.5, 0.17, 1.98, -0.9, "C3A46C/x", T, 2, "E9D9B0/x")
    # chảo và ca treo mặt trước
    with H.tai(0.62, 3.3, 0.03):
        tru(0.19, 0.06, (0, -0.06, 0), "3B4048/k", "y", 0.015, n=22)
        tru(0.15, 0.02, (0, -0.095, 0), "5A616C/k", "y", 0.004, n=20, vien=False)
        hop((0.06, 0.04, 0.32), (0, -0.05, 0.32), "3B4048/k", 0.012)
    # cờ nhỏ trên khung
    tru(0.02, 0.62, (-0.8, -0.1, 5.02), "7A6A48/k", n=8)
    dun([(0, 0), (0.36, -0.03), (0.28, -0.13), (0.36, -0.23), (0, -0.26)], 0.03, "D06A35/x", (-0.79, -0.1, 5.32), DUNG, 0.006)
