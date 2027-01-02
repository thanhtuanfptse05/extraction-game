"""Dựng ảnh từ tệp .glb của NPC, đúng thứ game nhận (ảnh màu đã nướng, khớp đã tách).

  python tools/models/npc/quay.py n01 [n02...] --ra THU_MUC [--dong DONG_TAC.json] [--buoc 1]

Không --dong: <mã>-truoc.png và <mã>-sau.png. Có --dong (tệp của dong_tac.luau): <mã>-000.png, <mã>-001.png...
"""

import argparse
import json
import math
import os

import chup  # nạp bpy và đường dẫn
import bpy
from mathutils import Matrix

GLB = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../assets/export/npc")


def xoay(g):
    """CFrame.Angles của Roblox (x phải, y lên, z sau) viết theo trục Blender (x trái, y sau, z lên)."""
    r = Matrix.Rotation
    return r(math.radians(-g["x"]), 4, "X") @ r(math.radians(g["y"]), 4, "Z") @ r(math.radians(g["z"]), 4, "Y")


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("ma", nargs="+")
    p.add_argument("--ra", required=True)
    p.add_argument("--dong")
    p.add_argument("--glb", default=GLB)
    p.add_argument("--goc", type=float, default=24)
    p.add_argument("--thu", action="store_true", help="ảnh nhỏ, nhanh")
    a = p.parse_args()
    for ma in a.ma:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.preferences.addon_enable(module="cycles")
        bpy.ops.import_scene.gltf(filepath=os.path.join(a.glb, ma + ".glb"))
        _, vien = chup.vat_lieu()
        for o in bpy.data.objects:
            if o.type == "MESH" and o.name.endswith("_Vien"):
                o.data.materials.clear()
                o.data.materials.append(vien)
        d, c = chup.canh(a.thu)
        s = bpy.context.scene
        if not a.dong:
            for ten, goc in (("truoc", 24), ("sau", 204)):
                chup.nhin(c, d, goc)
                s.render.filepath = os.path.join(a.ra, f"{ma}-{ten}.png")
                bpy.ops.render.render(write_still=True)
            continue
        s.render.resolution_x, s.render.resolution_y, s.cycles.samples = 240, 304, 4
        s.render.use_persistent_data = True
        s.render.film_transparent = False
        chup.nhin(c, d, a.goc, 16.5)
        goc0 = {o.name[5:]: o.matrix_basis.copy() for o in bpy.data.objects if o.name.startswith("Khop_")}
        with open(a.dong, encoding="utf-8") as f:
            khung = json.load(f)[ma]
        goc_re = {o: o.location.z for o in bpy.data.objects if o.parent is None and o.type in ("EMPTY", "MESH") and (o.children or o.name.startswith("Khop_"))}
        for i, tu in enumerate(khung):
            ha = tu.pop("ha", 0)
            for o, z in goc_re.items():
                o.location.z = z + ha
            for ten, g in tu.items():
                bpy.data.objects["Khop_" + ten].matrix_basis = goc0[ten] @ xoay(g)
            s.render.filepath = os.path.join(a.ra, f"{ma}-{i:03d}.png")
            bpy.ops.render.render(write_still=True)
