"""Icon kiểu B cho đồ ném và cận chiến (GĐ4, nhóm 4, D-127). Mã và tên món: Danh mục đồ ném và cận chiến.

  python tools/icons/do_nem/chay.py [nm2 cc ...] [--thu] [--ra THU_MUC]

Bộ khối dùng chung với tools/icons/do_suu_tam, chụp bằng tools/icons/icon.py. Khung: docs/design/model/khung-icon.md.
"""

import argparse
import os
import sys
import tempfile

import numpy as np

DAY = os.path.dirname(os.path.abspath(__file__))
GOC = os.path.abspath(os.path.join(DAY, "..", "..", ".."))
sys.path[:0] = [DAY, os.path.dirname(DAY), os.path.join(os.path.dirname(DAY), "do_suu_tam")]

import bpy  # noqa: E402
import icon  # noqa: E402
import khoi  # noqa: E402
import mon_nem  # noqa: E402, F401
from mathutils import Matrix  # noqa: E402


def lam(ma, ra):
    dung, goc = khoi.ITEMS[ma]
    khoi.reset()
    dung()
    m = Matrix()
    for ten, truc in (("tilt", "X"), ("rz", "Z"), ("ry", "Y"), ("rx", "X")):
        m = m @ Matrix.Rotation(np.radians(goc[ten]), 4, truc)
    for o in bpy.data.objects:
        o.matrix_world = m @ o.matrix_world
    bpy.ops.preferences.addon_enable(module="cycles")
    bpy.context.view_layer.update()
    r = icon.place_camera()
    icon.place_light()
    with tempfile.TemporaryDirectory() as tam:
        icon.render_layers(tam, r)
        icon.compose(tam, os.path.join(ra, ma + ".png"))


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("ma", nargs="*")
    p.add_argument("--thu", action="store_true", help="chụp nhỏ để xem nhanh")
    p.add_argument("--ra", default=os.path.join(GOC, "assets", "export", "icons", "do-nem"))
    a = p.parse_args()
    if a.thu:
        icon.OUTLINE = icon.OUTLINE * 320 / icon.RENDER_PX
        icon.RENDER_PX = 320
    os.makedirs(a.ra, exist_ok=True)
    chon = [k for k in khoi.ITEMS if not a.ma or any(k == x or (x.isalpha() and k.startswith(x)) for x in a.ma)]
    if not chon:
        sys.exit("Không có món nào khớp: " + " ".join(a.ma))
    for ma in chon:
        lam(ma, a.ra)
        print("xong", ma, flush=True)
