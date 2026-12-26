"""Ảnh bản đồ nhìn thẳng từ trên xuống, chụp từ chính dữ liệu dựng map (nen.npz, dung.json và các tệp .blend của kit;
MAP_KIT_BLEND trỏ tới thư mục có cả bộ kit và tệp của export_blend.py).

    python3 -I anh_ban_do.py nen.npz dung.json <thư mục ra> [--mau 24] [--diem 2048] [--o 2]

Ra ban-do.png vuông 2048 điểm phủ đúng `bounds` của Config/Map08 (X 1350 đến 3450, Z -1050 đến 1050) và bốn ô 1024 điểm
map08_<hàng>_<cột>.png để tải lên. Đường biên MapLimits không vẽ.
Bộ ảnh chi tiết cho mức phóng to của bản đồ toàn màn: --diem 4096 --o 4 (mười sáu ô 1024 điểm).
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
import numpy as np  # noqa: E402

CANH, TAM = 2100, (2400, 0)


def vat_lieu(ten="Col"):
    m = bpy.data.materials.new("ban_do")
    m.use_nodes = True
    nt = m.node_tree
    at = nt.nodes.new("ShaderNodeVertexColor")
    at.layer_name = ten
    bs = nt.nodes["Principled BSDF"]
    bs.inputs["Roughness"].default_value = 1.0
    nt.links.new(at.outputs[0], bs.inputs["Base Color"])
    return m


def main():
    nen, dung, ra = sys.argv[1:4]
    so = lambda ten, md: int(sys.argv[sys.argv.index(ten) + 1]) if ten in sys.argv else md  # noqa: E731
    mau, diem, o_canh = so("--mau", 24), so("--diem", 2048), so("--o", 2)
    os.makedirs(ra, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    mat = vat_lieu()
    D = np.load(nen)
    for ten in sorted({k.split("|")[0] for k in D.files}):
        v, t, c, o = (D["%s|%s" % (ten, k)] for k in "vtco")
        v = v + o
        me = bpy.data.meshes.new(ten)
        me.from_pydata(np.stack([v[:, 0], -v[:, 2], v[:, 1]], 1).tolist(), [], t.tolist())
        ca = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
        ca.data.foreach_set("color_srgb", np.concatenate([np.repeat(c, 3, axis=0), np.ones((len(c) * 3, 1))], 1).astype(np.float32).ravel())
        me.materials.append(mat)
        sc.collection.objects.link(bpy.data.objects.new(ten, me))
    kho = {}
    for f in sorted(glob.glob(os.path.join(os.environ["MAP_KIT_BLEND"], "*.blend"))):
        with bpy.data.libraries.load(f) as (x, y):
            y.objects = list(x.objects)
        for ob in y.objects:
            if ob is not None and ob.type == "MESH":
                kho.setdefault(ob.name.split(".")[0], ob.data)
    thieu = set()
    dl = json.load(open(dung))
    for phan in dl["phan"].values():
        for m in phan:
            if m[0] not in kho:
                thieu.add(m[0])
                continue
            ob = bpy.data.objects.new(m[0], kho[m[0]])
            ob.location = (m[1], -m[2], m[4])
            ob.rotation_euler = (0, 0, math.radians(m[3]))
            if m[0] in dl.get("co", {}):
                ob.scale = (dl["co"][m[0]],) * 3
            if len(m) > 5:
                ob.scale = (1, m[5], 1)
            sc.collection.objects.link(ob)
    assert not thieu, "thiếu model: %s" % sorted(thieu)
    w = bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.62, 0.72, 0.86, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 1.0
    s = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN"))
    s.data.energy, s.data.angle = 2.6, math.radians(4)
    s.rotation_euler = (math.radians(38), 0, math.radians(35))
    sc.collection.objects.link(s)
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    cam.data.type, cam.data.ortho_scale, cam.data.clip_end = "ORTHO", CANH, 3000
    cam.location = (TAM[0], -TAM[1], 1000)
    sc.render.engine, sc.cycles.samples, sc.cycles.use_denoising, sc.cycles.max_bounces = "CYCLES", mau, True, 3
    sc.view_settings.view_transform = "Standard"
    sc.render.resolution_x = sc.render.resolution_y = diem
    sc.render.image_settings.file_format = "PNG"
    sc.render.film_transparent = True
    sc.render.filepath = os.path.join(ra, "ban-do.png")
    bpy.ops.render.render(write_still=True)

    from PIL import Image
    im = Image.open(sc.render.filepath).convert("RGBA")
    p = np.asarray(im)
    hang = np.nonzero(p[..., 3].min(1) == 255)[0]
    p = p[np.clip(np.arange(len(p)), hang[0], hang[-1])]  # nền thiếu vài stud ở hai mép bắc, nam: kéo dài hàng điểm cuối
    im = Image.fromarray(p).convert("RGB")
    im.save(sc.render.filepath)
    n = diem // o_canh
    for i in range(o_canh):
        for j in range(o_canh):
            im.crop((j * n, i * n, (j + 1) * n, (i + 1) * n)).save(os.path.join(ra, "map08_%d_%d.png" % (i + 1, j + 1)))


main()
