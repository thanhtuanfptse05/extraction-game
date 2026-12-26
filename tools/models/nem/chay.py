"""Dựng 8 đồ ném và 3 món cận chiến bản cho game: bỏ mặt bị che, nướng màu, độ nhám, độ kim loại vào ảnh 512, xuất .glb.

  python tools/models/nem/chay.py [mã...] [--ra THU_MUC] [--glb THU_MUC] [--khong-nuong]

Cần bộ dựng và bảng vật liệu của khung súng (tools/models/sung/kit.py, vat_lieu.py). Hình ở hinh.py, đơn vị 100 mm.
Ra: <mã>.json, <mã>-mau.png, <mã>-chat.png (lục: độ nhám, lam: kim loại), <mã>.so.json. Đơn vị xuất: stud, gốc ở điểm cầm.
"""

import argparse
import json
import math
import os
import sys

DAY = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [DAY, os.path.join(DAY, "..", "sung"), os.path.join(DAY, "..", "bac7")]
if os.environ.get("KHUNG_SUNG"):  # chạy khi khung súng chưa nằm cùng nhánh
    sys.path.insert(0, os.environ["KHUNG_SUNG"])

import dung  # noqa: E402  (nạp bpy trước bmesh)
import bmesh  # noqa: E402
import bpy  # noqa: E402
import hinh  # noqa: E402
import khoi7  # noqa: E402
import kit  # noqa: E402
import numpy as np  # noqa: E402
import vat_lieu  # noqa: E402
from mathutils import Vector  # noqa: E402
from mathutils.bvhtree import BVHTree  # noqa: E402

CO_ANH = 512
# stud cho mỗi 100 mm, đo bằng mắt trên nhân vật R15 dạng khối tay rộng gần 1 stud (TẠM, chỉnh khi cầm thử trong Roblox)
TI_LE = {"nm": 0.8, "cc1": 0.75, "cc2": 0.75, "cc3": 0.62}
TRAN = {"nm": 1600, "cc": 1250}  # tam giác một món (TẠM)

# mã: tên tệp, điểm cầm, phần chuyển động {phần: (các bộ phận, khớp, trục)}, điểm gắn hiệu ứng
MON = {
    "nm1": ("LuuDanLon", (0, 0, 0.47), {"DayChay": (["day_chay"], (-0.03, 0, 0.96), None)}, {"Lua": (0.27, -0.066, 1.212)}),
    "nm2": ("LuuDanNo", (0, 0, 0.42), "ngoi:0.83", {}),
    "nm3": ("HopKhoiSon", (0, 0, 0.45), {"DayChay": (["day_chay"], (0.02, 0, 0.88), None)}, {"Lua": (-0.225, -0.052, 1.12), "Khoi": (0, 0, 0.92)}),
    "nm4": ("LuuDanKhoi", (0, 0, 0.58), "ngoi:1.15", {"Khoi": (0, 0, 1.17)}),
    "nm5": ("BoPhaoChoang", (0, 0, 0.45), {"DayChay": (["ngoi"], (0, 0, 0.9), None)}, {"Lua": (0.175, -0.033, 1.335)}),
    "nm6": ("LuuDanChoang", (0, 0, 0.56), "ngoi:1.14", {}),
    "nm7": ("ChaiLua", (0, 0, 0.5), {"Gie": (["gie"], (0, 0, 1.4), None)}, {"Lua": (0.03, 0, 1.6)}),
    "nm8": ("LuuDanLua", (0, 0, 0.5), "ngoi:1.17", {}),
    "cc1": ("DaoGam", (-0.55, 0, 0), {}, {"DauLuoi": (1.78, 0, 0), "ChanLuoi": (0.2, 0, 0)}),
    "cc2": ("RiuNho", (-1.2, 0, -0.03), {}, {"DauLuoi": (1.33, 0, -1.0), "ChanLuoi": (1.33, 0, -0.3)}),
    "cc3": ("XengGap", (-0.9, 0, 0), {"Luoi": (["luoi"], (0.92, 0, 0), (0, 1, 0))}, {"DauLuoi": (2.62, 0, 0), "ChanLuoi": (1.1, 0, 0)}),
}

