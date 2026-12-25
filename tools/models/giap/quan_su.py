"""Dòng quân sự tác chiến: lính đặc nhiệm hiện đại, 7 cấp.
Nét chung cả dòng: áo mang tấm có dây đai, túi băng đạn, bộ đàm, miếng dán trơn; mũ có ray, tai nghe và cần mic.
Mỗi cấp một môi trường và một màu: xanh ô liu, rằn ri rừng, cát sa mạc, xanh thép, rằn ri biển tối, xám đô thị, rằn ri tinh nhuệ."""
import math
import random

import khoi7 as K7
from than import *

DEN = "22252B/b"
BO = {}


def bo(ma, **k):
    def ghi(f):
        BO[ma] = {"f": f, **k}
        return f

    return ghi


def het_giap():
    """Từ đây trở đi là mũ: đánh dấu chỗ tách hai món."""
    K7.PHAN["Than"]["mu"] = len(K7.VO)


def ran(h, maus, n, seed, u, z, w, ht, o, co=(0.09, 0.17)):
    """Mảng rằn ri dán trên thân, trong ô w x ht quanh (u, z)."""
    g = random.Random(seed)
    for i in range(n):
        a = [(g.uniform(*co) * math.cos(q * 1.05) * 1.25, g.uniform(co[0] * 0.7, co[1] * 0.7) * math.sin(q * 1.05)) for q in range(6)]
        t = g.uniform(0, 3.14)
        c, s = math.cos(t), math.sin(t)
        h.om([(x * c - y * s, x * s + y * c) for x, y in a], 0.012, maus[i % len(maus)], u + g.uniform(-w / 2, w / 2), z + g.uniform(-ht / 2, ht / 2), o, 0, vien=False)


def ran_mu(M, maus, n, seed, o=0.082, lat0=14, lat1=70, truoc=0):
    """Mảng rằn ri trên mũ. truoc: vĩ độ thấp nhất ở nửa trước, để mảng không thòi xuống kính."""
    g = random.Random(seed)
    for i in range(n):
        a = [(g.uniform(0.1, 0.19) * math.cos(q * 1.05) * 1.3, g.uniform(0.07, 0.13) * math.sin(q * 1.05)) for q in range(6)]
        lon, lat = i * 137.5 % 360, lat0 + (i * 29) % (lat1 - lat0)
        if min(lon, 360 - lon) < 60:
            lat = max(lat, truoc)
        M.om(a, 0.012, maus[i % len(maus)], lon, lat, o, 0, xoay=g.uniform(0, 90), vien=False)


def tui_dan(mau, keo=None, bang=DEN, w=0.27, h=0.46, d=0.16):
    """Túi băng đạn hở miệng, thấy đầu băng đạn, có dây giữ."""
    hop((w, d, h), (0, -d / 2, 0), mau, 0.035)
    hop((w * 0.68, d * 0.6, 0.16), (0, -d / 2, h / 2 + 0.05), bang, 0.02)
    hop((w * 1.04, 0.03, 0.07), (0, -d - 0.005, h * 0.16), keo or mau, 0.008, vien=False)


def bo_dam(cao=0.7, mau=DEN):
    hop((0.22, 0.15, 0.4), (0, -0.075, 0), mau, 0.03)
    hop((0.16, 0.05, 0.12), (0, -0.16, 0.06), "4A4F58/b", 0.01, vien=False)
    tru(0.035, 0.1, (0.05, -0.075, 0.25), mau, n=8)
    tru(0.016, cao, (0.05, -0.075, 0.3 + cao / 2), mau, n=8)


def mieng(w, h, mau, v=None):
    """Miếng dán trơn; v = màu chữ V cấp bậc."""
    hop((w, 0.02, h), (0, -0.01, 0), mau, 0.006)
    if v:
        dun([(-w * 0.3, -h * 0.2), (0, h * 0.22), (w * 0.3, -h * 0.2), (w * 0.17, -h * 0.2), (0, 0.0), (-w * 0.17, -h * 0.2)], 0.012, v, (0, -0.022, 0), DUNG, 0, vien=False)


def day_dai(h, u, z, w, n, mau, o, buoc=0.11):
    for i in range(n):
        h.tam(w, 0.05, 0.02, mau, u, z + i * buoc, o, 0.01, 0.004, vien=False)


def khan_co(maus, z=3.97, r=0.48):
    for i in range(3):
        with nhom((0, -0.03, z + i * 0.075), (6 - i * 5, i * 4 - 4, 0)):
            xuyen(r - i * 0.03, 0.09, (0, 0, 0), maus[i], n=28)


def mat_na(mau, dinh=-6):
    """Khăn trùm che nửa mặt dưới và cổ."""
    Cau((0, 0, 4.62), (0.6, 0.6, 0.6), 0.55, 0.95).vo(-88, 0.0, 0.04, mau, dinh=dinh, m=8)
    tru(0.37, 0.3, (0, 0, 4.02), mau, n=24)


def ray_mu(M, mau=DEN, den=None):
    def f():
        M.om([(-0.4, -0.05), (0.3, -0.09), (0.42, 0.0), (0.3, 0.09), (-0.4, 0.07)], 0.07, mau, 92, 24, 0.08)
        if den:
            with M.tai(72, 36, 0.13):
                tru(0.06, 0.2, (0, -0.06, 0), mau, "x", 0.015, n=12)
                cau(0.05, (-0.11, -0.06, 0), den, n=8, vien=False)

    hai_ben(f)


THEP = "8B93A0/k"


def dao(vo, can, dai=0.4, nguoc=False):
    """Dao trong bao, dựng dọc; nguoc = cán quay xuống."""
    with nhom(rot=(0, 180, 0) if nguoc else (0, 0, 0)):
        hop((0.11, 0.06, dai), (0, -0.03, 0), vo, 0.02)
        hop((0.085, 0.07, 0.2), (0, -0.035, dai / 2 + 0.11), can, 0.025)
        hop((0.16, 0.05, 0.03), (0, -0.03, dai / 2 + 0.005), THEP, 0.005, vien=False)
        hop((0.13, 0.02, 0.05), (0, -0.065, dai * 0.15), can, 0.005, vien=False)


def garo(tab="E0782F/x", mau="2A2D33/x"):
    """Garô cuộn ngang có tai kéo màu."""
    tru(0.065, 0.3, (0, -0.065, 0), mau, "x", 0.02, n=10)
    hop((0.06, 0.03, 0.11), (0.09, -0.13, 0), tab, 0.008, vien=False)


def que_sang(mau, n=2):
    """Que đánh dấu cài dọc."""
    for i in range(n):
        x = (i - (n - 1) / 2) * 0.1
        tru(0.035, 0.28, (x, -0.04, 0), mau, b=0.012, n=8)
        tru(0.04, 0.06, (x, -0.04, 0.15), "2A2D33/b", b=0.008, n=8, vien=False)


def moc(mau=THEP):
    """Móc khóa treo ở đai."""
    xuyen(0.07, 0.018, (0, -0.02, -0.06), mau, "y", n=14)


def tay_keo(h, mau, z=3.6, o=0.1):
    """Quai kéo sau gáy."""
    with h.tai(h.sau, z, o):
        hop((0.5, 0.05, 0.09), (0, -0.03, 0), mau, 0.02)
        for q in (-0.2, 0.2):
            hop((0.09, 0.06, 0.13), (q, -0.03, 0), "2A2D33/x", 0.01, vien=False)


