"""Chụp 11 NPC căn cứ. python tools/models/npc/chup.py [mã...] [--ra THU_MUC] [--thu]
Ra <mã>-truoc.png, <mã>-sau.png và in số tam giác bản đủ chi tiết."""

import argparse
import os

import npc as N  # noqa: I001  (nạp bpy qua nguoi)
import npc_nen  # noqa: F401  (thêm N12 đến N31)
import npc_dan  # noqa: F401  (thêm N32 đến N41)
import bpy
import dung
import numpy as np
from khoi7 import VO, lam_lai
from mathutils import Vector

DAY_VIEN = 0.022


def vat_lieu():
    m = bpy.data.materials.new("mau")
    m.use_nodes = True
    t = m.node_tree
    b = next(x for x in t.nodes if x.type == "BSDF_PRINCIPLED")
    c, s = t.nodes.new("ShaderNodeVertexColor"), t.nodes.new("ShaderNodeVertexColor")
    c.layer_name, s.layer_name = "mau", "chat"
    t.links.new(c.outputs[0], b.inputs["Base Color"])
    t.links.new(c.outputs[0], b.inputs["Emission Color"])
    r = t.nodes.new("ShaderNodeSeparateColor")
    t.links.new(s.outputs[0], r.inputs[0])
    t.links.new(r.outputs[0], b.inputs["Roughness"])
    t.links.new(r.outputs[1], b.inputs["Metallic"])
    t.links.new(r.outputs[2], b.inputs["Emission Strength"])
    v = bpy.data.materials.new("vien")
    v.use_nodes = True
    t = v.node_tree
    t.nodes.clear()
    ra, tr, em = (t.nodes.new("ShaderNode" + x) for x in ("OutputMaterial", "BsdfTransparent", "Emission"))
    em.inputs[0].default_value = (0.012, 0.014, 0.025, 1)
    g, lp, mx, tr2 = (t.nodes.new("ShaderNode" + x) for x in ("NewGeometry", "LightPath", "MixShader", "Math"))
    tr2.operation = "MULTIPLY"
    nb = t.nodes.new("ShaderNodeMath")
    nb.operation = "SUBTRACT"
    nb.inputs[0].default_value = 1
    t.links.new(g.outputs["Backfacing"], nb.inputs[1])
    t.links.new(nb.outputs[0], tr2.inputs[0])
    t.links.new(lp.outputs["Is Camera Ray"], tr2.inputs[1])
    t.links.new(tr2.outputs[0], mx.inputs[0])
    t.links.new(tr.outputs[0], mx.inputs[1])
    t.links.new(em.outputs[0], mx.inputs[2])
    t.links.new(mx.outputs[0], ra.inputs[0])
    return m, v


CHAT = {"k": (0.38, 0.45, 0), "b": (0.4, 0, 0), "x": (0.95, 0, 0), "*": (0.5, 0, 1)}


def luoi(mm, mv):
    tong = 0
    for v in VO:
        me = bpy.data.meshes.new("v")
        me.from_pydata(v["dinh"], [], v["mat"])
        a, c = me.color_attributes.new("mau", "FLOAT_COLOR", "CORNER"), me.color_attributes.new("chat", "FLOAT_COLOR", "CORNER")
        mau, chat = [], []
        for h in v["mau"]:
            k = "*" if h.endswith("*") else h.partition("/")[2]
            mau += [(*dung.tuyen(h[:6]), 1)] * 3
            chat += [(*CHAT.get(k, (0.7, 0, 0)), 1)] * 3
        a.data.foreach_set("color", np.array(mau, np.float32).ravel())
        c.data.foreach_set("color", np.array(chat, np.float32).ravel())
        me.materials.append(mm)
        o = bpy.data.objects.new("v", me)
        bpy.context.collection.objects.link(o)
        me.shade_smooth()
        me.set_sharp_from_angle(angle=np.radians(v["goc_min"]))
        tong += len(v["mat"])
        if v["vien"]:
            n = [Vector(q.vector) for q in me.vertex_normals]
            m2 = bpy.data.meshes.new("vien")
            m2.from_pydata([p + q * DAY_VIEN for p, q in zip(v["dinh"], n)], [], [f[::-1] for f in v["mat"]])
            m2.materials.append(mv)
            bpy.context.collection.objects.link(bpy.data.objects.new("vien", m2))
    return tong


def canh(thu):
    s = bpy.context.scene
    s.render.engine = "CYCLES"
    s.cycles.samples = 12 if thu else 14
    s.cycles.use_denoising = True
    s.cycles.max_bounces, s.cycles.transparent_max_bounces = 3, 24
    s.render.film_transparent = True
    s.view_settings.view_transform = "Standard"
    s.render.resolution_x, s.render.resolution_y = (420, 540) if thu else (700, 900)
    w = bpy.data.worlds.new("w")
    s.world = w
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.72, 0.8, 1, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.62
    d = bpy.data.objects.new("nang", bpy.data.lights.new("nang", "SUN"))
    d.data.energy, d.data.angle, d.data.color = 2.5, 0.05, (1, 0.94, 0.84)
    s.collection.objects.link(d)
    c = bpy.data.objects.new("may", bpy.data.cameras.new("may"))
    s.collection.objects.link(c)
    s.camera = c
    c.data.type, c.data.ortho_scale = "PERSP", 1
    c.data.lens = 70
    return d, c


def nhin(c, d, goc, xa=15.5, tam=(0, 0, 2.95)):
    g = np.radians(goc)
    h = Vector((np.sin(g), -np.cos(g), 0.2)).normalized()
    c.location = Vector(tam) + h * xa
    c.rotation_euler = h.to_track_quat("Z", "Y").to_euler()
    g2 = g - 0.75
    d.rotation_euler = Vector((np.sin(g2), -np.cos(g2), 1.15)).to_track_quat("Z", "Y").to_euler()


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("ma", nargs="*")
    p.add_argument("--ra", default="/tmp/npc")
    p.add_argument("--thu", action="store_true")
    p.add_argument("--truoc", action="store_true", help="chỉ chụp mặt trước")
    a = p.parse_args()
    for ma in a.ma or N.NPC:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.preferences.addon_enable(module="cycles")
        lam_lai()
        N.NPC[ma][1]()
        mm, mv = vat_lieu()
        n = luoi(mm, mv)
        d, c = canh(a.thu)
        for ten, goc in (("truoc", 24), ("sau", 204))[: 1 if a.truoc else 2]:
            nhin(c, d, goc, **({"xa": 19.5, "tam": (0, 0, 3.9)} if ma.startswith("n32") else {}))  # bố cõng con cao hơn khung thường
            bpy.context.scene.render.filepath = os.path.join(a.ra, f"{ma}-{ten}.png")
            bpy.ops.render.render(write_still=True)
        print("XONG", ma, N.NPC[ma][0], "tam giác", n, flush=True)