# chất thêm của nhóm này: mã -> (kiểu của khung súng, màu, kim loại, độ nhám)
THEM = {
    "QO": ("N", "3B3E2E", 0.15, 0.6), "QT": ("N", "2C2F27", 0.1, 0.62), "QX": ("S", "4C5149", 0.55, 0.5), "VX": ("N", "8F8E82", 0, 0.6),
    "DS": ("N", "43201B", 0.15, 0.55), "BK": ("N", "2F3133", 0, 0.5), "LO": ("S", "8D9092", 0.5, 0.45), "GN2": ("N", "8F8873", 0, 0.85),
    "SN": ("N", "43555B", 0, 0.5), "TH": ("N", "74664D", 0, 0.9), "SA": ("N", "A08D6C", 0, 0.8), "DE": ("N", "1C1A18", 0, 0.9),
    "GI": ("N", "5B332A", 0, 0.85), "GI2": ("N", "806A50", 0, 0.85), "GN": ("N", "8D846E", 0, 0.85), "VA": ("N", "827B6C", 0, 0.92),
    "DA": ("N", "3A2A20", 0, 0.75), "TT": ("N", "3C4A38", 0, 0.12), "TT2": ("N", "3E2E17", 0, 0.12),
}  # fmt: skip


def khop_ngoi(z):
    """Ngòi quân dụng: mỏ vịt bật quanh mép sau đầu ngòi, chốt rút ngang."""
    return {"MoVit": (["mo_vit"], (-0.13, 0, z + 0.325), (0, 1, 0)), "Chot": (["chot"], (0.045, 0, z + 0.236), None)}


def chat(ma):
    if ma not in THEM:
        return vat_lieu.chat(ma)
    kieu, mau, kim, nham = THEM[ma]
    cu = vat_lieu.VAT_LIEU[kieu]
    vat_lieu.VAT_LIEU[kieu] = dict(cu, mau=mau, metallic=kim, roughness=nham)
    m = vat_lieu.chat(kieu)
    vat_lieu.VAT_LIEU[kieu] = cu
    return m


def lay_khoi(o):
    """Lưới đã vát, đã khoét của một khối, tam giác hóa: (đỉnh, tam giác, số cạnh hở)."""
    bm = bmesh.new()
    bm.from_mesh(o.data)
    ho = sum(len(e.link_faces) != 2 for e in bm.edges)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bm.verts.index_update()
    d = [o.matrix_world @ v.co for v in bm.verts]
    m = [[v.index for v in f.verts] for f in bm.faces if f.calc_area() > 1e-7]
    bm.free()
    return d, m, ho


def dung_mon(ma):
    """Dựng, chia theo phần chuyển động, bỏ mặt không bao giờ thấy trong phần của nó."""
    ten, cam, dong, _ = MON[ma]
    if isinstance(dong, str):
        dong = khop_ngoi(float(dong.split(":")[1]))
    getattr(hinh, ma)()
    kit.hoan_thien()
    bpy.context.view_layer.update()
    phan = {b: p for p, (ds, _, _) in dong.items() for b in ds}
    manh, ho = {}, 0
    for b, ds in kit.PARTS.items():
        for o in ds:
            d, m, h = lay_khoi(o)
            ho += h
            q = manh.setdefault(phan.get(b, "Than"), {"loai": "than", "mau": "", "vo": []})
            q["vo"].append({"dinh": d, "mat": m, "chat": o["chat"], "goc_min": 1.0})
    for q in manh.values():
        d, m = [], []
        for vo in q["vo"]:
            m += [[len(d) + j for j in t] for t in vo["mat"]]
            d += vo["dinh"]
        cay = BVHTree.FromPolygons(d, m)
        for vo in q["vo"]:
            vo["giu"] = dung.thay_duoc(vo["dinh"], vo["mat"], cay)
    khop = {"Than": {"cha": None, "goc": list(cam)}}
    for p, (_, goc, truc) in dong.items():
        khop[p] = {"cha": "Than", "goc": list(goc), **({"truc": list(truc)} if truc else {})}
    return manh, khop, ho


def vat_lieu_nuong(ma, kieu, anh):
    """Đổi vật liệu của khung súng thành phát sáng: màu nền (có mòn cạnh, bóng khe), hoặc độ nhám và kim loại."""
    m = chat(ma)
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    ra = next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL")
    ph = nt.nodes.new("ShaderNodeEmission")
    v = b.inputs["Base Color"]
    if kieu == "chat":
        ph.inputs[0].default_value = (0, b.inputs["Roughness"].default_value, b.inputs["Metallic"].default_value, 1)
    elif v.is_linked:
        nt.links.new(v.links[0].from_socket, ph.inputs[0])
    else:
        ph.inputs[0].default_value = v.default_value
    nt.links.new(ph.outputs[0], ra.inputs[0])
    nut = nt.nodes.new("ShaderNodeTexImage")
    nut.image = anh
    nt.nodes.active = nut
    return m


