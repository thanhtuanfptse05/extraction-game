"""Chuẩn hóa model có sẵn (assets/models/Model Game) để đưa vào game (phiếu docs/demos/GD1.7-dua-model-vao-game.md).

Chạy bằng Blender 5.3 hoặc gói bpy 5.3 (cloud: pip install bpy==5.3.1), từ gốc repo:
  blender -b --factory-startup --python-exit-code 1 -P tools/models/chuan_hoa.py -- [--chi id1,id2] [--khong-anh] [--ra dir]
  --ra dir: ghi FBX, texture, icon, ảnh kiểm vào dir thay vì assets/ (chỉ cần số đo mới, giữ nguyên tệp đã tải lên).
  python -I -c "import runpy, sys; sys.argv = ['x', '--chi', 'wpn_rifle_sample']; runpy.run_path('tools/models/chuan_hoa.py')"

Đọc tools/models/danh_sach_gd1.json. Mỗi món đi qua đúng một khâu chung (skill roblox-game-builder,
blender-theo-anh.md mục 4b): bỏ đèn, camera, nền; xoay về một hướng; đưa về cỡ stud; gộp mesh theo mảnh; một vật
liệu một ảnh (tối đa 1024); đánh dấu điểm gắn; đo; xuất FBX theo luật xuất của Roblox; render icon và ảnh kiểm.

Ghi ra:
  assets/export/models/<id>.fbx     model để tải lên Roblox (tools/models/tai_len.py)
  assets/export/icons/<id>.png      icon ô đồ 512x512 nền trong suốt
  assets/renders/GD1/<id>.png       ảnh kiểm: điểm gắn (đồ cầm tay) hoặc model trên thân R15 khối (đồ mặc)
  tools/models/so_do_gd1.json       bảng số đo; tools/models/ghi_danh_muc.py đổi thành src/Shared/Models/Catalog.luau

Hệ trục (đầu ra, theo Roblox): stud; X sang phải, Y lên, -Z là mặt trước (LookVector).
  Súng, dao: nòng hay mũi chĩa -Z, phía trên súng là +Y. Đồ mặc: theo nhân vật R15 đứng thẳng nhìn -Z.
  Điểm gắn ghi vị trí stud tính từ tâm hộp bao của mảnh (MeshPart của Roblox đặt gốc ở tâm hộp bao).
Trong Blender trước khi xuất: mặt trước nhìn -Y, lên +Z; xuất "Z Forward, Y Up, FBX Unit Scale", 1 đơn vị = 1 stud,
Path Mode Copy + Embed Textures (trang Blender và Export requirements của Roblox Creator Docs, đọc 19/12/2026).
"""

import json
import math
import os
import shutil
import sys
import tempfile

import bpy
from bpy_extras.io_utils import axis_conversion
from mathutils import Matrix, Vector

GOC = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
NGUON = os.path.join(GOC, "assets", "models", "Model Game")
DANH_SACH = os.path.join(GOC, "tools", "models", "danh_sach_gd1.json")
RA_MODEL = os.path.join(GOC, "assets", "export", "models")
RA_ICON = os.path.join(GOC, "assets", "export", "icons")
RA_TEXTURE = os.path.join(GOC, "assets", "export", "textures")  # dự phòng khi Roblox bỏ texture nhúng trong FBX
RA_KIEM = os.path.join(GOC, "assets", "renders", "GD1")
SO_DO = os.path.join(GOC, "tools", "models", "so_do_gd1.json")

