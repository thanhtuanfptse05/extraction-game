"""Xuất mặt đất và mặt nước (nen.npz của nen_dat.py) thành .fbx để tải lên Roblox, hoặc vẽ ảnh xem trước.

    python3 -I nen_fbx.py nen.npz <thư mục ra>                              tệp .fbx từng ô và nen-moi.json
    python3 -I nen_fbx.py nen.npz <thư mục ra> --anh X Z CAO [X Z CAO ...]   ảnh nhìn chéo vào các điểm, kèm ảnh cả map
    blender -b --python nen_fbx.py -- nen.npz <thư mục ra>

Đặt ô trong Roblox: CFrame.new(tam) với tam trong nen-moi.json (tâm hộp bao, tọa độ thế giới của map).
"""
import json
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import duong_dan  # noqa: E402,F401
import bpy  # noqa: E402
import numpy as np  # noqa: E402
from mathutils import Matrix, Vector  # noqa: E402

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
D = np.load(args[0])
ra = args[1]
anh = [float(v) for v in args[args.index("--anh") + 1:]] if "--anh" in args else None
os.makedirs(ra, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
try:
    bpy.ops.preferences.addon_enable(module="io_scene_fbx")
except Exception as e:  # bản bpy đã bật sẵn thì bỏ qua
    print("fbx:", e)
sc = bpy.context.scene
mat = bpy.data.materials.new("matte_clay")


def khoi(ten):
    v, t, c, o = (D["%s|%s" % (ten, k)] for k in "vtco")
    lo, hi = v.min(0), v.max(0)
    tam = (lo + hi) / 2
    v = v - tam
    me = bpy.data.meshes.new(ten)
    me.from_pydata(np.stack([v[:, 0], -v[:, 2], v[:, 1]], 1).tolist(), [], t.tolist())
    me.update()
    ca = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
    ca.data.foreach_set("color_srgb", np.concatenate([np.repeat(c, 3, axis=0), np.ones((len(c) * 3, 1))], 1).astype(np.float32).ravel())
    me.materials.append(mat)
    ob = bpy.data.objects.new(ten, me)
    sc.collection.objects.link(ob)
    return ob, (o + tam).astype(float), (hi - lo).astype(float), len(t)


ten_o = sorted({k.split("|")[0] for k in D.files})
if anh is None:
    os.makedirs(os.path.join(ra, "models"), exist_ok=True)
    bang = []
    for ten in ten_o:
        ob, tam, size, n = khoi(ten)
        bang.append(dict(name=ten, tris=n, size=[round(s, 4) for s in size], tam=[round(s, 4) for s in tam]))
        ob.data.transform(Matrix.Rotation(math.pi, 4, "Z"))
        bpy.ops.object.select_all(action="DESELECT")
        ob.select_set(True)
        bpy.context.view_layer.objects.active = ob
        ob.data.color_attributes.active_color_index = ob.data.color_attributes.find("Col")
        bpy.ops.export_scene.fbx(filepath=os.path.join(ra, "models", ten + ".fbx"), use_selection=True, object_types={"MESH"}, apply_unit_scale=True,
                                 apply_scale_options="FBX_SCALE_UNITS", axis_forward="Z", axis_up="Y", use_triangles=True, mesh_smooth_type="FACE", colors_type="SRGB", prioritize_active_color=True, bake_anim=False, add_leaf_bones=False, path_mode="STRIP")
        bpy.data.objects.remove(ob)
    json.dump(bang, open(os.path.join(ra, "nen-moi.json"), "w"), indent=1)
    print("đã xuất", len(bang), "ô,", sum(b["tris"] for b in bang), "tam giác, ô nặng nhất", max(b["tris"] for b in bang))
else:
    mat.use_nodes = True
    nt = mat.node_tree
    at = nt.nodes.new("ShaderNodeVertexColor")
    at.layer_name = "Col"
    bs = nt.nodes["Principled BSDF"]
    bs.inputs["Roughness"].default_value = 0.95
    nt.links.new(at.outputs[0], bs.inputs["Base Color"])
    for ten in ten_o:
        ob, tam, _, _ = khoi(ten)
        ob.location = (tam[0], -tam[2], tam[1])
    w = bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.42, 0.62, 0.92, 1)
    s = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN"))
    s.data.energy = 3.4
    s.rotation_euler = (math.radians(48), 0, math.radians(35))
    sc.collection.objects.link(s)
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    cam.data.clip_end = 9000
    sc.render.engine, sc.cycles.samples, sc.cycles.use_denoising = "CYCLES", 12, True
    sc.view_settings.view_transform = "Standard"
    sc.render.image_settings.file_format = "JPEG"
    cam.data.type, cam.data.ortho_scale = "ORTHO", 2300
    cam.location = (2400, 0, 2000)
    sc.render.resolution_x, sc.render.resolution_y, sc.render.filepath = 1700, 1520, os.path.join(ra, "ca-map.jpg")
    bpy.ops.render.render(write_still=True)
    cam.data.type, cam.data.lens = "PERSP", 30
    sc.render.resolution_x, sc.render.resolution_y = 1400, 800
    for i in range(0, len(anh), 3):
        x, z, h = anh[i:i + 3]
        t = Vector((x, -z, 0))
        cam.location = t + Vector((-h * 0.5, -h * 1.3, h))
        cam.rotation_euler = (t - cam.location).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = os.path.join(ra, "goc-%d.jpg" % (i // 3 + 1))
        bpy.ops.render.render(write_still=True)