def khoa_vai(o, z=3.8, x=0.54, mau="2A2E38/b"):
    """Khóa cài trên hai dây vai."""
    def f():
        with THAN.tai(x, z, o):
            khoa(0.24, 0.13, mau)

    hai_ben(f)


def vien_tam(h, pts, d, mau, u, z, o, k=1.07):
    """Viền bọc quanh tấm: một tấm màu khác, rộng hơn, nằm dưới."""
    h.om([(a * k, b * k) for a, b in pts], max(0.03, d - 0.035), mau, u, z, o, 0.04)


def dai_hong(h, mau, z=2.9, w=0.56):
    """Đai hông có khóa, hai bên sườn."""
    def f():
        h.tam(w, 0.13, 0.04, mau, h.ben, z, 0.05, 0.03)
        with h.tai(h.ben, z, 0.09):
            khoa(0.16, 0.1)

    hai_ben(f)


def ong_nuoc(x=0.5, o=0.2, mau="3A4048/x"):
    """Ống nước vắt qua vai, đầu ngậm trước ngực."""
    quet(cong([(x, 0.62, 3.5), (x + 0.06, 0.4, 4.1 + o * 0.3), (x + 0.04, -0.3, 4.12 + o * 0.3), (x - 0.02, -0.58 - o, 3.84), (x - 0.06, -0.6 - o, 3.56)], 5), 0.028, mau, m=6)
    cau(0.045, (x - 0.06, -0.6 - o, 3.53), "5E8FA8/x", n=8)


def day_thun(M, mau, o=0.09, a=32, b=56):
    """Dây thun chằng zíc zắc trên mũ."""
    hai_ben(lambda: M.doc([(22, a), (46, b), (72, a), (100, b), (128, a), (152, b)], 0.028, mau, 0.022, o, vien=False))


def mat_meo(M, mau="E6EC9A/b", o=0.09, lat=24):
    """Hai miếng phản quang sau mũ."""
    for q in (-9, 9):
        M.om(bo_goc(0.11, 0.07, 0.015), 0.012, mau, 180 + q, lat, o, 0, vien=False)


def oc_mu(M, mau=THEP, o=0.09, ds=((38, 30), (130, 22))):
    """Ốc bắt quai mũ."""
    def f():
        for lon, lat in ds:
            with M.tai(lon, lat, o):
                tru(0.035, 0.03, (0, -0.012, 0), mau, "y", 0.008, n=8, vien=False)

    hai_ben(f)


# Q1: Tân binh. Áo giáp mềm xanh ô liu, mũ trơn
@bo("q1", ten="Tân binh")
def _():
    X, T, P = "6E7C48/x", "525E36/x", "B9B48C/x"
    THAN.khoi([(2.36, 0.0), (2.38, 0.05), (3.68, 0.05), (3.74, 0)], X)
    quai_vai(X, 0.4, 0.5, 0.06)
    THAN.dai([(0, 2.4), (0, 3.66)], 0.1, T, 0.02, 0.05, 0.006)
    for u in (-0.44, 0.44):
        day_dai(THAN, u, 3.14, 0.6, 3, T, 0.05)
        with THAN.tai(u, 2.72, 0.05):
            tui(0.5, 0.46, 0.13, T, X, nut=P)
    with THAN.tai(0.44, 3.56, 0.05):
        mieng(0.36, 0.13, P)
    day_dai(THAN, THAN.sau, 2.6, 1.3, 5, T, 0.05, 0.2)
    with THAN.tai(THAN.sau, 3.6, 0.05):
        hop((0.44, 0.06, 0.1), (0, -0.04, 0), T, 0.02)
    THAN.vong(2.08, 2.26, 0, 0.07, T)
    with THAN.tai(0, 2.17, 0.07):
        khoa(0.28, 0.16)
    with THAN.tai(0.72, 2.14, 0.07):
        tui(0.3, 0.36, 0.16, T)
    khoa_vai(0.16, 3.76)
    with THAN.tai(-0.44, 3.56, 0.05):
        tui(0.4, 0.22, 0.08, T, X, nut=P)
    with THAN.tai(-0.76, 2.2, 0.07):
        dao(T, DEN, 0.34)
    with THAN.tai(0.32, 2.17, 0.07):
        moc()
    with THAN.tai(THAN.sau - 0.56, 2.26, 0.07):  # bi đông
        tru(0.17, 0.36, (0, -0.15, 0.0), T, b=0.06, n=14)
        tru(0.07, 0.08, (0, -0.15, 0.22), P, b=0.015, n=10)
    with THAN.tai(THAN.sau + 0.5, 2.2, 0.07):
        tui(0.4, 0.34, 0.16, T, X, nut=P)
    dai_hong(THAN, T, 2.9)
    dai_hong(THAN, T, 3.24)
    het_giap()
    M = Cau((0, 0.02, 4.74), (0.75, 0.81, 0.7), 0.9, 1)
    M.vo([(0, 6), (70, 2), (100, -14), (180, -18)], 0, 0.09, "667442/x", m=16)
    M.doc([(a, 15) for a in range(-180, 181, 12)], 0.09, T, 0.03, 0.09)
    for a in (168, 192):
        M.om(bo_goc(0.12, 0.06, 0.02), 0.02, "F2E9A0/b", a, 15, 0.125, 0, vien=False)
    oc_mu(M)
    M.om(bo_goc(0.2, 0.13, 0.02), 0.02, P, 0, 44, 0.09, 0.006)
    hai_ben(lambda: M.om(bo_goc(0.2, 0.14, 0.03), 0.02, T, 64, 46, 0.09, 0.006))
    tai_nghe("vuong", "525E36", nhan=X, z=4.5, x=0.67)
    quai_cam(DEN)


