"""Dựng hình và chụp icon kiểu B cho đồ sưu tầm chưa có model (GĐ4, nhóm 1; Tuán duyệt icon 24/12).

  python tools/icons/do_suu_tam/chay.py yt nl26 [--thu] [--ra THU_MUC] [--phan 0/4]

Nhận mã món (nl26) hoặc mã loại (dt yt dc gd mn tb nl), không nhận gì thì làm hết. --thu chụp nhỏ để xem nhanh,
--phan i/n chia việc cho nhiều tiến trình. Cần Blender hoặc gói pip `bpy`, và Pillow.
Hình chỉ dựng cho icon, không phải model dùng trong game. 16 món đã có model thì icon chụp từ tệp .blend của model
bằng tools/icons/icon.py. Khung phong cách: docs/design/model/khung-icon.md.
"""

import argparse
import glob
import importlib
import math
import os
import sys
import tempfile
import traceback

DAY = os.path.dirname(os.path.abspath(__file__))
GOC = os.path.abspath(os.path.join(DAY, "..", "..", ".."))
sys.path[:0] = [os.path.dirname(DAY), DAY]

import bpy  # noqa: E402
import icon  # noqa: E402
import khoi  # noqa: E402
from mathutils import Matrix  # noqa: E402


def xoay(do, truc):
    return Matrix.Rotation(math.radians(do), 4, truc)


def chup(ma, ra):
    dung, goc = khoi.ITEMS[ma]
    khoi.reset()
    dung()
    m = xoay(goc["tilt"], "X") @ xoay(goc["rz"], "Z") @ xoay(goc["ry"], "Y") @ xoay(goc["rx"], "X")
    for o in bpy.data.objects:
        o.matrix_world = m @ o.matrix_world
    bpy.ops.preferences.addon_enable(module="cycles")
    bpy.context.view_layer.update()
    with tempfile.TemporaryDirectory() as tam:
        r = icon.place_camera()
        icon.place_light()
        icon.render_layers(tam, r)
        icon.compose(tam, os.path.join(ra, ma + ".png"))


def main():
    p = argparse.ArgumentParser()
    p.add_argument("ma", nargs="*")
    p.add_argument("--thu", action="store_true")
    p.add_argument("--ra", default=os.path.join(GOC, "assets", "export", "icons", "do-suu-tam"))
    p.add_argument("--phan", default="0/1")
    a = p.parse_args()
    if a.thu:
        icon.OUTLINE = icon.OUTLINE * 320 / icon.RENDER_PX
        icon.RENDER_PX = 320
    os.makedirs(a.ra, exist_ok=True)
    for f in sorted(glob.glob(os.path.join(DAY, "mon_*.py"))):
        importlib.import_module(os.path.basename(f)[:-3])
    chon = [k for k in khoi.ITEMS if not a.ma or any(k == x or (x.isalpha() and k.startswith(x)) for x in a.ma)]
    if not chon:
        sys.exit("Không có công thức cho: " + " ".join(a.ma) + " (món lấy icon từ model có sẵn thì dùng tools/icons/icon.py)")
    i, n = map(int, a.phan.split("/"))
    loi = 0
    for ma in chon[i::n]:
        try:
            chup(ma, a.ra)
            print("xong", ma, flush=True)
        except Exception:
            loi += 1
            print("LỖI", ma, traceback.format_exc()[-600:], flush=True)
    sys.exit(1 if loi else 0)


if __name__ == "__main__":
    main()
