"""Hình túi đeo ngực, chỉ để chụp icon (túi không hiện trên người nên không có model game).

Mỗi túi một thiết kế riêng; số ngăn nhìn thấy trên hình bằng số ngăn dùng nhanh của bậc (bậc 1: 3 ngăn, bậc 5: 7 ngăn).
BO[<mã>] = {ten, anh, bac, f}; hệ toạ độ như giáp: trước -Y, z 2 đến 4 là thân người.
"""

import math

from than import *  # noqa: F403  (tools/models/giap/than.py)

DONG, BAC, DEN = "C9953A/k", "B9C0CA/k", "23262D/b"
NG = Hinh(0.88, 0.5, 5)
BO = {}


def tui_ngan(ma, **k):
    def ghi(f):
        BO[ma] = {"f": f, **k}
        return f

    return ghi


# ---- bộ phận dùng chung ----
def day_vai(mau, x=0.44, w=0.2, dem=None, vach=None, kieu="soc", zd=2.95, cheo=True, kl="2A2E38/b", yen=None, wd=0.3):
    """Hai dây vai có đệm, chụm lại ở miếng yên sau lưng rồi chéo xuống đai (cheo) hoặc thẳng xuống.

    vach là màu trang trí trên đệm; kieu: soc (sọc ngang), giua (một vạch dọc), vien (hai mép), dinh (đinh tán), mang (hai mảng).
    """
    truoc = [(x, -0.55, zd), (x, -0.57, 3.3), (x * 1.04, -0.52, 3.56), (x * 1.08, -0.32, 3.78), (x * 1.08, 0.0, 3.86), (x * 0.98, 0.3, 3.74)]
    sau = [(x * 0.6, 0.5, 3.46), (0.05, 0.55, 3.2), (-x * 0.75, 0.54, 2.86), (-x * 1.1, 0.52, 2.62)] if cheo else [(x * 0.9, 0.5, 3.46), (x * 0.85, 0.54, 3.1), (x * 0.85, 0.52, 2.62)]

    def f():
        bang(cong(truoc + sau, 5), w, 0.05, mau, ngang=(1, 0, 0))
        if dem:
            q = cong([(x * 1.01, -0.6, 3.34), (x * 1.04, -0.56, 3.58), (x * 1.08, -0.34, 3.83), (x * 1.08, 0.0, 3.91), (x * 1.0, 0.28, 3.8)], 6)
            bang(q, wd, 0.09, dem, ngang=(1, 0, 0))
            if vach and kieu in ("soc", "mang"):
                for i in range(3, len(q) - 2, 4) if kieu == "soc" else (4, 14):
                    n = 1 if kieu == "soc" else 2
                    bang(q[i - n : i + n + 1], wd * 1.03, 0.125, vach, ngang=(1, 0, 0), vien=False)
            for lech, ww in {"giua": ((0, 0.24),), "vien": ((-0.42, 0.18), (0.42, 0.18))}.get(kieu, ()) if vach else ():
                bang([v + Vector((lech * wd, 0, 0)) for v in q], wd * ww, 0.115, vach, ngang=(1, 0, 0), vien=False)
            for i in range(2, len(q) - 1, 3) if vach and kieu == "dinh" else ():
                cau(0.035, q[i] + (q[i] - Vector((x, 0, 3.3))).normalized() * 0.045, vach, n=10, vien=False)
        with nhom((x, -0.585, 3.17), (-3, 0, 0)):
            khoa_cai(w * 1.15, 0.16, kl)

    hai_ben(f)
    if yen:
        with nhom((0, 0.56, 3.24)):
            dun([(0.2 * math.cos(a), 0.22 * math.sin(a)) for a in [math.radians(i * 60) for i in range(6)]], 0.07, yen, (0, 0, 0), DUNG, 0.02)


def khoa_cai(w, h, mau):
    """Khóa bấm nhựa hoặc kim loại: thân, hai ngạnh, rãnh giữa."""
    hop((w, 0.06, h * 0.55), (0, -0.03, -h * 0.22), mau, 0.018)
    hop((w * 0.8, 0.05, h * 0.5), (0, -0.03, h * 0.26), mau, 0.015)
    hop((w * 0.34, 0.07, h * 0.3), (0, -0.035, -h * 0.2), "5A6170/b", 0.01, vien=False)