# Q2: Trinh sát rừng. Đai mang đạn rằn ri, mũ nhẹ cài vải ngụy trang
@bo("q2", ten="Trinh sát rừng")
def _():
    B, C1, C2, C3, T = "5B6B3B/x", "3C4829/x", "7A5C38/x", "2A2E22/x", "4A4030/x"
    CM = [C1, C2, C3]
    quai_vai(T, 0.26, 0.5, 0.06, zt=2.86, zs=2.7)
    THAN.vong(2.72, 2.92, 0.0, 0.05, T)
    THAN.tam(1.0, 0.16, 0.04, T, THAN.sau, 3.46, 0.03, 0.04, 0.01)
    THAN.om([(-0.86, -0.36), (0.86, -0.36), (0.86, 0.26), (0.62, 0.36), (-0.62, 0.36), (-0.86, 0.26)], 0.1, B, 0, 2.92, 0.02, 0.04)
    ran(THAN, CM, 8, 2, 0, 3.12, 1.2, 0.14, 0.112, (0.06, 0.12))
    for u in (-0.6, -0.2, 0.2, 0.6):
        with THAN.tai(u, 2.82, 0.12):
            tui_dan("4E5C34/x", T)
    THAN.vong(2.08, 2.28, 0, 0.08, T)
    with THAN.tai(0, 2.18, 0.08):
        khoa(0.3, 0.18)
    for u, m in ((0.7, B), (-0.7, C1)):
        with THAN.tai(u, 2.14, 0.08):
            tui(0.32, 0.38, 0.17, m, C2)
    khan_co((B, C2, C1))
    with THAN.tai(THAN.sau, 3.0, 0.03):  # ba lô nước nhỏ
        hop((0.76, 0.22, 0.9), (0, -0.11, 0.06), B, 0.08)
        hop((0.5, 0.09, 0.34), (0, -0.25, -0.16), C1, 0.03)
        hop((0.3, 0.06, 0.2), (0.14, -0.24, 0.26), C2, 0.02)
        hop((0.2, 0.05, 0.14), (-0.2, -0.24, 0.3), C3, 0.02, vien=False)
    with THAN.tai(-0.6, 3.5, 0.08):
        bo_dam(0.6)
    THAN.tam(0.9, 0.08, 0.03, T, 0, 3.5, 0.13, 0.02)  # dây ngang ngực
    with THAN.tai(0, 3.5, 0.17):
        khoa(0.2, 0.13)
    with THAN.tai(0.5, 3.24, 0.17):
        dao(C1, DEN, 0.32, nguoc=True)
    with THAN.tai(-0.48, 3.12, 0.17):
        que_sang("C9B37C/x")
    with THAN.tai(-0.34, 2.17, 0.08):
        garo()
    with THAN.tai(0.34, 2.16, 0.08):
        moc()
    with THAN.tai(THAN.sau, 2.44, 0.05):  # áo mưa cuộn dưới ba lô
        tru(0.13, 0.84, (0, -0.15, 0), C2, "x", 0.05, n=12)
        for q in (-0.24, 0.24):
            tru(0.14, 0.06, (q, -0.15, 0), T, "x", 0.01, n=12, vien=False)
    het_giap()
    M = Cau((0, 0.02, 4.73), (0.73, 0.79, 0.68), 0.85, 0.95)
    M.vo([(0, 8), (50, 6), (72, 16), (112, 16), (136, -12), (180, -18)], 0, 0.08, B, m=16)
    ran_mu(M, CM, 18, 5, 0.072)
    g = random.Random(8)
    for k in range(11):  # dải vải ngụy trang buộc trên mũ
        M.om([(-0.05, -0.16), (0.05, -0.12), (0.03, 0.16), (-0.06, 0.1)], 0.035, (C2, "7F8F4A/x", B)[k % 3], k * 33 + 10, 26 + (k * 17) % 40, 0.085, 0.008, xoay=g.uniform(0, 180))
    M.doc([(a, 20 if abs(a) < 60 else 26) for a in range(-180, 181, 12)], 0.05, DEN, 0.02, 0.08, vien=False)
    ray_mu(M)
    day_thun(M, DEN, 0.085, 36, 56)
    mat_meo(M, o=0.085)
    oc_mu(M, o=0.085)
    tai_nghe("vuong", "3C4829", nhan=T, z=4.52, x=0.66)
    quai_cam(DEN)


def co_giap(mau, z0=3.9, cao=0.3, day=0.1):
    """Cổ giáp dựng đứng quanh cổ."""
    CO = Hinh(0.7, 0.6, 3)
    CO.khoi([(z0, 0.0), (z0 + 0.02, day), (z0 + cao - 0.02, day + 0.03), (z0 + cao + 0.02, day - 0.03), (z0 + cao - 0.02, 0.02)], mau)


def ham_mu(mau, vach=None, z=4.6):
    """Giáp hàm: thanh che cằm nối hai má, hở phần mắt."""
    J = Cau((0, 0, z), (0.66, 0.68, 0.6), 0.6, 0.85)
    p = [(-0.76, 0.24), (-0.72, -0.06), (-0.4, -0.22), (0.4, -0.22), (0.72, -0.06), (0.76, 0.24), (0.58, 0.24), (0.52, 0.04), (0.26, -0.04), (-0.26, -0.04), (-0.52, 0.04), (-0.58, 0.24)]
    J.om(p, 0.08, mau, 0, -22, 0.0, 0.03)
    if vach:
        for q in (-12, 0, 12):
            J.om(bo_goc(0.06, 0.11, 0.02), 0.012, vach, q, -34, 0.082, 0, vien=False)


def yem(mau, cm=None, vien_mau=None, o=0.13, seed=31):
    """Tấm che bụng dưới treo trước đai lưng, chỉ bản nặng."""
    THAN.om([(-0.36, -0.2), (0.36, -0.2), (0.42, 0.18), (-0.42, 0.18)], 0.1, mau, 0, 2.3, o, 0.04)
    if cm:
        ran(THAN, cm, 5, seed, 0, 2.3, 0.5, 0.2, o + 0.092, (0.06, 0.1))
    if vien_mau:
        THAN.tam(0.7, 0.05, 0.02, vien_mau, 0, 2.44, o + 0.095, 0.01, 0.004, vien=False)


def giap_vai(mau, cm=None, mieng_mau=None, v=None, z=3.68, r=(0.58, 0.6, 0.46), lop2=None):
    """Vòm giáp vai, có thể dán rằn ri, miếng dán và lớp tấm thứ hai."""
    def vai():
        c = Cau((1.5, 0, z), r, 0.6, 0.65)
        c.vo([(0, 6), (90, -12), (180, 6)], 0.0, 0.12, mau)
        if cm:
            for i, (a, b) in enumerate(((40, 30), (90, 50), (140, 26), (70, 8), (120, 4))):
                c.om([(0.14 * math.cos(q * 1.05) * 1.25, 0.1 * math.sin(q * 1.05)) for q in range(6)], 0.012, cm[i % len(cm)], a, b, 0.112, 0, xoay=i * 40, vien=False)
        if lop2:
            c.om([(-0.34, -0.1), (0.34, -0.1), (0.28, 0.2), (-0.28, 0.2)], 0.05, lop2, 90, 44, 0.12, 0.02)
        if mieng_mau:
            c.om(bo_goc(0.3, 0.2, 0.03), 0.03, mieng_mau, 90, 18, 0.12, 0.008)
            if v:
                c.om([(-0.1, -0.06), (0, 0.07), (0.1, -0.06), (0.055, -0.06), (0, 0.0), (-0.055, -0.06)], 0.015, v, 90, 18, 0.155, 0, vien=False)

    hai_ben(vai)


