"""Icon kiểu B cho nhóm đồ tiêu hao (GĐ4, nhóm 2, D-112). Mã và tên món: Danh mục đồ tiêu hao.

  python tools/icons/do_tieu_hao/chay.py [ct10 ts ...] [--thu] [--ra THU_MUC] [--phan 0/4]

Món đã có model thì chụp từ tệp .blend (bảng MODEL, kèm phần bỏ đi và chỗ đổi màu); món chưa có thì dựng hình bằng
công thức trong mon_th.py. Bộ khối và các tham số dùng chung với tools/icons/do_suu_tam. Khung phong cách:
docs/design/model/khung-icon.md.
"""

import argparse
import os
import sys
import tempfile
import traceback

import numpy as np
from PIL import Image
from scipy import ndimage as nd

DAY = os.path.dirname(os.path.abspath(__file__))
GOC = os.path.abspath(os.path.join(DAY, "..", "..", ".."))
sys.path[:0] = [DAY, os.path.dirname(DAY), os.path.join(os.path.dirname(DAY), "do_suu_tam")]

import bpy  # noqa: E402
import icon  # noqa: E402
import khoi  # noqa: E402
import mon_th  # noqa: E402, F401
from mathutils import Matrix, Vector  # noqa: E402

KHO = os.path.join(GOC, "assets", "models", "Model Game")
# mã: (thư mục model, đầu tên các phần bỏ đi, cách đổi màu)
MODEL = {
    "ct1": ("medical/Gauze", None, "thap_xanh"),
    "ct2": ("medical/Splint", None, None),
    "ct4": ("medical/FirstAidPouch", None, "thap_xanh"),
    "ct6": ("medical/LargeFirstAidBag", None, "thap_xanh"),
    "ct7": ("medical/FirstAidBox", None, None),
    "ct8": ("medical/OrthopedicKit", None, None),
    "ct11": ("medical/TraumaKit", None, "thap_xanh_het"),
    "ct13": ("medical/AdvancedAidCase", None, None),
    "ct14": ("medical/RecoveryKit", None, None),
    "ct15": ("medical/ComprehensiveKit", None, None),
    "da5": ("food/InstantNoodles", None, None),
    "da6": ("food/Chocolate", None, None),
    "da8": ("food/CannedFish", None, None),
    "da9": ("food/CannedMeat", None, None),
    "da10": ("food/GrilledSkewers", None, None),
    "nu4": ("drink/MilkCarton", None, None),
    "nu6": ("drink/EnergyDrink", None, None),
}
XANH = np.array([52, 168, 96], np.float32)  # màu chữ thập thay cho đỏ


def thap_xanh(anh, can_nen_sang=True):
    """Chữ thập đỏ nằm trên nền sáng đổi sang xanh lá. Mảng đỏ khác (vỏ túi) giữ nguyên."""
    a = np.asarray(anh).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    do = (r > 120) & (r - np.maximum(g, b) > 70) & (a[..., 3] > 200)
    sang = (np.minimum(np.minimum(r, g), b) > 150) & (a[..., 3] > 200)
    nhan, n = nd.label(do)
    for i in range(1, n + 1):
        m = nhan == i
        if not 60 < m.sum() < 9000:
            continue
        vien = nd.binary_dilation(m, iterations=9) & ~nd.binary_dilation(m, iterations=5)
        if can_nen_sang and sang[vien].mean() < 0.7:
            continue
        vung = nd.binary_dilation(m, iterations=4)
        dam = np.clip((r - np.maximum(g, b)) / np.percentile((r - np.maximum(g, b))[m], 60), 0, 1) * vung
        bong = np.clip(r / np.percentile(r[m], 80), 0.5, 1.1)[..., None]
        k = dam[..., None]
        a[..., :3] = a[..., :3] * (1 - k) + XANH * bong * k
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")


DOI = {"thap_xanh": thap_xanh, "thap_xanh_het": lambda a: thap_xanh(a, False)}


def nam_cheo(goc, xoay):
    """Đặt trục dài của món nằm chéo trên khung hình, mặt trước nhìn về máy ảnh, đầu trên hơi ngả tới."""
    v = icon.VIEW
    phai = Vector((-v.y, v.x, 0)).normalized()
    len_ = v.cross(phai)
    g = np.radians(goc)
    z = (phai * np.cos(g) + len_ * np.sin(g) + v * 0.22).normalized()
    y = -(v - z * v.dot(z)).normalized()
    x = y.cross(z)
    return Matrix((x, y, z)).transposed().to_4x4() @ Matrix.Rotation(np.radians(xoay), 4, "Z")


def chup(tam, tep):
    bpy.context.view_layer.update()
    r = icon.place_camera()
    icon.place_light()
    icon.render_layers(tam, r)
    icon.compose(tam, tep)


def lam(ma, ra):
    tep = os.path.join(ra, ma + ".png")
    doi = None
    with tempfile.TemporaryDirectory() as tam:
        if ma in MODEL:
            thu_muc, bo, doi = MODEL[ma]
            icon.open_model(os.path.join(KHO, thu_muc, os.path.basename(thu_muc) + ".blend"), 0)
            for o in list(bpy.data.objects):
                if bo and o.name.startswith(bo):
                    bpy.data.objects.remove(o)
        else:
            dung, goc = khoi.ITEMS[ma]
            khoi.reset()
            dung()
            m = Matrix()
            if ma in mon_th.NAM:
                m = nam_cheo(*mon_th.NAM[ma])
            for ten, truc in (("tilt", "X"), ("rz", "Z"), ("ry", "Y"), ("rx", "X")):
                m = m @ Matrix.Rotation(np.radians(goc[ten]), 4, truc)
            for o in bpy.data.objects:
                o.matrix_world = m @ o.matrix_world
            bpy.ops.preferences.addon_enable(module="cycles")
        chup(tam, tep)
    if doi:
        DOI[doi](Image.open(tep).convert("RGBA")).save(tep)


def main():
    p = argparse.ArgumentParser()
    p.add_argument("ma", nargs="*")
    p.add_argument("--thu", action="store_true", help="chụp nhỏ để xem nhanh")
    p.add_argument("--ra", default=os.path.join(GOC, "assets", "export", "icons", "do-tieu-hao"))
    p.add_argument("--phan", default="0/1", help="chia việc cho nhiều tiến trình, ví dụ 0/4")
    a = p.parse_args()
    if a.thu:
        icon.OUTLINE = icon.OUTLINE * 320 / icon.RENDER_PX
        icon.RENDER_PX = 320
    os.makedirs(a.ra, exist_ok=True)
    het = [*MODEL, *khoi.ITEMS]
    chon = [k for k in het if not a.ma or any(k == x or (x.isalpha() and k.startswith(x)) for x in a.ma)]
    if not chon:
        sys.exit("Không có món nào khớp: " + " ".join(a.ma))
    i, n = map(int, a.phan.split("/"))
    loi = 0
    for ma in chon[i::n]:
        try:
            lam(ma, a.ra)
            print("xong", ma, flush=True)
        except Exception:
            loi += 1
            print("LỖI", ma, traceback.format_exc()[-700:], flush=True)
    sys.exit(1 if loi else 0)


if __name__ == "__main__":
    main()
