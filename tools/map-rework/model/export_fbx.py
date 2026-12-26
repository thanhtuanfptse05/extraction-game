"""Xuất từng model của bộ kit thành một tệp .fbx để tải lên Roblox, kèm bảng kích thước và tâm.

Chạy bằng Python có bpy:   python3 -I export_fbx.py <thư mục ra> [module ...] [--chi ten1,ten2]
Chạy bằng Blender:         blender -b --python export_fbx.py -- <thư mục ra> [module ...] [--chi ten1,ten2]

Module "sua_kit" là các món gốc của bộ kit đã được sửa (cần MAP_KIT_BLEND); va_cham của chúng để trống: giữ kiểu đang có trong map.

Hình được quay sẵn 180 độ quanh trục đứng vì Roblox đọc trục từ đầu tệp FBX. Trong kit-moi.json:
size và tam (tâm hộp bao so với gốc món) theo trục Roblox; đặt PivotOffset = -tam để gốc món trùng bản Blender.
"""
import importlib
import json
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import duong_dan  # noqa: E402
import bpy  # noqa: E402
import kitlib  # noqa: E402
from mathutils import Matrix  # noqa: E402

# Kiểu va chạm trong Roblox. Không có tên ở đây thì là "Hull". "Khong": chỉ là hình. "Cay": chỉ thân cây va chạm.
VA_CHAM = {
    "PreciseConvexDecomposition": """fwall_bay wall_go_door wall_go_window wall_tre_door wall_tre_window den_mouth gate_farm stall_frame dam_wall dam_gate
        crane_gantry billboard water_wheel windmill radio_mast dish conveyor_tall tent_big bunk_bed cliff_low cliff_quarry net_rack crusher shelf_tall sign_board
        fence_tre dock_rail rail_buffer pump_big excavator tank_h cart trailer tractor
        flag_camp car_wreck boat_beached log_pile hay_stack saw_table wheelbarrow stall_table cot concrete_pipe drill_press stool bench bed desk well
        roof_shed_24 stack sign_gas roof_16_lam roof_24_la roof_24_san roof_24_thong roof_32_lam roof_32_san roof_32_thong lamp campfire""".split(),
    "Box": """floor_16 wall_go_solid wall_tre_solid post_go post_tre dock_deck dock_post loot_safe loot_crate_mil radio_rack control_panel woodpile lumber_stack
        hay_bale sink""".split(),
    "Khong": "cloud_a cloud_b cloud_c cloud_d fern lily crop field_rows jeep xe_san mai_bat noi_treo vong_rut san_dat lum_jeep lum_xe rail_bed rail_track nest bones basket".split(),
    "Cay": "tree_red bamboo_a bamboo_b".split(),
}
KIEU = {n: k for k, v in VA_CHAM.items() for n in v}

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
chi = None
if "--chi" in args:
    i = args.index("--chi")
    chi = set(args[i + 1].split(","))
    args = args[:i] + args[i + 2:]
ra = args[0]
mods = args[1:] or ["models_b1", "models_b2", "models_b3", "models_b4"]
kitlib.load_style(duong_dan.style())
os.makedirs(os.path.join(ra, "models"), exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
try:
    bpy.ops.preferences.addon_enable(module="io_scene_fbx")
except Exception as e:  # bản bpy đã bật sẵn thì bỏ qua
    print("fbx:", e)
mat = bpy.data.materials.new("matte_clay")
quay = Matrix.Rotation(math.pi, 4, "Z")
bang = []


def mon(ten):
    """Lần lượt trả về (tên, nhóm, object, kiểu va chạm) của một module."""
    if ten == "sua_kit":
        import sua_kit
        for name, (tep, _) in sua_kit.SUA.items():
            if not chi or name in chi:
                yield name, tep, sua_kit.doi_tuong(bpy, name, duong_dan.kit_blend(tep + ".blend"), mat), None
        return
    for name, group, fn, kw in importlib.import_module(ten).REG:
        if chi and name not in chi:
            continue
        m = kitlib.Model(name, group, ground=kw.get("ground", True), ao=kw.get("ao", 1.0), note=kw.get("note", ""))
        fn(m)
        m.bake()
        yield name, group, kitlib.to_blender(m, bpy, mat), KIEU.get(name, "Hull")


for ten in mods:
    for name, group, o, va in mon(ten):
        if o.name not in bpy.context.scene.collection.objects:
            bpy.context.scene.collection.objects.link(o)
        v = [tuple(q.co) for q in o.data.vertices]  # Blender (x, y, z) = Roblox (x, -z, y)
        lo = [min(q[k] for q in v) for k in range(3)]
        hi = [max(q[k] for q in v) for k in range(3)]
        bang.append(dict(name=name, group=group, dot=ten, tris=sum(len(p.vertices) - 2 for p in o.data.polygons), va_cham=va,
                         size=[round(hi[0] - lo[0], 4), round(hi[2] - lo[2], 4), round(hi[1] - lo[1], 4)],
                         tam=[round((hi[0] + lo[0]) / 2, 4), round((hi[2] + lo[2]) / 2, 4), round(-(hi[1] + lo[1]) / 2, 4)]))
        o.data.transform(quay)
        bpy.ops.object.select_all(action="DESELECT")
        o.select_set(True)
        bpy.context.view_layer.objects.active = o
        o.data.color_attributes.active_color_index = o.data.color_attributes.find("Col")
        bpy.ops.export_scene.fbx(filepath=os.path.join(ra, "models", name + ".fbx"), use_selection=True, object_types={"MESH"}, apply_unit_scale=True,
                                 apply_scale_options="FBX_SCALE_UNITS", axis_forward="Z", axis_up="Y", use_triangles=True, mesh_smooth_type="FACE", colors_type="SRGB", prioritize_active_color=True, bake_anim=False, add_leaf_bones=False, path_mode="STRIP")
        bpy.data.objects.remove(o)
if chi and chi - {b["name"] for b in bang}:
    raise SystemExit("không thấy: %s" % sorted(chi - {b["name"] for b in bang}))
with open(os.path.join(ra, "kit-moi.json"), "w", encoding="utf-8") as f:
    json.dump(dict(style=kitlib.PACK, models=bang), f, ensure_ascii=False, indent=1)
print("đã xuất", len(bang), "model,", sum(b["tris"] for b in bang), "tam giác")