# ---- Số chung (Claude quyết, Tuán chốt 2026-12-18: cỡ stud, chỗ cầm, điểm gắn là việc của Claude) ----
# Tệp FBX của Codex tính bằng mét, 0,28 m mỗi stud, đồ mặc khớp thân R15 (tools/roblox-field/SKILL.md).
MET_MOI_STUD_CODEX = 0.28
# Súng và dao: súng trường mẫu dài 3,0 stud (khung-sung.md, Tuán duyệt 18/12). AK47 của Codex dài 1,008 m, nên
# mọi súng và dao dùng chung một tỉ lệ để giữ tương quan to nhỏ giữa các khẩu; món nào cần khác thì ghi "dai".
MET_MOI_STUD_VU_KHI = 1.008 / 3.0
ANH_TOI_DA = 1024  # Roblox thu mọi ảnh về tối đa 1024
TAM_GIAC_TOI_DA = 20000  # giới hạn một mesh của Roblox
TAM_GIAC_CANH_BAO = {"sung": 8000, "dao": 5000, "cam": 9000, "giap": 10000, "mu": 10000, "balo": 5000}

# Điểm thân R15 trên khung R15 của Codex (Blender, stud, chân ở z = 0, nhân vật nhìn -Y, bên trái là +X).
# HatAttachment, BodyBackAttachment lấy đúng Empty Codex đặt trong tệp mũ, balo. Các điểm còn lại đặt trên khung
# xương R15 trong tệp giáp (UpperTorso 2,4-4,0, sâu 1; LowerTorso 2,0-2,4; cánh tay trên tâm x = ±1,5, rộng 1;
# vai ở z = 3,763) theo vị trí tương đối đo trên avatar R15 thật trong Studio (20/12/2026, tỉ lệ 1):
#   BodyFront  UpperTorso (0, -0,05, -0,481), cỡ (1,839, 1,901, 1,073): gần tâm thân, sát mặt trước
#   WaistFront LowerTorso (0, -0,328, -0,52), cỡ (1,672, 0,632, 1,037): ở mặt dưới, mặt trước
#   Shoulder   UpperArm (±0,184 vào trong, 0,51, -0,075), cỡ (0,942, 1,213, 0,759): cao 3,74 tính từ chân
# Avatar mỗi người khác nhau; điểm gắn bám theo Attachment của từng avatar nên chỉ cần đúng vị trí tương đối.
DIEM_THAN = {
    "HatAttachment": (0.0, 0.0, 5.1),
    "BodyBackAttachment": (0.0, 0.5, 3.2),
    "BodyFrontAttachment": (0.0, -0.45, 3.16),
    "WaistFrontAttachment": (0.0, -0.5, 2.0),
    "LeftShoulderAttachment": (1.3, -0.08, 3.75),
    "RightShoulderAttachment": (-1.3, -0.08, 3.75),
}
# Mảnh giáp của Codex -> điểm thân (Contracts/Assets BODY_POINTS).
MANH_GIAP = {
    "Vest": "BodyFrontAttachment",
    "LowerGuard": "WaistFrontAttachment",
    "Pauldron_L": "LeftShoulderAttachment",
    "Pauldron_R": "RightShoulderAttachment",
}

# Blender (mặt trước -Y, lên +Z) -> Roblox, đúng phép đổi trục bộ xuất FBX dùng với "Z Forward, Y Up".
DOI_TRUC = axis_conversion(from_forward="Y", from_up="Z", to_forward="Z", to_up="Y").to_4x4()


def doc_tham_so():
    global RA_MODEL, RA_ICON, RA_TEXTURE, RA_KIEM
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else sys.argv[1:]
    chi, anh = None, True
    i = 0
    while i < len(argv):
        if argv[i] == "--chi":
            chi = set(argv[i + 1].split(","))
            i += 1
        elif argv[i] == "--khong-anh":
            anh = False
        elif argv[i] == "--ra":
            ra = os.path.abspath(argv[i + 1])
            RA_MODEL, RA_ICON = os.path.join(ra, "models"), os.path.join(ra, "icons")
            RA_TEXTURE, RA_KIEM = os.path.join(ra, "textures"), os.path.join(ra, "renders")
            i += 1
        i += 1
    return chi, anh


def r3(v):
    return [round(float(x), 4) + 0.0 for x in v]


def sang_roblox(v):
    """Vector Blender (đã chuẩn hóa) -> mảng {x, y, z} theo trục Roblox."""
    return r3(DOI_TRUC.to_3x3() @ Vector(v))


