"""Trại lính (T), ổ quái (O) và cụm chỗ nấp ven đường (V): vị trí và bố cục.

Luật (số tạm): cách mép đường 40 đến 70, cách điểm vào trận cũ từ 150, cách nhau từ 180, có vật chắn cao từ 5 giữa trại và đường,
cờ hoặc miệng hang nhô cao hơn vật chắn, hai lối vào. Kiểm bằng python3 trai.py.
"""
import math

import numpy as np
from scipy import ndimage as nd

import base
import lib
from lib import Frame, Poi

VAO = [(2087, 66), (2310.5, -689), (1777.5, 614), (2621, 731.5), (2996, -677.5), (3147, -39)]
RUT = [(2030, -161), (1796, 441.5), (1817.5, -646.5), (3177.5, -486), (3099, -22), (3163.5, 492.5)]
# mã, tên, vùng, x, z, kiểu
CHO = [
    ("T1", "Trại đèo gỗ", "Tây bắc", 2093, -501, "go"),
    ("T2", "Trại ao tây", "Tây bắc", 1740, -165, "leu"),
    ("T3", "Trại rừng đông hồ", "Quanh hồ", 2940, -195, "leu"),
    ("T4", "Trại sườn đồi hồ", "Quanh hồ", 2098, 250, "da"),
    ("T5", "Trại đông bắc", "Đông", 3091, -799, "xe"),
    ("T6", "Trại dốc xưởng", "Đông", 3249, 369, "xe"),
    ("T7", "Trại đầu mỏ", "Nam", 3066, 790, "da"),
    ("T8", "Trại đông cầu bắc", "Đông", 2648, -531, "go"),
    ("O1", "Hang sau đồi gỗ", "Tây bắc", 1840, -715, "da"),
    ("O2", "Hang bãi xe", "Tây bắc", 1596, -48, "go"),
    ("O3", "Hang đèo hồ", "Quanh hồ", 2770, 36, "da"),
    ("O4", "Hang đông bắc", "Đông", 3324, -591, "go"),
    ("O5", "Hang nam xưởng", "Đông", 3090, 505, "da"),
    ("O6", "Hang rừng nam", "Nam", 1960, 740, "go"),
    ("O7", "Hang cầu nam", "Nam", 2235, 794, "da"),
]
CHAN = {  # vật chắn phía đường: tên món và bề ngang dọc theo cung
    "go": [("log_pile", 13), ("stone_block", 8), ("log_pile", 13), ("hay_stack", 9), ("log_pile", 13)],
    "leu": [("stone_block", 8), ("log_pile", 13), ("stone_block", 8.5), ("log_pile", 13), ("stone_block", 8)],
    "da": [("stone_block", 8.5), ("log_pile", 13), ("stone_block", 8.5), ("stone_block", 8.5), ("log_pile", 13), ("stone_block", 8.5)],
    "xe": [("car_wreck", 14), ("stone_block", 8.5), ("van", 16), ("car_wreck", 14)],
}


def nearest_road(B, x, z):
    p = np.argwhere(B["road"] > 0)
    d = np.hypot(p[:, 1] + base.OX - x, p[:, 0] + base.OZ - z)
    k = d.argmin()
    return float(p[k, 1] + base.OX), float(p[k, 0] + base.OZ), float(d[k])


def de(a, b):
    """Hai chân đế (đa giác lồi) có đè nhau không."""
    for p in (a, b):
        for i in range(len(p)):
            ux, uz = p[(i + 1) % len(p)][0] - p[i][0], p[(i + 1) % len(p)][1] - p[i][1]
            n = math.hypot(ux, uz)
            t = [[(x * -uz + z * ux) / n for x, z in q] for q in (a, b)]
            if min(t[0]) >= max(t[1]) - 1e-9 or min(t[1]) >= max(t[0]) - 1e-9:
                return False
    return True


def ring(p, f, items, r):
    """Xếp vật chắn khít nhau thành cung tròn bán kính r quanh hướng ra đường (+z)."""
    goc, truoc = [], None
    a = 0.0
    for n, _ in items:  # góc của từng món: vừa đủ để chân đế không đè lên món trước
        while True:
            it = dict(name=n, x=r * math.sin(a), z=r * math.cos(a), rot=math.degrees(a))
            if truoc is None or not de(lib.full_rect(truoc), lib.full_rect(it)):
                break
            a += 0.01
        goc.append(a)
        truoc = it
    k0, k1 = lib.KIT[items[0][0]], lib.KIT[items[-1][0]]
    dau, cuoi = goc[0] + k0["x0"] / r, goc[-1] + k1["x1"] / r
    lech = (dau + cuoi) / 2
    for (n, _), a in zip(items, goc):
        a -= lech
        q = r + {"hay_stack": 1.2, "van": 0.8}.get(n, 0)  # nhích ra ngoài cung một chút để không tựa sát vào món bên cạnh
        p.P(n, q * math.sin(a), q * math.cos(a), math.degrees(a), 0, f, chan=True)
    return (cuoi - dau) / 2