def nap(w, h, d, m, mn=None, day=None, kl=DONG, cuc=True, xoi=0.02):
    """Túi có nắp: đáy may gờ, nắp vát góc, dây và cúc. Gốc giữa lưng túi, mặt ngoài -Y."""
    mn, day = mn or m, day or m
    hop((w, d, h), (0, -d / 2, 0), m, min(0.05, d * 0.3), doan=3)
    hop((w * 1.02, d * 1.02, 0.03), (0, -d / 2, -h * 0.34), day, 0.008, vien=False)
    hop((w * 1.08, d * 1.12, 0.09), (0, -d * 0.54, h / 2 - 0.02), mn, 0.035)
    t, y = h / 2, -d - 0.03
    dun([(-w * 0.54, t), (w * 0.54, t), (w * 0.54, h * 0.16), (w * 0.3, -h * 0.02), (-w * 0.3, -h * 0.02), (-w * 0.54, h * 0.16)], 0.045, mn, (0, y, 0), DUNG, 0.014)
    hop((w * 0.2, 0.025, h * 0.42), (0, y - 0.03, h * 0.06), day, 0.006, vien=False)
    if cuc:
        tru(min(0.05, w * 0.13), 0.035, (0, y - 0.05, -h * 0.03), kl, "y", 0.01, n=14, vien=False)
    else:
        with nhom((0, y - 0.035, -h * 0.03)):
            khoa_cai(w * 0.36, h * 0.2, kl)


def tui_khoa(w, h, d, m, khoa_mau=DEN, keo=DONG, bo=0.1, cung=0.28):
    """Túi khóa kéo bo tròn, khóa chạy cong phía trên, tay kéo có dây."""
    hop((w, d, h), (0, -d / 2, 0), m, bo, doan=4)
    z = h * cung
    p = [(-w * 0.42, -d - 0.004, z - h * 0.16), (-w * 0.38, -d - 0.008, z), (0, -d - 0.008, z + 0.01), (w * 0.38, -d - 0.008, z), (w * 0.42, -d - 0.004, z - h * 0.16)]
    quet(cong(p, 5), 0.022, khoa_mau, m=6, vien=False)
    with nhom((-w * 0.3, -d - 0.02, z)):
        hop((0.05, 0.04, 0.06), (0, 0, 0), keo, 0.01, vien=False)
        hop((0.035, 0.03, 0.13), (0, -0.01, -0.09), keo, 0.01, vien=False)


def bang_hop(m, day=None, w=0.26, h=0.5, d=0.18, thun=None):
    """Túi băng đạn hở miệng, thấy đầu băng, dây thun giữ qua đỉnh."""
    hop((w * 0.72, d * 0.62, 0.3), (0, -d / 2, h / 2 + 0.04), DEN, 0.02)
    hop((w * 0.76, d * 0.7, 0.04), (0, -d / 2, h / 2 + 0.17), "4A5060/b", 0.01, vien=False)
    hop((w, d, h), (0, -d / 2, 0), m, 0.04, doan=3)
    for z in (0.12, -0.02, -0.16):
        hop((w * 1.02, 0.02, 0.05), (0, -d - 0.006, z * h / 0.5), day or m, 0.006, vien=False)
    if thun:
        quet(cong([(0, -d - 0.03, h * 0.22), (0, -d - 0.02, h / 2 + 0.06), (0, -d * 0.7, h / 2 + 0.2), (0, -0.02, h / 2 + 0.1)], 4), 0.018, thun, m=6, vien=False)


def binh(r, h, m, nap_mau, dai=None):
    """Bình nước tròn đứng trong ngăn."""
    tru(r, h, (0, -r, 0), m, b=r * 0.3, n=20)
    tru(r * 0.55, 0.1, (0, -r, h / 2 + 0.04), nap_mau, b=0.02, n=14)
    if dai:
        tru(r * 1.05, h * 0.5, (0, -r, -h * 0.2), dai, b=0.03, n=20)


def dai_lung(m, z0, z1, o=0.05):
    """Đai vòng quanh người, rỗng giữa."""
    us = [NG.L * i / 72 for i in range(72)]
    z = (z0 + z1) / 2
    bang([NG.diem(u, z, o / 2) for u in us], z1 - z0, o, m, n=[Vector((*NG.phap(u, z), 0)) for u in us], kin=True)