def co_roblox(kich):
    return [abs(x) for x in sang_roblox(kich)]


def lam_sach():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.unit_settings.system = "NONE"
    s.unit_settings.scale_length = 1.0


def tim_fbx(thu_muc):
    fs = [f for f in os.listdir(thu_muc) if f.lower().endswith(".fbx")]
    if len(fs) != 1:
        raise RuntimeError(f"{thu_muc}: cần đúng 1 tệp FBX, có {fs}")
    return os.path.join(thu_muc, fs[0])


def ap_bien_doi(obj, m):
    """Đưa biến đổi thế giới (nhân thêm m) vào dữ liệu mesh, để vật ở gốc, không cha."""
    mw = m @ obj.matrix_world
    if obj.data.users > 1:
        obj.data = obj.data.copy()
    obj.parent = None
    obj.data.transform(mw)
    if mw.determinant() < 0:
        obj.data.flip_normals()
    obj.matrix_world = Matrix.Identity(4)


def anh_cua(objs):
    for o in objs:
        for slot in o.material_slots:
            mat = slot.material
            if mat and mat.use_nodes:
                for n in mat.node_tree.nodes:
                    if n.type == "TEX_IMAGE" and n.image and n.image.size[0] > 0:
                        return n.image
    return None


def mot_uv(o):
    uvs = o.data.uv_layers
    if len(uvs) == 0:
        raise RuntimeError(f"{o.name}: không có UV")
    giu = uvs.active_render if uvs.active_render else uvs[0]
    for u in [u for u in uvs if u != giu]:
        uvs.remove(u)
    uvs[0].name = "UVMap"


def gop(objs, ten):
    for o in objs:
        mot_uv(o)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1:
        bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active
    o.name = ten
    o.data.name = ten
    return o


def vat_lieu_mot_anh(o, anh, ten, thu_tam):
    """Một vật liệu, một ảnh tối đa ANH_TOI_DA, lưu PNG để bộ xuất FBX nhúng vào."""
    w, h = anh.size
    k = min(1.0, ANH_TOI_DA / max(w, h))
    moi = anh.copy()
    moi.name = f"{ten}_tex"
    if k < 1.0:
        moi.scale(max(1, round(w * k)), max(1, round(h * k)))
    duong = os.path.join(thu_tam, f"{ten}.png")
    moi.filepath_raw = duong
    moi.file_format = "PNG"
    moi.save()
    mat = bpy.data.materials.new(f"{ten}_mat")
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Roughness"].default_value = 0.8
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = moi
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    o.data.materials.clear()
    o.data.materials.append(mat)
    for p in o.data.polygons:
        p.material_index = 0
    return list(moi.size)


def hop_bao(objs):
    mn = Vector((1e9, 1e9, 1e9))
    mx = Vector((-1e9, -1e9, -1e9))
    for o in objs:
        for v in o.data.vertices:
            c = o.matrix_world @ v.co
            mn = Vector(map(min, mn, c))
            mx = Vector(map(max, mx, c))
    return mn, mx


def tam_giac(o):
    o.data.calc_loop_triangles()
    return len(o.data.loop_triangles)


def dau_nong(o):
    """Tâm lát cắt ở đầu nòng: các đỉnh trong 3% chiều dài tính từ điểm xa nhất về phía -Y."""
    mn, mx = hop_bao([o])
    dai = mx.y - mn.y
    lat = [o.matrix_world @ v.co for v in o.data.vertices if (o.matrix_world @ v.co).y <= mn.y + 0.03 * dai]
    a = Vector(map(min, *[tuple(p) for p in lat])) if len(lat) > 1 else lat[0]
    b = Vector(map(max, *[tuple(p) for p in lat])) if len(lat) > 1 else lat[0]
    return Vector(((a.x + b.x) / 2, mn.y, (a.z + b.z) / 2))


