"""Chụp từng mẫu của Hồ Marlow nhìn thẳng từ trên và lấy đường bao thật, cho bàn 2D.

    BPY_DIR=<gói bpy> MAP_KIT_BLEND=<thư mục .blend> python3 -I tools/ban-2d/hinh_mau.py <thư mục json hòm> [...]

Thư mục .blend: style/templates và các tệp do tools/map-rework/model/export_blend.py xuất. Món có bản sửa trong sua_kit.py dùng bản sửa.
Thư mục json hòm: kết quả của tools/models/hom/dung.py. Ra docs/design/map-moi/ban-2d/ho-marlow-mau.webp (mọi mẫu trên một ảnh)
và ho-marlow-mau.json: mỗi mẫu có chỗ trên ảnh, khung theo stud, đường bao, tên và nhóm.
"""
import glob
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "map-rework", "model")]
import duong_dan  # noqa: E402
import bpy  # noqa: E402
import numpy as np  # noqa: E402
import shapely  # noqa: E402
from PIL import Image, ImageFilter  # noqa: E402
import sua_kit  # noqa: E402
import ten_mau  # noqa: E402

RA = os.path.join(HERE, "..", "..", "docs", "design", "map-moi", "ban-2d")
NANG = np.array([-0.42, -0.5, 0.76])  # hướng tới mặt trời: tây bắc, trên cao
CO = {"bush_a": 0.5, "bush_b": 0.5}  # lib.CO: cỡ dùng trong map
RONG, KE = 2048, 2


def luoi_kit():
    """{tên: (tam giác n x 3 x 3, màu n x 3)}; trục Blender."""
    kho = {}
    for ten, (tep, _) in sua_kit.SUA.items():
        kho[ten] = sua_kit.doi_tuong(bpy, ten, duong_dan.kit_blend(tep + ".blend")).data
    for f in sorted(glob.glob(duong_dan.kit_blend())):
        with bpy.data.libraries.load(f) as (x, y):
            y.objects = list(x.objects)
        for o in y.objects:
            if o is not None and o.type == "MESH":
                kho.setdefault(o.name.split(".")[0], o.data)
    for ten, me in kho.items():
        me.calc_loop_triangles()
        n = len(me.loop_triangles)
        v, t, l = np.empty(len(me.vertices) * 3), np.empty(n * 3, int), np.empty(n * 3, int)
        me.vertices.foreach_get("co", v)
        me.loop_triangles.foreach_get("vertices", t)
        me.loop_triangles.foreach_get("loops", l)
        c = np.empty(len(me.loops) * 4)
        me.color_attributes["Col"].data.foreach_get("color_srgb", c)
        yield ten, v.reshape(-1, 3)[t].reshape(-1, 3, 3), c.reshape(-1, 4)[l, :3].reshape(-1, 3, 3).mean(1)


def luoi_hom(thu_muc):
    for f in sorted(glob.glob(os.path.join(thu_muc, "*.json"))):
        d = json.load(open(f))
        T, M = [], []
        for ten, q in d["manh"].items():
            if not ten.startswith(("Dong", "VienDong")) or ten.endswith("_Toi"):
                continue
            t = np.array(q["p"], float)[np.array(q["f"])]
            m = np.array(q["c"], float)[..., :3].reshape(len(t), 3, 3).mean(1)
            if ten == "VienDong":  # vỏ lật: trong game chỉ thấy phần thò ra quanh hòm
                o = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])[:, 2] > 0
                t, m = t[o], m[o]
            T.append(t)
            M.append(m)
        yield "hom_" + d["ma"], d, np.concatenate(T), np.concatenate(M)


