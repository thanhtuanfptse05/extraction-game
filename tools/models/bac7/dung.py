"""Dựng model đồ bậc 7 từ công thức mon7.py: kiểm lưới, trải UV, nướng ảnh màu, xuất dữ liệu.

  python tools/models/bac7/dung.py [mã...] [--ra THU_MUC] [--co 1024] [--khong-nuong] [--nhe]

Mỗi món ra: <mã>.json (lưới cho trang xem), <mã>-mau.png (ảnh màu đã nướng bóng, mép sáng), <mã>-chat.png
(G = nhám, B = kim loại, dùng cho SurfaceAppearance), <mã>.so.json (số đo). --nhe: bản cho điện thoại.
Cần Blender hoặc gói pip `bpy`, numpy, Pillow.

Mảnh trong model: `<Phần>` lưới có ảnh màu; `<Phần>_Sang<n>` phần phát sáng (Neon); `<Phần>_Kinh<n>` kính trong;
`<Phần>_Man_<tên>` màn hình; `<Phần>_Vien` vỏ viền (mặt lật vào trong, màu mực). Đơn vị: stud, trước -Y, trên +Z.
"""

import argparse
import json
import math
import os
import sys

DAY = os.path.dirname(os.path.abspath(__file__))
GOC = os.path.abspath(os.path.join(DAY, "..", "..", ".."))
sys.path.insert(0, DAY)

import bpy  # noqa: E402  (gói pip: phải nạp trước bmesh)
import bmesh  # noqa: E402
import khoi7  # noqa: E402
import mon7  # noqa: E402, F401
import numpy as np  # noqa: E402
import tranh7  # noqa: E402
from mathutils import Vector  # noqa: E402
from mathutils.bvhtree import BVHTree  # noqa: E402
from PIL import Image  # noqa: E402

MUC = "1E2133"
DAY_VIEN = 0.012  # stud
VIEN_NHO = 0.11  # bản nhẹ: khối nhỏ hơn ngần này (stud) không có viền riêng
TRAN, TRAN_NHE = 20000, (6000, 3000)  # tam giác một món (tạm): bản đủ chưa tính viền; bản nhẹ (thân, viền)
CHAT = {"": (0.5, 0.0), "k": (0.3, 0.85), "b": (0.28, 0.0), "x": (0.85, 0.0)}  # nhám, kim loại


def tuyen(h):
    return [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in (int(h[i : i + 2], 16) / 255 for i in (0, 2, 4))]


def tach_mau(m):
    """'RRGGBB/k' -> (loại, màu, chất). Loại: than, sang, kinh, man, tranh."""
    if m[0] == "#":
        return "man", m[1:], ""
    if m[0] == "@":
        return "tranh", m[1:], ""
    if m[-1] in "*~":
        return {"*": "sang", "~": "kinh"}[m[-1]], m[:-1], ""
    c, _, q = m.partition("/")
    return "than", c, q


def huong(n):
    """n hướng rải đều quanh mặt cầu."""
    v = math.pi * (3 - math.sqrt(5))
    return [Vector((math.sqrt(1 - z * z) * math.cos(v * i), math.sqrt(1 - z * z) * math.sin(v * i), z)) for i, z in ((i, 1 - (2 * i + 1) / n) for i in range(n))]


HUONG = huong(72)


def thay_duoc(dinh, mat, cay, ca_cau=False):
    """Tam giác nào còn nhìn thấy được: có ít nhất một tia từ mặt nó thoát ra ngoài các khối đặc cùng phần."""
    giu, ngau = [], np.random.default_rng(7)
    for t in mat:
        a, b, c = (dinh[j] for j in t)
        n = (b - a).cross(c - a)
        dt = n.length / 2
        n.normalize()
        h = [q for q in HUONG if ca_cau or q.dot(n) > 0.08]
        diem = [(a + b + c) / 3] + [(x * 0.9 + y * 0.05 + z * 0.05) for x, y, z in ((a, b, c), (b, c, a), (c, a, b))]
        for u, v in ngau.random((min(60, int(dt / 0.0016)), 2)):
            diem.append(a + (b - a) * (u if u + v < 1 else 1 - u) + (c - a) * (v if u + v < 1 else 1 - v))
        giu.append(any(cay.ray_cast(p + n * 2e-4, q)[0] is None for p in diem for q in h))
    return giu


