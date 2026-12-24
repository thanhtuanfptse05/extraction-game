"""Chụp icon kiểu B của đồ bậc 7 từ chính model đã nướng màu.

  python tools/models/bac7/icon7.py <mã> --mon THU_MUC --dang THU_MUC --ra THU_MUC

--mon: nơi dung.py ghi <mã>.json và <mã>-mau.png. --dang: <mã>.json là ma trận từng phần ở tư thế chụp (mở nắp,
dựng chảo...) và <mã>-<màn>.png là hình trên màn, lấy từ máy diễn động tác. Kính bỏ qua để thấy bên trong.
"""

import argparse
import json
import os
import sys
import tempfile

import bpy
import numpy as np
from mathutils import Matrix

DAY = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.abspath(os.path.join(DAY, "..", "..", "icons")))
import icon  # noqa: E402

# xoay thêm trước khi chụp: (ngả quanh X, xoay quanh Z), độ
GOC = {"tb24": (14, 8), "gd29": (30, 4), "mn28": (14, 0), "mn29": (-24, 8), "dc31": (0, -14), "mn30": (4, 22), "yt28": (0, 18), "dc30": (0, 14), "dt30": (0, 10), "yt27": (0, 12), "tb25": (4, 14), "nl25": (0, 24), "nl26": (0, 0), "dt31": (6, 6)}


def vat_lieu(ten, anh=None, mau=None, sang=False):
    m = bpy.data.materials.new(ten)
    m.use_nodes = True
    t = m.node_tree
    b = next(n for n in t.nodes if n.type == "BSDF_PRINCIPLED")
    if anh:
        i = t.nodes.new("ShaderNodeTexImage")
        i.image = bpy.data.images.load(anh)
        t.links.new(i.outputs[0], b.inputs["Base Color"])
        if sang:
            t.links.new(i.outputs[0], b.inputs["Emission Color"])
    else:
        c = [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in (int(mau[k : k + 2], 16) / 255 for k in (0, 2, 4))]
        b.inputs["Base Color"].default_value = (*c, 1)
        b.inputs["Emission Color"].default_value = (*c, 1)
    b.inputs["Emission Strength"].default_value = 1 if sang else 0
    return m


def dung(ma, mon, dang):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    d = json.load(open(os.path.join(mon, ma + ".json")))
    tu_the = json.load(open(os.path.join(dang, ma + ".json")))
    than = vat_lieu("than", os.path.join(mon, ma + "-mau.png"))
    x, z = GOC.get(ma, (0, 0))
    xoay = Matrix.Rotation(np.radians(x), 4, "X") @ Matrix.Rotation(np.radians(z), 4, "Z")
    for ten, q in d["manh"].items():
        if q["loai"] in ("vien", "kinh"):
            continue
        p = np.array(q["p"], np.float64).reshape(-1, 3) / 2e4
        f = np.array(q["i"]).reshape(-1, 3)
        me = bpy.data.meshes.new(ten)
        me.from_pydata(p.tolist(), [], f.tolist())
        if "u" in q:
            u = np.array(q["u"], np.float32).reshape(-1, 2) / 8192
            me.uv_layers.new().data.foreach_set("uv", u[f.ravel()].ravel())
        if "n" in q:
            n = np.array(q["n"], np.float64).reshape(-1, 3) / 100
            me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
            me.normals_split_custom_set_from_vertices((n / np.maximum(1e-6, np.linalg.norm(n, axis=1, keepdims=True))).tolist())
        if q["loai"] == "than":
            m = than
        elif q["loai"] == "man":
            m = vat_lieu(ten, os.path.join(dang, f"{ma}-{ten.split('_Man_')[1]}.png"), sang=True)
        else:
            m = vat_lieu(ten, mau=q["mau"], sang=True)
        me.materials.append(m)
        o = bpy.data.objects.new(ten, me)
        bpy.context.collection.objects.link(o)
        o.matrix_world = xoay @ Matrix(np.array(tu_the[ten.split("_")[0]]).reshape(4, 4).T.tolist())


def main():
    p = argparse.ArgumentParser()
    p.add_argument("ma")
    for x in ("--mon", "--dang", "--ra"):
        p.add_argument(x, required=True)
    a = p.parse_args()
    dung(a.ma, a.mon, a.dang)
    bpy.ops.preferences.addon_enable(module="cycles")
    bpy.context.view_layer.update()
    with tempfile.TemporaryDirectory() as tam:
        r = icon.place_camera()
        icon.place_light()
        icon.render_layers(tam, r)
        icon.compose(tam, os.path.join(a.ra, a.ma + ".png"))
    print("xong", a.ma)


if __name__ == "__main__":
    main()
