"""Dựng NPC căn cứ bản nhẹ, nướng ảnh màu từ bản đủ chi tiết, xuất .glb tách khớp.

  python tools/models/npc/chay_npc.py [mã...] [--ra THU_MUC] [--khong-nuong] [--glb THU_MUC]

Ra: <mã>.json, <mã>-mau.png, <mã>-chat.png, <mã>.so.json. Toạ độ: chân z = 0, trước -Y, gốc giữa hai bàn chân.
Phần: Than (thân, chân, túi), Dau (quay quanh cổ), TayT, TayP (quay ở vai), CangT, CangP (quay ở khuỷu, kèm đồ cầm).
"""

import argparse
import json
import os
import sys

import npc  # nạp bpy và đường dẫn trước
import npc_nen  # noqa: F401  (N12 đến N31)
import npc_dan  # noqa: F401  (N32 đến N41)
import nguoi
import chay
import dung
import khoi7

GOC = (0, 0, 0)
TRAN = (9000, 7000)  # tam giác một NPC: thân, viền (TẠM)
CO = 1024
# Người ngoại cảnh (N12 trở đi) đông và ở xa hơn nên nhẹ hơn: trần tam giác, cỡ ảnh, độ lệch cung tròn, khối nhỏ nhất có viền.
TRAN_DONG, CO_DONG, SAI_DONG, VIEN_DONG = (4800, 4400), 512, 0.026, 0.42
SAI_RIENG = {"n15": 0.032, "n21": 0.029}  # hai người nhiều đồ, lược thêm chút để trong trần
DI = {16, 24, 26, 27, 28, 32, 33, 34, 35, 38, 39, 40, 41}  # có người đi lại: tách hai chân


def so_ma(ma):
    return int("".join(c for c in ma if c.isdigit()))


dung.VIEN_NHO, dung.DAY_VIEN = 0.24, 0.022


def dang_ky():
    for ma, (_, ve) in npc.NPC.items():

        def f(ve=ve, ma=ma):
            nguoi.CHIA_CHAN[0] = so_ma(ma) in DI
            ve()
            nguoi.CHIA_CHAN[0] = False
            if so_ma(ma) in DI:
                nguoi.tach_chan()
            khoi7.VO[:] = [v for v in khoi7.VO if not v.get("dan")]

        khoi7.MON[ma] = (f, {"ten": "Npc" + ma[1:], "rong": 1.0, "giua": GOC, "sai": 0.022 if so_ma(ma) < 12 else SAI_RIENG.get(ma, SAI_DONG)})


def ban_du(ma):
    khoi7.NHE[0] = False
    khoi7.lam_lai()
    npc.NPC[ma][1]()
    khoi7.NHE[0] = True
    khoi7.VO[:] = [v for v in khoi7.VO if not v["mau"][0].endswith("*")]
    return chay.gop_du(GOC)


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("ma", nargs="*")
    p.add_argument("--ra", default="/tmp/npc/nhe")
    p.add_argument("--glb")
    p.add_argument("--khong-nuong", action="store_true")
    a = p.parse_args()
    khoi7.NHE[0] = True
    os.makedirs(a.ra, exist_ok=True)
    dang_ky()
    hong = False
    for ma in a.ma or list(npc.NPC):
        dong = so_ma(ma) >= 12
        tran, co = (TRAN_DONG, CO_DONG) if dong else (TRAN, CO)
        dung.VIEN_NHO, khoi7.HUU_NHE[0] = (VIEN_DONG, 0.11) if dong else (0.24, 0.45)
        manh, khop, so = dung.dung_mon(ma)
        qua = so["tam_giac"] > tran[0] or so["tam_giac_vien"] > tran[1]
        hong |= bool(so["vo_hong"]) or qua
        print("@@", ma, so["co_stud"], so["tam_giac"], "+", so["tam_giac_vien"], "mảnh", so["so_manh"], "QUÁ TRẦN" if qua else "", "HỎNG " + str(so["vo_hong"])[:300] if so["vo_hong"] else "", flush=True)
        uv = dung.nuong(ma, manh, a.ra, co, a.khong_nuong, 4)
        if not a.khong_nuong:
            print("   trúng", round(chay.nuong_chi_tiet(ma, a.ra, co, ban_du), 3), flush=True)
        dl = {"ma": ma, "co": so["co_stud"], "khop": khop, "manh": {t: dung.gop(q, uv.get(t), khop[t.split("_")[0]]["goc"]) for t, q in manh.items()}}
        for duoi, x in ((".json", dl), (".so.json", {**so, "khop": khop})):
            with open(os.path.join(a.ra, ma + duoi), "w", encoding="utf-8") as f:
                json.dump(x, f, ensure_ascii=False, separators=(",", ":"))
        if a.glb and not a.khong_nuong:
            import xuat

            os.makedirs(a.glb, exist_ok=True)
            print("   ", xuat.xuat(ma, a.ra, a.glb), flush=True)
    sys.exit(1 if hong else 0)
