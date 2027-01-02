"""Thân người chung của NPC căn cứ: R15 dạng khối có dáng tay, mặt, tóc. Trước -Y, trên +Z, chân z = 0, tay trái ở +X."""

import os
import sys
from contextlib import contextmanager

DAY = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [DAY, os.path.join(DAY, "..", "giap"), os.path.join(DAY, "..", "bac7"), os.path.join(DAY, "..", "balo")]

import dung  # noqa: E402,F401  (nạp bpy trước bmesh)
import khoi7 as K  # noqa: E402
from mathutils import Vector  # noqa: E402
from than import *  # noqa: E402,F403
from than import _guong  # noqa: E402

MUC = "2A2F3E/b"
CANH = Hinh(0.47, 0.47, 6, tam=(1.5, 0))
CHAN = Hinh(0.47, 0.48, 6, tam=(0.5, 0))
CHIA_CHAN = [False]  # người đi lại: tách ChanT, ChanP quay ở hông
VAY = Hinh(0.99, 0.5, 12, co=[(0.7, 1.1, 1.2, 0), (2.1, 1, 1, 0)])  # tà áo, tạp dề quanh hai chân


def _ghi_chan(ham):
    """Mọi khối ốm theo chân được ghi lại, để tách thành hai phần ChanT và ChanP."""
    def f(*a, **k):
        n = len(K.VO)
        ra = ham(*a, **k)
        for v in K.VO[n:]:
            v["chan"] = True
        return ra

    return f


for _t in ("khoi", "om", "tam", "vong", "dai", "doc", "vo"):
    if hasattr(CHAN, _t):
        setattr(CHAN, _t, _ghi_chan(getattr(CHAN, _t)))


def tach_chan():
    """Gọi sau khi dựng xong một người đi lại."""
    for v in K.VO:
        if v.get("chan") and v["phan"] == "Than":
            v["phan"] = "ChanT" if sum(p[0] for p in v["dinh"]) > 0 else "ChanP"


def than(ao, quan, giay="3A3230/x", da="E3B48C"):
    if CHIA_CHAN[0]:
        for ten, x in (("ChanT", 0.5), ("ChanP", -0.5)):
            K.PHAN[ten] = {"cha": "Than", "goc": tuple(K.NGAN[-1] @ Vector((x, 0, 1.95)))}
    THAN.khoi([(1.98, -0.06), (2.04, 0), (3.94, 0), (4.0, -0.06)], ao)
    hai_ben(lambda: CHAN.khoi([(0.3, 0), (1.93, 0), (1.97, -0.03)], quan))
    hai_ben(lambda: CHAN.khoi([(0, 0.03), (0.06, 0.05), (0.34, 0.05), (0.38, 0)], giay))
    tru(0.34, 0.3, (0, 0, 4.02), da, n=24)


def tay(ben, nang=0, xoay=0, dang=4, gap=0, ao="AAAAAA", da="E3B48C", xan=False, gang=None, tren=None):
    """Một tay. ben 1 = trái, -1 = phải; nang: giơ ra trước; xoay: quay vào trong; dang: dang ra; gap: gập khuỷu.
    xan: tay áo xắn tới khuỷu; gang: màu găng; tren(): vẽ thêm ở bắp tay. Trả về tâm bàn tay."""
    ten = "T" if ben > 0 else "P"
    with _guong(ben), nhom((1.5, 0, 3.75), (-nang, -dang, -xoay)), nhom((-1.5, 0, -3.75)):
        K.PHAN["Tay" + ten] = {"cha": "Than", "goc": tuple(K.NGAN[-1] @ Vector((1.5, 0, 3.75)))}
        K.HIEN.append("Tay" + ten)
        CANH.khoi([(2.98, -0.02), (3.93, 0), (4.0, -0.07)], ao)
        if xan:
            CANH.vong(2.96, 3.14, 0, 0.05, ao)
        if tren:
            tren()
        K.HIEN.pop()
        K.PHAN["Cang" + ten] = {"cha": "Tay" + ten, "goc": tuple(K.NGAN[-1] @ Vector((1.5, 0, 3.0)))}
        K.HIEN.append("Cang" + ten)
        if gap > 15:
            tru(0.455, 0.9, (1.5, 0, 3.0), da if xan else ao, "x", 0.05, n=24)
        with nhom((1.5, 0, 3.0), (-gap, 0, 0)), nhom((-1.5, 0, -3.0)):
            CANH.khoi([(2.3, -0.02), (3.02, -0.02)], da if xan else ao)
            if gang:
                CANH.khoi([(1.96, -0.06), (2.03, 0.02), (2.5, 0.02), (2.5, 0.05), (2.6, 0.05), (2.6, 0)], gang)
            else:
                CANH.khoi([(1.98, -0.07), (2.04, -0.02), (2.32, -0.02)], da)
                if not xan:
                    CANH.vong(2.3, 2.42, -0.02, 0.03, ao)
            K.HIEN.pop()
            return K.NGAN[-1] @ Vector((1.5, 0, 2.1))


