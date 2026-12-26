"""Ngôn ngữ mô tả bố cục một POI: đặt món, ghép nhà từ tấm tường, kê đồ sát tường, chia khu, đặt toán lính.

Quy ước: x sang đông, z xuống nam, rot tính bằng độ, ngược chiều kim đồng hồ nhìn từ trên xuống, y là độ cao gốc món.
rot = 0 thì mặt trước của món quay về nam (+z). kit.json ghi chân đế từng món theo trục của tệp Blender (y lên bắc).
"""
import json
import math
import os

HERE = os.path.dirname(os.path.abspath(__file__))
KIT = json.load(open(os.path.join(HERE, "kit.json"), encoding="utf-8"))

# Món không chặn người: sàn, mái, đồ treo, đồ thấp bước qua được.
NOBLOCK = {
    "ffloor", "floor_24", "floor_32", "floor_16", "saw_roof", "truss", "roof_24_san", "roof_24_thong", "roof_24_la",
    "roof_32_lam", "roof_32_san", "roof_32_thong", "roof_16_lam", "roof_shed_24", "awning", "gearbig", "picture", "rug",
    "gate_sign", "pipe_str", "chair", "rail_track", "rail_bed", "field_rows", "crop", "dock_deck", "dash",
    "rock_flat", "grass_a", "grass_b", "flower_a", "fern", "lily", "reed", "bridge", "cable", "wire", "step", "curb",
    "loot_bag", "bones", "nest", "boards", "door_leaf", "lantern", "gate_farm_open",
}
# Phần thật sự chặn của món có chân hoặc có khe: danh sách hình chữ nhật (x0, x1, y0, y1) theo trục Blender.
PARTS = {
    "canopy": [(-10.4, -7.6, -2, 2), (7.6, 10.4, -2, 2)],
    "crane_gantry": [(-18.6, -15.4, -7.5, 7.5), (15.4, 18.6, -7.5, 7.5)],
    "gate_farm": [(-7.2, -4.7, -1.2, 5.4), (4.7, 7.2, -1.2, 5.4)],
    "windmill": [(-7, 7, -7, 7)],
    "billboard": [(-9.4, -6.7, -1.3, 4.6), (6.7, 9.4, -1.3, 4.6)],
    "sign_gas": [(-1.2, 1.2, -1.2, 1.2)],
    "dish": [(-5.2, 5.2, -5.2, 5.2)],
    "stall_frame": [(-5.9, 5.9, -3.9, -2.5), (-5.9, 5.9, 2.0, 3.8)],
    "lamp": [(-0.8, 0.8, -0.8, 0.8)],
    "pole": [(-0.8, 0.8, -0.8, 0.8)],
    "flag_camp": [(-0.7, 0.7, -0.7, 0.7)],
    "fence_metal": [(-5.95, 5.95, -0.3, 0.3)], "fence_wood": [(-3.95, 3.95, -0.3, 0.3)], "fence_tre": [(-3.95, 3.95, -0.3, 0.3)],
    "conveyor_tall": [(-13.7, 12.9, -2.2, 2.2)],
    "tree_green": [(-1.4, 1.4, -1.4, 1.4)], "tree_gold": [(-1.4, 1.4, -1.4, 1.4)], "tree_red": [(-1.4, 1.4, -1.4, 1.4)],
    "pine_a": [(-1.5, 1.5, -1.5, 1.5)], "pine_b": [(-1.3, 1.3, -1.3, 1.3)], "pine_c": [(-1.1, 1.1, -1.1, 1.1)],
    "pine_dead": [(-1.2, 1.2, -1.2, 1.2)], "bamboo_a": [(-2.6, 2.6, -2.4, 2.4)], "bamboo_b": [(-2.4, 2.4, -2.4, 2.4)],
    "sign_post": [(-3.4, 3.4, -0.5, 0.5)],
    "dam_wall": [(-12, 12, -5.2, 5.2)], "dam_gate": [(-12, 12, -5.2, 5.2)],
    "cont_open": [(-10.1, 10.1, -4.3, -3.6), (-10.1, 10.1, 3.6, 4.3), (-10.1, -9.4, -4.3, 4.3), (10.1, 13.8, -6.5, -3.6), (10.1, 13.8, 3.6, 6.5)],
}
# Món trông như hòm nhỏ không dùng làm đồ trang trí: người chơi sẽ tưởng là hòm mở được (Tuán 25/12). Tên cũ trong bố cục
# được thay bằng món cùng cỡ theo mặt nền của khu; số thứ hai là góc xoay thêm cho vừa chỗ. Hòm thật (loot_*) do lớp game đặt.
THAY_HOM = {
    "betong": [("cable_reel", 0), ("barrels", 0), ("sack_pile", 90)], "soi": [("stone_block", 0), ("sack_pile", 90), ("cable_reel", 0)],
    "dat": [("woodpile", 0), ("sack_pile", 90), ("hay_bale", 0)], "co": [("woodpile", 0), ("hay_bale", 0)],
    "cat": [("woodpile", 0), ("sack_pile", 90)], "go": [("sack_pile", 90), ("woodpile", 0)],
}
HINH_HOM = ("crates", "fish_crate")
# Cây có tán xòe thấp hơn đầu người, cần khối chặn: {tên: (độ cao mép dưới tán, bán kính chặn)}. Chỉ còn thông bé, tán chạm đất.
# Thông lớn đã nâng tán lên 8 stud (Tuán 25/12, câu 62), cây lá tròn từ 6,5 stud: người đi bên dưới, chỉ thân chặn.
TAN = {"pine_c": (0.0, 3.9)}
CAO_DAU = 5.3  # đỉnh đầu người chơi
CO = {"bush_a": 0.5, "bush_b": 0.5}  # cỡ đặt vào map so với model (Tuán 25/12: bụi nhỏ lại một nửa)
# Mặt trên của các món nền: đồ đặt trong nhà, trên bến, trong công-ten-nơ phải kê lên mặt này, không kê ở mặt đất.
MAT_SAN = {"floor_16": 0.4, "floor_24": 0.4, "floor_32": 0.4, "ffloor": 0.35, "dock_deck": 0.4, "cont_open": 0.82, "rail_bed": 0.45}
KHONG_NANG = ("wall_", "fwall", "post_", "fpost", "floor", "ffloor", "roof", "saw_roof", "truss", "door_leaf", "boards", "awning", "gearbig", "gate", "fence", "dock_",
              "cont_", "rail_", "wagon", "canopy", "stall_", "bridge", "sign_", "dam_", "boat_small", "water_wheel", "crane", "conveyor")
