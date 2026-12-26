"""Vẽ mặt bằng một POI (hoặc một ô bất kỳ của map) từ dữ liệu bố cục. python3 ve.py P01 [--luoi] [--ra THU_MUC]"""
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import base  # noqa: E402
import lib  # noqa: E402

MAT = {"betong": (205, 200, 190), "dat": (214, 184, 142), "cat": (236, 214, 168), "soi": (196, 190, 184), "co": (176, 201, 128), "go": (201, 160, 112)}
WALL = {"kem": (244, 232, 206), "lam": (110, 150, 176), "son": (196, 104, 84), "go": (150, 100, 62), "tre": (206, 178, 96), "f": (92, 122, 140)}


def font(px, bold=False):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf" % ("-Bold" if bold else ""),):
        if os.path.exists(p):
            return ImageFont.truetype(p, int(px))
    return ImageFont.load_default(int(px))


def color(n):
    if n.startswith("loot_"):
        return (232, 128, 40)
    if n.startswith(("tree_", "pine", "bamboo", "bush")):
        return (92, 138, 74)
    if n.startswith(("cont_", "truck", "van", "bus", "car_", "tractor", "trailer", "excavator", "wagon", "forklift", "boat")):
        return (120, 132, 168)
    if n.startswith(("fence", "wall_stone", "dock_rail", "dock_post", "barrier", "sandbags", "gate")):
        return (120, 92, 66)
    if n.startswith(("stack", "silo", "water_tower", "radio_mast", "windmill", "crane", "dish", "billboard", "sign_gas", "tank", "watchtower", "conveyor_tall")):
        return (178, 74, 62)
    return (146, 128, 108)


def ground(B, x0, z0, x1, z1, S):
    zz = np.clip(((np.arange(int((z1 - z0) * S)) + .5) / S + z0 - base.OZ).astype(int), 0, B["flat"].shape[0] - 1)
    xx = np.clip(((np.arange(int((x1 - x0) * S)) + .5) / S + x0 - base.OX).astype(int), 0, B["flat"].shape[1] - 1)
    a = np.empty((len(zz), len(xx), 3), np.uint8)
    a[:] = (134, 160, 104)
    a[B["flat"][zz][:, xx]] = (188, 208, 142)
    a[B["water"][zz][:, xx]] = (122, 184, 204)
    r = B["road"][zz][:, xx]
    a[r > 0] = (224, 206, 170)
    return Image.fromarray(a)


