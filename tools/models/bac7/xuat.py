"""Ghép dữ liệu dung.py thành tệp .glb: mỗi phần chuyển động một nút, gốc đặt đúng khớp, ảnh màu nhúng sẵn.

  python tools/models/bac7/xuat.py [mã...] --mon THU_MUC --ra THU_MUC

--mon: nơi dung.py --nhe ghi <mã>.json, <mã>-mau.png, <mã>-chat.png. Đơn vị stud (1 đơn vị = 1 stud).
Màn hình xuất ra tấm phẳng tối; hình trên màn do code vẽ lúc chạy.
"""

import argparse
import json
import os
import sys
import tempfile

import bpy
import numpy as np
from PIL import Image

DAY = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, DAY)
import khoi7  # noqa: E402
import mon7  # noqa: E402, F401


def tuyen(h):
    return [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in (int(h[i : i + 2], 16) / 255 for i in (0, 2, 4))]


def vat_lieu(ten, loai, mau, anh=None, chat=None):
    m = bpy.data.materials.new(ten)
    m.use_nodes = True
    m.use_backface_culling = loai != "kinh"
    t = m.node_tree
    b = next(n for n in t.nodes if n.type == "BSDF_PRINCIPLED")
    if loai == "than":
        i, c, s = t.nodes.new("ShaderNodeTexImage"), t.nodes.new("ShaderNodeTexImage"), t.nodes.new("ShaderNodeSeparateColor")
        i.image, c.image = anh, chat
        c.image.colorspace_settings.name = "Non-Color"
        t.links.new(i.outputs[0], b.inputs["Base Color"])
        t.links.new(c.outputs[0], s.inputs[0])
        t.links.new(s.outputs[1], b.inputs["Roughness"])
        t.links.new(s.outputs[2], b.inputs["Metallic"])
        return m
    c = (*tuyen(mau), 1)
    b.inputs["Base Color"].default_value = c
    b.inputs["Roughness"].default_value = {"vien": 1.0, "kinh": 0.05}.get(loai, 0.5)
    if loai == "sang":
        b.inputs["Emission Color"].default_value = c
        b.inputs["Emission Strength"].default_value = 1.0
    if loai == "kinh":
        b.inputs["Alpha"].default_value = 0.15
    return m


def xuat(ma, mon, ra):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    with open(os.path.join(mon, ma + ".json")) as f:
        d = json.load(f)
    anh = bpy.data.images.load(os.path.join(mon, ma + "-mau.png"))
    nho = os.path.join(tempfile.mkdtemp(), ma + "-chat.png")
    Image.open(os.path.join(mon, ma + "-chat.png")).convert("RGB").resize((512, 512), Image.BOX).save(nho)
    chat = bpy.data.images.load(nho)
    than, goc = vat_lieu("Than", "than", "", anh, chat), {}
    ten_mon = khoi7.MON[ma][1]["ten"]
    cha = bpy.data.objects.new(ten_mon, None)
    bpy.context.collection.objects.link(cha)
    for ten, k in d["khop"].items():
        o = bpy.data.objects.new("Khop_" + ten, None)
        bpy.context.collection.objects.link(o)
        g0 = d["khop"][k["cha"]]["goc"] if k["cha"] else (0, 0, 0)
        o.parent = goc[k["cha"]] if k["cha"] else cha
        o.location = [a - b for a, b in zip(k["goc"], g0)]
        if "truc" in k:
            o["truc"] = k["truc"]
        goc[ten] = o
    vl = {}
    for ten, q in d["manh"].items():
        me = bpy.data.meshes.new(ten)
        p, i = np.array(q["p"], np.float64).reshape(-1, 3) / 2e4, np.array(q["i"]).reshape(-1, 3)
        me.from_pydata(p.tolist(), [], i.tolist())
        if "u" in q:
            u = np.array(q["u"], np.float64).reshape(-1, 2) / 8192
            me.uv_layers.new(name="UV").data.foreach_set("uv", u[i.ravel()].ravel())
        if "n" in q:
            n = np.array(q["n"], np.float64).reshape(-1, 3)
            n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
            me.normals_split_custom_set(n[i.ravel()].tolist())
        loai = q["loai"]
        mau = "10151F" if loai == "man" else (q["mau"] or "FFFFFF")[:6]
        if loai != "than" and (loai, mau) not in vl:
            vl[loai, mau] = vat_lieu(f"{loai}_{mau}", loai, mau)
        me.materials.append(than if loai == "than" else vl[loai, mau])
        o = bpy.data.objects.new(ten, me)
        bpy.context.collection.objects.link(o)
        o.parent = goc[ten.split("_")[0]]
    tep = os.path.join(ra, f"{ma}-{ten_mon}.glb")
    bpy.ops.export_scene.gltf(filepath=tep, export_format="GLB", export_extras=True, export_animations=False, export_image_format="AUTO")
    return tep


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("ma", nargs="*")
    p.add_argument("--mon", default="/tmp/bac7")
    p.add_argument("--ra", required=True)
    a = p.parse_args()
    os.makedirs(a.ra, exist_ok=True)
    for ma in a.ma or khoi7.MON:
        t = xuat(ma, a.mon, a.ra)
        print("XONG", t, round(os.path.getsize(t) / 1e6, 2), "MB", flush=True)