DOOR_HALF = {8: 2.65, 12: 3.2}
BAY_HALF = 4.2
LOOT = {  # món chứa đồ: cấp hòm cao nhất chỗ đó chịu được (sức chứa, chưa phải lớp game)
    "loot_safe": 4, "loot_crate_mil": 3, "loot_cabinet": 3, "loot_chest": 2, "loot_locker": 2, "loot_ammo": 2,
    "loot_drawer": 1, "loot_toolbox": 1, "loot_bag": 1,
}


class Frame:
    """Hệ tọa độ con: gốc (x, z) xoay rot độ."""

    def __init__(self, x=0.0, z=0.0, rot=0.0):
        self.x, self.z, self.rot = x, z, rot
        a = math.radians(rot)
        self.c, self.s = math.cos(a), math.sin(a)

    def pt(self, lx, lz):
        return (self.x + lx * self.c + lz * self.s, self.z - lx * self.s + lz * self.c)


def corners(it, x0, x1, y0, y1):
    f = Frame(it["x"], it["z"], it["rot"])
    return [f.pt(x, -y) for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))]


def rects(it):
    """Các đa giác chân đế thật sự chặn người."""
    n = it["name"]
    if it.get("loop") or n in NOBLOCK or it["y"] > 2.4:
        return []
    k = KIT[n]
    if n.endswith("_door") and "wall" in n:
        if it.get("bit"):
            return [corners(it, k["x0"], k["x1"], k["y0"], k["y1"])]
        g = DOOR_HALF[12 if n.startswith("fwall") else 8]
        return [corners(it, k["x0"], -g, k["y0"], k["y1"]), corners(it, g, k["x1"], k["y0"], k["y1"])]
    if n == "fwall_bay":
        return [corners(it, k["x0"], -BAY_HALF, k["y0"], k["y1"]), corners(it, BAY_HALF, k["x1"], k["y0"], k["y1"])]
    if n in PARTS:
        return [corners(it, *p) for p in PARTS[n]]
    return [corners(it, k["x0"], k["x1"], k["y0"], k["y1"])]


def full_rect(it):
    k = KIT[it["name"]]
    return corners(it, k["x0"], k["x1"], k["y0"], k["y1"])


def trong_hop(it, x, z):
    """Điểm (x, z) có nằm trong chân đế của món không."""
    k = KIT[it["name"]]
    f = Frame(it["x"], it["z"], it["rot"])
    dx, dz = x - f.x, z - f.z
    return k["x0"] <= dx * f.c - dz * f.s <= k["x1"] and k["y0"] <= -(dx * f.s + dz * f.c) <= k["y1"]