def chi(ds, mau, kin=False):
    """Đường may: hàng mũi chỉ ngắn dọc theo đường 2D trên mặt phẳng y = -0.004 của hệ hiện tại."""
    for a, b in zip(ds, ds[1:] + (ds[:1] if kin else [])):
        n = max(1, round(math.dist(a, b) / 0.07))
        g = math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))
        for i in range(n):
            t = (i + 0.5) / n
            hop((0.04, 0.012, 0.014), (a[0] + (b[0] - a[0]) * t, -0.004, a[1] + (b[1] - a[1]) * t), mau, 0, rot=(0, -g, 0), vien=False)


# ---- bậc 1: 3 ngăn ----
@tui_ngan("tn1a", bac=1, ten="Dây đeo da", anh="Leather bandolier", xoay=(4, 52))
def _():
    L, S, V = "8A5530/x", "6B3E22/x", "E7C98F/x"
    p = [(-0.66, -0.56, 2.5), (-0.24, -0.62, 2.92), (0.26, -0.6, 3.42), (0.56, -0.46, 3.74), (0.66, -0.16, 3.92), (0.66, 0.2, 3.92), (0.54, 0.48, 3.7), (0.2, 0.58, 3.3), (-0.3, 0.58, 2.8), (-0.68, 0.5, 2.44), (-0.92, 0.26, 2.24), (-0.98, 0, 2.18), (-0.88, -0.34, 2.28)]
    q = cong(p + p[:1], 5)[:-1]
    phap = [Vector((v[0] * 0.5, v[1] * 1.6, max(0, v[2] - 3.4) * 2)).normalized() for v in q]
    bang(q, 0.27, 0.06, L, n=phap, kin=True)
    bang(q, 0.17, 0.075, S, n=phap, kin=True, vien=False)
    for i, (x, z) in enumerate(((-0.5, 2.68), (-0.14, 3.04), (0.22, 3.4))):
        with nhom((x, -0.6 - 0.02 * (i == 1), z), (0, -45, 0)):
            nap(0.4, 0.44, 0.22, L, "A56A3C/x", S)
            with nhom((0, -0.275, 0)):
                chi([(-0.17, 0.19), (-0.17, 0.08), (-0.1, 0.02)], V)
                chi([(0.17, 0.19), (0.17, 0.08), (0.1, 0.02)], V)
    with nhom((0.55, -0.5, 3.72), (-35, -45, 0)):
        hop((0.24, 0.05, 0.34), (0, -0.03, 0), DONG, 0.05)
        hop((0.13, 0.07, 0.2), (0, -0.03, 0), S, 0.03, vien=False)
        hop((0.03, 0.08, 0.26), (0, -0.04, 0), DONG, 0.01, vien=False)


@tui_ngan("tn1b", bac=1, ten="Túi chạy bộ", anh="Runner pouch")
def _():
    T, X, L = "1E9FA6/x", "146C78/x", "D7F03C/b"
    day_vai("2B3140/x", 0.36, 0.12, T, zd=2.95, kl="4A5264/b", yen=X, wd=0.19)
    dai_lung("2B3140/x", 2.62, 2.76)
    with NG.tai(0, 2.86, 0.03):
        tui_khoa(0.86, 0.58, 0.26, T, "123F47/b", L, 0.13)
        hop((0.5, 0.03, 0.17), (0, -0.265, -0.13), X, 0.05)
        dun([(-0.17, -0.03), (0.03, -0.03), (0.13, 0.07), (-0.07, 0.07)], 0.015, L, (0, -0.29, -0.15), DUNG, 0, vien=False)
    for q in (-1, 1):
        with NG.tai(q * 0.72, 2.82, 0.03):
            tui_khoa(0.36, 0.44, 0.2, X, "0E343C/b", L, 0.08)
    hai_ben(lambda: hop((0.13, 0.03, 0.05), (0.375, -0.625, 3.44), L, 0.01, rot=(-12, 0, 0), vien=False))


