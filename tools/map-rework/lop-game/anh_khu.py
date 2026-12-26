"""Ảnh từng khu nhìn thẳng từ trên xuống, bỏ mái nhà để thấy trong phòng, có hòm thật (chạy bằng python3 -I).

    python3 -I lop-game/anh_khu.py nen.npz dung.json lop_game.json <thư mục ra> [P01 P02 ...]

Ra <mã>.png và khung.json (tâm và cạnh từng ảnh) để ve_khu.py vẽ chỗ đứng lên.
"""
import glob
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "model"))
import duong_dan  # noqa: E402,F401
import hom_mau  # noqa: E402
import bpy  # noqa: E402
import numpy as np  # noqa: E402

MAI = ("roof_", "saw_roof", "truss", "gearbig")
DIEM = 1300


def main():
    nen, dung, lop, ra = sys.argv[1:5]
    ma = sys.argv[5:]
    os.makedirs(ra, exist_ok=True)
    lg = json.load(open(lop))
    khu = [n for n in lg["noi"] if n["loai"] in ("poi", "trai", "o") and (not ma or n["ma"] in ma)]
    khung = {}
    for n in khu:
        p = np.array([d for g in n["nhom"] for c in g["cho"] for d in c["diem"]] + [(h["x"], h["z"]) for h in n["hom"]])
        a, b = p.min(0), p.max(0)
        khung[n["ma"]] = [*((a + b) / 2).tolist(), float((b - a).max() + 44)]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    m = bpy.data.materials.new("ban_do")
    m.use_nodes = True
    at = m.node_tree.nodes.new("ShaderNodeVertexColor")
    at.layer_name = "Col"
    bs = m.node_tree.nodes["Principled BSDF"]
    bs.inputs["Roughness"].default_value = 1.0
    m.node_tree.links.new(at.outputs[0], bs.inputs["Base Color"])
    gan = lambda x, z, r: any(abs(x - kx) < k / 2 + r and abs(z - kz) < k / 2 + r for kx, kz, k in khung.values())  # noqa: E731
    D = np.load(nen)
    for ten in sorted({k.split("|")[0] for k in D.files}):
        v, t, c, o = (D["%s|%s" % (ten, k)] for k in "vtco")
        v = v + o
        if not gan((v[:, 0].min() + v[:, 0].max()) / 2, (v[:, 2].min() + v[:, 2].max()) / 2, 160):
            continue
        me = bpy.data.meshes.new(ten)
        me.from_pydata(np.stack([v[:, 0], -v[:, 2], v[:, 1]], 1).tolist(), [], t.tolist())
        ca = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
        ca.data.foreach_set("color_srgb", np.concatenate([np.repeat(c, 3, axis=0), np.ones((len(c) * 3, 1))], 1).astype(np.float32).ravel())
        me.materials.append(m)
        sc.collection.objects.link(bpy.data.objects.new(ten, me))
    kho = {}
    for f in sorted(glob.glob(os.path.join(os.environ["MAP_KIT_BLEND"], "*.blend"))):
        with bpy.data.libraries.load(f) as (x, y):
            y.objects = list(x.objects)
        for ob in y.objects:
            if ob is not None and ob.type == "MESH":
                kho.setdefault(ob.name.split(".")[0], ob.data)
    dl = json.load(open(dung))
    mon = [q for v in dl["phan"].values() for q in v if not q[0].startswith(MAI)]
    for m in hom_mau.MAU:  # hòm vẽ bằng khối bao
        me = bpy.data.meshes.new(m)
        v, t = hom_mau.khoi(m)
        me.from_pydata(v, [], t)
        kho[m] = me
    mon += [[h["ketmon"] if h.get("ung") else h["mon"], *(h["ket"] if h.get("ung") else (h["x"], h["z"])), h["rot"], h["y"]] for n in lg["noi"] for h in n["hom"]]
    for q in mon:
        if q[0] in kho and gan(q[1], q[2], 20):
            ob = bpy.data.objects.new(q[0], kho[q[0]])
            ob.location = (q[1], -q[2], q[4])
            ob.rotation_euler = (0, 0, math.radians(q[3]))
            if q[0] in dl.get("co", {}):
                ob.scale = (dl["co"][q[0]],) * 3
            if len(q) > 5:
                ob.scale = (1, q[5], 1)
            sc.collection.objects.link(ob)
    w = bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.72, 0.78, 0.88, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 1.25
    s = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN"))
    s.data.energy, s.data.angle = 1.8, math.radians(6)
    s.rotation_euler = (math.radians(24), 0, math.radians(35))
    sc.collection.objects.link(s)
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    cam.data.type, cam.data.clip_end = "ORTHO", 3000
    sc.render.engine, sc.cycles.samples, sc.cycles.use_denoising, sc.cycles.max_bounces = "CYCLES", 10, True, 2
    sc.view_settings.view_transform = "Standard"
    sc.render.resolution_x = sc.render.resolution_y = DIEM
    sc.render.image_settings.file_format = "PNG"
    sc.render.use_persistent_data = True
    for k, (x, z, canh) in khung.items():
        cam.location, cam.data.ortho_scale = (x, -z, 900), canh
        sc.render.filepath = os.path.join(ra, k + ".png")
        bpy.ops.render.render(write_still=True)
    json.dump(khung, open(os.path.join(ra, "khung_%s.json" % ("_".join(ma) or "ca")), "w"))


main()