def dung_mon(ma):
    f, tt = khoi7.MON[ma]
    khoi7.lam_lai()
    khoi7.SAI = tt.get("sai", 0.005)
    f()
    k = tt["rong"]
    dinh = [v for vo in khoi7.VO for v in vo["dinh"]]
    giua = Vector([(min(v[i] for v in dinh) + max(v[i] for v in dinh)) / 2 for i in range(3)])
    if "giua" in tt:
        giua = Vector(tt["giua"])
    manh, loi, cay = {}, [], {}
    if khoi7.NHE[0]:
        for ten in khoi7.PHAN:  # khối đặc của từng phần, để bỏ mặt bị che kín
            d, m = [], []
            for vo in khoi7.VO:
                if vo["phan"] == ten and tach_mau(vo["mau"][0])[0] in ("than", "tranh", "sang"):
                    m += [[len(d) + j for j in t] for t in vo["mat"]]
                    d += [(v - giua) * k for v in vo["dinh"]]
            if m:
                cay[ten] = BVHTree.FromPolygons(d, m)
    for vo in khoi7.VO:
        if vo["ho"] or vo["tich"] <= 0:
            loi.append((vo["phan"], vo["mau"][0], vo["ho"], round(vo["tich"], 6)))
        dd = [(v - giua) * k for v in vo["dinh"]]
        loai, c, _ = tach_mau(vo["mau"][0])
        ten = vo["phan"]
        if loai in ("sang", "kinh"):
            nhan = {"sang": "_Sang", "kinh": "_Kinh"}[loai]
            ds = [m for m in manh if m.startswith(ten + nhan)]
            ten = next((m for m in ds if manh[m]["mau"] == c), ten + nhan + str(len(ds) + 1))
        elif loai == "man":
            ten = ten + "_Man_" + c.split("|")[0]
        q = manh.setdefault(ten, {"loai": "than" if loai == "tranh" else loai, "mau": c, "vo": []})
        giu = thay_duoc(dd, vo["mat"], cay[vo["phan"]]) if vo["phan"] in cay and loai in ("than", "tranh", "sang") else [True] * len(vo["mat"])
        q["vo"].append({**vo, "dinh": dd, "giu": giu})
        dai = max(max(v[i] for v in dd) - min(v[i] for v in dd) for i in range(3))
        if vo["vien"] and loai != "kinh" and any(giu) and not (khoi7.NHE[0] and dai < VIEN_NHO):
            bm = bmesh.new()
            vs = [bm.verts.new(p) for p in dd]
            for t in vo["mat"]:
                bm.faces.new([vs[j] for j in t])
            bm.normal_update()
            z = manh.setdefault(vo["phan"] + "_Vien", {"loai": "vien", "mau": MUC, "vo": []})
            d2 = [v.co + v.normal * DAY_VIEN * min(1.8, v.calc_shell_factor()) for v in vs]
            nguoc = [t[::-1] for t in vo["mat"]]
            if vo["phan"] in cay:
                nguoc = [t for t, g in zip(nguoc, thay_duoc(d2, nguoc, cay[vo["phan"]], True)) if g]
            z["vo"].append({"dinh": d2, "mat": nguoc, "giu": [True] * len(nguoc)})
            bm.free()
    khop = {}
    for ten, g in khoi7.PHAN.items():
        khop[ten] = {"cha": g["cha"], "goc": [round(x, 5) for x in (Vector(g["goc"]) - giua) * k] if ten != "Than" else [0, 0, 0]}
        if "truc" in g:
            khop[ten]["truc"] = [round(x, 5) for x in g["truc"]]
    dd = np.array([v for m, q in manh.items() if q["loai"] != "vien" and not (q["loai"] == "sang" and tt.get("bo_do") == m) for vo in q["vo"] for v in vo["dinh"]])
    dem = lambda chon: sum(sum(vo["giu"]) for q in manh.values() if chon(q) for vo in q["vo"])
    so = {
        "ten": tt["ten"],
        "co_stud": [round(float(x), 3) for x in dd.max(0) - dd.min(0)],
        "tam_giac": dem(lambda q: q["loai"] != "vien"),
        "tam_giac_vien": dem(lambda q: q["loai"] == "vien"),
        "so_manh": len(manh),
        "vo_hong": loi,
    }
    return manh, khop, so