# ---- bậc 2: 4 ngăn ----
@tui_ngan("tn2a", bac=2, ten="Yếm thợ mộc", anh="Carpenter bib")
def _():
    C, D, L, V = "D8BE8C/x", "C2A36B/x", "7E4A28/x", "8E6A3A/x"
    day_vai(L, 0.44, 0.16, zd=3.2, kl=DONG, yen=L)
    dai_lung(L, 2.6, 2.74)
    NG.om([(-0.78, -0.52), (0.78, -0.52), (0.78, 0.1), (0.56, 0.46), (-0.56, 0.46), (-0.78, 0.1)], 0.07, C, 0, 2.86, 0.02, 0.03)
    NG.om([(-0.6, 0.0), (0.6, 0.0), (0.53, 0.07), (-0.53, 0.07)], 0.09, L, 0, 3.25, 0.02, 0.02)
    for u, w, h in ((-0.56, 0.36, 0.52), (-0.18, 0.36, 0.44), (0.2, 0.36, 0.44), (0.58, 0.36, 0.52)):
        with NG.tai(u, 2.66, 0.08):
            hop((w, 0.2, h), (0, -0.1, 0), D, 0.045, doan=3)
            hop((w * 1.03, 0.22, 0.09), (0, -0.1, h / 2 - 0.04), L, 0.02)
            for q in (-1, 1):
                tru(0.028, 0.03, (q * w * 0.4, -0.215, h / 2 - 0.04), DONG, "y", 0.008, n=10, vien=False)
            with nhom((0, -0.2, -0.06)):
                chi([(-w * 0.36, h * 0.3), (-w * 0.36, -h * 0.28), (w * 0.36, -h * 0.28), (w * 0.36, h * 0.3)], V)
    with NG.tai(-0.56, 3.08, 0.18):  # búa
        tru(0.045, 0.6, (0, 0, 0.02), "C98F4E/x", b=0.015, n=10)
        hop((0.34, 0.13, 0.13), (0, 0, 0.36), BAC, 0.03)
        hop((0.1, 0.17, 0.17), (-0.17, 0, 0.36), BAC, 0.03)
    with NG.tai(-0.2, 2.98, 0.18):  # thước gấp, bút chì
        hop((0.1, 0.05, 0.42), (-0.07, 0, 0), "F2C230/x", 0.01, rot=(0, -6, 0))
        tru(0.035, 0.36, (0.08, 0, 0.02), "D9503A/x", b=0.005, n=6)
        tru(0.035, 0.08, (0.08, 0, 0.24), "EBD2A4/x", b=0.002, n=6, r2=0.008)
    with NG.tai(0.2, 2.98, 0.18):  # đục
        tru(0.055, 0.24, (0, 0, 0.12), "B8442E/x", b=0.02, n=12)
        tru(0.03, 0.2, (0, 0, -0.06), BAC, n=8)
    with NG.tai(0.58, 3.06, 0.18):  # chổi quét
        hop((0.2, 0.07, 0.2), (0, 0, 0.18), "EAD9A8/x", 0.02)
        hop((0.21, 0.08, 0.08), (0, 0, 0.05), BAC, 0.015)
        hop((0.09, 0.06, 0.24), (0, 0, -0.08), "3E7CB1/x", 0.02)


@tui_ngan("tn2b", bac=2, ten="Đai yếm vải bạt", anh="Canvas webbing")
def _():
    X, D, S = "7C8A4E/x", "5D6A38/x", "46512B/x"
    day_vai(D, 0.46, 0.2, X, S, "giua", 2.72, cheo=True, kl=BAC, yen=S, wd=0.26)
    dai_lung(D, 2.44, 2.68, 0.06)
    with NG.tai(0, 2.56, 0.06):
        hop((0.34, 0.06, 0.3), (0, -0.03, 0), DONG, 0.05)
        hop((0.2, 0.08, 0.16), (0, -0.03, 0), D, 0.02, vien=False)
        hop((0.05, 0.09, 0.22), (0.02, -0.04, 0), DONG, 0.01, vien=False)
    for u, w, h in ((-0.46, 0.42, 0.52), (0.46, 0.42, 0.52)):
        with NG.tai(u, 2.5, 0.06):
            nap(w, h, 0.27, X, X, S, DONG)
    with NG.tai(-1.06, 2.5, 0.06):  # bi đông
        tru(0.27, 0.22, (0, -0.13, -0.02), "8A9099/k", "y", 0.07, n=26)
        tru(0.21, 0.25, (0, -0.13, -0.02), D, "y", 0.05, n=26)
        tru(0.07, 0.14, (0, -0.13, 0.3), DEN, b=0.02, n=12)
        hop((0.08, 0.27, 0.5), (0, -0.13, 0.0), S, 0.02, vien=False)
    with NG.tai(1.04, 2.5, 0.06):
        nap(0.38, 0.42, 0.24, D, D, S, DONG)