def chuan_hoa_mot(muc, thu_tam):
    lam_sach()
    loai = muc["loai"]
    thu_muc = os.path.join(NGUON, muc["nguon"])
    bpy.ops.import_scene.fbx(filepath=tim_fbx(thu_muc))
    empties = {o.name: o.matrix_world.translation.copy() for o in bpy.data.objects if o.type == "EMPTY"}
    meshes = [o for o in bpy.data.objects if o.type == "MESH"]
    anh = anh_cua(meshes)
    if anh is None:
        raise RuntimeError(f"{muc['id']}: không thấy ảnh texture")

    # Tỉ lệ và hướng.
    xoay = Matrix.Identity(4)
    if loai in ("sung", "dao"):
        xoay = Matrix.Rotation(math.pi, 4, "Z")  # Codex để nòng chĩa +Y; mặt trước của game là -Y
        ti_le = 1.0 / MET_MOI_STUD_VU_KHI
    else:
        ti_le = 1.0 / MET_MOI_STUD_CODEX
    m = xoay @ Matrix.Scale(ti_le, 4)
    for o in meshes:
        ap_bien_doi(o, m)
    if "dai" in muc:  # chiều dài riêng của món (theo trục trước sau)
        mn, mx = hop_bao(meshes)
        k = muc["dai"] / (mx.y - mn.y)
        for o in meshes:
            o.data.transform(Matrix.Scale(k, 4))
        m = Matrix.Scale(k, 4) @ m
        ti_le *= k
    diem_goc = {ten: m @ p for ten, p in empties.items()}
    for o in [o for o in bpy.data.objects if o.type != "MESH"]:
        bpy.data.objects.remove(o)

    # Mảnh.
    if loai == "giap":
        manh = []
        for o in meshes:
            if o.name not in MANH_GIAP:
                raise RuntimeError(f"{muc['id']}: mảnh lạ {o.name}")
            manh.append((o.name, MANH_GIAP[o.name], [o]))
        manh.sort(key=lambda m: list(MANH_GIAP).index(m[0]))  # mảnh thân (Vest) đứng đầu: mảnh chính của Model
    elif loai == "mu":
        manh = [("Helmet", "HatAttachment", meshes)]
    elif loai == "balo":
        manh = [("Backpack", "BodyBackAttachment", meshes)]
    else:
        manh = [("Main", None, meshes)]

    ten_anh = None
    ket_qua_manh, diem, objs = [], {}, []
    for ten, diem_than, ds in manh:
        o = gop(ds, f"{muc['id']}_{ten}" if len(manh) > 1 else muc["id"])
        ten_anh = vat_lieu_mot_anh(o, anh, o.name, thu_tam)
        mn, mx = hop_bao([o])
        tam = (mn + mx) / 2
        ket_qua_manh.append(
            {"name": ten, "bodyPoint": diem_than, "size": co_roblox(mx - mn), "tris": tam_giac(o), "center": sang_roblox(tam)}
        )
        if diem_than:
            if diem_than in diem_goc:
                p = diem_goc[diem_than]
            else:
                p = Vector(DIEM_THAN[diem_than])
            diem[diem_than] = {"piece": ten, "pos": sang_roblox(p - tam), "rot": [0, 0, 0]}
        else:
            if "RightGripAttachment" not in diem_goc:
                raise RuntimeError(f"{muc['id']}: thiếu Empty RightGripAttachment")
            diem["Grip"] = {"piece": ten, "pos": sang_roblox(diem_goc["RightGripAttachment"] - tam), "rot": [0, 0, 0]}
            if loai == "sung":
                if "LeftHandTarget" in diem_goc:
                    diem["Support"] = {"piece": ten, "pos": sang_roblox(diem_goc["LeftHandTarget"] - tam), "rot": [0, 0, 0]}
                diem["Muzzle"] = {"piece": ten, "pos": sang_roblox(dau_nong(o) - tam), "rot": [0, 0, 0]}
        objs.append(o)

    mn, mx = hop_bao(objs)
    tris = sum(p["tris"] for p in ket_qua_manh)
    canh_bao = []
    for p in ket_qua_manh:
        if p["tris"] > TAM_GIAC_TOI_DA:
            canh_bao.append(f"mảnh {p['name']} {p['tris']} tam giác, quá giới hạn Roblox {TAM_GIAC_TOI_DA}")
    if tris > TAM_GIAC_CANH_BAO[loai]:
        canh_bao.append(f"{tris} tam giác, quá mức gợi ý {TAM_GIAC_CANH_BAO[loai]} của nhóm")
    return {
        "id": muc["id"],
        "kind": "worn" if loai in ("giap", "mu", "balo") else "held",
        "loai": loai,
        "source": "assets/models/Model Game/" + muc["nguon"],
        "size": co_roblox(mx - mn),
        "tris": tris,
        "scale": round(ti_le, 4),
        "texture": ten_anh,
        "pieces": ket_qua_manh,
        "points": diem,
        "warnings": canh_bao,
    }, objs