# Q3: Bộ binh sa mạc. Màu cát, áo mang tấm, khăn quấn cổ
def q3(k):
    H = k == "nang"
    X, C, S, D, T = "B08D57/x", "C7A56B/x", "5E6B3F/x", "2B2E36/b", "8C6E42/x"
    CM = ["6F7844/x", "7D5B36/x", "C9B37C/x"]
    THAN.khoi([(2.3, 0.0), (2.32, 0.05), (3.6, 0.05), (3.64, 0)], X)
    quai_vai(X, 0.34, 0.52, 0.09)
    d = 0.16 if H else 0.09
    ng = [(-0.64, -0.7), (0.64, -0.7), (0.68, 0.1), (0.46, 0.44), (-0.46, 0.44), (-0.68, 0.1)] if H else [(-0.54, -0.6), (0.54, -0.6), (0.58, 0.08), (0.4, 0.4), (-0.4, 0.4), (-0.58, 0.08)]
    if H:
        quai_vai(T, 0.36, 0.52, 0.06, o=0.16, zt=3.86, zs=3.86)
    for u in (0, THAN.sau):
        THAN.om(ng, d, C, u, 3.2, 0.05, 0.05)
        for i in range(3 if H else 2):
            THAN.tam(1.1 if H else 0.9, 0.055, 0.02, T, u, 3.42 - i * 0.12, 0.045 + d, 0.01, 0.004, vien=False)
    for u in ((-0.4, 0, 0.4) if H else (-0.22, 0.22)):
        with THAN.tai(u, 2.74, 0.04 + d):
            hop((0.36, 0.17, 0.5), (0, -0.08, 0), C, 0.04)
            hop((0.27, 0.1, 0.16), (0, -0.08, 0.28), D, 0.02)
            hop((0.1, 0.03, 0.4), (0, -0.18, 0.06), T, 0.01, vien=False)
    with THAN.tai(-0.42 if H else -0.34, 3.52, 0.05 + d):
        dun(bo_goc(0.3, 0.18, 0.02), 0.02, S, (0, -0.02, 0), DUNG, 0.005)
        dun([(-0.09, -0.05), (0, 0.05), (0.09, -0.05), (0.05, -0.05), (0, 0.0), (-0.05, -0.05)], 0.03, "F0D58A", (0, -0.025, 0), DUNG, 0, vien=False)
    with THAN.tai(0.62, 3.5, 0.1):
        hop((0.2, 0.16, 0.42), (0, -0.08, 0), S, 0.03)
        hop((0.16, 0.12, 0.2), (0, -0.08, 0.26), D, 0.02)
        tru(0.018, 0.62, (0.05, -0.08, 0.62), D, n=8)
    THAN.vong(2.05, 2.24, 0, 0.09, T)
    with THAN.tai(0, 2.14, 0.09):
        khoa(0.3, 0.18)
    for u in (0.62, -0.62):
        with THAN.tai(u, 2.1, 0.09):
            tui(0.34, 0.36, 0.18, S)
    khan_co(("A9B07A/x", "98A06A/x", "B6BC88/x"), 3.98, 0.46)
    if H:
        hai_ben(lambda: THAN.tam(0.62, 0.3, 0.06, T, THAN.ben, 2.75, 0.05, 0.04))
        with THAN.tai(THAN.sau, 2.95, 0.04 + d):  # túi nước sau lưng
            hop((0.66, 0.2, 0.86), (0, -0.09, 0), S, 0.07)
            for q in (-0.2, 0.2):
                hop((0.06, 0.03, 0.8), (q, -0.2, 0), T, 0.01, vien=False)
            hop((0.4, 0.05, 0.24), (0, -0.2, -0.16), C, 0.03)
        co_giap(X, 3.88, 0.26, 0.09)
        giap_vai(C, CM, S, "F0D58A", z=3.66, r=(0.58, 0.6, 0.46))
        yem(C, CM, T, 0.12)
    else:
        with THAN.tai(THAN.sau, 2.7, 0.04 + d):
            bang_dan(3, 0.8, 0.05, 0.11, T)
    P = 0.05 + d
    for u in (0, THAN.sau):
        vien_tam(THAN, ng, d, T, u, 3.2, 0.05)
    khoa_vai(0.22, 3.82)
    with THAN.tai(0.14, 3.55, P):
        garo()
    with THAN.tai(-0.5 if H else -0.44, 3.1, P):
        que_sang("C7D46A/x")
    tay_keo(THAN, T, 3.54, P)
    if H:
        ong_nuoc(0.5, 0.24)
    else:
        with THAN.tai(-0.3, 2.12, 0.09):
            dao(S, D, 0.3)
        with THAN.tai(0.3, 2.13, 0.09):
            moc()
        dai_hong(THAN, T, 2.9)
        with THAN.tai(THAN.sau, 3.14, P):
            tui(0.5, 0.36, 0.13, S, C)
    het_giap()
    M = Cau((0, 0.02, 4.72), (0.74, 0.79, 0.68), 0.82, 1)
    M.vo([(0, 8), (52, 6), (78, -14), (115, -20), (180, -24)] if H else [(0, 10), (50, 8), (72, 20), (112, 20), (136, -8), (180, -16)], 0, 0.09, "A98F5C/x")
    ran_mu(M, CM, 20 if H else 14, 4, 0.085, 14, 70)
    M.doc([(a, 14 if H else 22) for a in range(-120, 121, 12)], 0.1 if H else 0.06, D, 0.05 if H else 0.02, 0.08)
    if H:
        for a in (-1, 1):  # kính gạt lên mũ
            M.om(bo_goc(0.34, 0.24, 0.1), 0.13, D, a * 17, 26, 0.08, 0.04)
            M.om(bo_goc(0.26, 0.16, 0.07), 0.03, "7FB6C9/b", a * 17, 26, 0.2, 0.01)
        M.om(bo_goc(0.42, 0.26, 0.04), 0.035, C, 0, 62, 0.09, 0.01)
        ham_mu("A98F5C/x", D)
    else:
        ray_mu(M)
    mat_meo(M)
    oc_mu(M, "2B2E36/b")
    hai_ben(lambda: M.om(bo_goc(0.2, 0.14, 0.03), 0.02, S, 122, 46, 0.09, 0.006))
    if not H:
        day_thun(M, D, 0.09, 36, 58)
    tai_nghe("vuong", "7E8A55", nhan="B08D57", z=4.52, x=0.66)
    quai_cam(T)


