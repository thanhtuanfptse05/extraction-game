"""Chụp icon kiểu B của 21 balo từ bản đủ chi tiết của chính công thức dựng model (khung: docs/design/model/khung-icon.md).

  python tools/models/balo/icon_balo.py [mã...] [--thu] [--ra THU_MUC] [--phan 0/3]

Balo để riêng, quai cong ra sau (balo.RIENG), mặt ngoài của túi quay về máy ảnh.
"""

import os
import sys

DAY = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [DAY, os.path.join(DAY, "..", "giap")]

import icon_giap  # noqa: E402  (nạp bpy trước)
import balo  # noqa: E402
import bpy  # noqa: E402
import chay  # noqa: E402
import chay_balo  # noqa: E402

XOAY = (-4, 186)


def lam(ma, ra):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    chay.khoi7.NHE[0] = False
    chay_balo.lap(ma, rieng=True)
    chay.gop_du(chay_balo.GOC)
    icon_giap.chup(XOAY, os.path.join(ra, ma + ".png"))
    print("xong", ma, flush=True)


if __name__ == "__main__":
    icon_giap.lenh(list(balo.BO), lam, "balo")