def vat_lieu_nuong(kieu, hinh=None, z0=0.0, z1=1.0):
    """Vật liệu phát sáng để nướng: 'mau' (màu + bóng khe + mép sáng + chuyển sắc) hay 'chat'."""
    m = bpy.data.materials.new(kieu + str(hinh))
    m.use_nodes = True
    n, noi = m.node_tree.nodes, m.node_tree.links.new
    n.clear()
    ra, ph = n.new("ShaderNodeOutputMaterial"), n.new("ShaderNodeEmission")
    noi(ph.outputs[0], ra.inputs[0])
    if kieu == "chat":
        a = n.new("ShaderNodeVertexColor")
        a.layer_name = "chat"
        noi(a.outputs[0], ph.inputs[0])
        return m

    def toan(op, a, b):
        x = n.new("ShaderNodeMath")
        x.operation = op
        for i, q in enumerate((a, b)):
            if isinstance(q, (int, float)):
                x.inputs[i].default_value = q
            else:
                noi(q, x.inputs[i])
        return x.outputs[0]

    def dai(x, a, b, c=0.0, d=1.0):
        r = n.new("ShaderNodeMapRange")
        r.interpolation_type = "SMOOTHSTEP"
        noi(x, r.inputs[0])
        for i, v in enumerate((a, b, c, d)):
            r.inputs[i + 1].default_value = v
        return r.outputs[0]

    def tron(he, a, b, kieu_tron="MIX"):
        x = n.new("ShaderNodeMix")
        x.data_type, x.blend_type = "RGBA", kieu_tron
        if isinstance(he, (int, float)):
            x.inputs[0].default_value = he
        else:
            noi(he, x.inputs[0])
        for i, q in ((6, a), (7, b)):
            if isinstance(q, tuple):
                x.inputs[i].default_value = (*q, 1)
            else:
                noi(q, x.inputs[i])
        return x.outputs[2]

    if hinh:
        t = n.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(hinh, check_existing=True)
        uv = n.new("ShaderNodeUVMap")
        uv.uv_map = "hinh"
        noi(uv.outputs[0], t.inputs[0])
        mau = t.outputs[0]
    else:
        a = n.new("ShaderNodeVertexColor")
        a.layer_name = "mau"
        mau = a.outputs[0]
    hh, vt = n.new("ShaderNodeNewGeometry"), n.new("ShaderNodeSeparateXYZ")
    noi(hh.outputs["Position"], vt.inputs[0])
    # chuyển sắc trên sáng dưới tối, hơi lạnh dần
    cao = dai(vt.outputs[2], z0, z1)
    mau = tron(1.0, mau, tron(cao, (0.70, 0.70, 0.86), (1.08, 1.05, 1.0)), "MULTIPLY")
    # loang màu nhẹ kiểu vẽ tay
    nh = n.new("ShaderNodeTexNoise")
    nh.inputs["Scale"].default_value, nh.inputs["Detail"].default_value = 3.0, 2
    noi(hh.outputs["Position"], nh.inputs[0])
    mau = tron(1.0, mau, tron(dai(nh.outputs[0], 0.35, 0.65), (0.90, 0.90, 0.95), (1.06, 1.05, 1.03)), "MULTIPLY")
    # bóng khe: rộng nhạt và hẹp đậm
    for xa, tu, den, he in ((0.30, 0.95, 0.35, 0.55), (0.06, 0.85, 0.35, 0.75)):
        ao = n.new("ShaderNodeAmbientOcclusion")
        ao.samples, ao.inputs["Distance"].default_value = 8, xa
        mau = tron(toan("MULTIPLY", dai(ao.outputs["AO"], den, tu, 1, 0), he), mau, tron(1.0, mau, (0.36, 0.30, 0.52), "MULTIPLY"))
    # mép sáng
    bv, dt = n.new("ShaderNodeBevel"), n.new("ShaderNodeVectorMath")
    bv.samples, bv.inputs[0].default_value = 8, 0.014
    dt.operation = "DOT_PRODUCT"
    noi(bv.outputs[0], dt.inputs[0])
    noi(hh.outputs["Normal"], dt.inputs[1])
    ao = n.new("ShaderNodeAmbientOcclusion")
    ao.samples, ao.inside, ao.inputs["Distance"].default_value = 8, True, 0.035
    loi = dai(ao.outputs["AO"], 0.45, 0.85)  # mép lồi: tia vào trong thoát ra sớm
    mep = toan("MULTIPLY", dai(dt.outputs["Value"], 0.992, 0.93, 0, 1), loi)
    sang = tron(1.0, mau, (0.34, 0.32, 0.28), "ADD")
    mau = tron(toan("MULTIPLY", mep, 0.8), mau, tron(1.0, sang, (1.25, 1.22, 1.15), "MULTIPLY"))
    noi(mau, ph.inputs[0])
    return m