def nuong(ma, manh, ra, bo_nuong):
    """Gộp mọi mặt còn giữ thành một lưới, trải UV, nướng hai ảnh. Trả về UV theo góc của từng phần."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    d, m, vl, ds_chat, doan = [], [], [], [], {}
    for p, q in manh.items():
        t0 = len(m)
        for vo in q["vo"]:
            if vo["chat"] not in ds_chat:
                ds_chat.append(vo["chat"])
            m += [[len(d) + j for j in t] for t, g in zip(vo["mat"], vo["giu"]) if g]
            vl += [ds_chat.index(vo["chat"])] * sum(vo["giu"])
            d += vo["dinh"]
        doan[p] = (t0, len(m))
    me = bpy.data.meshes.new("gop")
    me.from_pydata(d, [], m)
    me.uv_layers.new(name="UV")
    o = bpy.data.objects.new("gop", me)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    # hàn đỉnh trùng chỉ để trải UV liền mảnh; thứ tự mặt không đổi
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(50), island_margin=0.004, area_weight=0.3)
    bpy.ops.object.mode_set(mode="OBJECT")
    uv = np.empty(len(me.loops) * 2, np.float32)
    me.uv_layers["UV"].data.foreach_get("uv", uv)
    uv = uv.reshape(-1, 3, 2)
    if not bo_nuong:
        bpy.ops.preferences.addon_enable(module="cycles")
        s = bpy.context.scene
        s.render.engine = "CYCLES"
        s.cycles.use_denoising = False
        s.view_settings.view_transform = "Standard"
        s.render.bake.margin, s.render.bake.use_clear = 5, True
        for kieu, mau in (("chat", 1), ("mau", 24)):
            im = bpy.data.images.new(kieu, CO_ANH, CO_ANH)
            if kieu == "chat":
                im.colorspace_settings.name = "Non-Color"
            s.cycles.samples = mau
            me.materials.clear()
            for c in ds_chat:
                me.materials.append(vat_lieu_nuong(c, kieu, im))
            me.polygons.foreach_set("material_index", vl)
            bpy.ops.object.bake(type="EMIT")
            im.filepath_raw = os.path.join(ra, f"{ma}-{kieu}.png")
            im.file_format = "PNG"
            im.save()
    return {p: uv[a:b] for p, (a, b) in doan.items()}


def lam(ma, ra, glb=None, bo_nuong=False):
    ten, cam, _, gan = MON[ma]
    k = TI_LE.get(ma) or TI_LE[ma[:2]]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    kit.PARTS.clear()
    manh, khop, ho = dung_mon(ma)
    uv = nuong(ma, manh, ra, bo_nuong)
    # về stud, gốc ở điểm cầm
    cam = Vector(cam)
    doi = lambda p: (Vector(p) - cam) * k  # noqa: E731
    for q in manh.values():
        for vo in q["vo"]:
            vo["dinh"] = [doi(p) for p in vo["dinh"]]
    for g in khop.values():
        g["goc"] = [round(x, 5) for x in doi(g["goc"])]
    diem = [p for q in manh.values() for vo in q["vo"] for p in vo["dinh"]]
    so = {
        "ten": ten,
        "co_stud": [round(max(p[i] for p in diem) - min(p[i] for p in diem), 3) for i in range(3)],
        "tam_giac": sum(sum(vo["giu"]) for q in manh.values() for vo in q["vo"]),
        "truoc_khi_bo_mat": sum(len(vo["mat"]) for q in manh.values() for vo in q["vo"]),
        "phan": {p: sum(sum(vo["giu"]) for vo in q["vo"]) for p, q in manh.items()},
        "canh_ho": ho,
        "gan": {t: [round(x, 4) for x in doi(p)] for t, p in gan.items()},
        "khop": khop,
    }
    dl = {"ma": ma, "co": so["co_stud"], "khop": khop, "gan": so["gan"], "manh": {p: dung.gop(q, uv[p], khop[p]["goc"]) for p, q in manh.items()}}
    for duoi, x in ((".json", dl), (".so.json", so)):
        with open(os.path.join(ra, ma + duoi), "w", encoding="utf-8") as f:
            json.dump(x, f, ensure_ascii=False, separators=(",", ":"))
    if glb and not bo_nuong:
        import xuat

        khoi7.MON[ma] = (None, {"ten": ten})
        os.makedirs(glb, exist_ok=True)
        xuat.xuat(ma, ra, glb)
    return so


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("ma", nargs="*")
    p.add_argument("--ra", default="/tmp/nem-model")
    p.add_argument("--glb")
    p.add_argument("--khong-nuong", action="store_true")
    a = p.parse_args()
    os.makedirs(a.ra, exist_ok=True)
    hong = False
    for ma in a.ma or MON:
        so = lam(ma, a.ra, a.glb, a.khong_nuong)
        qua = so["tam_giac"] > TRAN[ma[:2]]
        hong |= qua or bool(so["canh_ho"])
        print("@@", ma, so["ten"], so["co_stud"], so["truoc_khi_bo_mat"], "->", so["tam_giac"], so["phan"], "hở", so["canh_ho"], "QUÁ TRẦN" if qua else "", flush=True)
    sys.exit(1 if hong else 0)