# ---- bậc 3: 5 ngăn ----
@tui_ngan("tn3a", bac=3, ten="Áo câu cá", anh="Fishing vest")
def _():
    K, N, D = "D9B65C/x", "2F5D73/x", "B08E3C/x"
    p = [(0.06, -0.62), (1.3, -0.62), (1.3, 0.1), (1.08, 0.32), (0.74, 0.74), (0.34, 0.74), (0.06, 0.16)]
    hai_ben(lambda: NG.om(p, 0.08, K, 0, 3.0, 0.02, 0.03))
    NG.om([(-1.32, -0.62), (1.32, -0.62), (1.32, 0.1), (1.0, 0.4), (0.8, 0.74), (-0.8, 0.74), (-1.0, 0.4), (-1.32, 0.1)], 0.07, D, NG.sau, 3.0, 0.02, 0.03)
    q = [(0.54, -0.5, 3.7), (0.54, -0.36, 3.84), (0.54, 0, 3.9), (0.54, 0.36, 3.84), (0.54, 0.5, 3.7)]
    hai_ben(lambda: bang(cong(q, 5), 0.38, 0.09, N, ngang=(1, 0, 0)))
    hai_ben(lambda: NG.om([(0.03, -0.62), (0.09, -0.62), (0.09, 0.16), (0.03, 0.16)], 0.1, N, 0, 3.0, 0.02, 0.012))
    with NG.tai(0.0, 2.74, 0.09):
        khoa_cai(0.24, 0.14, DEN)

    def f():
        with NG.tai(0.55, 2.66, 0.1):
            nap(0.66, 0.46, 0.2, K, N, D, BAC)
        with NG.tai(0.5, 3.2, 0.1):
            nap(0.4, 0.34, 0.15, K, N, D, BAC)

    hai_ben(f)
    with NG.tai(1.18, 2.72, 0.1):
        tui_khoa(0.36, 0.42, 0.18, N, DEN, BAC, 0.07)
    with NG.tai(-0.5, 3.52, 0.12):  # mồi câu: phao và cá giả
        cau(0.085, (0.1, -0.06, 0.02), "E2402F/b", n=16)
        cau(0.087, (0.1, -0.062, -0.01), "F4F1E8/b", s=(1, 1, 0.72), n=16, vien=False)
    with NG.tai(-0.66, 3.5, 0.12):
        cau(0.08, (0, -0.05, 0), "4FC1A6/b", s=(0.7, 0.6, 1.5), n=14)
        dun([(-0.06, 0), (0.06, 0), (0, 0.09)], 0.03, "F08A3C/b", (0, -0.05, -0.17), DUNG, 0.006)
    with NG.tai(0.62, 3.5, 0.12):  # cuộn dây cước
        tru(0.12, 0.06, (0, -0.05, 0), "E9EEF2/b", "y", 0.012, n=20)
        tru(0.085, 0.09, (0, -0.06, 0), "57B7E0/b", "y", 0.01, n=18, vien=False)
        tru(0.035, 0.11, (0, -0.065, 0), DEN, "y", 0.006, n=10, vien=False)


@tui_ngan("tn3b", bac=3, ten="Túi ngực tách đôi", anh="Split chest rig")
def _():
    G, D, C = "7C8894/x", "56616E/x", "D49A4C/x"
    day_vai(D, 0.46, 0.18, G, C, "mang", 2.95, kl=DEN, yen=D, wd=0.28)
    dai_lung(D, 2.52, 2.62, 0.03)
    dai_lung(D, 2.96, 3.06, 0.03)

    def f():
        NG.om([(-0.38, -0.36), (0.38, -0.36), (0.38, 0.3), (0.3, 0.38), (-0.3, 0.38), (-0.38, 0.3)], 0.08, D, 0.58, 2.78, 0.03, 0.025)
        for u in (0.39, 0.77):
            with NG.tai(u, 2.74, 0.11):
                nap(0.34, 0.66, 0.22, G, G, C, C, cuc=False)

    hai_ben(f)
    for z in (2.57, 3.01):
        NG.tam(0.5, 0.1, 0.03, C, 0, z, 0.03, 0.02, 0.008)
        with NG.tai(0, z, 0.06):
            khoa_cai(0.22, 0.15, DEN)
    with nhom((-0.47, -0.64, 3.44), (-9, 0, 0)):
        nap(0.3, 0.36, 0.17, G, G, C, DEN)
    with nhom((0.47, -0.66, 3.46), (-9, 0, 0)):
        xuyen(0.085, 0.022, (0, -0.04, -0.07), BAC, "y", n=16)