def nuong(ma, manh, ra, co, bo_nuong, so_mau=10):
    """Gộp mọi vỏ có ảnh màu thành một lưới, trải UV, nướng. Trả về UV theo góc cho từng mảnh."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    d, m, mau, chat, uvh, vl, doan, hinh = [], [], [], [], [], [], [], [None]
    for ten, q in manh.items():
        if q["loai"] != "than":
            continue
        t0 = len(m)
        for vo in q["vo"]:
            n0 = len(d)
            d += vo["dinh"]
            for t, c, g in zip(vo["mat"], vo["mau"], vo["giu"]):
                if not g:
                    continue
                loai, c, ch = tach_mau(c)
                m.append([n0 + j for j in t])
                if loai == "tranh":
                    ten_h, w, h = c.split("|")
                    if ten_h not in hinh:
                        hinh.append(ten_h)
                    vl.append(hinh.index(ten_h))
                    uvh += [(vo["cuc"][j][0] / float(w) + 0.5, vo["cuc"][j][1] / float(h) + 0.5) for j in t]
                    c, ch = "808080", ""
                else:
                    vl.append(0)
                    uvh += [(0, 0)] * 3
                nham, kim = CHAT[ch]
                mau += [(*tuyen(c), 1)] * 3
                chat += [(0, nham, kim, 1)] * 3
        doan.append((ten, t0, len(m)))
    me = bpy.data.meshes.new("gop")
    me.from_pydata(d, [], m)
    for ten_l, dl in (("mau", mau), ("chat", chat)):
        a = me.color_attributes.new(ten_l, "FLOAT_COLOR", "CORNER")
        a.data.foreach_set("color", np.array(dl, np.float32).ravel())
    me.uv_layers.new(name="hinh").data.foreach_set("uv", np.array(uvh, np.float32).ravel())
    me.uv_layers.new(name="UV")
    me.uv_layers["UV"].active = True
    me.polygons.foreach_set("material_index", vl)
    o = bpy.data.objects.new("gop", me)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.0025, area_weight=0.3)
    bpy.ops.object.mode_set(mode="OBJECT")
    uv = np.empty(len(me.loops) * 2, np.float32)
    me.uv_layers["UV"].data.foreach_get("uv", uv)
    uv = uv.reshape(-1, 3, 2)
    if not bo_nuong:
        zz = [v[2] for v in d]
        bpy.ops.preferences.addon_enable(module="cycles")
        s = bpy.context.scene
        s.render.engine = "CYCLES"
        s.cycles.samples, s.cycles.use_denoising = 10, False
        s.view_settings.view_transform = "Standard"
        s.render.bake.margin, s.render.bake.use_clear = 6, True
        for kieu in ("chat", "mau"):
            me.materials.clear()
            im = bpy.data.images.new(kieu, co, co)
            if kieu == "chat":
                im.colorspace_settings.name = "Non-Color"
                s.cycles.samples = 1
            else:
                s.cycles.samples = so_mau
            for h in hinh:
                vm = vat_lieu_nuong(kieu, tranh7.ve(h, ra) if h else None, min(zz), max(zz))
                nut = vm.node_tree.nodes.new("ShaderNodeTexImage")
                nut.image = im
                vm.node_tree.nodes.active = nut
                me.materials.append(vm)
            me.polygons.foreach_set("material_index", vl)
            bpy.ops.object.bake(type="EMIT")
            im.filepath_raw = os.path.join(ra, f"{ma}-{kieu}.png")
            im.file_format = "PNG"
            im.save()
    return {ten: uv[a:b] for ten, a, b in doan}


def goc_phap(vo):
    """Pháp tuyến theo góc tam giác, gãy ở cạnh gắt hơn goc_min."""
    p, t = np.array(vo["dinh"], np.float64), np.array(vo["mat"])
    a = np.cross(p[t[:, 1]] - p[t[:, 0]], p[t[:, 2]] - p[t[:, 0]])
    dt = np.linalg.norm(a, axis=1, keepdims=True)
    f = a / np.maximum(dt, 1e-15)
    ke = [[] for _ in p]
    for i, q in enumerate(t):
        for j in q:
            ke[j].append(i)
    cs = math.cos(math.radians(vo["goc_min"])) - 1e-4
    ra = np.zeros((len(t), 3, 3))
    for i, q in enumerate(t):
        for c, j in enumerate(q):
            kk = ke[j]
            ra[i, c] = a[[x for x in kk if f[x] @ f[i] >= cs]].sum(0)
    return ra / np.maximum(np.linalg.norm(ra, axis=2, keepdims=True), 1e-15)


def gop(q, uv, goc):
    """Gộp đỉnh trùng: trả về vị trí, pháp tuyến, uv, chỉ số."""
    P, N, U = [], [], []
    for vo in q["vo"]:
        g = np.array(vo["giu"])
        if not g.any():
            continue
        t = np.array(vo["mat"])[g]
        P.append(np.array(vo["dinh"], np.float64)[t])
        if q["loai"] != "vien":
            N.append(goc_phap(vo)[g])
        if q["loai"] == "man":
            w, h = map(float, q["mau"].split("|")[1:])
            U.append(np.array([(c[0] / w + 0.5, c[1] / h + 0.5) for c in vo["cuc"]])[t])
    P = np.concatenate(P).reshape(-1, 3) - np.array(goc)
    cot = [np.round(P * 2e4)]
    if N:
        cot.append(np.round(np.concatenate(N).reshape(-1, 3) * 100))
    u = np.concatenate(U).reshape(-1, 2) if U else uv.reshape(-1, 2) if uv is not None else None
    if u is not None:
        cot.append(np.round(u * 8192))
    x, i = np.unique(np.concatenate(cot, 1).astype(int), axis=0, return_inverse=True)
    i = np.asarray(i).ravel()
    ra = {"loai": q["loai"], "mau": q["mau"].split("|")[0], "p": x[:, :3].ravel().tolist(), "i": i.tolist()}
    c = 3
    if N:
        ra["n"] = x[:, 3:6].ravel().tolist()
        c = 6
    if q["loai"] == "man":
        w, h = map(float, q["mau"].split("|")[1:])
        ra["ti"] = round(w / h, 3)
    if u is not None:
        ra["u"] = x[:, c : c + 2].ravel().tolist()
    return ra


def main():
    p = argparse.ArgumentParser()
    p.add_argument("ma", nargs="*")
    p.add_argument("--ra", default="/tmp/bac7")
    p.add_argument("--co", type=int, default=1024)
    p.add_argument("--khong-nuong", action="store_true")
    p.add_argument("--nhe", action="store_true", help="bản cho điện thoại: ít cạnh hơn, bỏ mặt bị che kín")
    a = p.parse_args()
    khoi7.NHE[0] = a.nhe
    os.makedirs(a.ra, exist_ok=True)
    hong = False
    for ma in a.ma or khoi7.MON:
        manh, khop, so = dung_mon(ma)
        hong |= bool(so["vo_hong"]) or (so["tam_giac"] > TRAN_NHE[0] or so["tam_giac_vien"] > TRAN_NHE[1] if a.nhe else so["tam_giac"] > TRAN)
        print(ma, so["ten"], so["co_stud"], so["tam_giac"], "+", so["tam_giac_vien"], "mảnh", so["so_manh"], "HỎNG " + str(so["vo_hong"])[:600] if so["vo_hong"] else "", flush=True)
        uv = nuong(ma, manh, a.ra, a.co, a.khong_nuong)
        dl = {"ma": ma, "co": so["co_stud"], "khop": khop, "manh": {}}
        for ten, q in manh.items():
            dl["manh"][ten] = gop(q, uv.get(ten), khop[ten.split("_")[0]]["goc"])
        with open(os.path.join(a.ra, ma + ".json"), "w") as f:
            json.dump(dl, f, separators=(",", ":"))
        with open(os.path.join(a.ra, ma + ".so.json"), "w", encoding="utf-8") as f:
            json.dump({**so, "khop": khop}, f, ensure_ascii=False, indent=1)
    sys.exit(1 if hong else 0)


if __name__ == "__main__":
    main()