def draw(p, B, S=4, box=None, luoi=False, ten=True, phong=True, linh=True):
    import check
    x0, z0, x1, z1 = box or check.bounds(p, 16)
    im = ground(B, x0, z0, x1, z1, S)
    d = ImageDraw.Draw(im, "RGBA")
    T = lambda pts: [((x - x0) * S, (z - z0) * S) for x, z in pts]  # noqa: E731
    if getattr(p, "mon", None):
        d.line(T(p.mon), fill=(214, 184, 142, 230), width=6 * S, joint="curve")
    for z in p.zones:
        d.polygon(T(z["poly"]), fill=MAT[z["mat"]] + (150,), outline=(90, 74, 56, 200))
    for it in p.items:
        if it["name"] in ("dock_deck", "rail_track", "rail_bed", "field_rows", "rug", "pallet"):
            d.polygon(T(lib.full_rect(it)), fill=(196, 158, 110, 255), outline=(120, 92, 62, 255))
    for h in p.houses:
        f = lib.Frame(h["x"], h["z"], h["rot"])
        w, dd = h["w"] / 2, h["d"] / 2
        c = (150, 146, 140) if h["closed"] else (250, 243, 226)
        d.polygon(T([f.pt(-w, -dd), f.pt(w, -dd), f.pt(w, dd), f.pt(-w, dd)]), fill=c)
        for dx, dz, side, _ in h["doors"]:
            a = f.pt(dx, dz)
            q = T([a])[0]
            d.ellipse([q[0] - 2.6 * S, q[1] - 2.6 * S, q[0] + 2.6 * S, q[1] + 2.6 * S], fill=(90, 170, 110, 90))
    for it in p.items:
        n = it["name"]
        if n.startswith(("wall_", "fwall", "post_", "fpost")) and not n.startswith("wall_stone"):
            m = "f" if n[0] == "f" else n.split("_")[1]
            for r in lib.rects(it):
                d.polygon(T(r), fill=WALL.get(m, (90, 90, 90)), outline=(60, 48, 40))
            if n.endswith("window"):
                f = lib.Frame(it["x"], it["z"], it["rot"])
                d.line(T([f.pt(-2, 0), f.pt(2, 0)]), fill=(120, 200, 230), width=max(1, S // 2))
            continue
        if n in ("canopy", "crane_gantry", "awning", "gate_farm", "billboard", "stall_frame", "windmill", "conveyor_tall", "dish", "tent_big"):
            d.polygon(T(lib.full_rect(it)), fill=color(n) + (70,), outline=color(n))
        for r in lib.rects(it):
            d.polygon(T(r), fill=color(n), outline=(60, 48, 40))
        if n.startswith(("tree_", "pine", "bamboo")):
            q = T([(it["x"], it["z"])])[0]
            d.ellipse([q[0] - 5 * S, q[1] - 5 * S, q[0] + 5 * S, q[1] + 5 * S], fill=(92, 138, 74, 90))
        if luoi and lib.rects(it) and S >= 4:
            q = T([(it["x"], it["z"])])[0]
            d.text(q, n.replace("loot_", "$")[:9], fill=(20, 20, 20), font=font(9), anchor="mm")
    if linh:
        for q in p.squads:
            c = {"trong": (150, 40, 60), "san": (200, 40, 40), "tuan": (120, 50, 160)}[q["where"]]
            if q["route"]:
                r = T(q["route"])
                d.line(r + [r[0]], fill=c + (170,), width=max(1, S // 2))
            for a, b in T(q["pts"]):
                d.ellipse([a - 1.3 * S, b - 1.3 * S, a + 1.3 * S, b + 1.3 * S], fill=c, outline=(255, 255, 255))
    if ten:
        for z in p.zones:
            ax, az = min(q[0] for q in z["poly"]), min(q[1] for q in z["poly"])
            a, b = T([(ax, az)])[0]
            t = z["code"] + ". " + z["name"]
            fo = font(3.4 * S, True)
            w = d.textlength(t, font=fo)
            d.rectangle([a, b - 4.6 * S, a + w + 2 * S, b], fill=(60, 48, 40, 225))
            d.text((a + S, b - 2.3 * S), t, fill=(255, 250, 238), font=fo, anchor="lm")
        if phong:
            for h in p.houses:
                f = lib.Frame(h["x"], h["z"], h["rot"])
                for r in ([] if h["closed"] else h["rooms"]):
                    a, b = T([f.pt((r[1] + r[3]) / 2, (r[2] + r[4]) / 2)])[0]
                    d.text((a, b), r[0], fill=(70, 40, 30), font=font(2.6 * S, True), anchor="mm", stroke_width=2, stroke_fill=(250, 243, 226))
    if luoi:
        for x in range(math.ceil(x0 / 20) * 20, int(x1), 20):
            d.line(T([(x, z0), (x, z1)]), fill=(0, 0, 0, 50))
            d.text(((x - x0) * S, 2), str(x), fill=(0, 0, 0), font=font(11))
        for z in range(math.ceil(z0 / 20) * 20, int(z1), 20):
            d.line(T([(x0, z), (x1, z)]), fill=(0, 0, 0, 50))
            d.text((2, (z - z0) * S), str(z), fill=(0, 0, 0), font=font(11))
    return im


if __name__ == "__main__":
    import check
    B = base.load()
    ra = sys.argv[sys.argv.index("--ra") + 1] if "--ra" in sys.argv else "."
    for a in sys.argv[1:]:
        if a.startswith("P") and a[1:].isdigit():
            draw(check.load(a) if "--tho" in sys.argv else check.load_fixed(a, B), B, 5, luoi="--luoi" in sys.argv).save(os.path.join(ra, a + ".png"), compress_level=1)
