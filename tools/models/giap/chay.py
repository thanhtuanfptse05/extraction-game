"""Dựng 12 giáp và 12 mũ dòng quân sự bản nhẹ, nướng ảnh màu từ bản đủ chi tiết. Dùng lại bộ dựng của tools/models/bac7.

  python tools/models/giap/chay.py [mã...] [--ra THU_MUC] [--khong-nuong] [--glb THU_MUC]

Mã: <bộ>g là giáp thân, <bộ>m là mũ, ví dụ q4ag, q4am. Ra: <mã>.json, <mã>-mau.png, <mã>-chat.png, <mã>.so.json.
Toạ độ theo người R15 dạng khối (chân z = 0, trước -Y): giáp lấy gốc giữa thân, mũ lấy gốc giữa đầu.
Phần: Than (gắn UpperTorso), VaiT và VaiP (giáp vai, gắn hai UpperArm), Lung (tấm và đồ gài sau lưng, ẩn khi đeo balo), Mu là phần Than của món mũ (gắn Head).
"""

import argparse
import json
import math
import os
import sys
import unicodedata

DAY = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [DAY, os.path.join(DAY, "..", "bac7")]

import dung  # noqa: E402  (nạp bpy trước bmesh)
import bpy  # noqa: E402
import khoi7  # noqa: E402
import numpy as np  # noqa: E402
import quan_su  # noqa: E402
from mathutils import Vector  # noqa: E402

GOC = {"g": (0, 0, 3), "m": (0, 0, 4.62)}
TRAN = {"g": (4000, 3800), "m": (2700, 2500)}  # tam giác một món: thân, viền (TẠM)
CO = {"g": 1024, "m": 512}
dung.VIEN_NHO, dung.DAY_VIEN = 0.2, 0.02
dung.CHAT.update({"b": (0.5, 0.0), "k": (0.42, 0.7)})  # bớt bóng gắt ngoài nắng


def loc(bo, loai):
    """Dựng cả bộ rồi chỉ giữ một món; bỏ mảnh trên tay, chân; gán phần chuyển động theo tay."""
    khoi7.lam_lai()
    quan_su.BO[bo]["f"]()
    moc = khoi7.PHAN["Than"].pop("mu")
    vo = khoi7.VO[:moc] if loai == "g" else khoi7.VO[moc:]
    giu = []
    for v in vo:
        lo = [min(p[i] for p in v["dinh"]) for i in range(3)]
        hi = [max(p[i] for p in v["dinh"]) for i in range(3)]
        cx, cy, cz = ((a + b) / 2 for a, b in zip(lo, hi))
        if loai == "g" and (abs(cx) > 1.12 and cz < 3.3 or cz < 1.9 and cy < 0.4):
            continue
        if loai == "g" and abs(cx) > 1.12:
            v["phan"] = "VaiT" if cx > 0 else "VaiP"  # người nhìn về -Y nên tay trái ở +X
        elif loai == "g" and lo[1] > 0.5:
            v["phan"] = "Lung"
        giu.append(v)
    tra_dan(giu)
    for p, x in (("VaiT", 1.5), ("VaiP", -1.5)):
        if any(v["phan"] == p for v in giu):
            khoi7.PHAN[p] = {"cha": "Than", "goc": (x, 0, 3)}
    if any(v["phan"] == "Lung" for v in giu):
        khoi7.PHAN["Lung"] = {"cha": "Than", "goc": GOC["g"]}
    khoi7.VO[:] = giu


def tra_dan(vo):
    """Đường gân, vạch in thẳng trên lưng áo (không nằm trên tấm nào) thuộc về Than, để còn đó khi Lung ẩn."""
    hop = [([min(p[i] for p in v["dinh"]) for i in range(3)], [max(p[i] for p in v["dinh"]) for i in range(3)]) for v in vo]
    ao = [h for v, h in zip(vo, hop) if v["phan"] == "Than" and not v.get("dan")]
    tam = [h for v, h in zip(vo, hop) if v["phan"] == "Lung" and not v.get("dan")]
    for v, (lo, hi) in zip(vo, hop):
        if v["phan"] != "Lung" or not v.get("dan"):
            continue
        x, z = (lo[0] + hi[0]) / 2, (lo[2] + hi[2]) / 2

        def nam_tren(ds):
            return any(a[0] <= x <= b[0] and a[2] <= z <= b[2] and lo[1] - 0.06 < b[1] <= hi[1] + 0.02 for a, b in ds)

        if nam_tren(ao) and not nam_tren(tam):
            v["phan"] = "Than"


def khong_dau(ten):
    """Tên tệp và tên nút trong Roblox: "Lính thủy đánh bộ, nhẹ" thành "LinhThuyDanhBoNhe"."""
    t = unicodedata.normalize("NFD", ten.replace("đ", "d").replace("Đ", "D"))
    t = "".join(c for c in t if c.isascii() and (c.isalnum() or c == " "))
    return "".join(x[0].upper() + x[1:] for x in t.split())


def dich_lung(vo, dau=1):
    """Đưa phần Lung ra xa lúc nướng, để bóng và hình của nó không in lên lưng giáp (chỗ lộ ra khi đeo balo)."""
    for v in vo:
        v["dinh"] = [p + Vector((0, 3 * dau, 0)) for p in v["dinh"]]


def ban_du_roi(ma):
    return ban_du(ma, lambda vo: dich_lung([v for v in vo if v["phan"] == "Lung"]))


def dang_ky():
    for bo, tt in quan_su.BO.items():
        for loai in "gm":

            def f(bo=bo, loai=loai):
                loc(bo, loai)
                khoi7.VO[:] = [v for v in khoi7.VO if not v.get("dan")]

            khoi7.MON[bo + loai] = (f, {"ten": ("Giap" if loai == "g" else "Mu") + khong_dau(tt["ten"]), "rong": 1.0, "giua": GOC[loai], "sai": 0.014})


