"""Dựng 21 balo bản nhẹ, nướng ảnh màu từ bản đủ chi tiết. Dùng lại bộ dựng của tools/models/bac7 và tools/models/giap.

  python tools/models/balo/chay_balo.py [mã...] [--ra THU_MUC] [--khong-nuong] [--glb THU_MUC]

Mã bl01 đến bl21. Ra: <mã>.json, <mã>-mau.png, <mã>-chat.png, <mã>.so.json.
Toạ độ theo người R15 dạng khối (chân z = 0, trước -Y), gốc giữa thân (0, 0, 3), gắn UpperTorso.
Phần: Than là cái túi, Quai là quai và đai ôm quanh người. Tách riêng để khi mặc giáp thì dời túi ra sau và nới quai.
"""

import argparse
import json
import os
import sys

DAY = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [DAY, os.path.join(DAY, "..", "giap"), os.path.join(DAY, "..", "bac7")]

import dung  # noqa: E402  (nạp bpy trước bmesh)
import balo  # noqa: E402
import chay  # noqa: E402  (tools/models/giap/chay.py)
import khoi7  # noqa: E402

GOC = (0, 0, 3)
TRAN = (4600, 4000)  # tam giác một balo: thân, viền (TẠM)
CO = 1024


def lap(ma, rieng=False):
    khoi7.lam_lai()
    balo.RIENG[0] = rieng
    for viec, ten in (("quai", "Quai"), ("tui", "Than")):
        n = len(khoi7.VO)
        balo.BO[ma][viec]()
        for v in khoi7.VO[n:]:
            v["phan"] = ten
    khoi7.PHAN["Quai"] = {"cha": "Than", "goc": GOC}


def dang_ky():
    for ma, tt in balo.BO.items():

        def f(ma=ma):
            lap(ma)
            khoi7.VO[:] = [v for v in khoi7.VO if not v.get("dan")]

        khoi7.MON[ma] = (f, {"ten": "Balo" + chay.khong_dau(tt["ten"].removeprefix("Balo ")), "rong": 1.0, "giua": GOC, "sai": 0.014})


def ban_du(ma):
    khoi7.NHE[0] = False
    lap(ma)
    khoi7.NHE[0] = True
    return chay.gop_du(GOC)


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("ma", nargs="*")
    p.add_argument("--ra", default="/tmp/balo")
    p.add_argument("--glb")
    p.add_argument("--khong-nuong", action="store_true")
    a = p.parse_args()
    khoi7.NHE[0] = True
    os.makedirs(a.ra, exist_ok=True)
    dang_ky()
    hong = False
    for ma in a.ma or balo.BO:
        manh, khop, so = dung.dung_mon(ma)
        qua = so["tam_giac"] > TRAN[0] or so["tam_giac_vien"] > TRAN[1]
        hong |= bool(so["vo_hong"]) or qua
        print("@@", ma, so["ten"], so["co_stud"], so["tam_giac"], "+", so["tam_giac_vien"], "mảnh", so["so_manh"], "QUÁ TRẦN" if qua else "", "HỎNG " + str(so["vo_hong"])[:300] if so["vo_hong"] else "", flush=True)
        uv = dung.nuong(ma, manh, a.ra, CO, a.khong_nuong, 4)
        if not a.khong_nuong:
            print("   trúng", round(chay.nuong_chi_tiet(ma, a.ra, CO, ban_du), 3), flush=True)
        dl = {"ma": ma, "co": so["co_stud"], "khop": khop, "manh": {t: dung.gop(q, uv.get(t), khop[t.split("_")[0]]["goc"]) for t, q in manh.items()}}
        for duoi, x in ((".json", dl), (".so.json", {**so, "khop": khop})):
            with open(os.path.join(a.ra, ma + duoi), "w", encoding="utf-8") as f:
                json.dump(x, f, ensure_ascii=False, separators=(",", ":"))
        if a.glb and not a.khong_nuong:
            import xuat

            os.makedirs(a.glb, exist_ok=True)
            xuat.xuat(ma, a.ra, a.glb)
    sys.exit(1 if hong else 0)