# ---- bậc 4: 6 ngăn ----
@tui_ngan("tn4a", bac=4, ten="Túi ngực cứu hộ", anh="Rescue chest rig")
def _():
    W, T, L, D = "EEF1EC/x", "2FA58E/x", "BFE86A/b", "1F6E62/x"
    day_vai(D, 0.46, 0.18, T, W, "vien", 3.0, kl="3A4550/b", yen=T, wd=0.28)
    dai_lung(D, 2.44, 2.6, 0.05)
    NG.om([(-0.96, -0.4), (0.96, -0.4), (0.96, 0.2), (0.7, 0.4), (-0.7, 0.4), (-0.96, 0.2)], 0.08, T, 0, 2.86, 0.02, 0.03)
    with NG.tai(0, 2.78, 0.1):
        tui_khoa(0.92, 0.72, 0.32, W, D, T, 0.12, 0.33)
        for z in (-0.02, -0.16):
            hop((0.86, 0.025, 0.055), (0, -0.33, z), T, 0.008, vien=False)
        hop((0.3, 0.03, 0.11), (0.22, -0.335, 0.1), L, 0.02, vien=False)
        quet(cong([(-0.12, -0.14, 0.34), (-0.1, -0.14, 0.44), (0.1, -0.14, 0.44), (0.12, -0.14, 0.34)], 4), 0.028, D, m=8)
    with NG.tai(-0.76, 2.72, 0.08):
        binh(0.15, 0.56, "8FD8F0/b", W, T)
    with NG.tai(0.76, 2.74, 0.08):  # ngăn kéo cắt băng
        hop((0.3, 0.16, 0.44), (0, -0.08, -0.06), D, 0.04)
        for q in (-1, 1):
            with nhom((q * 0.075, -0.1, 0.28), (0, q * 12, 0)):
                xuyen(0.075, 0.026, (0, 0, 0.06), "F08A3C/b", "y", n=18)
        hop((0.05, 0.03, 0.2), (0, -0.1, 0.13), BAC, 0.008)
    with NG.tai(1.16, 2.68, 0.06):
        nap(0.36, 0.5, 0.22, W, T, D, L)
    with nhom((-0.47, -0.65, 3.44), (-9, 0, 0)):
        nap(0.28, 0.34, 0.15, T, T, D, L)
    with nhom((0.47, -0.65, 3.42), (-9, 0, 0)):  # đèn hiệu tròn
        hop((0.26, 0.12, 0.3), (0, -0.06, 0), D, 0.05)
        tru(0.085, 0.07, (0, -0.14, 0.03), L, "y", 0.02, n=16)


@tui_ngan("tn4b", bac=4, ten="Túi ngực thợ mỏ", anh="Miner chest rig")
def _():
    K, G, O = "3A3E47/x", "565C68/x", "F07F2A/x"
    day_vai(K, 0.48, 0.2, G, O, "soc", 3.0, cheo=False, kl=DEN, yen=None, wd=0.32)
    NG.om([(-1.0, -0.62), (1.0, -0.62), (1.0, 0.2), (0.72, 0.5), (-0.72, 0.5), (-1.0, 0.2)], 0.1, K, 0, 2.88, 0.02, 0.035)
    dai_lung(K, 2.4, 2.62, 0.05)
    NG.tam(0.9, 0.24, 0.04, G, 0, 3.2, 0.12, 0.05, 0.012)
    with NG.tai(0, 3.2, 0.16):
        khoa_cai(0.24, 0.16, O)
        for q in (-0.32, 0.32):
            hop((0.13, 0.025, 0.05), (q, -0.01, 0), O, 0.006, vien=False)
    for z in (2.92, 2.6):  # hai ống đựng nằm ngang
        with nhom((0, -0.76, z)):
            tru(0.145, 1.0, (0, 0, 0), G, "x", 0.03, n=20)
            for q in (-1, 1):
                tru(0.155, 0.12, (q * 0.47, 0, 0), K, "x", 0.025, n=20)
                hop((0.09, 0.33, 0.33), (q * 0.22, 0, 0), O, 0.09, doan=3)
            hop((0.2, 0.03, 0.08), (0, -0.14, 0.02), "E9E3D2/x", 0.01, vien=False)
    for q in (-1, 1):
        with NG.tai(q * 0.82, 2.7, 0.1):
            nap(0.36, 0.6, 0.26, G, K, O, DEN, cuc=False)
        with NG.tai(q * 1.24, 2.7, 0.06):
            nap(0.34, 0.5, 0.22, G, K, O, DEN, cuc=False)
    with nhom((0.47, -0.66, 3.42), (-9, 0, 0)):
        xuyen(0.09, 0.024, (0, -0.04, -0.08), O, "y", n=16)