def make(row, B):
    ma, ten, vung, x, z, kieu = row
    rx, rz, d = nearest_road(B, x, z)
    f = Frame(x, z, math.degrees(math.atan2(rx - x, rz - z)))
    la_trai = ma[0] == "T"
    p = Poi(ma, ten, "Cờ và lều cao hơn vật chắn" if la_trai else "Miệng hang cao 15 nhô trên vật chắn", "")
    p.vung, p.cach_duong, p.loai = vung, round(d), "trai" if la_trai else "o"
    R = 24
    poly = [f.pt(R * 1.12 * math.sin(math.radians(a)), R * 1.12 * math.cos(math.radians(a))) for a in range(0, 360, 20)]
    p.Z(ma, ten, poly, "dat")
    end = ring(p, f, CHAN[kieu], R + 1)
    # hai lối vào ở hai đầu cung, mỗi lối có một vật chắn lùi ra ngoài để không nhìn thẳng vào trong
    for s in (-1, 1):
        a = end + 0.42
        p.P("rock_c", s * (R + 11) * math.sin(a), (R + 11) * math.cos(a), math.degrees(s * a), 0, f, chan=True)
    L = lambda n, lx, lz, r=0: p.P(n, lx, lz, r, 0, f)  # noqa: E731
    if la_trai:
        flip = -1 if int(ma[1]) % 2 else 1
        L("tent_big", -10 * flip, -16, 0)
        L("tent_big", 9 * flip, -17, 0)
        L("tent", 23 * flip, -13, 270 if flip > 0 else 90)
        L("flag_camp", 0, -20)
        L("campfire", 0, -1)
        L("log", -4 * flip, 8)
        L("stump", 6 * flip, 3)
        L("crates", -21 * flip, -9, 90)
        L("barrels", 9 * flip, 16)
        L("sandbags", -18.5 * flip, 6, 80 * flip)
        L("loot_crate_mil", 0, -9)
        L("loot_chest", -15 * flip, -8, 90)
        L("loot_ammo", 13 * flip, 3, 0)
        L("loot_toolbox", 1 * flip, 17, 0)
        pt = lambda a: [f.pt(*q) for q in a]  # noqa: E731
        p.squad("Quanh lửa trại", "san", pt([(4, -5), (-4, 5)]))
        p.squad("Gác hai lối", "san", pt([(21, 0), (-21, 2)]))
        p.squad("Tuần quanh trại", "tuan", pt([(0, 9), (14, -8)]), pt([(-14, 6), (12, 12), (16, -9), (-14, -6)]))
    else:
        L("den_mouth", 0, -21)
        L("nest", -9, -3)
        L("bones", 3.5, -1, 40)
        L("nest", 12, -8.5, 30)
        L("rock_a", -17, -10, 60)
        L("rock_a", 18, 4, 20)
        L("log", -14, 9, 40)
        L("pine_dead", -19, 2)
        L("pine_dead", 17, -14)
        L("stump", 3, 11)
        L("loot_crate_mil", -3, -11)
        L("loot_bag", 6, 6)
        L("loot_chest", -16, -3, 90)
        pt = lambda a: [f.pt(*q) for q in a]  # noqa: E731
        p.squad("Trước miệng hang", "san", pt([(2, -9), (-4, -6), (5, -4)]))
        p.squad("Lảng vảng quanh ổ", "tuan", pt([(-10, 4), (10, 9), (0, 5)]), pt([(-12, 5), (0, 14), (13, 8), (2, 2)]))
    # đường mòn: từ đường tới đầu cung chắn, rồi vòng vào trong
    e = end + 0.3
    s = 1 if ma[0] == "T" and int(ma[1]) % 2 else -1
    vao1 = f.pt(s * (R + 1) * math.sin(e), (R + 1) * math.cos(e))
    ngoai = f.pt(s * (R + 9) * math.sin(end * 0.9), (R + 9) * math.cos(end * 0.9))
    p.mon = [(rx, rz), ngoai, vao1, f.pt(s * 10, 5)]
    return p


