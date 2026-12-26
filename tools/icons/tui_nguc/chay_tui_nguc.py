"""Chụp icon kiểu B của túi đeo ngực (khung: docs/design/model/khung-icon.md).

  python tools/icons/tui_nguc/chay_tui_nguc.py [mã...] [--thu] [--ra THU_MUC] [--phan 0/3]
"""

import os
import sys

DAY = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [DAY, os.path.join(DAY, "..", "..", "models", "giap"), os.path.join(DAY, "..", "..", "models", "bac7")]

import icon_giap  # noqa: E402  (nạp bpy trước)
import bpy  # noqa: E402
import chay as chay_giap  # noqa: E402
import tui_nguc  # noqa: E402

XOAY = (-6, 4)


def lam(ma, ra):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    chay_giap.khoi7.NHE[0] = False
    chay_giap.khoi7.lam_lai()
    tui_nguc.BO[ma]["f"]()
    chay_giap.gop_du((0, 0, 3))
    icon_giap.chup(tui_nguc.BO[ma].get("xoay", XOAY), os.path.join(ra, ma + ".png"))
    print("xong", ma, flush=True)


if __name__ == "__main__":
    icon_giap.lenh(list(tui_nguc.BO), lam, "tui-nguc")