# Q4: Lính thủy đánh bộ. Xanh thép, tấm ngực hai lớp, kính vàng cam
def q4(k):
    H = k == "nang"
    X, G, S, V, D = "2E3547/x", "46536E", "5C6B89", "E8B23A", "23262F/b"
    if H:
        THAN.khoi([(2.32, 0.0), (2.34, 0.07), (3.7, 0.07), (3.9, 0.03), (3.94, -0.02)], X)
    else:
        THAN.khoi([(2.34, 0.0), (2.36, 0.05), (3.64, 0.05), (3.7, 0)], X)
    quai_vai(X, 0.36, 0.55, 0.1 if H else 0.07)
    nguc = [(-0.62, -0.42), (-0.5, -0.56), (0.5, -0.56), (0.62, -0.42), (0.7, 0.12), (0.44, 0.5), (0.3, 0.42), (-0.3, 0.42), (-0.44, 0.5), (-0.7, 0.12)]
    if not H:
        nguc = [(a * 0.86, b * 0.9) for a, b in nguc]
    d = 0.13 if H else 0.08
    if H:
        quai_vai(S, 0.2, 0.55, 0.05, o=0.17, zt=3.62, zs=3.62)
    for u in (0, THAN.sau):
        THAN.om(nguc, d, G, u, 3.3, 0.06, 0.05)
        if H:
            THAN.om([(a * 0.72, b * 0.62) for a, b in nguc], 0.05, S, u, 3.32, 0.18, 0.02)
            THAN.om([(-0.5, -0.17), (0.5, -0.17), (0.58, 0.13), (-0.58, 0.13)], 0.11, G, u, 2.52, 0.07, 0.04)
    for q in (-0.3, -0.18):
        THAN.om([(-0.05, -0.2), (0.05, -0.2), (0.05, 0.2), (-0.05, 0.2)], 0.03, V, q, 3.4, 0.22 if H else 0.13, 0.01, vien=False)
    THAN.vong(2.08, 2.3, 0, 0.09, X)
    with THAN.tai(0, 2.19, 0.09):
        khoa(0.34, 0.2, "5C6B89/k")
    for u in ((0.52, 0.86, -0.52, -0.86) if H else (0.62, -0.62)):
        with THAN.tai(u, 2.2, 0.08):
            tui(0.27, 0.36, 0.17, "39435A", "46536E")
    with THAN.tai(0.62, 3.62, 0.2 if H else 0.1):
        hop((0.2, 0.14, 0.36), (0, -0.07, -0.02), D, 0.03)
        tru(0.02, 0.5, (0.06, -0.07, 0.38), D, n=8)
    if H:
        hai_ben(lambda: THAN.om([(-0.36, -0.44), (0.36, -0.44), (0.3, 0.3), (-0.2, 0.38)], 0.12, G, THAN.ben, 2.85, 0.06, 0.05))
        co_giap(X, 3.9, 0.3, 0.1)

        def vai():
            c = Cau((1.5, 0, 3.6), (0.55, 0.56, 0.5), 0.6, 0.6)
            c.vo([(0, 8), (90, -12), (180, 8)], 0.02, 0.12, G)
            c.om([(-0.3, -0.16), (0.3, -0.16), (0.24, 0.16), (-0.24, 0.16)], 0.05, S, 86, 8, 0.12)
            c.om(bo_goc(0.24, 0.1, 0.02), 0.02, V, 86, 40, 0.12, 0.006, vien=False)

        hai_ben(vai)
    else:
        for i in range(2):
            with THAN.tai((i - 0.5) * 0.44, 2.72, 0.06 + d):
                tui_dan("39435A/x", "5C6B89/x", w=0.3, h=0.4)
        with THAN.tai(THAN.sau, 2.62, 0.06):
            bang_dan(3, 0.9, 0.05, 0.11, "39435A/x")
    P = 0.06 + d
    for u in (0, THAN.sau):
        vien_tam(THAN, nguc, d, "23293A/x", u, 3.3, 0.06, 1.06)
    khoa_vai(0.22, 3.84, mau="5C6B89/k")
    with THAN.tai(0.3, 3.44, P + (0.05 if H else 0)):
        mieng(0.3, 0.2, "23293A/x", V)
    with THAN.tai(0.36, 3.04, P + (0.02 if H else 0)):
        garo(V)
    tay_keo(THAN, "23293A/x", 3.62, P)
    if H:
        ong_nuoc(0.52, 0.26)
        for u in (-0.28, 0.28):
            with THAN.tai(u, 2.2, 0.09):
                cau(0.1, (0, -0.1, 0), "39435A/x", s=(1, 1, 1.2), n=10)
                tru(0.05, 0.07, (0, -0.1, 0.14), "5C6B89/k", b=0.01, n=8)
    else:
        with THAN.tai(-0.5, 3.08, P):
            que_sang(V)
        with THAN.tai(-0.3, 2.19, 0.09):
            dao("39435A/x", D, 0.3)
        with THAN.tai(0.3, 2.18, 0.09):
            moc("5C6B89/k")
        dai_hong(THAN, "39435A/x", 2.9)
        with THAN.tai(THAN.sau, 3.3, P):
            tui(0.52, 0.36, 0.13, "39435A", "46536E")
    het_giap()
    M = Cau((0, 0.02, 4.72), (0.72, 0.76, 0.66), 0.72, 0.92)
    M.vo([(0, 2), (48, 2), (72, 14), (112, 14), (138, -18), (180, -24)] if H else [(0, 6), (48, 6), (72, 20), (112, 20), (136, -8), (180, -16)], 0, 0.08, G)
    if H:
        M.om([(-0.2, -0.3), (0.2, -0.3), (0.26, 0.2), (0.1, 0.42), (-0.1, 0.42), (-0.26, 0.2)], 0.05, S, 0, 44, 0.08)
        with M.tai(0, 24, 0.1):
            hop((0.3, 0.09, 0.26), (0, -0.04, 0), D, 0.03)
            hop((0.14, 0.06, 0.16), (0, -0.1, 0), "5C6B89/k", 0.02)
        M.om(bo_goc(0.34, 0.2, 0.03), 0.03, X, 180, 30, 0.08, 0.01)
        ham_mu(G, X)

    def ray():
        M.om([(-0.4, -0.05), (0.3, -0.09), (0.42, 0.0), (0.3, 0.09), (-0.4, 0.07)], 0.07, D, 92, 24, 0.08)
        for i in range(3):
            M.om(bo_goc(0.11, 0.05, 0.02), 0.03, S, 75 + i * 17, 24, 0.14, 0.008, vien=False)

    hai_ben(ray)
    hai_ben(lambda: M.doc([(28, 72), (45, 50), (62, 30)], 0.05, X, 0.03, 0.08))
    oc_mu(M, "5C6B89/k", 0.08)
    mat_meo(M, "F0A63C/b", 0.08)
    if not H:
        day_thun(M, X, 0.08, 38, 60)
    tai_nghe("goc", "39435A", nhan=S, z=4.58)
    quai_cam(X)
    kinh_bao_ho(D, "F0A63C/b", X)


