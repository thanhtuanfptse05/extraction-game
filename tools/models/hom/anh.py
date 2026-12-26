"""Chụp hòm từ <mã>.json do dung.py ghi, vẽ như Roblox vẽ: không thấy mặt sau, màu theo góc mặt.

  python3 anh.py <thư mục json> <thư mục ảnh> <mã,mã> [0,1]     0 đóng, 1 mở
Biến môi trường: PX, SPP, AZ (góc nhìn ngang), EL (góc nhìn xuống), KHUNG (bề rộng khung, stud), CAO (tâm khung, stud), THE (mã thẻ gắn lên hòm).
"""
import json
import math
import os
import sys

if os.environ.get("BPY_DIR"):
    sys.path.insert(0, os.environ["BPY_DIR"])
import bpy  # noqa: E402
import bmesh  # noqa: E402
from mathutils import Euler, Matrix, Vector  # noqa: E402

E = os.environ.get


def tuyen(c):
    return [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c]


def chat(loai):
    M = bpy.data.materials.new(loai)
    M.use_nodes = True
    t = M.node_tree
    t.nodes.clear()
    ra, tron, thau = t.nodes.new("ShaderNodeOutputMaterial"), t.nodes.new("ShaderNodeMixShader"), t.nodes.new("ShaderNodeBsdfTransparent")
    g, mau = t.nodes.new("ShaderNodeNewGeometry"), t.nodes.new("ShaderNodeVertexColor")
    mau.layer_name = "Col"
    if loai in ("sang", "vien", "toi"):
        s = t.nodes.new("ShaderNodeEmission")
        s.inputs[1].default_value = 1.25 if loai == "sang" else 1
        t.links.new(mau.outputs[0], s.inputs[0])
    else:
        s = t.nodes.new("ShaderNodeBsdfPrincipled")
        s.inputs["Roughness"].default_value = 0.1 if loai == "kinh" else 0.6
        s.inputs["Specular IOR Level"].default_value = 0.25
        s.inputs["Alpha"].default_value = 0.3 if loai == "kinh" else 1
        t.links.new(mau.outputs[0], s.inputs["Base Color"])
    t.links.new(g.outputs["Backfacing"], tron.inputs[0])
    t.links.new(s.outputs[0], tron.inputs[1])
    t.links.new(thau.outputs[0], tron.inputs[2])
    t.links.new(tron.outputs[0], ra.inputs[0])
    return M


def luoi(ten, q):
    """Lưới có cạnh sắc theo ngưỡng góc của từng khối."""
    me = bpy.data.meshes.new(ten)
    me.from_pydata([Vector(p) for p in q["p"]], [], q["f"])
    c = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
    for p, m in zip(me.polygons, q["c"]):
        p.use_smooth = True
        for k, i in enumerate(p.loop_indices):
            c.data[i].color = (*tuyen(m[k]), 1)
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.verts.ensure_lookup_table()
    for e in bm.edges:
        e.smooth = len(e.link_faces) == 2 and e.calc_face_angle(4) < math.radians(q["nhan"][e.verts[0].index])
    bm.to_mesh(me)
    bm.free()
    return me


def goc_phan(ten):
    return ten.split("_")[0]


def mo_ra(k):
    m = Matrix.Identity(4)
    if k["truc"]:
        g = Vector(k["goc"])
        m = Matrix.Translation(g) @ Matrix.Rotation(math.radians(k["mo"]), 4, Vector(k["truc"])) @ Matrix.Translation(-g)
    return Matrix.Translation(k["truot"]) @ m if k["truot"] else m


def dat(d, mo, col):
    chats = {k: bpy.data.materials.get(k) or chat(k) for k in ("than", "sang", "kinh", "vien", "toi")}
    for ten, q in d["manh"].items():
        if d["cap"] and mo == (ten.split("_")[0] in ("Dong", "VienDong")):  # đóng: bản gộp; mở: từng phần
            continue
        me = luoi(ten, q)
        me.materials.append(chats[q["loai"]])
        o = bpy.data.objects.new(ten, me)
        col.objects.link(o)
        k = d["khop"].get(goc_phan(ten))
        if mo and k:
            o.matrix_world = mo_ra(k)
        if q["loai"] in ("vien", "toi"):
            for a in ("visible_shadow", "visible_diffuse", "visible_glossy", "visible_transmission"):
                setattr(o, a, False)


def gan_the(d, vao, ma_the, mo, col):
    c = d["cho_the"]
    t = json.load(open(os.path.join(vao, ma_the + ".json"), encoding="utf-8"))
    m = Matrix.Translation(c["goc"]) @ Euler([math.radians(a) for a in c["xoay"]]).to_matrix().to_4x4() @ Matrix.Scale(c["s"], 4)
    k = d["khop"].get(c["phan"])
    truoc = set(col.objects)
    dat(t, False, col)
    for o in set(col.objects) - truoc:
        o.matrix_world = (mo_ra(k) if mo and k else Matrix.Identity(4)) @ m


def canh():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    bpy.ops.preferences.addon_enable(module="cycles")
    s.render.engine, s.cycles.device = "CYCLES", "CPU"
    s.cycles.samples, s.cycles.use_denoising = int(E("SPP", "24")), True
    s.cycles.transparent_max_bounces, s.cycles.max_bounces = 32, 3
    s.render.film_transparent, s.view_settings.view_transform = True, "Standard"
    s.render.resolution_x = s.render.resolution_y = int(E("PX", "640"))
    s.render.threads_mode, s.render.threads = "FIXED", 1
    w = s.world = bpy.data.worlds.new("w")
    w.use_nodes = True
    n = w.node_tree.nodes["Background"]
    n.inputs[0].default_value, n.inputs[1].default_value = (0.78, 0.85, 1, 1), 0.7
    for r, e, c, a in (((50, 0, -52), 2.4, (1, 0.95, 0.86), 0.12), ((60, 0, 120), 0.7, (0.7, 0.85, 1), 0.3)):
        den = bpy.data.lights.new("l", "SUN")
        den.energy, den.color, den.angle = e, c, a
        o = bpy.data.objects.new("l", den)
        o.rotation_euler = [math.radians(v) for v in r]
        s.collection.objects.link(o)
    cm = bpy.data.cameras.new("c")
    cm.type, cm.ortho_scale = "ORTHO", float(E("KHUNG", "8.1"))
    o = bpy.data.objects.new("c", cm)
    s.collection.objects.link(o)
    s.camera = o
    az, el = math.radians(float(E("AZ", "-28"))), math.radians(float(E("EL", "26")))
    h = Vector((-math.sin(az) * math.cos(el), -math.cos(az) * math.cos(el), math.sin(el)))
    o.location = Vector((0, 0, float(E("CAO", "2.1")))) + h * 40
    o.rotation_euler = (-h).to_track_quat("-Z", "Y").to_euler()


if __name__ == "__main__":
    vao, ra, ds = sys.argv[1:4]
    for ma in ds.split(","):
        d = json.load(open(os.path.join(vao, ma + ".json"), encoding="utf-8"))
        for mo in (sys.argv[4] if len(sys.argv) > 4 else "0,1").split(","):
            canh()
            dat(d, mo == "1", bpy.context.scene.collection)
            if E("THE"):
                gan_the(d, vao, E("THE"), mo == "1", bpy.context.scene.collection)
            bpy.context.scene.render.filepath = os.path.join(ra, f"{ma}_{mo}.png")
            bpy.ops.render.render(write_still=True)
