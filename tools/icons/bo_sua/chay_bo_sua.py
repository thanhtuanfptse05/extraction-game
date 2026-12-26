"""Chụp icon kiểu B của bộ sửa giáp (sg1 đến sg7) và bộ sửa mũ (sm1 đến sm7). Khung: docs/design/model/khung-icon.md.

  python tools/icons/bo_sua/chay_bo_sua.py [mã...] [--thu] [--ra THU_MUC] [--phan 0/3]
"""

import os
import sys

DAY = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [DAY, os.path.join(DAY, "..", "..", "models", "giap"), os.path.join(DAY, "..", "..", "models", "bac7")]

import icon_giap  # noqa: E402  (nạp bpy trước)
import bo_sua  # noqa: E402
import bpy  # noqa: E402
import chay as chay_giap  # noqa: E402

XOAY = (0, -14)  # quay mặt có miếng dán về phía máy ảnh


def lam(ma, ra):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    chay_giap.khoi7.NHE[0] = False
    chay_giap.khoi7.lam_lai()
    bo_sua.BO[int(ma[2])]("giap" if ma[1] == "g" else "mu")
    chay_giap.gop_du((0, 0, 0.6))
    icon_giap.chup(XOAY, os.path.join(ra, ma + ".png"))
    print("xong", ma, flush=True)


if __name__ == "__main__":
    icon_giap.lenh([f"s{k}{i}" for i in bo_sua.BO for k in "gm"], lam, "bo-sua")