def dau(da="E3B48C", may="4A3226", mieng="nghiem", mat=True, kieu_may=0):
    """Gọi sau cùng: từ đây tới hết món, mọi khối thuộc phần Dau (quay quanh cổ)."""
    K.PHAN["Dau"] = {"cha": "Than", "goc": (0, 0, 3.95)}
    K.HIEN[:] = ["Than", "Dau"]
    DAU.vo(-88, -0.5, 0, da, m=16)
    for x in (-1, 1):
        if mat:
            cau(0.075, (x * 0.2, -0.585, 4.56), MUC, s=(1, 0.35, 1.35), vien=False)
        if may:
            DAU.om(bo_goc(0.2, 0.05, 0.02), 0.025, may, x * 20, 15 + kieu_may, 0, 0.005, xoay=x * 6, vien=False)
    if mieng == "cuoi":
        DAU.doc([(-13, -19), (-6, -24), (6, -24), (13, -19)], 0.035, "8A4038/x", 0.02, 0, vien=False)
    elif mieng:
        DAU.om(bo_goc(0.16, 0.035, 0.015), 0.02, "8A4038/x", 0, -22, 0, 0, vien=False)


def toc(mau, mep=((0, 32), (48, 30), (74, 4), (105, 0), (130, -28), (180, -34)), day=0.09, dinh=90):
    DAU.vo(list(mep), 0, day, mau, m=14, dinh=dinh)


def rau(mau, to=1.0):
    """Râu quai nón: khối ôm hàm, chừa miệng."""
    DAU.om([(-0.58, 0.2), (-0.44, 0.1), (-0.22, 0.14), (0, 0.17), (0.22, 0.14), (0.44, 0.1), (0.58, 0.2), (0.52, -0.16), (0.3, -0.3 * to), (0, -0.38 * to), (-0.3, -0.3 * to), (-0.52, -0.16)], 0.14, mau, 0, -24, -0.02, 0.05)


def ria(mau, vut=0.0, lat=-10):
    def f():
        DAU.om([(0, 0.05), (0.14, 0.05), (0.3, 0.02 + vut), (0.25, -0.06 + vut * 0.5), (0.1, -0.08), (0, -0.04)], 0.08, mau, 0, lat, 0, 0.0)

    hai_ben(f)


def co_ao(mau, z=3.96, r=0.42):
    """Cổ áo bẻ hai bên."""
    tien([(r - 0.06, z - 0.03), (r + 0.06, z - 0.03), (r + 0.02, z + 0.16), (r - 0.04, z + 0.16)], mau, vong=True, n=24)
    hai_ben(lambda: THAN.om([(0.02, 0.0), (0.4, 0.06), (0.42, -0.06), (0.24, -0.3)], 0.05, mau, 0, 3.94, 0.0, 0.012))


def tap_de(mau, day_mau, z0=1.0, z1=3.5, w=1.3, nguc=True):
    """Tạp dề: yếm ngực, dây lưng, vạt trước chân."""
    if nguc:
        THAN.om([(-w * 0.5, -0.1), (w * 0.5, -0.1), (w * 0.36, z1 - 2.2), (-w * 0.36, z1 - 2.2)], 0.06, mau, 0, 2.2, 0, 0.02)
        hai_ben(lambda: bang(cong([(w * 0.32, -0.55, z1 - 0.06), (0.42, -0.5, 3.96), (0.4, 0, 4.05), (0.2, 0.52, 3.85), (-0.3, 0.55, 2.3)], 5), 0.13, 0.04, day_mau, ngang=(1, 0, 0)))
    THAN.vong(2.1, 2.26, 0, 0.07, day_mau)
    VAY.om([(-0.82, z0 - 2.15), (0.82, z0 - 2.15), (0.8, 0.02), (-0.8, 0.02)], 0.06, mau, 0, 2.15, 0.02, 0.02)


def ta_ao(mau, z0=0.8, vien_mau=None, ho=True):
    """Tà áo khoác dài quanh chân; ho: khe mở phía trước."""
    VAY.khoi([(z0, 0.02), (z0 + 0.03, 0.07), (2.1, 0.05), (2.14, 0)], mau)
    if ho:
        VAY.dai([(0, z0 + 0.02), (0, 2.1)], 0.1, vien_mau or "2A2D35/x", 0.02, 0.065, 0.004, vien=False)


def tui_deo(mau, nap, u=None, z=1.75, w=0.62, h=0.56, d=0.3, day_mau=None, cheo=True, ben=1):
    """Túi đeo bên hông, dây chéo ngực."""
    u = THAN.ben if u is None else u
    with _guong(ben):
        if cheo:
            bang(duong(THAN, [(u - 0.1, 2.2), (0.55, 2.6), (-0.3, 3.6), (-0.45, 3.96)], 0.08) + [Vector((-0.5, 0, 4.06))] + duong(THAN, [(THAN.sau + 0.5, 3.94), (THAN.sau + 0.2, 3.4), (THAN.sau - 0.7, 2.5), (THAN.sau - 0.95, 2.2)], 0.08), 0.15, 0.045, day_mau or nap, ngang=(0.7, 0, 0.7))
        with THAN.tai(u, z, 0.06):
            tui(w, h, d, mau, nap)


@contextmanager
def cam(ten):
    """Đồ cầm đi theo cẳng tay: CangT (trái) hoặc CangP (phải)."""
    K.HIEN.append(ten)
    try:
        yield
    finally:
        K.HIEN.pop()


def khan_lau(mau):
    """Khăn vắt trong tay, rủ xuống; gốc ở mu bàn tay."""
    for x, d, n in ((-0.2, 0.62, -7), (0.02, 0.8, 0), (0.24, 0.56, 8)):  # ba nếp vải vắt qua mu bàn tay
        with nhom((x, 0, 0), (0, n, 0)):
            bang(cong([(0, 0.34, -0.16), (0, 0.24, 0.1), (0, 0, 0.14), (0, -0.14, 0.02), (0, -0.19, -d * 0.5), (0, -0.16, -d)], 5), 0.28, 0.07, mau, ngang=(1, 0, 0))