def xuat_fbx(objs, duong):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.ops.export_scene.fbx(
        filepath=duong,
        use_selection=True,
        object_types={"MESH"},
        apply_unit_scale=True,
        apply_scale_options="FBX_SCALE_UNITS",
        axis_forward="Z",
        axis_up="Y",
        path_mode="COPY",
        embed_textures=True,
        mesh_smooth_type="FACE",
        use_mesh_modifiers=True,
        add_leaf_bones=False,
        bake_anim=False,
    )


# ---- Ảnh ----


def dung_den(tam, ban_kinh):
    w = bpy.data.worlds.new("nen")
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.9, 0.92, 0.95, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.6
    bpy.context.scene.world = w
    for ten, huong, nang in (("key", (-0.5, -1.0, 1.2), 4.0), ("fill", (1.2, -0.4, 0.5), 1.5), ("rim", (0.3, 1.2, 0.8), 2.5)):
        d = bpy.data.lights.new(ten, "SUN")
        d.energy = nang
        o = bpy.data.objects.new(ten, d)
        bpy.context.collection.objects.link(o)
        o.rotation_euler = Vector(huong).to_track_quat("Z", "Y").to_euler()


def dung_camera(tam, huong, kich, len_tren=(0, 0, 1)):
    cam = bpy.data.cameras.new("cam")
    cam.type = "ORTHO"
    cam.ortho_scale = kich
    o = bpy.data.objects.new("cam", cam)
    bpy.context.collection.objects.link(o)
    h = Vector(huong).normalized()
    o.location = tam + h * 50
    o.rotation_euler = (-h).to_track_quat("-Z", "Y").to_euler()
    cam.clip_end = 200
    bpy.context.scene.camera = o
    return o


def chup(duong, w, h, trong_suot):
    s = bpy.context.scene
    s.render.engine = "CYCLES"
    s.cycles.device = "CPU"
    s.cycles.samples = 24
    s.cycles.use_denoising = True
    s.render.resolution_x, s.render.resolution_y = w, h
    s.render.resolution_percentage = 100
    s.render.film_transparent = trong_suot
    s.render.image_settings.file_format = "PNG"
    s.render.image_settings.color_mode = "RGBA" if trong_suot else "RGB"
    s.view_settings.view_transform = "Standard"
    s.render.filepath = duong
    bpy.ops.render.render(write_still=True)


def bo_khung(mn, mx, huong, ngang_tren_doc=1.0):
    """Cỡ khung ortho (theo cạnh dài của ảnh) vừa hộp bao khi nhìn theo huong."""
    h = Vector(huong).normalized()
    ben = h.cross(Vector((0, 0, 1)))
    if ben.length < 1e-6:
        ben = Vector((1, 0, 0))
    ben.normalize()
    len_ = ben.cross(h).normalized()
    goc = [Vector((x, y, z)) for x in (mn.x, mx.x) for y in (mn.y, mx.y) for z in (mn.z, mx.z)]
    rong = max(p.dot(ben) for p in goc) - min(p.dot(ben) for p in goc)
    cao = max(p.dot(len_) for p in goc) - min(p.dot(len_) for p in goc)
    if ngang_tren_doc >= 1.0:
        return max(rong, cao * ngang_tren_doc) * 1.12
    return max(rong / ngang_tren_doc, cao) * 1.12


