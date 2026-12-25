"""Dựng cảnh trạm rút trên nền map thật để duyệt hình (chạy bằng python3 -I).

    python3 -I lop-game/canh_rut.py nen.npz dung.json vao_rut.json R1 <thư mục ra> [số mẫu]

Ra bốn ảnh: người có điểm rút nhìn bao quát và sát vòng rút, đối thủ đứng cùng chỗ đó, và nhìn từ xa thấy cột sáng.
"""
import glob
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "model"))
import duong_dan  # noqa: E402
import bpy  # noqa: E402
import kitlib  # noqa: E402
import models_b6  # noqa: E402
import numpy as np  # noqa: E402
from mathutils import Matrix, Vector  # noqa: E402

# (tên, x, y, góc quay) quanh tâm khoảng trống; phía -y là phía đường, vòng rút ở (0, -7)
RIENG = [("san_dat", 0, 0, 0), ("xe_san", -1, 11.2, 0), ("mai_bat", -3, 7.4, 0), ("ban_do_san", -3.4, 3.6, 4), ("jeep", 11.6, -0.6, -98), ("gia_da", -14.2, 2.6, 38), ("campfire", -11, -5, 0), ("noi_treo", -11, -5, 0),
         ("stool", -14.3, -6.5, 20), ("stool", -8.4, -1.6, 70), ("vong_san", 0, -7, 0), ("den_hieu", 5.6, 0.2, 0)]
KHAC = [("lum_xe", -1, 11.2, 0), ("lum_jeep", 11.6, -0.6, -98)]
DEN = (5.6, 0.2, 5.6)  # gốc cột sáng


def cot_sang(sc, F, r, cao, dam):
    mt = bpy.data.materials.new("sang")
    mt.use_nodes = True
    N, K = mt.node_tree.nodes, mt.node_tree.links
    N.clear()
    e, t, mx, out = N.new("ShaderNodeEmission"), N.new("ShaderNodeBsdfTransparent"), N.new("ShaderNodeMixShader"), N.new("ShaderNodeOutputMaterial")
    e.inputs[0].default_value, e.inputs[1].default_value = (0.16, 0.95, 0.62, 1), 1.25
    tc, sp, mr = N.new("ShaderNodeTexCoord"), N.new("ShaderNodeSeparateXYZ"), N.new("ShaderNodeMapRange")
    K.new(tc.outputs["Object"], sp.inputs[0])
    K.new(sp.outputs["Z"], mr.inputs[0])
    mr.inputs[1].default_value, mr.inputs[2].default_value, mr.inputs[3].default_value, mr.inputs[4].default_value = cao * 0.15, cao, dam, 0.0
    K.new(mr.outputs[0], mx.inputs[0])
    K.new(t.outputs[0], mx.inputs[1])
    K.new(e.outputs[0], mx.inputs[2])
    K.new(mx.outputs[0], out.inputs[0])
    n = 16
    p = [(r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n), z) for z in (0, cao) for i in range(n)]
    me = bpy.data.meshes.new("sang")
    me.from_pydata(p, [], [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)])
    me.materials.append(mt)
    ob = bpy.data.objects.new("sang", me)
    ob.matrix_world = F @ Matrix.Translation(DEN)
    ob.visible_shadow = False
    sc.collection.objects.link(ob)
    return ob