# Q5: Người nhái. Rằn ri biển tối, phao cổ, bình thở kín; không có gì phát sáng
def q5(k):
    L, H = k == "nhe", k == "nang"
    K, B, TN, S, OD, D = "1F2327/x", "3C4F4C/x", "8F8463/x", "5E6670/k", "353B33/x", "16181C/x"
    CM = ["2A3836/x", "566B63/x", "1B2224/x"]
    THAN.khoi([(2.2, 0.0), (2.22, 0.04), (3.84, 0.04), (3.9, 0)], K)
    quai_vai(B, 0.3, 0.54, 0.07)
    if H:  # tấm chống đạn rằn ri phủ ngoài áo lặn
        ng = [(-0.62, -0.5), (-0.48, -0.62), (0.48, -0.62), (0.62, -0.5), (0.7, 0.14), (0.48, 0.46), (-0.48, 0.46), (-0.7, 0.14)]
        for i, u in enumerate((0, THAN.sau)):
            THAN.om(ng, 0.12, B, u, 3.26, 0.04, 0.05)
            ran(THAN, CM, 10, 21 + i, u, 3.24, 0.9, 0.66, 0.152)
        hai_ben(lambda: THAN.om([(-0.34, -0.34), (0.34, -0.34), (0.3, 0.3), (-0.26, 0.34)], 0.11, B, THAN.ben, 2.85, 0.04, 0.05))
    o = 0.16 if H else 0.04
    if not H:
        THAN.vong(2.38, 2.9, 0.03, 0.1, B)
    if not H:
        ran(THAN, CM, 9, 12, 0, 2.64, 1.5, 0.36, 0.102, (0.07, 0.13))
        day_dai(THAN, THAN.sau, 2.46, 1.4, 4, TN, 0.1)
    rc = 0.11 if L else 0.15
    p = [(0.38, -0.62 - o * 0.6, 2.96), (0.52, -0.64 - o * 0.6, 3.3), (0.54, -0.58 - o * 0.4, 3.8), (0.52, -0.2, 4.14), (0.44, 0.3, 4.1), (0.24, 0.62, 3.92), (0.0, 0.68, 3.88)]
    quet(cong(p + [(-x, y, z) for x, y, z in p[-2::-1]], 6), rc, OD, m=10)  # phao cổ
    for q in (-1, 1):
        cau(rc + 0.02, (q * 0.38, -0.62 - o * 0.6, 2.92), TN, s=(1, 1, 0.7), n=14)
        if not L:
            quet(cong([(q * 0.2, -0.7 - o, 3.44), (q * 0.42, -0.76 - o * 0.7, 3.78), (q * 0.36, -0.52, 4.12)], 5), 0.05, D, m=8)  # ống thở
    with THAN.tai(0, 3.2, o):  # bình thở kín trước ngực
        w, hh = (0.44, 0.4) if L else (0.6, 0.56)
        hop((w, 0.2, hh), (0, -0.1, 0), OD, 0.06)
        tru(0.12, 0.05, (0, -0.21, 0.06), S, "y", 0.015, n=20)
        tru(0.07, 0.05, (0, -0.225, 0.06), D, "y", 0.01, n=16, vien=False)
        hop((w * 0.6, 0.03, 0.06), (0, -0.21, -hh * 0.3), TN, 0.008, vien=False)
    for u in ((-0.24, 0.24) if not H else (-0.4, 0.0, 0.4)):
        with THAN.tai(u, 2.62, 0.1 if not H else 0.16):
            tui_dan(B, TN, w=0.3, h=0.4)
    THAN.vong(2.06, 2.3, 0.02, 0.1, D)
    for u in ((-0.78, 0.78) if L else (-0.78, -0.48, 0.48, 0.78)):  # chì đeo đai
        with THAN.tai(u, 2.18, 0.1):
            hop((0.24, 0.1, 0.2), (0, -0.05, 0), S, 0.03)
    with THAN.tai(0, 2.18, 0.1):
        khoa(0.3, 0.18)
    with THAN.tai(THAN.sau, 3.0, 0.16 if H else 0.04):
        if L:
            hop((0.7, 0.1, 0.7), (0, -0.05, 0.1), OD, 0.04)
            hop((0.5, 0.03, 0.06), (0, -0.11, 0.2), TN, 0.008, vien=False)
        else:  # hai bình khí nhỏ sau lưng
            for q in (-0.23, 0.23):
                tru(0.2, 0.95, (q, -0.22, 0.05), OD, b=0.09)
                tru(0.21, 0.07, (q, -0.22, 0.24), TN, b=0.01, vien=False)
                tru(0.07, 0.12, (q, -0.22, 0.58), S, b=0.02)
            hop((0.72, 0.1, 0.2), (0, -0.12, -0.22), D, 0.03)
    with THAN.tai(-0.62, 3.52, 0.06 + (0.12 if H else 0)):
        bo_dam(0.5)
    with THAN.tai(0.5, 3.56, 0.05 + (0.12 if H else 0)):
        mieng(0.3, 0.14, TN)
    if H:
        giap_vai(B, CM, TN, z=3.68, r=(0.6, 0.62, 0.48), lop2=OD)
        yem(B, CM, TN)
    kx = 0.7
    with THAN.tai(-kx, 2.66, 0.16 if H else 0.1):  # dao lặn
        dao(D, TN, 0.34)
    with THAN.tai(kx, 2.68, 0.16 if H else 0.1):
        que_sang("7E8C5A/x")
    with THAN.tai(0.36, 2.96, o + 0.03):  # đồng hồ áp suất
        tru(0.085, 0.05, (0, -0.025, 0), S, "y", 0.012, n=14)
        tru(0.06, 0.05, (0, -0.035, 0), "D8DCC8/b", "y", 0.006, n=12, vien=False)
    if not H:
        with THAN.tai(-0.44, 2.16, 0.1):  # cuộn dây
            for r in (0.11, 0.07):
                xuyen(r, 0.03, (0, -0.04, 0), TN, "y", n=14)
        with THAN.tai(0.44, 2.17, 0.1):
            moc()
    tay_keo(THAN, TN, 3.66, 0.16 if H else 0.05)
    if L:
        with THAN.tai(THAN.sau, 2.5, 0.05):  # bình dự phòng nằm ngang
            tru(0.11, 0.66, (0, -0.12, 0), OD, "x", 0.05, n=12)
            tru(0.115, 0.06, (0.12, -0.12, 0), TN, "x", 0.01, n=12, vien=False)
            tru(0.05, 0.08, (0.37, -0.12, 0), S, "x", 0.015, n=8)
    het_giap()
    M = Cau((0, 0.02, 4.73), (0.73, 0.79, 0.68), 0.8, 0.95)
    M.vo([(0, 10), (50, 8), (72, 20), (112, 20), (136, -10), (180, -18)] if not H else [(0, 8), (50, 6), (74, 4), (112, 2), (138, -16), (180, -22)], 0, 0.08, B, m=16)
    if not L:
        ran_mu(M, CM, 16, 6, 0.072, truoc=28)
    for q in (-1, 1):  # khe thoát nước, nằm phía sau: để phía trước trông như khuôn mặt
        for b in (46, 66):
            M.om(bo_goc(0.08, 0.2, 0.04), 0.02, D, q * 150, b, 0.085, 0, vien=False)
    M.doc([(a, 22 if not H else 14) for a in range(-180, 181, 12)], 0.05, TN, 0.02, 0.08, vien=False)
    ray_mu(M, D)
    if H:
        M.om(bo_goc(0.4, 0.26, 0.04), 0.035, OD, 0, 60, 0.08, 0.01)
        ham_mu(B, D)
    kinh_bao_ho(D, "7890A0/b", K, lat=30, z=4.74, r=0.8)
    mat_na(K)
    mat_meo(M, o=0.08)
    oc_mu(M, "5E6670/k", 0.08)
    if L:
        day_thun(M, D, 0.08, 36, 58)
    tai_nghe("goc", "2A3836", nhan=TN, z=4.56, x=0.68)