# ---- bậc 5: 7 ngăn ----
@tui_ngan("tn5a", bac=5, ten="Trạm liên lạc", anh="Signal station rig")
def _():
    N, B, S, C = "2C3F63/x", "4A6696/x", "8FA9CF/x", "6FE3E0/b"
    day_vai(N, 0.47, 0.2, B, S, "giua", 3.0, kl=DEN, yen=N, wd=0.3)
    dai_lung(N, 2.42, 2.6, 0.05)
    NG.om([(-1.0, -0.5), (1.0, -0.5), (1.0, 0.2), (0.74, 0.44), (-0.74, 0.44), (-1.0, 0.2)], 0.09, N, 0, 2.86, 0.02, 0.03)
    with NG.tai(0, 3.04, 0.12):  # bàn điều khiển có màn hình
        with nhom(rot=(8, 0, 0)):
            dun([(-0.5, -0.24), (-0.42, -0.32), (0.42, -0.32), (0.5, -0.24), (0.5, 0.24), (0.42, 0.32), (-0.42, 0.32), (-0.5, 0.24)], 0.14, B, (0, -0.07, 0), DUNG, 0.03)
            dun(bo_goc(0.7, 0.42, 0.04), 0.03, DEN, (-0.06, -0.145, 0.02), DUNG, 0.01)
            dun(bo_goc(0.62, 0.35, 0.03), 0.02, "1F6F86/b", (-0.06, -0.165, 0.02), DUNG, 0, vien=False)
            p = [(-0.27, -0.06), (-0.17, 0.02), (-0.08, -0.03), (0.02, 0.1), (0.12, 0.03), (0.25, 0.12)]
            quet([(x - 0.06, -0.18, z + 0.0) for x, z in p], 0.014, C, m=6, vien=False)
            for i in range(3):
                tru(0.035, 0.05, (0.385, -0.16, 0.14 - i * 0.13), ("F2C230/b", "E2503A/b", "7BD66B/b")[i], "y", 0.01, n=12, vien=False)
    for i, u in enumerate((-0.92, -0.62)):  # pin
        with NG.tai(u, 2.6, 0.1):
            hop((0.26, 0.2, 0.46), (0, -0.1, 0), S, 0.04, doan=3)
            hop((0.27, 0.21, 0.08), (0, -0.1, -0.06), N, 0.015, vien=False)
            tru(0.04, 0.08, (0, -0.1, 0.26), DEN, b=0.012, n=10)
    with NG.tai(-0.26, 2.52, 0.1):
        nap(0.36, 0.38, 0.22, B, B, N, S)
    with NG.tai(0.14, 2.52, 0.1):  # cuộn dây
        hop((0.36, 0.14, 0.38), (0, -0.07, 0), N, 0.04)
        for i in range(3):
            xuyen(0.13 - i * 0.012, 0.024, (0, -0.16 - i * 0.03, 0), "F2A13C/b", "y", n=22)
    with NG.tai(0.56, 2.56, 0.1):  # hộp nguồn có giắc
        hop((0.42, 0.24, 0.42), (0, -0.12, 0), B, 0.045, doan=3)
        for z in (0.09, -0.07):
            tru(0.05, 0.06, (-0.1, -0.26, z), DEN, "y", 0.012, n=12, vien=False)
        hop((0.12, 0.03, 0.22), (0.1, -0.245, 0), S, 0.015, vien=False)
    quet(cong([(-0.62, -0.72, 2.9), (-0.56, -0.86, 3.0), (-0.42, -0.86, 2.86), (0.3, -0.98, 2.72), (0.46, -0.9, 2.64)], 6), 0.024, DEN, m=6, vien=False)
    with NG.tai(1.0, 2.76, 0.1):  # máy bộ đàm, ăng ten
        hop((0.3, 0.2, 0.6), (0, -0.1, 0), N, 0.04)
        hop((0.2, 0.04, 0.16), (0, -0.205, 0.14), C, 0.01, vien=False)
        for i in range(3):
            hop((0.18, 0.03, 0.025), (0, -0.205, -0.04 - i * 0.06), S, 0, vien=False)
        tru(0.045, 0.12, (0.06, -0.1, 0.35), DEN, n=10)
        tru(0.026, 0.74, (0.06, -0.1, 0.76), DEN, n=8)
        cau(0.045, (0.06, -0.1, 1.14), "E2503A/b", n=10)
    with nhom((-0.48, -0.66, 3.44), (-9, 0, 0)):
        nap(0.28, 0.32, 0.15, B, B, N, S)