def main():
    nen, dung, vr, ma, ra = sys.argv[1:6]
    mau = int(sys.argv[6]) if len(sys.argv) > 6 else 24
    os.makedirs(ra, exist_ok=True)
    kitlib.load_style(duong_dan.style())
    J = json.load(open(vr))
    r = next(k for k in J["rut"] if k["ma"] == ma)
    X, Z = r["x"], r["z"]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    m = bpy.data.materials.new("map")
    m.use_nodes = True
    at = m.node_tree.nodes.new("ShaderNodeVertexColor")
    at.layer_name = "Col"
    bs = m.node_tree.nodes["Principled BSDF"]
    bs.inputs["Roughness"].default_value = 1.0
    bs.inputs["Specular IOR Level"].default_value = 0.1
    m.node_tree.links.new(at.outputs[0], bs.inputs["Base Color"])
    D = np.load(nen)
    for ten in sorted({k.split("|")[0] for k in D.files}):
        v, t, c, o = (D["%s|%s" % (ten, k)] for k in "vtco")
        v = v + o
        if v[:, 0].max() < X - 700 or v[:, 0].min() > X + 700 or v[:, 2].max() < Z - 700 or v[:, 2].min() > Z + 700:
            continue
        me = bpy.data.meshes.new(ten)
        me.from_pydata(np.stack([v[:, 0], -v[:, 2], v[:, 1]], 1).tolist(), [], t.tolist())
        ca = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
        ca.data.foreach_set("color_srgb", np.concatenate([np.repeat(c, 3, axis=0), np.ones((len(c) * 3, 1))], 1).astype(np.float32).ravel())
        me.materials.append(m)
        sc.collection.objects.link(bpy.data.objects.new(ten, me))
    kho = {}
    for f in sorted(glob.glob(duong_dan.kit_blend())):
        with bpy.data.libraries.load(f) as (x, y):
            y.objects = list(x.objects)
        for ob in y.objects:
            if ob is not None and ob.type == "MESH":
                kho.setdefault(ob.name.split(".")[0], ob.data)
                ob.data.materials.clear()
                ob.data.materials.append(m)
    for ten, nhom, fn, kw in models_b6.REG:
        k = kitlib.Model(ten, nhom, ground=kw.get("ground", True), ao=kw.get("ao", 1.0))
        fn(k)
        kho[ten] = kitlib.to_blender(k.bake(), bpy, m).data
    dl = json.load(open(dung))
    n = 0
    for q in (q for v in dl["phan"].values() for q in v):
        d = math.dist((q[1], q[2]), (X, Z))
        if q[0] not in kho or d > 520:
            continue
        if d < 19:  # khoảng trống của trạm
            n += 1
            continue
        ob = bpy.data.objects.new(q[0], kho[q[0]])
        ob.location, ob.rotation_euler = (q[1], -q[2], q[4]), (0, 0, math.radians(q[3]))
        if q[0] in dl.get("co", {}):
            ob.scale = (dl["co"][q[0]],) * 3
        if len(q) > 5:
            ob.scale = (1, q[5], 1)
        sc.collection.objects.link(ob)
    print("dọn", n, "món")
    # quay trạm cho phía mở nhìn ra đường gần nhất
    vao = min((p for v in J["vao"] for d in v["duong"] for p in d), key=lambda p: abs(math.dist(p, (X, Z)) - 60))
    goc = math.atan2(-(vao[1] - Z), vao[0] - X) + math.pi / 2
    F = Matrix.Translation((X, -Z, 0)) @ Matrix.Rotation(goc, 4, "Z")
    nhom = {}
    for ten, ds in (("rieng", RIENG), ("khac", KHAC), ("sang", [])):
        nhom[ten] = []
        for k, x, y, g in ds:
            ob = bpy.data.objects.new(k, kho[k])
            ob.matrix_world = F @ Matrix.Translation((x, y, 0)) @ Matrix.Rotation(math.radians(g), 4, "Z")
            sc.collection.objects.link(ob)
            nhom[ten].append(ob)
    for r1, cao, dam in ((0.35, 420, 0.85), (0.8, 420, 0.4), (1.7, 300, 0.13)):  # cột sáng: lõi và hai lớp quầng, nhạt dần theo cao
        nhom["sang"].append(cot_sang(sc, F, r1, cao, dam))
    nguoi = kitlib.Model("nguoi", "tam")  # hình người 5 stud để so cỡ
    for a, b in ((-1.02, -0.05), (0.05, 1.02)):
        nguoi.box(a, b, -0.5, 0.5, 0, 2, "lam_xam")
    nguoi.box(-1, 1, -0.5, 0.5, 2, 4, "do_dao_cu")
    for a, b in ((-1.95, -1.05), (1.05, 1.95)):
        nguoi.box(a, b, -0.5, 0.5, 2, 4, "vang_nhat")
    nguoi.box(-0.6, 0.6, -0.6, 0.6, 4, 5.2, "vang_nhat")
    ob = bpy.data.objects.new("nguoi", kitlib.to_blender(nguoi.bake(), bpy, m).data)
    ob.matrix_world = F @ Matrix.Translation((0.5, -7, 0)) @ Matrix.Rotation(math.radians(20), 4, "Z")
    sc.collection.objects.link(ob)
    w = bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.32, 0.58, 0.86, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.95
    s = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN"))
    s.data.energy, s.data.angle, s.data.color = 3.2, math.radians(2), (1, 0.94, 0.85)
    s.matrix_world = F.to_3x3().to_4x4() @ Matrix.Rotation(math.radians(-38), 4, "Z") @ Matrix.Rotation(math.radians(46), 4, "X")
    sc.collection.objects.link(s)
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    cam.data.clip_end = 4000
    sc.render.engine, sc.cycles.samples, sc.cycles.use_denoising, sc.cycles.max_bounces = "CYCLES", mau, True, 3
    sc.cycles.transparent_max_bounces = 16
    sc.view_settings.view_transform = "Standard"
    sc.render.resolution_x, sc.render.resolution_y = 1500, 850
    sc.render.use_persistent_data = True

    def chup(ten, tu, toi, f, hien):
        a, b = F @ Vector(tu), F @ Vector(toi)
        cam.location, cam.rotation_euler, cam.data.lens = a, (b - a).to_track_quat("-Z", "Y").to_euler(), f
        for k, obs in nhom.items():
            for ob in obs:
                ob.hide_render = k not in hien
        sc.render.filepath = os.path.join(ra, "%s_%s.png" % (ma, ten))
        bpy.ops.render.render(write_still=True)

    chup("nguoi", (-17, -50, 21), (0.5, 0, 3), 32, ("rieng", "sang"))
    chup("doi_thu", (-17, -50, 21), (0.5, 0, 3), 32, ("khac",))
    chup("gan", (-5, -27, 11), (1.2, -3.5, 3.6), 30, ("rieng", "sang"))
    # đứng trên đường, cách trạm chừng 260 stud, camera sau lưng nhân vật
    xa = min((p for v in J["vao"] for d in v["duong"] for p in d), key=lambda p: abs(math.dist(p, (X, Z)) - 260))
    a = F.inverted() @ Vector((xa[0], -xa[1], 13))
    chup("xa", a, (8, 8, 48), 30, ("rieng", "sang"))


main()