# Q6: Chống khủng bố. Rằn ri xám đô thị, cổ cao, mũ có kính chắn
def q6(k):
    L, H = k == "nhe", k == "nang"
    K, G, R, W = "1B1D22/x", "7C838D/x", "D23B2E/x", "E9EAEC/x"
    CM = ["5A616C/x", "A6ACB5/x", "3B4049/x"]
    NG = Hinh(1.02, 0.55, 16, co=[(2.2, 0.95, 0.94, 0), (3.2, 1, 1.1, 0), (3.95, 0.95, 0.95, 0)])
    if L:
        NG.khoi([(2.32, 0.0), (2.34, 0.05), (3.66, 0.05), (3.72, 0)], K)
    else:
        NG.khoi([(2.3, 0.0), (2.32, 0.07), (3.72, 0.07), (3.9, 0.03), (3.94, -0.02)], K)
    quai_vai(K, 0.4, 0.54, 0.07 if L else 0.1)
    nguc = [(-0.62, -0.5), (-0.46, -0.62), (0.46, -0.62), (0.62, -0.5), (0.7, 0.14), (0.48, 0.46), (-0.48, 0.46), (-0.7, 0.14)]
    if L:
        nguc = [(a * 0.84, b * 0.86) for a, b in nguc]
    d = 0.09 if L else 0.14
    for i, u in enumerate((0, NG.sau)):
        NG.om(nguc, d, G, u, 3.24, 0.06, 0.05)
        ran(NG, CM, 7 if L else 10, 7 + i, u, 3.2, 0.74 if L else 0.9, 0.56 if L else 0.66, 0.052 + d)
    if H:  # lớp tấm thứ hai trên ngực và yếm che họng
        NG.om([(-0.52, -0.16), (0.52, -0.16), (0.44, 0.2), (-0.44, 0.2)], 0.06, "3B4049/x", 0, 3.46, 0.2, 0.02)
        THAN.om([(-0.3, -0.12), (0.3, -0.12), (0.24, 0.14), (-0.24, 0.14)], 0.08, G, 0, 3.88, 0.16, 0.03)
    with NG.tai(0.0, 3.52, 0.06 + d + (0.06 if H else 0)):
        mieng(0.5 if not L else 0.4, 0.16, W)
    with NG.tai(-0.44 if not L else -0.36, 3.26, 0.06 + d):
        mieng(0.15, 0.15, R)
    with NG.tai(NG.sau, 3.42, 0.06 + d):
        mieng(0.8 if not L else 0.6, 0.24, W)
    with NG.tai(NG.sau, 3.72 if not L else 3.6, 0.1):
        hop((0.46, 0.07, 0.1), (0, -0.05, 0), K, 0.02)
    for u in ((-0.2, 0.2) if L else (-0.36, 0.0, 0.36)):
        with NG.tai(u, 2.76, 0.06 + d):
            tui_dan(K, G)
    THAN.vong(2.06, 2.28, 0, 0.11, K)
    with THAN.tai(0, 2.17, 0.11):
        khoa(0.36, 0.2, "8B93A0/k")
    for u in (0.56, -0.56):
        with THAN.tai(u, 2.16, 0.11):
            tui(0.3, 0.36, 0.17, K, "2A2D33")
    with THAN.tai(0.86, 2.22, 0.11):  # hai lựu đạn choáng
        for q in (-0.1, 0.1):
            tru(0.08, 0.32, (q, -0.1, 0), "596270/k", b=0.02, n=12)
            tru(0.05, 0.07, (q, -0.1, 0.2), R, b=0.01, n=10, vien=False)
    with NG.tai(NG.sau + 0.52, 3.0, 0.06 + d):
        bo_dam(0.9 if not L else 0.6)
    if not L:
        hai_ben(lambda: NG.om([(-0.36, -0.34), (0.36, -0.34), (0.32, 0.3), (-0.28, 0.34)], 0.12, G, NG.ben, 2.85, 0.06, 0.05))
        co_giap(K, 3.9, 0.42 if H else 0.3, 0.1)
        giap_vai(G, CM, W, r=(0.66, 0.68, 0.52) if H else (0.58, 0.6, 0.46), lop2="3B4049/x" if H else None)
    if H:
        yem(G, CM, K, 0.14)
    P = 0.06 + d
    khoa_vai(0.2, 3.8, mau="8B93A0/k")
    with NG.tai(0.36, 3.28, P):
        garo(R)
    with THAN.tai(-0.86, 2.2, 0.11):
        dao(K, "2A2D33/b", 0.3)
    with NG.tai(NG.sau - 0.5, 2.86, P):  # dây trói nhựa
        for q in (-0.05, 0.06):
            xuyen(0.1, 0.012, (q, -0.02 - abs(q) * 0.2, 0), W, "y", n=12, vien=False)
        hop((0.1, 0.04, 0.08), (0, -0.02, 0.1), K, 0.01)
    with THAN.tai(-0.54, 3.72, 0.2):  # đèn pin cài vai
        tru(0.05, 0.22, (0, -0.06, 0), "3D424B/b", b=0.015, n=10)
        tru(0.06, 0.06, (0, -0.06, 0.12), "596270/k", b=0.012, n=10)
    if L:
        dai_hong(NG, "2A2D33/x", 2.9)
        day_dai(NG, NG.sau, 2.6, 0.9, 2, "3B4049/x", P)
    het_giap()
    M = Cau((0, 0.02, 4.72), (0.76, 0.82, 0.72), 0.8, 0.92)
    M.vo([(0, 12), (60, 8), (80, -22), (180, -30)] if not L else [(0, 12), (56, 10), (74, 20), (112, 20), (136, -12), (180, -20)], 0, 0.1, "3D424B/x", m=18)
    if L:
        kinh_bao_ho(K, "A9D3E6/b", K)
    else:
        M.om(doc_theo([(-0.68, 0.34), (0, 0.4), (0.68, 0.34)], 0.14), 0.1, K, 0, 0, 0.07, 0.03)
        M.om([(-0.64, 0.3), (0.64, 0.3), (0.62, -0.26), (0.36, -0.5), (-0.36, -0.5), (-0.62, -0.26)], 0.035, "A9D3E6/b", 0, -4, 0.03, 0.015)
        M.om([(-0.4, 0.14), (-0.26, 0.14), (-0.1, 0.24), (-0.26, 0.24)], 0.012, "F4FBFF/b", 0, -4, 0.068, 0, vien=False)

        def chot():
            with M.tai(66, 16, 0.1):
                tru(0.08, 0.07, (0, -0.03, 0), "8B93A0/k", "y", 0.015, n=12)

        hai_ben(chot)
        with M.tai(180, 0, 0.1):
            hop((0.44, 0.12, 0.22), (0, -0.06, 0), K, 0.03)
    M.om(bo_goc(0.4, 0.3, 0.04), 0.03, W, 0, 60, 0.1, 0.01)
    if H:
        hai_ben(lambda: M.om(bo_goc(0.34, 0.3, 0.05), 0.04, G, 118, 34, 0.1, 0.012))
        M.om(bo_goc(0.5, 0.26, 0.04), 0.04, G, 180, 40, 0.1, 0.012)
        ham_mu("3D424B/x", K, z=4.56)
    ray_mu(M, "1B1D22/b", "F2E7BE/b")
    mat_na(K)
    mat_meo(M, "E9EAEC/b", 0.1)
    hai_ben(lambda: M.om(bo_goc(0.14, 0.14, 0.02), 0.02, R, 58, 46, 0.1, 0.006))
    if L:
        oc_mu(M, "8B93A0/k", 0.1)
        day_thun(M, K, 0.1, 38, 60)
    tai_nghe("goc", "1B1D22", nhan=R, z=4.56, x=0.74, mic=False)