def nang_san(p):
    """Kê đồ lên mặt sàn nhà, mặt bến, sàn công-ten-nơ mà nó đứng trên (gọi một lần, sau khi mọi món đã yên vị)."""
    nen = [it for it in p.items if it["name"] in MAT_SAN]
    for it in p.items:
        if it["name"].startswith(KHONG_NANG) or it["y"] > 4 or it["y"] < 0:
            continue
        cao = max((n["y"] + MAT_SAN[n["name"]] for n in nen if trong_hop(n, it["x"], it["z"])), default=0.0)
        if cao > 0:
            it["y"] = round(it["y"] + cao - (0.3 if it["name"] == "bed" else 0), 2)  # chân giường trong model đã cao hơn gốc 0,3


SIDE_ROT = {"N": 0, "S": 180, "W": 90, "E": 270}


class Poi:
    def __init__(self, id_, name, moc, mo_ta):
        self.id, self.name, self.moc, self.mo_ta = id_, name, moc, mo_ta
        self.items, self.zones, self.houses, self.squads, self.notes, self.changes = [], [], [], [], [], []
        self.zone = ""
        self.thay = 0  # số món hình hòm đã thay

    # ---- đặt món
    def P(self, name, x, z, rot=0, y=0.0, f=None, **kw):
        assert name in KIT, "%s: kit không có món %s" % (self.id, name)
        if f is not None:
            x, z = f.pt(x, z)
            rot = rot + f.rot
        if name in HINH_HOM:
            mat = next((q["mat"] for q in self.zones if q["code"] == self.zone), "dat")
            self.thay += 1
            if kw.get("trong"):  # trong nhà: món nhỏ kê sát tường
                name, them = ("basket", 0) if name == "fish_crate" else ("woodpile", 0)
            else:
                name, them = ("buoy", 0) if name == "fish_crate" and mat == "go" else THAY_HOM[mat][self.thay % len(THAY_HOM[mat])]
            rot += them
        it = dict(name=name, x=round(x, 2), z=round(z, 2), rot=round(rot % 360, 2), y=round(y, 2), zone=self.zone)
        it.update(kw)
        self.items.append(it)
        return it

    def Z(self, code, name, poly, mat):
        """Khu có tên và mặt nền: betong, dat, cat, soi, co, go."""
        self.zone = code
        self.zones.append(dict(code=code, name=name, poly=poly, mat=mat))

    def line(self, name, x0, z0, x1, z1, step=None, skip=(), y=0.0):
        """Rải món dọc đoạn thẳng (rào, tường thấp, ray); skip: chỉ số ô bỏ trống làm lối đi."""
        k = KIT[name]
        step = step or {"fence_wood": 8, "fence_tre": 8, "fence_metal": 12, "rail_track": 24, "rail_bed": 24, "wall_stone_low": 8}.get(name, k["x1"] - k["x0"])
        d = math.hypot(x1 - x0, z1 - z0)
        n = max(1, int(round(d / step)))
        rot = -math.degrees(math.atan2(z1 - z0, x1 - x0))
        for i in range(n):
            if i in skip:
                continue
            t = (i + 0.5) * step / d
            self.P(name, x0 + (x1 - x0) * t, z0 + (z1 - z0) * t, rot, y)

    def many(self, *rows):
        for r in rows:
            self.P(*r)

    # ---- nhà
    def house(self, name, x, z, rot=0, mat="kem", nx=4, nz=3, doors="S1", win=None, roof=None, parts=(), rooms=None,
              furn=(), closed=False, bays=""):
        """Nhà ghép tấm. mat kem/lam/son/go/tre: tấm 8 cao 12; mat f: tấm xưởng 12 cao 20.
        doors: "S1 N2" là cửa ở tấm số 1 mặt nam và tấm số 2 mặt bắc (đếm từ tây sang đông, từ bắc xuống nam).
        parts: vách trong ("x", lx, tấm cửa[, đầu, cuối]) dọc theo z tại lx, hoặc ("z", lz, tấm cửa[, đầu, cuối]) dọc theo x tại lz.
        rooms: [(tên, x0, z0, x1, z1)] theo tọa độ trong nhà; mặc định là một phòng.
        furn: [(phòng, cạnh, t, món)] kê lưng sát tường, t là vị trí dọc tường (x hoặc z trong nhà).
        """
        T = 12 if mat == "f" else 8
        H = 20.0 if mat == "f" else 12.0
        pre = "fwall" if mat == "f" else "wall_" + mat
        post = "fpost" if mat == "f" else "post_" + mat
        inner = "wall_kem" if mat == "f" else pre
        f = Frame(x, z, rot)
        hw, hd = nx * T / 2, nz * T / 2
        D = set(doors.split())
        B = set(bays.split())
        W = None if win is None else set(win.split())
        door_pts = []
        for side, cnt in (("N", nx), ("S", nx), ("W", nz), ("E", nz)):
            for i in range(cnt):
                key = side + str(i)
                t = (-hw if side in "NS" else -hd) + T / 2 + T * i
                px, pz = {"N": (t, -hd), "S": (t, hd), "W": (-hw, t), "E": (hw, t)}[side]
                kind = "solid"
                if key in B:
                    kind = "bay"
                elif key in D:
                    kind = "door"
                elif (key in W) if W is not None else (i % 2 == (1 if cnt > 3 else 0)):
                    kind = "window"
                it = self.P("%s_%s" % (pre, kind), px, pz, SIDE_ROT[side], 0, f)
                if kind in ("door", "bay"):
                    if closed:
                        it["bit"] = True
                        self.P("door_leaf", px, pz, SIDE_ROT[side], 0, f)
                        out = {"N": 0.9, "S": -0.9}.get(side, 0)
                        self.P("boards", px, pz - out if side in "NS" else pz, SIDE_ROT[side], 2.2, f)
                    else:
                        door_pts.append((px, pz, side, BAY_HALF if kind == "bay" else DOOR_HALF[T]))
        for px in (-hw, hw):
            for pz in (-hd, hd):
                self.P(post, px, pz, 0, 0, f)
        inner_doors = []
        for axis, at, dd, *span in parts:
            dd = {int(v) for v in str(dd).split(",") if v != ""}
            lo, hi = span if span else ((-hd, hd) if axis == "x" else (-hw, hw))
            n = int(round((hi - lo) / 8))
            for i in range(n):
                t = lo + 4 + 8 * i
                kind = "door" if i in dd else "solid"
                if axis == "x":
                    self.P("%s_%s" % (inner, kind), at, t, 90, 0, f)
                else:
                    self.P("%s_%s" % (inner, kind), t, at, 0, 0, f)
                if kind == "door":
                    inner_doors.append((at, t, "X", 2.65) if axis == "x" else (t, at, "Z", 2.65))
        # sàn và mái
        w, d = 2 * hw, 2 * hd
        if mat == "f":
            for i in range(int(w // 24)):
                for j in range(int(d // 24)):
                    self.P("ffloor", -hw + 12 + 24 * i, -hd + 12 + 24 * j, 0, 0, f)
        else:
            self.P({(32, 24): "floor_32", (24, 24): "floor_24", (16, 16): "floor_16"}[(w, d)], 0, 0, 0, 0, f)
        roof = roof or {(32, 24): "roof_32_lam", (24, 24): "roof_24_san", (16, 16): "roof_16_lam"}.get((w, d))
        if roof == "saw":
            for j in range(nz):
                self.P("saw_roof", 0, hd - 12 * j, 0, 20.2, f)
            for i in range(-2, 3):
                self.P("truss", 12 * i, 0, 0, 20.0, f)
        elif roof == "shed":
            for i in range(int(w // 24)):
                for j in range(int(d // 24)):
                    self.P("roof_shed_24", -hw + 12 + 24 * i, -hd + 12 + 24 * j, 0, H + 0.12 * (i % 2) + 6.4 * 0, f)
        else:
            self.P(roof, 0, 0, 0, H, f)
        rooms = rooms or [(name, -hw, -hd, hw, hd)]
        for r, side, t, piece in furn:
            _, x0, z0, x1, z1 = rooms[r]
            k = KIT[piece]
            off = 1.0 + k["y1"]
            cx = (k["x0"] + k["x1"]) / 2  # t là tâm bề ngang của món
            t += cx if side in "SW" else -cx
            px, pz = {"N": (t, z0 + off), "S": (t, z1 - off), "W": (x0 + off, t), "E": (x1 - off, t)}[side]
            self.P(piece, px, pz, SIDE_ROT[side], 0, f, trong=name)
        self.houses.append(dict(name=name, x=x, z=z, rot=rot, w=w, d=d, h=H, mat=mat, closed=closed, rooms=rooms,
                                doors=door_pts, inner=inner_doors, zone=self.zone))
        return f

    # ---- toán lính (sức chứa)
    def squad(self, role, where, pts, route=None):
        """where: trong (trong nhà), san (ngoài sân), tuan (tuần theo route)."""
        self.squads.append(dict(role=role, where=where, pts=pts, route=route))

    def note(self, x, z, text):
        self.notes.append((x, z, text))

    def slots(self):
        return [dict(x=it["x"], z=it["z"], tier=LOOT[it["name"]], name=it["name"], trong=it.get("trong", "")) for it in self.items if it["name"] in LOOT]
