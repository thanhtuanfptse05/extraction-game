"""Dựng, nướng và xuất 13 ống tiêm. Dùng lại bộ dựng của tools/models/bac7.

  python tools/models/ong_tiem/chay.py [mã...] [--ra THU_MUC] [--co 512] [--glb THU_MUC] [--khong-nuong]

Ra: <mã>.json, <mã>-mau.png, <mã>-chat.png, <mã>.so.json; có --glb thì thêm <mã>-<Tên>.glb. Cần pip bpy, numpy, Pillow.
"""

import argparse
import json
import os
import sys

DAY = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [DAY, os.path.join(DAY, "..", "bac7")]

import dung  # noqa: E402  (nạp bpy trước bmesh)
import khoi7  # noqa: E402
import ong  # noqa: E402
import xuat  # noqa: E402

TRAN = (1400, 950)  # tam giác một ống: thân, viền (TẠM)

if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("ma", nargs="*")
    p.add_argument("--ra", default="/tmp/ong")
    p.add_argument("--co", type=int, default=512)
    p.add_argument("--glb")
    p.add_argument("--khong-nuong", action="store_true")
    a = p.parse_args()
    khoi7.NHE[0] = True
    os.makedirs(a.ra, exist_ok=True)
    hong = False
    for ma in a.ma or ong.BANG:
        manh, khop, so = dung.dung_mon(ma)
        qua = so["tam_giac"] > TRAN[0] or so["tam_giac_vien"] > TRAN[1]
        hong |= bool(so["vo_hong"]) or qua
        print("@@", ma, so["ten"], so["co_stud"], so["tam_giac"], "+", so["tam_giac_vien"], "mảnh", so["so_manh"], "QUÁ TRẦN" if qua else "", "HỎNG " + str(so["vo_hong"])[:400] if so["vo_hong"] else "", flush=True)
        uv = dung.nuong(ma, manh, a.ra, a.co, a.khong_nuong)
        dl = {"ma": ma, "co": so["co_stud"], "khop": khop, "manh": {t: dung.gop(q, uv.get(t), khop[t.split("_")[0]]["goc"]) for t, q in manh.items()}}
        for duoi, x in ((".json", dl), (".so.json", {**so, "khop": khop})):
            with open(os.path.join(a.ra, ma + duoi), "w", encoding="utf-8") as f:
                json.dump(x, f, ensure_ascii=False)
        if a.glb and not a.khong_nuong:
            os.makedirs(a.glb, exist_ok=True)
            xuat.xuat(ma, a.ra, a.glb)
    sys.exit(1 if hong else 0)