def icon(objs, loai, duong):
    mn, mx = hop_bao(objs)
    tam = (mn + mx) / 2
    # Súng, dao: nhìn ngang bên phải súng (phía cửa tống vỏ), nòng sang phải ảnh, hơi từ trên.
    # Balo: góc 3/4 phía sau lưng (mặt túi, không phải mặt quai). Đồ khác: góc 3/4 mặt trước.
    if loai in ("sung", "dao"):
        huong = (-1.0, 0.0, 0.25)
    elif loai == "balo":
        huong = (-0.8, 1.0, 0.7)
    else:
        huong = (-0.8, -1.0, 0.7)
    dung_den(tam, (mx - mn).length)
    dung_camera(tam, huong, bo_khung(mn, mx, huong))
    chup(duong, 512, 512, True)


def hinh_nom():
    """Thân R15 khối (số theo khung xương R15 trong tệp giáp của Codex) để xem đồ mặc ngồi đúng chỗ."""
    khoi = [
        ((0, 0, 4.5), (1.2, 1.2, 1.2)),
        ((0, 0, 3.2), (2.0, 1.0, 1.6)),
        ((0, 0, 2.2), (2.0, 1.0, 0.4)),
        ((1.5, 0, 3.0), (1.0, 1.0, 2.0)),
        ((-1.5, 0, 3.0), (1.0, 1.0, 2.0)),
        ((0.5, 0, 1.0), (1.0, 1.0, 2.0)),
        ((-0.5, 0, 1.0), (1.0, 1.0, 2.0)),
    ]
    mat = bpy.data.materials.new("than")
    mat.use_nodes = True
    next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (0.55, 0.57, 0.6, 1)
    for tam, kich in khoi:
        bpy.ops.mesh.primitive_cube_add(location=tam)
        o = bpy.context.active_object
        o.scale = (kich[0] / 2, kich[1] / 2, kich[2] / 2)
        o.data.materials.append(mat)


def anh_kiem(objs, ket_qua, duong):
    """Đồ cầm tay: nhìn ngang, dấu đỏ Grip, xanh dương Support, xanh lá Muzzle. Đồ mặc: trên thân R15 khối."""
    mn, mx = hop_bao(objs)
    if ket_qua["kind"] == "held":
        mau = {"Grip": (230, 30, 30), "Support": (30, 80, 255), "Muzzle": (20, 200, 60)}
        tam_manh = {p["name"]: p["center"] for p in ket_qua["pieces"]}
        nghich = DOI_TRUC.to_3x3().inverted()
        huong = (-1.0, 0.0, 0.0)
        dung_den((mn + mx) / 2, 1)
        w, h = 900, 500
        cam = dung_camera((mn + mx) / 2, huong, bo_khung(mn, mx, huong, w / h))
        chup(duong, w, h, False)
        # Chấm điểm gắn vẽ đè lên ảnh (điểm Grip nằm trong báng nên vẽ 3D sẽ bị che).
        from bpy_extras.object_utils import world_to_camera_view
        from PIL import Image, ImageDraw

        anh = Image.open(duong).convert("RGB")
        ve = ImageDraw.Draw(anh)
        for ten, d in ket_qua["points"].items():
            p = nghich @ (Vector(tam_manh[d["piece"]]) + Vector(d["pos"]))
            c = world_to_camera_view(bpy.context.scene, cam, p)
            x, y = c.x * w, (1 - c.y) * h
            ve.ellipse((x - 9, y - 9, x + 9, y + 9), outline=mau[ten], width=4)
            ve.line((x - 14, y, x + 14, y), fill=mau[ten], width=2)
            ve.line((x, y - 14, x, y + 14), fill=mau[ten], width=2)
            ve.text((x + 12, y - 24), ten, fill=mau[ten])
        anh.save(duong)
        return
    hinh_nom()
    mn2 = Vector((min(mn.x, -2.0), min(mn.y, -0.5), 0.0))
    mx2 = Vector((max(mx.x, 2.0), max(mx.y, 0.5), max(mx.z, 5.2)))
    tam = (mn2 + mx2) / 2
    dung_den(tam, 1)
    # Hai cảnh cạnh nhau: trước (nhìn từ -Y) và nghiêng (nhìn từ +X).
    tam_files = []
    for i, huong in enumerate(((0.0, -1.0, 0.0), (1.0, 0.0, 0.0))):
        dung_camera(tam, huong, 6.4)
        f = duong.replace(".png", f"_{i}.png")
        chup(f, 500, 560, False)
        tam_files.append(f)
    from PIL import Image  # chỉ cần cho ảnh kiểm đồ mặc

    anh = [Image.open(f) for f in tam_files]
    gh = Image.new("RGB", (sum(a.width for a in anh), anh[0].height), "white")
    x = 0
    for a in anh:
        gh.paste(a, (x, 0))
        x += a.width
    gh.save(duong)
    for f in tam_files:
        os.remove(f)


