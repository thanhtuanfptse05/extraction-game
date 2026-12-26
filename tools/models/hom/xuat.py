"""Xuất hòm và thẻ ra FBX để tải lên Roblox, kèm bảng số cho code và cho script dựng trong Studio.

  python3 xuat.py <thư mục json của dung.py> <thư mục ra>       (cần gói bpy; đặt BPY_DIR nếu cài riêng)

Ra: models/hom_<mã>.fbx (thẻ: models/the_<mã>.fbx), hom.json (cỡ, tâm, chất liệu từng mảnh), CrateLooks.luau
(chép vào src/Shared/Config) và hom_mo.json (chép vào tools/map-rework/lop-game: chỗ nắp chiếm khi mở, để đặt hòm không vướng tường).
Tọa độ Roblox (x, y, z) = Blender (x, z, -y); mặt trước hòm quay về +Z. Lưới xoay sẵn 180 độ như model của map.
"""
import glob
import json
import math
import os
import sys

if os.environ.get("BPY_DIR"):
    sys.path.insert(0, os.environ["BPY_DIR"])
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import anh  # noqa: E402
import bpy  # noqa: E402
from mathutils import Euler, Matrix, Vector  # noqa: E402

MAU_CAP = {1: "FFFFFF", 2: "5BBF62", 3: "4C9BF0", 4: "A66BF0", 5: "F5C518", 6: "FF3B3B"}
rb = lambda p: [round(p[0], 4) + 0.0, round(p[2], 4) + 0.0, round(-p[1], 4) + 0.0]
hexa = lambda c: "".join("%02X" % round(v * 255) for v in c)


def tach_mau(q):
    """Mảnh phát sáng: mỗi màu một lưới, vì Neon lấy màu của Part."""
    nhom = {}
    for f, c in zip(q["f"], q["c"]):
        nhom.setdefault(hexa(c[0]), []).append(f)
    for mau, fs in sorted(nhom.items()):
        d = sorted({i for f in fs for i in f})
        m = {a: b for b, a in enumerate(d)}
        yield mau, dict(loai="sang", p=[q["p"][i] for i in d], f=[[m[i] for i in f] for f in fs], c=[[[1, 1, 1]] * 3] * len(fs), nhan=[q["nhan"][i] for i in d])


def cac_manh(d):
    for ten, q in d["manh"].items():
        if q["loai"] == "sang":
            for i, (mau, r) in enumerate(tach_mau(q), 1):
                yield "%s%s%d" % (ten, "" if ten.endswith("Sang") else "_Sang", i), r, mau
        elif q["loai"] == "vien" and d["cap"] < 7:
            yield ten, dict(q, c=[[[1, 1, 1]] * 3] * len(q["f"])), MAU_CAP[d["cap"]]
        else:
            yield ten, q, None


def fbx(d, tep):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    try:
        bpy.ops.preferences.addon_enable(module="io_scene_fbx")
    except Exception:  # bản bpy đã bật sẵn thì bỏ qua
        pass
    quay = Matrix.Rotation(math.pi, 4, "Z")
    mat = bpy.data.materials.new("hom")
    ra = []
    for ten, q, mau in cac_manh(d):
        me = anh.luoi(ten, q)
        lo, hi = [min(p[k] for p in q["p"]) for k in range(3)], [max(p[k] for p in q["p"]) for k in range(3)]
        co = [round(hi[k] - lo[k], 4) for k in (0, 2, 1)]
        ra.append(dict(ten=ten, loai=q["loai"], mau=mau, tam_giac=len(q["f"]), co=co, tam=rb([(a + b) / 2 for a, b in zip(lo, hi)])))
        me.transform(quay)
        c = me.color_attributes["Col"]
        b = me.color_attributes.new("Mau", "BYTE_COLOR", "CORNER")
        for x, y in zip(b.data, c.data):
            x.color = y.color
        me.color_attributes.remove(me.color_attributes["Col"])
        me.color_attributes.active_color_index = 0
        me.materials.append(mat)
        o = bpy.data.objects.new(ten, me)
        bpy.context.collection.objects.link(o)
        o.select_set(True)
    bpy.ops.export_scene.fbx(filepath=tep, use_selection=True, object_types={"MESH"}, apply_unit_scale=True, apply_scale_options="FBX_SCALE_UNITS",
                             axis_forward="Z", axis_up="Y", use_triangles=True, mesh_smooth_type="OFF", colors_type="SRGB", prioritize_active_color=True,
                             bake_anim=False, add_leaf_bones=False, path_mode="STRIP")
    return ra


