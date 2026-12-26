"""Nắn các món rời ngoài sân: đẩy món đè nhau, lấn đường hoặc ra khỏi đất phẳng về chỗ trống gần nhất; thêm chỗ nấp ở quãng trống.

Nhà, đồ trong nhà, hàng rào và mốc lớn không tự dời: phải sửa tay trong poi/*.py. Mỗi món bị dời được ghi vào p.changes.
"""
import math

import numpy as np
from scipy import ndimage as nd

import lib

FIXED = ("wall_", "fwall", "post_", "fpost", "fence", "dock", "rail_", "dam_", "boat_small", "buoy", "gate", "water_wheel", "cliff", "stack", "silo", "water_tower",
         "crane", "radio_mast", "windmill", "watchtower", "sign_gas", "gas_can", "canopy", "excavator", "saw_roof", "truss")
COVER = {"betong": ("cable_reel", "barrels", "sandbags"), "dat": ("woodpile", "sandbags", "log"), "cat": ("woodpile", "boat_beached", "barrels"), "soi": ("stone_block", "barrels", "sandbags"),
         "co": ("log", "hay_bale", "woodpile"), "go": ("buoy", "buoy", "buoy")}
R = 16


def movable(it):
    return bool(lib.rects(it)) and not it.get("trong") and not it.get("chan") and not it.get("bit") and it["y"] < 0.5 and not it["name"].startswith(FIXED)


def in_house(p, x, z, pad=1.5):
    for h in p.houses:
        f = lib.Frame(h["x"], h["z"], h["rot"])
        dx, dz = x - f.x, z - f.z
        lx, lz = dx * f.c - dz * f.s, dx * f.s + dz * f.c
        if abs(lx) < h["w"] / 2 + pad and abs(lz) < h["d"] / 2 + pad:
            return True
    return False