def chup(T, M, co):
    """Ảnh RGBA nhìn từ trên (x sang phải, nam xuống dưới) và khung [x0, z0, x1, z1]."""
    x, z, h = T[..., 0], -T[..., 1], T[..., 2]
    k = [x.min(), z.min(), x.max(), z.max()]
    canh = max(k[2] - k[0], k[3] - k[1])
    s = min(16, 300 / canh) * 2  # chụp gấp đôi rồi thu lại cho mịn
    w, d = int(np.ceil((k[2] - k[0]) * s)) + 4, int(np.ceil((k[3] - k[1]) * s)) + 4
    n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-9
    n *= np.where(n[:, 2:] < 0, -1, 1)  # nhìn từ trên nên lấy mặt ngửa
    sang = 0.62 + 0.46 * np.clip(n @ (NANG / np.linalg.norm(NANG)), 0, 1)
    sau, anh = np.full((d, w), -1e9), np.zeros((d, w, 3))
    X, Z = (x - k[0]) * s + 2, (z - k[1]) * s + 2
    for i in range(len(T)):
        a, b, c = zip(X[i], Z[i])
        dt = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
        if abs(dt) < 1e-6:
            continue
        u0, u1 = max(0, int(X[i].min() - 0.5)), min(w, int(X[i].max() + 1.5))
        v0, v1 = max(0, int(Z[i].min() - 0.5)), min(d, int(Z[i].max() + 1.5))
        px, pz = np.meshgrid(np.arange(u0, u1) + 0.5, np.arange(v0, v1) + 0.5)
        p = ((px - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (pz - a[1])) / dt
        q = ((b[0] - a[0]) * (pz - a[1]) - (px - a[0]) * (b[1] - a[1])) / dt
        cao = h[i, 0] + p * (h[i, 1] - h[i, 0]) + q * (h[i, 2] - h[i, 0])
        o = (p >= -0.002) & (q >= -0.002) & (p + q <= 1.002) & (cao > sau[v0:v1, u0:u1])
        sau[v0:v1, u0:u1][o] = cao[o]
        anh[v0:v1, u0:u1][o] = M[i] * sang[i]
    kin = sau > -1e8
    bac = np.zeros_like(sau)  # bậc cao thấp giữa hai điểm cạnh nhau: viền tối cho dễ nhận hình
    for truc in (0, 1):
        for buoc in (1, -1):
            bac = np.maximum(bac, np.where(kin, np.roll(sau, buoc, truc) - sau, 0) * np.where(np.roll(kin, buoc, truc), 1, 0))
    anh *= (1 - 0.35 * np.clip(bac / 1.2, 0, 1))[..., None]
    im = Image.fromarray(np.dstack([np.clip(anh, 0, 1) * 255, kin * 255]).astype(np.uint8), "RGBA")
    # viền ngoài tối, mảnh
    day = np.asarray(im.getchannel("A").filter(ImageFilter.MinFilter(3)))
    a = np.asarray(im).copy()
    a[(day == 0) & kin, :3] = a[(day == 0) & kin, :3] * 0.45
    im = Image.fromarray(a, "RGBA").convert("RGBa").resize((w // 2 + w % 2, d // 2 + d % 2), Image.BOX).convert("RGBA")
    dt = (x[:, 1] - x[:, 0]) * (z[:, 2] - z[:, 0]) - (x[:, 2] - x[:, 0]) * (z[:, 1] - z[:, 0])
    g = [shapely.Polygon(list(zip(x[i], z[i]))) for i in np.nonzero(abs(dt) > 1e-4)[0]]
    bao = shapely.unary_union(shapely.make_valid(g)).buffer(0.03, join_style="mitre").simplify(max(0.04, canh * 0.003))
    poly = []
    for p in getattr(bao, "geoms", [bao]):
        if p.area < 0.05:
            continue
        poly.append([[[round(u * co, 2), round(v * co, 2)] for u, v in r.coords] for r in [p.exterior] + [r for r in p.interiors if shapely.Polygon(r).area > 1]])
    return im, [round((k[0] - 2 / s) * co, 3), round((k[1] - 2 / s) * co, 3), round((k[0] + (w - 2) / s) * co, 3), round((k[1] + (d - 2) / s) * co, 3)], poly, round(float(h.max()) * co, 2)


def main(hom):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    ds = []
    for ten, T, M in luoi_kit():
        t = ten_mau.ten(ten)
        if t and len(T):
            ds.append((ten, t[0], t[1], None, *chup(T, M, CO.get(ten, 1))))
    for m in hom:
        for ten, d, T, M in luoi_hom(m):
            ds.append((ten, "%s (cấp %d)" % (d["ten"], d["cap"]), ten_mau.HOM, d["cap"], *chup(T, M, 1)))
    ds.sort(key=lambda q: -q[4].height)
    x = y = cao = 0
    to = Image.new("RGBA", (RONG, 8192))
    ra = {}
    for ten, chu, nhom, cap, im, khung, poly, h in ds:
        if x + im.width > RONG:
            x, y, cao = 0, y + cao + KE, 0
        to.paste(im, (x, y))
        ra[ten] = dict(ten=chu, nhom=nhom, o=[x, y, im.width, im.height], khung=khung, cao=h, bao=poly, **({"cap": cap} if cap else {}))
        x += im.width + KE
        cao = max(cao, im.height)
    to = to.crop((0, 0, RONG, y + cao))
    to.save(os.path.join(RA, "ho-marlow-mau.webp"), quality=86, method=6)
    json.dump(ra, open(os.path.join(RA, "ho-marlow-mau.json"), "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"), sort_keys=True)
    print(len(ra), "mẫu, ảnh", to.size)


if __name__ == "__main__":
    main(sys.argv[1:])
