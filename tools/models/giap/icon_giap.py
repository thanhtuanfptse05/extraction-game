"""Chụp icon kiểu B của giáp và mũ từ bản đủ chi tiết của chính công thức dựng model (khung: docs/design/model/khung-icon.md).

  python tools/models/giap/icon_giap.py [mã...] [--thu] [--ra THU_MUC] [--phan 0/3]

Tên tệp: giap-<bộ>.png và mu-<bộ>.png, ví dụ giap-q4a.png. Dùng bản đủ thay cho ảnh nướng 1024 để nét chi tiết không nhòe.
"""

import argparse
import os
import sys
import tempfile

DAY = os.path.dirname(os.path.abspath(__file__))
GOC_REPO = os.path.abspath(os.path.join(DAY, "..", "..", ".."))
sys.path[:0] = [DAY, os.path.join(GOC_REPO, "tools", "icons")]

import chay  # noqa: E402  (nạp bpy trước)
import bpy  # noqa: E402
import icon  # noqa: E402
import numpy as np  # noqa: E402
import quan_su  # noqa: E402
from mathutils import Matrix, Vector  # noqa: E402

# xoay trước khi chụp: (ngả quanh X, xoay quanh Z), độ
XOAY = {"g": (-14, 6), "m": (4, 6)}
VAI_VAO = 0.34  # kéo giáp vai lại gần thân (không có tay ở giữa) để món to và gọn trong khung


def khep_vai(vo):
    for v in vo:
        if v["phan"] in ("VaiT", "VaiP"):
            q = -VAI_VAO if v["phan"] == "VaiT" else VAI_VAO
            v["dinh"] = [Vector((p[0] + q, p[1], p[2])) for p in v["dinh"]]


def lo(o, goc, huong, r):
    """Khoét giả lỗ cổ, lỗ tay: miếng tối có gờ nằm trên mặt ngoài, để nhìn ra cái áo chứ không ra cái hộp."""
    trung, diem, _, _ = o.ray_cast(Vector(goc), Vector(huong))
    if not trung:
        return
    quay = Vector(huong).to_track_quat("Z", "Y").to_matrix().to_4x4()
    for k, mau, day in ((1.0, (0.05, 0.055, 0.08, 1), 0.03), (0.86, (0.012, 0.013, 0.024, 1), 0.045)):
        bpy.ops.mesh.primitive_cylinder_add(vertices=40, radius=1, depth=2)
        c = bpy.context.object
        c.data.transform(Matrix.Translation(diem) @ quay @ Matrix.Diagonal((r[0] * k, r[1] * k, day, 1)))
        c.data.color_attributes.new("mau", "FLOAT_COLOR", "CORNER").data.foreach_set("color", mau * len(c.data.loops))


def chup(xoay, dich):
    """Chụp mọi lưới đang có trong cảnh (màu theo mặt) thành icon kiểu B ở tệp `dich`. xoay: (ngả quanh X, xoay quanh Z), độ."""
    # vật liệu nướng chỉ phát màu; đổi sang loại icon.py đọc được
    m = bpy.data.materials.new("mau")
    m.use_nodes = True
    t = m.node_tree
    n = t.nodes.new("ShaderNodeVertexColor")
    n.layer_name = "mau"
    b = next(x for x in t.nodes if x.type == "BSDF_PRINCIPLED")
    b.inputs["Emission Strength"].default_value = 0
    t.links.new(n.outputs[0], b.inputs["Base Color"])
    x, z = xoay
    for o in icon.meshes():
        o.data.materials.clear()
        o.data.materials.append(m)
        o.matrix_world = Matrix.Rotation(np.radians(x), 4, "X") @ Matrix.Rotation(np.radians(z), 4, "Z")
    bpy.ops.preferences.addon_enable(module="cycles")
    bpy.context.view_layer.update()
    with tempfile.TemporaryDirectory() as tam:
        r = icon.place_camera()
        icon.place_light()
        icon.render_layers(tam, r)
        icon.compose(tam, dich)


def lam(ma, ra):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    o = chay.ban_du(ma, khep_vai)
    if ma[-1] == "g":
        co_vai = "VaiT" in chay.khoi7.PHAN
        bpy.context.view_layer.update()
        lo(o, (0, 0, 3), (0, 0, -1), (0.5, 0.35) if co_vai else (0.4, 0.29))
        if ma == "q2g":  # áo hở sườn: đai hông và dây ngang cũng rỗng ở giữa
            for cao in (0.3, -0.45):
                lo(o, (0, 0, cao), (0, 0, -1), (0.84, 0.36))
        if not co_vai:
            for q in (-1, 1):
                lo(o, (3 * q, 0, 0.52), (-q, 0, 0), (0.3, 0.36))
    ten = ("giap-" if ma[-1] == "g" else "mu-") + ma[:-1] + ".png"
    chup(XOAY[ma[-1]], os.path.join(ra, ten))
    print("xong", ma, flush=True)


def lenh(danh_sach, lam, thu_muc):
    """Dòng lệnh chung: chạy lam(mã, thư mục ra) cho các mã được chọn."""
    p = argparse.ArgumentParser()
    p.add_argument("ma", nargs="*")
    p.add_argument("--thu", action="store_true", help="chụp nhỏ để xem nhanh")
    p.add_argument("--ra", default=os.path.join(GOC_REPO, "assets", "export", "icons", thu_muc))
    p.add_argument("--phan", default="0/1", help="chia việc cho nhiều tiến trình, ví dụ 0/3")
    a = p.parse_args()
    if a.thu:
        icon.OUTLINE = icon.OUTLINE * 320 / icon.RENDER_PX
        icon.RENDER_PX = 320
    os.makedirs(a.ra, exist_ok=True)
    i, n = map(int, a.phan.split("/"))
    for ma in (a.ma or danh_sach)[i::n]:
        lam(ma, a.ra)


if __name__ == "__main__":
    lenh([b + c for b in quan_su.BO for c in "gm"], lam, "giap-mu")