def gop_du(goc):
    """Gộp mọi vỏ đang có trong khoi7.VO thành một lưới, màu theo mặt, dời gốc về `goc`."""
    g = Vector(goc)
    d, m, mau = [], [], []
    for v in khoi7.VO:
        n = len(d)
        d += [p - g for p in v["dinh"]]
        m += [[n + j for j in t] for t in v["mat"]]
        for c in v["mau"]:
            mau += [(*dung.tuyen(dung.tach_mau(c)[1]), 1)] * 3
    me = bpy.data.meshes.new("du")
    me.from_pydata(d, [], m)
    a = me.color_attributes.new("mau", "FLOAT_COLOR", "CORNER")
    a.data.foreach_set("color", np.array(mau, np.float32).ravel())
    z = [p[2] for p in d]
    me.materials.append(dung.vat_lieu_nuong("mau", None, min(z), max(z)))
    o = bpy.data.objects.new("du", me)
    bpy.context.collection.objects.link(o)
    return o


def ban_du(ma, sua=None):
    """Bản đủ chi tiết, cùng gốc với bản nhẹ, một lưới có màu theo mặt. sua(danh sách vỏ) chỉnh trước khi gộp."""
    khoi7.NHE[0] = False
    loc(ma[:-1], ma[-1])
    khoi7.NHE[0] = True
    if sua:
        sua(khoi7.VO)
    return gop_du(GOC[ma[-1]])


def nuong_chi_tiet(ma, ra, co, lam_du=ban_du):
    """Bắn từ bản nhẹ (đã trải UV trong cảnh) vào bản đủ (lam_du(ma)), chỗ trúng thì thay màu của bản nhẹ."""
    thap = bpy.data.objects["gop"]
    cao = lam_du(ma)
    im = bpy.data.images.new("cao", co, co, alpha=True)
    im.generated_color = (0, 0, 0, 0)
    for vm in thap.data.materials:
        nut = vm.node_tree.nodes.new("ShaderNodeTexImage")
        nut.image = im
        vm.node_tree.nodes.active = nut
    bpy.ops.object.select_all(action="DESELECT")
    cao.select_set(True)
    thap.select_set(True)
    bpy.context.view_layer.objects.active = thap
    bpy.context.scene.cycles.samples = 9
    bpy.ops.object.bake(type="EMIT", use_selected_to_active=True, cage_extrusion=0.035, max_ray_distance=0.075, margin=0, use_clear=True)
    a = np.empty(co * co * 4, np.float32)
    im.pixels.foreach_get(a)
    a = a.reshape(co, co, 4)
    f = os.path.join(ra, f"{ma}-mau.png")
    nen = bpy.data.images.load(f)
    b = np.empty(co * co * 4, np.float32)
    nen.pixels.foreach_get(b)
    b = b.reshape(co, co, 4)
    trung = a[..., 3] > 0.9
    b[trung, :3] = np.where(a[trung, 3:4] > 0, a[trung, :3], 0)
    # nới mép: điểm trống cạnh mảnh lấy màu điểm vừa thay gần nhất
    from scipy import ndimage as nd

    kc, (iy, ix) = nd.distance_transform_edt(~trung, return_indices=True)
    can = (kc > 0) & (kc <= 5)
    b[can, :3] = b[iy[can], ix[can], :3]
    from PIL import Image

    Image.fromarray((np.clip(b[::-1, :, :3], 0, 1) * 255 + 0.5).astype(np.uint8)).save(f)
    return float(trung.mean())


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("ma", nargs="*")
    p.add_argument("--ra", default="/tmp/giap")
    p.add_argument("--glb")
    p.add_argument("--khong-nuong", action="store_true")
    a = p.parse_args()
    khoi7.NHE[0] = True
    os.makedirs(a.ra, exist_ok=True)
    dang_ky()
    hong = False
    for ma in a.ma or [b + c for b in quan_su.BO for c in "gm"]:
        k = ma[-1]
        manh, khop, so = dung.dung_mon(ma)
        qua = so["tam_giac"] > TRAN[k][0] or so["tam_giac_vien"] > TRAN[k][1]
        hong |= bool(so["vo_hong"]) or qua
        print("@@", ma, so["ten"], so["co_stud"], so["tam_giac"], "+", so["tam_giac_vien"], "mảnh", so["so_manh"], "QUÁ TRẦN" if qua else "", "HỎNG " + str(so["vo_hong"])[:300] if so["vo_hong"] else "", flush=True)
        lung = [v for t, q in manh.items() if t.split("_")[0] == "Lung" for v in q["vo"]]
        dich_lung(lung)
        uv = dung.nuong(ma, manh, a.ra, CO[k], a.khong_nuong, 4)
        if not a.khong_nuong:
            print("   trúng", round(nuong_chi_tiet(ma, a.ra, CO[k], ban_du_roi), 3), flush=True)
        dich_lung(lung, -1)
        dl = {"ma": ma, "co": so["co_stud"], "khop": khop, "manh": {t: dung.gop(q, uv.get(t), khop[t.split("_")[0]]["goc"]) for t, q in manh.items()}}
        for duoi, x in ((".json", dl), (".so.json", {**so, "khop": khop})):
            with open(os.path.join(a.ra, ma + duoi), "w", encoding="utf-8") as f:
                json.dump(x, f, ensure_ascii=False, separators=(",", ":"))
        if a.glb and not a.khong_nuong:
            import xuat

            os.makedirs(a.glb, exist_ok=True)
            xuat.xuat(ma, a.ra, a.glb)
    sys.exit(1 if hong else 0)