@tui_ngan("tn5b", bac=5, ten="Túi ngực viễn chinh", anh="Expedition chest rig")
def _():
    R, D, L, V = "8E2F3A/x", "642029/x", "B9793F/x", "F0DDB0/x"
    day_vai("6B3E22/x", 0.47, 0.2, R, DONG, "dinh", 3.0, kl=DONG, yen=L, wd=0.3)
    dai_lung("6B3E22/x", 2.38, 2.56, 0.06)
    NG.om([(-1.02, -0.52), (1.02, -0.52), (1.02, 0.2), (0.76, 0.46), (-0.76, 0.46), (-1.02, 0.2)], 0.1, D, 0, 2.86, 0.02, 0.035)
    with nhom((0, -0.76, 3.2)):  # ống bản đồ
        tru(0.12, 1.16, (0, 0, 0), L, "x", 0.03, n=20)
        for q in (-1, 1):
            tru(0.135, 0.1, (q * 0.56, 0, 0), DONG, "x", 0.025, n=20)
            tru(0.13, 0.07, (q * 0.3, 0, 0), D, "x", 0.012, n=20)
    with NG.tai(-0.28, 2.66, 0.12):
        nap(0.4, 0.56, 0.26, R, L, "6B3E22/x", DONG)
    with NG.tai(0.2, 2.66, 0.12):  # la bàn trên ngăn giữa
        hop((0.46, 0.22, 0.56), (0, -0.11, 0), R, 0.05, doan=3)
        tru(0.2, 0.07, (0, -0.25, 0.03), DONG, "y", 0.025, n=28)
        tru(0.155, 0.08, (0, -0.255, 0.03), V, "y", 0.008, n=26, vien=False)
        with nhom((0, -0.305, 0.03), (0, 28, 0)):
            dun([(-0.032, 0), (0.032, 0), (0, 0.13)], 0.014, "D23B2E/b", (0, 0, 0), DUNG, 0, vien=False)
            dun([(-0.032, 0), (0, -0.13), (0.032, 0)], 0.014, "2C3F63/b", (0, 0, 0), DUNG, 0, vien=False)
        tru(0.05, 0.06, (0, -0.25, 0.25), DONG, b=0.015, n=12)
    for u, w, h in ((-0.76, 0.4, 0.62), (0.68, 0.4, 0.62)):
        with NG.tai(u, 2.66, 0.12):
            nap(w, h, 0.28, L, R, "6B3E22/x", DONG)
    with NG.tai(1.12, 2.66, 0.08):  # ống nhòm một mắt trong bao
        tru(0.13, 0.42, (0, -0.14, -0.06), D, b=0.03, n=18)
        tru(0.115, 0.2, (0, -0.14, 0.22), DONG, b=0.015, n=18)
        tru(0.135, 0.08, (0, -0.14, 0.34), DONG, b=0.02, n=18)
        tru(0.1, 0.02, (0, -0.14, 0.385), "9ED7EE/b", b=0.004, n=16, vien=False)
    with nhom((-0.48, -0.66, 3.44), (-9, 0, 0)):
        nap(0.28, 0.32, 0.15, L, R, "6B3E22/x", DONG)
    with nhom((0.48, -0.665, 3.46), (-9, 0, 0)):  # huy hiệu
        dun(bo_goc(0.2, 0.2, 0.05), 0.03, DONG, (0, -0.02, 0), DUNG, 0.01)
        dun(sao(0.08), 0.02, D, (0, -0.045, 0), DUNG, 0, vien=False)