# Q7: Đặc chủng. Rằn ri tinh nhuệ, đủ đồ nghề nhất, kính gương vàng
def q7(k):
    L, H = k == "nhe", k == "nang"
    RG, CY, K, BR, NL = "4B5340/x", "A88A5C/x", "1C1E22/b", "C4923A/k", "7CFFB0/b"
    CM = ["6E6C4A/x", "8E7D57/x", "353C2E/x", "C4B085/x"]
    NG = Hinh(1.03, 0.56, 16, co=[(2.2, 0.94, 0.93, 0), (3.2, 1, 1.14, -0.01), (3.95, 0.95, 0.95, 0)])
    if L:
        NG.khoi([(2.3, 0.0), (2.32, 0.05), (3.68, 0.05), (3.74, 0)], RG)
    else:
        NG.khoi([(2.28, 0.0), (2.3, 0.08), (3.74, 0.08), (3.92, 0.04), (3.96, -0.02)], RG)
    quai_vai(RG, 0.42, 0.54, 0.08 if L else 0.11)
    quai_vai(CY, 0.2, 0.54, 0.05, o=0.15 if L else 0.18, zt=3.66, zs=3.66)
    nguc = [(-0.64, -0.3), (-0.5, -0.44), (0.5, -0.44), (0.64, -0.3), (0.72, 0.2), (0.5, 0.5), (-0.5, 0.5), (-0.72, 0.2)]
    if L:
        nguc = [(a * 0.86, b * 0.9) for a, b in nguc]
    d = 0.1 if L else 0.15
    for i, u in enumerate((0, NG.sau)):
        NG.om(nguc, d, RG, u, 3.36, 0.07, 0.06)
        ran(NG, CM, 8 if L else 12, 3 + i, u, 3.36, 0.78 if L else 0.95, 0.5 if L else 0.56, 0.062 + d)
    if H:
        NG.om([(-0.54, -0.14), (0.54, -0.14), (0.46, 0.16), (-0.46, 0.16)], 0.06, "353C2E/x", 0, 3.3, 0.21, 0.02)
    with NG.tai(0, 3.6, 0.07 + d):  # túi ngực có miếng dán cấp bậc và đèn nhận diện
        hop((0.72 if not L else 0.6, 0.1, 0.26), (0, -0.05, 0), CY, 0.04)
        with nhom((-0.16, -0.1, 0)):
            mieng(0.28, 0.16, "2A2D33/b", BR)
        hop((0.14, 0.02, 0.14), (0.2 if not L else 0.16, -0.11, 0), NL, 0.004, vien=False)
    NG.om(bo_goc(1.26 if not L else 1.0, 0.58, 0.06), 0.06, CY, 0, 2.92, 0.1 if not L else 0.07, 0.03)
    for u in ((-0.31, 0.0, 0.31) if L else (-0.46, -0.155, 0.155, 0.46)):
        with NG.tai(u, 2.92, 0.16 if not L else 0.13):
            tui_dan("5A5F48/x", CY)
    for q, c in (((1, 0.8),) if L else ((1, 1.0), (-1, 0.66))):
        with NG.tai(NG.sau + q * 0.62, 3.2, 0.1):
            bo_dam(c)
    quet(cong([(0.5, -0.64, 3.62), (0.66, -0.5, 3.96), (0.72, -0.16, 4.3)], 5), 0.022, K, m=6)
    khan_co((CY, "8E7D57/x", "C4B085/x"), 3.98, 0.5)
    THAN.vong(2.04, 2.3, 0, 0.12, K)
    with THAN.tai(0, 2.17, 0.12):
        dun([(-0.2, 0.11), (0.2, 0.11), (0.14, -0.11), (-0.14, -0.11)], 0.06, BR, (0, -0.03, 0), DUNG, 0.02)
    for u, m in (((0.6, RG), (-0.6, CY)) if L else ((0.5, RG), (0.84, CY), (-0.5, CY), (-0.84, RG))):
        with THAN.tai(u, 2.18, 0.12):
            tui(0.28, 0.36, 0.17, m, "5A5F48/x")
    with NG.tai(NG.sau, 3.08, 0.07 + d):
        if L:  # tấm lưng mỏng
            hop((0.74, 0.1, 0.7), (0, -0.05, 0), RG, 0.04)
            with nhom((0, -0.1, 0)):
                bang_dan(3, 0.6, 0.05, 0.11, "5A5F48/x")
        else:  # ba lô tấm sau lưng
            hop((0.86, 0.26, 1.0), (0, -0.13, 0), RG, 0.08)
            hop((0.6, 0.1, 0.4), (0, -0.3, -0.2), CY, 0.04)
            with nhom((0, -0.27, 0.22)):
                bang_dan(3, 0.66, 0.05, 0.11, "5A5F48/x")
            hop((0.3, 0.07, 0.09), (0, -0.14, 0.54), K, 0.02)
            tru(0.05, 0.08, (0.3, -0.3, 0.36), NL, "y", 0.012, n=10)
    if not L:
        hai_ben(lambda: NG.om([(-0.38, -0.36), (0.38, -0.36), (0.34, 0.32), (-0.3, 0.36)], 0.13, RG, NG.ben, 2.84, 0.07, 0.05))
        giap_vai(RG, CM, CY, BR, z=3.7, r=(0.66, 0.68, 0.52) if H else (0.58, 0.6, 0.46), lop2=CY if H else None)
    if H:
        co_giap(RG, 3.9, 0.3, 0.1)
        yem(RG, CM, CY, 0.15)
    P = 0.07 + d
    with NG.tai(0.5, 3.3, P):
        dao(CY, K, 0.3, nguoc=True)
    with NG.tai(-0.5, 3.3, P):
        que_sang("C9B37C/x")
    with NG.tai(0, 3.34, P + (0.06 if H else 0)):
        garo()
    khoa_vai(0.26, 3.86)
    if H:
        ong_nuoc(0.58, 0.28)
    else:
        tay_keo(NG, CY, 3.62, P)
        dai_hong(NG, CY, 2.86)
        with THAN.tai(0.3, 2.17, 0.12):
            moc(BR)
        with THAN.tai(-0.3, 2.18, 0.12):
            que_sang("7E8C5A/x", 1)
    het_giap()
    M = Cau((0, 0.02, 4.72), (0.74, 0.79, 0.68), 0.74, 0.92)
    M.vo([(0, 4), (48, 4), (72, 16), (112, 16), (138, -16), (180, -22)] if not H else [(0, 4), (50, 2), (76, 0), (112, -2), (138, -18), (180, -24)], 0, 0.09, RG, m=16)
    ran_mu(M, CM, 20, 9, truoc=28)
    M.om(bo_goc(0.36, 0.3, 0.04), 0.03, CY, 0, 62, 0.09, 0.01)
    M.om(bo_goc(0.42, 0.22, 0.03), 0.03, CY, 180, 30, 0.09, 0.01)
    M.om(bo_goc(0.12, 0.12, 0.02), 0.012, NL, 180, 30, 0.125, 0, vien=False)
    with M.tai(0, 26, 0.1):  # đế gắn kính nhìn đêm
        hop((0.3, 0.09, 0.26), (0, -0.04, 0), K, 0.03)
        hop((0.14, 0.06, 0.16), (0, -0.1, 0), BR, 0.02)
    ray_mu(M, K, None if L else "F2E7BE/b")
    if not L:
        with M.tai(180, -2, 0.09):  # hộp pin đối trọng
            hop((0.46, 0.13, 0.22), (0, -0.065, 0), CY, 0.03)
            hop((0.5, 0.03, 0.05), (0, -0.14, 0), K, 0.005, vien=False)
        with M.tai(150, 58, 0.09):
            tru(0.06, 0.08, (0, -0.04, 0), NL, "y", 0.015, n=12)
    if H:
        hai_ben(lambda: M.om(bo_goc(0.34, 0.28, 0.05), 0.04, CY, 122, 40, 0.09, 0.012))
        ham_mu(RG, BR, z=4.58)
    kinh_bao_ho("1C1E22/b", "E9B33C/b", K)
    mat_na("23262B/x")
    oc_mu(M, BR)
    day_thun(M, K, 0.09, 38, 56)
    tai_nghe("goc", "3A4132", nhan=CY, z=4.56, x=0.7)


KIEU = {"nhe": "nhẹ", "nang": "nặng"}
for _ma, _f, _ten in (("q3", q3, "Bộ binh sa mạc"), ("q4", q4, "Lính thủy đánh bộ"), ("q5", q5, "Người nhái"), ("q6", q6, "Chống khủng bố"), ("q7", q7, "Đặc chủng")):
    for _i, _k in enumerate(("nhe", "nang")):
        BO[_ma + "ab"[_i]] = dict(f=(lambda f=_f, k=_k: f(k)), ten=_ten + ", " + KIEU[_k])