def fix(p, B, cover=None):
    import check
    S = 2
    g = check.Grid(*check.bounds(p, 20), s=S)
    flat, road = g.sample(B["flat"]), g.sample(B["road"]) > 0
    deck = g.mask([lib.full_rect(it) for it in p.items if it["name"] == "dock_deck"])
    ok = (flat & ~nd.binary_dilation(road, iterations=2)) | deck
    keep_in = [it for it in p.items if lib.rects(it) and not movable(it)]
    occ = np.zeros(g.shape, bool)
    for it in keep_in:
        occ |= g.mask(lib.rects(it))
    # chừa lối trước mọi cửa: 7 stud ra ngoài và vào trong, rộng 6
    lane = np.zeros(g.shape, bool)
    for h in p.houses:
        f = lib.Frame(h["x"], h["z"], h["rot"])
        for dx, dz, side, half in h["doors"]:
            nx, nz = {"N": (0, -1), "S": (0, 1), "W": (-1, 0), "E": (1, 0)}[side]
            a, b = -7, 8
            q = [(dx + nx * t + nz * w, dz + nz * t + nx * w) for t, w in ((a, -3.2), (b, -3.2), (b, 3.2), (a, 3.2))]
            lane |= g.mask([[f.pt(*c) for c in q]])
    # món lớn đặt trước
    mv = [it for it in p.items if movable(it)]
    mv.sort(key=lambda it: -(lib.KIT[it["name"]]["x1"] - lib.KIT[it["name"]]["x0"]) * (lib.KIT[it["name"]]["y1"] - lib.KIT[it["name"]]["y0"]))
    zones = {z["code"]: g.mask([z["poly"]]) for z in p.zones}
    offs = sorted(((dx * .5, dz * .5) for dx in range(-2 * R, 2 * R + 1) for dz in range(-2 * R, 2 * R + 1) if dx * dx + dz * dz <= 4 * R * R), key=lambda o: o[0] ** 2 + o[1] ** 2)

    def fits(it, x, z, bad):
        m = [[(a + x - it["x"], b + z - it["z"]) for a, b in r] for r in lib.rects(it)]
        xs = [a for r in m for a, _ in r]
        zs = [b for r in m for _, b in r]
        i0, j0 = g.ij(min(xs), min(zs))
        i1, j1 = g.ij(max(xs), max(zs))
        if i0 < 0 or j0 < 0 or i1 + 1 >= g.shape[0] or j1 + 1 >= g.shape[1]:
            return False
        sub = check.base.poly_mask((i1 - i0 + 2, j1 - j0 + 2), m, g.x0 + j0 / S, g.z0 + i0 / S, S)
        return not (bad[i0:i1 + 2, j0:j1 + 2] & sub).any()

    drop = []
    for it in mv:
        small = it["name"].startswith("loot_") or lib.KIT[it["name"]]["x1"] - lib.KIT[it["name"]]["x0"] < 5
        bad = occ | ~ok | lane
        if not small:  # món lớn chừa khe 3 stud cho người lách qua
            bad = bad | nd.binary_dilation(occ, iterations=2)
        if fits(it, it["x"], it["z"], occ | ~ok | lane):
            occ |= g.mask(lib.rects(it))
            continue
        for dx, dz in offs:
            x, z = it["x"] + dx, it["z"] + dz
            if fits(it, x, z, bad):
                p.changes.append((it["name"], it["x"], it["z"], x, z))
                it["x"], it["z"] = round(x, 2), round(z, 2)
                occ |= g.mask(lib.rects(it))
                break
        else:
            drop.append(it)
    for it in drop:
        p.items.remove(it)
        p.changes.append((it["name"], it["x"], it["z"], None, None))
    # chỗ nấp ở quãng trống
    house = np.zeros(g.shape, bool)
    for h in p.houses:
        f = lib.Frame(h["x"], h["z"], h["rot"])
        w, d = h["w"] / 2 + 1, h["d"] / 2 + 1
        house |= g.mask([[f.pt(-w, -d), f.pt(w, -d), f.pt(w, d), f.pt(-w, d)]])
    added = 0
    for n in range(30):
        cov = np.zeros(g.shape, bool)
        for it in p.items:
            if lib.rects(it) and lib.KIT[it["name"]]["h"] >= 2.4 and it["name"] not in ("lamp", "pole", "fence_wood", "fence_tre", "fence_metal"):
                cov |= g.mask(lib.rects(it))
        z_all = np.zeros(g.shape, bool)
        for m in zones.values():
            z_all |= m
        dist = np.where(z_all & flat & ~occ, nd.distance_transform_edt(~cov) / S, 0)
        if dist.max() <= 13.2:
            break
        i, j = np.unravel_index(dist.argmax(), dist.shape)
        x, z = j / S + g.x0, i / S + g.z0
        code = next((c for c, m in zones.items() if m[i, j]), None)
        mat = next((q["mat"] for q in p.zones if q["code"] == code), "dat")
        name = (cover or COVER)[mat][n % 3]
        it = dict(name=name, x=x, z=z, rot=(37 * n) % 180 // 15 * 15, y=0.0, zone=code, them=True)
        bad = occ | ~ok | lane | nd.binary_dilation(house, iterations=4)
        done = False
        for dx, dz in offs:
            if fits(it, x + dx, z + dz, bad) and dx * dx + dz * dz < 100:
                it["x"], it["z"] = round(x + dx, 2), round(z + dz, 2)
                p.items.append(it)
                occ |= g.mask(lib.rects(it))
                added += 1
                done = True
                break
        if not done:
            break
    p.added = added
    # điểm đứng của lính và điểm tuần: về chỗ thân người đứng được gần nhất
    free = (flat | deck) & ~occ
    body = nd.distance_transform_edt(free) >= 1.6 * S
    lab, _ = nd.label(body)
    cnt = np.bincount(lab.ravel())
    cnt[0] = 0
    main = lab == cnt.argmax()
    inside = main & house
    outside = main & ~house

    def snap(x, z, m):
        i, j = g.ij(x, z)
        if 0 <= i < g.shape[0] and 0 <= j < g.shape[1] and m[i, j]:
            return x, z
        idx = np.argwhere(m)
        k = ((idx - (i, j)) ** 2).sum(1).argmin()
        return round(idx[k][1] / S + g.x0, 1), round(idx[k][0] / S + g.z0, 1)

    for q in p.squads:
        m = inside if q["where"] == "trong" else outside
        q["pts"] = [snap(x, z, m) for x, z in q["pts"]]
        if q["route"]:
            q["route"] = [snap(x, z, main) for x, z in q["route"]]
    return p