def nap_mo(d):
    """Hộp bao từng phần nắp lúc mở hết, trục của Blender: x0, x1, y0, y1, z0, z1."""
    ra = []
    for ten, k in d["khop"].items():
        p = [p for t, q in d["manh"].items() if t.split("_")[0] == ten and q["loai"] in ("than", "sang") for p in q["p"]]
        if p and (k["mo"] or k["truot"]):
            goc = Vector(k["goc"])
            xoay = Matrix.Rotation(math.radians(k["mo"]), 3, Vector(k["truc"])) if k["truc"] else Matrix.Identity(3)
            v = [xoay @ (Vector(q) - goc) + goc + Vector(k["truot"] or (0, 0, 0)) for q in p]
            ra.append([round(f(q[i] for q in v), 2) for i in range(3) for f in (min, max)])
    return ra


def so(v):
    return "%g" % (round(v, 3) + 0.0)


def v3(p):
    return "{ %s }" % ", ".join(map(so, p))


def main(vao, ra):
    os.makedirs(os.path.join(ra, "models"), exist_ok=True)
    bang, hom, the = {}, [], []
    for tep in sorted(glob.glob(os.path.join(vao, "??.json"))):
        d = json.load(open(tep, encoding="utf-8"))
        ten = ("hom_" if d["cap"] else "the_") + d["ma"]
        bang[ten] = fbx(d, os.path.join(ra, "models", ten + ".fbx"))
        (hom if d["cap"] else the).append(d)
    json.dump(bang, open(os.path.join(ra, "hom.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    o = ["--!strict",
         "-- Model hòm loot: 21 mẫu, mỗi cấp ba mẫu (Tuán duyệt 26/12/2026). TỆP SINH TỪ tools/models/hom (dung.py rồi xuat.py),",
         "-- đổi hình thì sửa ở đó và sinh lại, không sửa tay.",
         "--   * `size`, `center`: khối bao lúc đóng (stud) tính từ tâm đáy; mặt trước hòm quay về +Z.",
         "--   * `lids`: phần mở được. Bản lề ở `pivot` quay quanh `axis` một góc `angle` (độ); `slide`: đoạn trượt.",
         "--   * `tag`: chỗ gắn thẻ loại, trên phần `part`, xoay `turn` (độ, thứ tự X rồi Y rồi Z của thế giới), cỡ `scale`.", "",
         "export type Lid = { pivot: { number }, axis: { number }?, angle: number, slide: { number }? }",
         "export type Look = {", "\ttier: number,", "\tsize: { number },", "\tcenter: { number },", "\tlids: { [string]: Lid },",
         "\ttag: { part: string, at: { number }, turn: { number }, scale: number },", "}", "", "local looks: { [string]: Look } = {"]
    for d in sorted(hom, key=lambda d: (d["cap"], d["ma"])):
        dong = [m for m in bang["hom_" + d["ma"]] if m["ten"].startswith("Dong") and m["loai"] != "toi"]
        lo = [min(m["tam"][k] - m["co"][k] / 2 for m in dong) for k in range(3)]
        hi = [max(m["tam"][k] + m["co"][k] / 2 for m in dong) for k in range(3)]
        o += ["\thom_%s = { -- %s" % (d["ma"], d["ten"]), "\t\ttier = %d," % d["cap"], "\t\tsize = %s," % v3([b - a for a, b in zip(lo, hi)]),
              "\t\tcenter = %s," % v3([(a + b) / 2 for a, b in zip(lo, hi)]), "\t\tlids = {"]
        for ten, k in d["khop"].items():
            t = "\t\t\t%s = { pivot = %s, " % (ten, v3(rb(k["goc"])))
            t += "axis = %s, " % v3(rb(k["truc"])) if k["truc"] else ""
            t += "angle = %s" % so(k["mo"])
            t += ", slide = %s" % v3(rb(k["truot"])) if k["truot"] else ""
            o.append(t + " },")
        c = d["cho_the"]
        # góc xoay trong hệ Roblox: thẻ nằm ngửa quay mặt lên +Y, xoay thành quay ra trước
        m = Matrix(((1, 0, 0), (0, 0, 1), (0, -1, 0)))
        e = (m @ Euler([math.radians(a) for a in c["xoay"]]).to_matrix() @ m.transposed()).to_euler("XYZ")
        o += ["\t\t},", '\t\ttag = { part = "%s", at = %s, turn = %s, scale = %s },' % (c["phan"], v3(rb(c["goc"])), v3([math.degrees(a) for a in e]), so(c["s"])), "\t},"]
    o += ["}", "", "return looks", ""]
    open(os.path.join(ra, "CrateLooks.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(o))
    json.dump({"hom_" + d["ma"]: nap_mo(d) for d in hom}, open(os.path.join(ra, "hom_mo.json"), "w"))
    print("đã xuất", len(hom), "hòm,", len(the), "thẻ,", sum(len(v) for v in bang.values()), "mảnh")


if __name__ == "__main__":
    main(*sys.argv[1:3])