def main():
    chi, co_anh = doc_tham_so()
    ds = json.load(open(DANH_SACH, encoding="utf-8"))["models"]
    for d in (RA_MODEL, RA_ICON, RA_KIEM, RA_TEXTURE):
        os.makedirs(d, exist_ok=True)
    cu = {}
    if os.path.exists(SO_DO):
        cu = {m["id"]: m for m in json.load(open(SO_DO, encoding="utf-8"))["models"]}
    loi = []
    with tempfile.TemporaryDirectory() as thu_tam:
        for muc in ds:
            if chi and muc["id"] not in chi:
                continue
            try:
                kq, objs = chuan_hoa_mot(muc, thu_tam)
                xuat_fbx(objs, os.path.join(RA_MODEL, f"{muc['id']}.fbx"))
                # mọi mảnh dùng chung một ảnh: chép ảnh của mảnh đầu làm texture dự phòng
                shutil.copyfile(os.path.join(thu_tam, f"{objs[0].name}.png"), os.path.join(RA_TEXTURE, f"{muc['id']}.png"))
                if co_anh:
                    icon(objs, muc["loai"], os.path.join(RA_ICON, f"{muc['id']}.png"))
                    # ảnh kiểm dựng thêm vật vào cảnh, nên dựng lại từ đầu cho sạch
                    kq2, objs2 = chuan_hoa_mot(muc, thu_tam)
                    try:
                        anh_kiem(objs2, kq2, os.path.join(RA_KIEM, f"{muc['id']}.png"))
                    except ImportError:  # Python của Blender không có Pillow: bỏ ảnh kiểm, vẫn có FBX và icon
                        print(f"[chuan_hoa] {muc['id']}: bỏ ảnh kiểm (thiếu Pillow)", flush=True)
                cu[muc["id"]] = kq
                canh = ("  CẢNH BÁO: " + "; ".join(kq["warnings"])) if kq["warnings"] else ""
                print(f"[chuan_hoa] {kq['id']:24s} {kq['kind']:4s} cỡ {kq['size']} {kq['tris']} tam giác{canh}", flush=True)
            except Exception as e:  # một món hỏng không chặn cả lô
                loi.append(f"{muc['id']}: {e}")
                print(f"[chuan_hoa] LỖI {muc['id']}: {e}", flush=True)
    thu_tu = [m["id"] for m in ds]
    ra = {
        "_ghi_chu": "Sinh bởi tools/models/chuan_hoa.py, không sửa tay. Trục Roblox, stud, điểm tính từ tâm hộp bao của mảnh.",
        "models": [cu[i] for i in thu_tu if i in cu],
    }
    with open(SO_DO, "w", encoding="utf-8") as f:
        json.dump(ra, f, ensure_ascii=False, indent=1)
        f.write("\n")
    print(f"[chuan_hoa] xong {len(ra['models'])} món, {len(loi)} lỗi")
    if loi:
        print("\n".join(loi))
        sys.exit(1)


main()
