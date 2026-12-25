"""Dựng thử một nơi bằng Blender (bpy) từ dữ liệu bố cục và các tệp .blend của bộ kit, xuất ảnh nhìn chéo.

python3 -I xem_truoc.py TONG.pkl THU_MUC_BLEND THU_MUC_RA P05 T1 ... [--mau 24] [--bpy THU_MUC_BPY]
"""
import glob
import json
import math
import os
import pickle
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
if "--bpy" in sys.argv:
    sys.path.insert(0, sys.argv[sys.argv.index("--bpy") + 1])
import bpy  # noqa: E402
import mathutils  # noqa: E402

sys.path.insert(0, HERE)
import numpy as np  # noqa: E402
from scipy import ndimage as nd  # noqa: E402

import base  # noqa: E402
import lib  # noqa: E402

MAU = {"co": "#8DB35F", "doi": "#6E9A52", "duong": "#8A8F9C", "duongdat": "#C9A06C", "nuoc": "#4FA9C9", "betong": "#B4AFA8", "dat": "#C49A68", "cat": "#E3CB93", "soi": "#A8A29C", "go": "#A97B4E", "mon": "#BF9663"}


def lin(h):
    return tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1.0,)


def scene(M, cx, cz, R, src, che=None):
    for o in list(bpy.context.scene.collection.objects):
        bpy.data.objects.remove(o)
    sc = bpy.context.scene
    B = M["B"]
    flat = M["flat"]
    S = 2
    x0, z0 = int(cx - R), int(cz - R)
    n = int(2 * R / S)
    ii = np.clip(np.arange(n + 1) * S + z0 - base.OZ, 0, flat.shape[0] - 1)
    jj = np.clip(np.arange(n + 1) * S + x0 - base.OX, 0, flat.shape[1] - 1)
    hill = ~(flat | B["water"])
    d = nd.distance_transform_edt(hill)
    rng = np.random.default_rng(3)
    nz = nd.zoom(rng.random((flat.shape[0] // 24 + 2, flat.shape[1] // 24 + 2)), 24, order=1)[:flat.shape[0], :flat.shape[1]]
    H = np.where(hill, np.minimum(34, d * 0.75) * (0.7 + 0.6 * nz), 0) + np.where(B["water"], -1.4, 0)
    h = H[ii][:, jj]
    cls = np.where(hill, "doi", "co").astype("U8")
    cls[B["water"]] = "nuoc"
    c = cls[ii][:, jj]
    P = lambda x, z, y=0.0: (x - cx, -(z - cz), y)  # noqa: E731
    verts = [P(x0 + j * S, z0 + i * S, float(h[i, j])) for i in range(n + 1) for j in range(n + 1)]
    names = sorted(MAU)
    faces, mi = [], []
    for i in range(n):
        for j in range(n):
            a = i * (n + 1) + j
            faces.append((a, a + n + 1, a + n + 2, a + 1))
            mi.append(names.index(c[i, j]))
    me = bpy.data.meshes.new("nen")
    me.from_pydata(verts, [], faces)
    for k in names:
        m = bpy.data.materials.get("n_" + k) or bpy.data.materials.new("n_" + k)
        m.use_nodes = True
        bs = m.node_tree.nodes["Principled BSDF"]
        bs.inputs["Base Color"].default_value = lin(MAU[k])
        bs.inputs["Roughness"].default_value = 0.95
        me.materials.append(m)
    me.polygons.foreach_set("material_index", mi)
    sc.collection.objects.link(bpy.data.objects.new("nen", me))

    def tam(ten, vs, fs, mau):
        q = bpy.data.meshes.new(ten)
        q.from_pydata(vs, [], fs)
        q.materials.append(bpy.data.materials["n_" + mau])
        sc.collection.objects.link(bpy.data.objects.new(ten, q))

    def dai(ten, pts, rong, y, mau):
        vs, fs = [], []
        for i, (x, z) in enumerate(pts):
            a, b = pts[max(0, i - 1)], pts[min(len(pts) - 1, i + 1)]
            L = math.dist(a, b) or 1
            ux, uz = -(b[1] - a[1]) / L * rong / 2, (b[0] - a[0]) / L * rong / 2
            vs += [P(x + ux, z + uz, y), P(x - ux, z - uz, y)]
            if i:
                fs.append((2 * i - 2, 2 * i - 1, 2 * i + 1, 2 * i))
        tam(ten, vs, fs, mau)

    trong = lambda q: any(abs(x - cx) < R and abs(z - cz) < R for x, z in q)  # noqa: E731
    k = 0
    for p in M["C"]:
        if trong(p.mon):
            dai("mon", p.mon, 7, 0.05, "mon")
    for p in M["P"] + M["C"]:
        for z in p.zones:
            if trong(z["poly"]):
                k += 1
                tam("khu", [P(x, y, 0.06 + 0.004 * (k % 9)) for x, y in z["poly"]], [tuple(range(len(z["poly"])))], z["mat"])
    for n_, r in enumerate(B["frame"]["duong"]):
        q = [v for v in r["points"] if abs(v[0] - cx) < R + 20 and abs(v[1] - cz) < R + 20]
        if len(q) > 1:
            dai("duong", q, r["width"], 0.12 + 0.006 * n_, "duong" if r["surface"] == "asphalt" else "duongdat")
    roofs = []
    its = [i for p in M["P"] + M["C"] for i in p.items] + [i for v in M["V"] for i in v["mon"]] + M["cay"] + M["da"]
    for it in its:
        if abs(it["x"] - cx) > R - 4 or abs(it["z"] - cz) > R - 4:
            continue
        if che and it["zone"] == "R" and (it["x"] - cx) * che[0] + (it["z"] - cz) * che[1] > che[2]:
            continue  # cây đứng giữa máy nhìn và nơi cần xem
        if it["name"] not in src:
            print("thiếu model", it["name"])
            continue
        o = bpy.data.objects.new(it["name"], src[it["name"]].data)
        g = float(H[int(np.clip(it["z"] - base.OZ, 0, H.shape[0] - 1)), int(np.clip(it["x"] - base.OX, 0, H.shape[1] - 1))])
        o.location = P(it["x"], it["z"], it["y"] + (max(g, 0) if it["zone"] == "R" else 0))
        o.rotation_euler = (0, 0, math.radians(it["rot"]))
        sc.collection.objects.link(o)
        if it["name"].startswith(("roof", "saw_roof", "truss", "canopy", "awning")):
            roofs.append(o)
    w = bpy.data.worlds.get("w") or bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (0.42, 0.62, 0.92, 1)
    bg.inputs[1].default_value = 1.05
    sun = bpy.data.lights.new("s", "SUN")
    sun.energy, sun.angle, sun.color = 3.6, math.radians(1.5), (1.0, 0.96, 0.9)
    so = bpy.data.objects.new("s", sun)
    so.rotation_euler = (math.radians(48), 0, math.radians(35))
    sc.collection.objects.link(so)
    return roofs, P


def shot(path, P, eye, tgt, lens, wh, mau):
    sc = bpy.context.scene
    cam = bpy.data.cameras.new("c")
    cam.clip_end, cam.lens = 4000, lens
    co = bpy.data.objects.new("c", cam)
    sc.collection.objects.link(co)
    sc.camera = co
    co.location = P(*eye)
    v = mathutils.Vector(P(*tgt)) - co.location
    co.rotation_euler = v.to_track_quat("-Z", "Y").to_euler()
    sc.render.engine = "CYCLES"
    sc.cycles.samples, sc.cycles.use_denoising, sc.cycles.max_bounces, sc.cycles.diffuse_bounces = mau, True, 3, 2
    sc.view_settings.view_transform = "Standard"
    sc.render.resolution_x, sc.render.resolution_y = wh
    sc.render.image_settings.file_format = "JPEG"
    sc.render.image_settings.quality = 88
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    mau = int(a[a.index("--mau") + 1]) if "--mau" in a else 24
    ids = [q for q in a[3:] if q[0] in "PTO" and q[1:].isdigit()]
    M = pickle.load(open(a[0], "rb"))
    M["duong"] = M["B"]["road"] > 0
    M["mon_rong"] = nd.binary_dilation(M["mon"], iterations=3) & M["flat"]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    src = {}
    for f in sorted(glob.glob(os.path.join(a[1], "*.blend"))):
        with bpy.data.libraries.load(f) as (x, y):
            y.objects = list(x.objects)
        for o in y.objects:
            if o is not None and o.type == "MESH":
                n = o.name.split(".")[0]
                if n in lib.KIT:
                    src.setdefault(n, o)
    GOC = json.load(open(os.path.join(HERE, "goc-nhin.json"))) if os.path.exists(os.path.join(HERE, "goc-nhin.json")) else {}
    for p in M["P"] + M["C"]:
        if p.id not in ids:
            continue
        t = time.time()
        q = [v for z in p.zones for v in z["poly"]]
        xs, zs = [v[0] for v in q], [v[1] for v in q]
        cx, cz = (min(xs) + max(xs)) / 2, (min(zs) + max(zs)) / 2
        r = max(max(xs) - min(xs), max(zs) - min(zs)) / 2
        g = GOC.get(p.id, {})
        ang = math.radians(g.get("huong", 200))  # hướng đặt máy nhìn, 180 là từ phía nam
        roofs, P = scene(M, cx, cz, r + 130, src, (math.sin(ang), -math.cos(ang), r * 0.8 + 6))
        D = r * g.get("xa", 1.75) + 26
        hh = r * g.get("cao", 1.15) + 22
        for o in roofs:
            o.hide_render = "--mo-mai" in a
        shot(os.path.join(a[2], p.id + ("-trong" if "--mo-mai" in a else "") + ".jpg"), P, (cx + D * math.sin(ang), cz - D * math.cos(ang), hh), (cx, cz + r * 0.08, 0), 34, (1600, 1000), mau)
        print(p.id, "%.0f giây" % (time.time() - t), flush=True)