def sight(p, B, xa=110):
    """Tỉ lệ cặp (điểm trong trại, điểm trên đường) trong tầm xa bị vật cao từ 5 chắn."""
    import check
    x0, z0, x1, z1 = check.bounds(p, 0)
    g = check.Grid(x0 - 80, z0 - 80, x1 + 80, z1 + 80, s=1)
    tall = np.zeros(g.shape, bool)
    for it in p.items:
        if lib.KIT[it["name"]]["h"] >= 5 and lib.rects(it):
            tall |= g.mask(lib.rects(it))
    tall |= ~(g.sample(B["flat"]) | g.sample(B["water"]))
    road = np.argwhere(nd.binary_erosion(g.sample(B["road"]) > 0, iterations=3))[::17]
    pts = [q for s in p.squads for q in s["pts"]]
    n = b = 0
    for x, z in pts:
        i, j = g.ij(x, z)
        for a, c in road:
            L = math.hypot(a - i, c - j)
            if L > xa:
                continue
            t = np.linspace(0, 1, int(L) + 1)
            n += 1
            b += tall[(i + (a - i) * t).astype(int), (j + (c - j) * t).astype(int)].any()
    return b / max(n, 1), n


def add_rocks(p, B, muc=0.93):
    """Thêm tối đa ba tảng đá lớn ở vòng ngoài, mỗi lần chọn chỗ che thêm được nhiều nhất."""
    cx, cz = np.array(p.zones[0]["poly"]).mean(0)
    rx, rz = p.mon[0]
    a0 = math.atan2(rx - cx, rz - cz)
    mon = [((a[0] * (1 - t) + b[0] * t), (a[1] * (1 - t) + b[1] * t)) for a, b in zip(p.mon, p.mon[1:]) for t in np.linspace(0, 1, 12)]
    droad = nd.distance_transform_edt(B["road"] == 0)
    for _ in range(3):
        cur, _n = sight(p, B)
        if cur >= muc:
            return
        best = None
        for r in (35, 41):
            for k in range(-8, 9):
                a = a0 + k * 0.2
                x, z = cx + r * math.sin(a), cz + r * math.cos(a)
                i, j = int(z - base.OZ), int(x - base.OX)
                if not B["flat"][i, j] or droad[i, j] < 13 or min(math.dist((x, z), m) for m in mon) < 13:
                    continue
                if any(math.dist((x, z), (it["x"], it["z"])) < 13 for it in p.items if lib.rects(it)):
                    continue
                it = p.P("rock_c", x, z, math.degrees(a), chan=True)
                v = sight(p, B)[0]
                p.items.remove(it)
                if best is None or v > best[0]:
                    best = (v, x, z, math.degrees(a))
        if not best or best[0] - cur < 0.005:
            return
        p.P("rock_c", *best[1:], chan=True)


def all_camps(B):
    import sua
    out = []
    for r in CHO:
        p = make(r, B)
        sua.fix(p, B)
        add_rocks(p, B)
        out.append(p)
    return out


def check_camp(p, B, others):
    import check
    err, info = check.check(p, B)
    err = [e for e in err if not e.startswith(("chưa có chỗ hòm cấp 4", "số chỗ lính", "xa chỗ nấp"))]
    z = np.array(p.zones[0]["poly"]).mean(0)
    vao = min(math.dist(z, v) for v in VAO)
    near = min(math.dist(z, o) for o in others)
    che, n = sight(p, B)
    if not 40 <= p.cach_duong <= 70:
        err.append("cách đường %d ngoài 40 đến 70" % p.cach_duong)
    if vao < 150:
        err.append("gần điểm vào %d" % vao)
    if near < 180:
        err.append("gần nơi khác %d" % near)
    if che < 0.85:
        err.append("vật chắn chỉ che %.0f%%" % (100 * che))
    if not 5 <= info["linh"] <= 8:
        err.append("quân số %d" % info["linh"])
    info.update(cach_duong=p.cach_duong, vao=round(vao), gan_nhat=round(near), che=round(che, 2), vung=p.vung)
    return err, info


if __name__ == "__main__":
    B = base.load()
    C = all_camps(B)
    import sys
    for p in C:
        oth = [(r[3], r[4]) for r in CHO if r[0] != p.id]
        err, info = check_camp(p, B, oth)
        info.pop("phong_ct")
        print(p.id, p.name, info)
        for e in err:
            print("   -", e)
    if "--ve" in sys.argv:
        import os
        import ve
        ra = sys.argv[sys.argv.index("--ve") + 1]
        os.makedirs(ra, exist_ok=True)
        for p in C:
            im = ve.draw(p, B, 5, box=(p.items[0]["x"] - 75, p.items[0]["z"] - 75, p.items[0]["x"] + 75, p.items[0]["z"] + 75), luoi=True)
            im.save(os.path.join(ra, p.id + ".png"), compress_level=1)
