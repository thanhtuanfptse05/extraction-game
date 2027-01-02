"""Dựng từ bản duyệt 2D. Chạy tại gốc repo với PYTHONUTF8=1. Đầu ra ở build/marlow2. Thêm --update-sites để cập nhật Marlow2Sites."""
from pathlib import Path
import json
import math
import re
import shutil
import subprocess
import sys

MAP = Path("tools/map-rework")
SOURCE = Path("docs/design/map-moi/ban-2d/ho-marlow.json")
DATA = MAP / "lop-game"
OUT = Path("build/marlow2")
OUT.mkdir(exist_ok=True, parents=True)
sys.path.insert(0, str(DATA.resolve()))
import xuat_luau
import tram


def read(path):
    return json.loads(path.read_text("utf-8-sig"))


def save(name, data):
    (OUT / name).write_text(json.dumps(data, separators=(",", ":")), "utf8")
    return str(OUT / name)


source = read(SOURCE)
live = json.loads(subprocess.check_output(["node", "tools/marlow2/doc-ban-ve.cjs", str(SOURCE)]))
plan = live["P"]
old = source["mon"]
rev = {i: m for i, m in zip(live["so"], plan["mon"], strict=True) if i >= 0}
d = read(MAP / "dung/du-lieu/dung.json")
offset = sum(map(len, d["phan"].values()))
assert old[offset][0] == "vao" and len(old) - offset == 922
assert len(plan["mon"]) == 5173 and plan["san"] == -0.11
assert all(source[k] == plan[k] for k in ("bien", "nuoc", "doi", "cau", "khung"))
parts = {key: [] for key in d.pop("phan")}
for idx, (m, orig) in enumerate(zip(plan["mon"], live["so"], strict=True)):
    if orig >= offset:
        continue
    name, x, z, yaw, y, group, *extra = m
    key = plan["cum"][group]["ma"] if group >= 0 else "V"
    parts[key].append([name, x, z, -yaw, y, extra[0] if extra else None, idx + 1])
assert sum(map(len, parts.values())) == 4251
# Six cover objects obstruct the 3D trucks, equipment or extraction circles.
# Keep the six station frames unchanged. Push only these objects out radially.
clearance = {5154: ("R2", 20.5), 5172: ("R2", 21), 5155: ("R3", 19.5),
             5156: ("R4", 21), 5115: ("R5", 21), 3722: ("R6", 20.5)}
moves = {}
for group in parts.values():
    for obj in group:
        index = obj[6]
        if index not in clearance:
            continue
        key, radius = clearance[index]
        c = next(p for p in plan["diem"] if p["ma"] == key)
        x, z = obj[1:3]
        dx, dz = x-c["x"], z-c["z"]
        dist = math.hypot(dx, dz)
        assert 9 < dist < 15 and obj[0] in {"rock_a", "rock_c", "pine_a", "pine_c"}
        obj[1:3] = [round(c["x"]+radius*dx/dist, 2), round(c["z"]+radius*dz/dist, 2)]
        moves[index] = [key, obj[0], x, z, *obj[1:3]]
assert len(moves) == 6
save("clearance.json", moves)
save("surface.json", d)
save("parts.json", parts)

# Chuyển các vị trí theo chỉ số cũ, kiểm cả loại và tọa độ để tránh trượt thứ tự.
sites, gates, camps = [read(DATA / name) for name in ("lop_game.json", "vao_rut.json", "tram.json")]
points = {v["ma"]: v for v in plan["diem"]}
assert len(points) == 62
i = offset


def take(kind, x, z, group=None):
    global i
    src, m = old[i], rev[i]
    assert src[0] == m[0] == kind and math.dist(src[1:3], (x, z)) < .015, (i, src, x, z)
    if group:
        assert plan["cum"][m[5]]["ma"] == group
    i += 1
    return m


for v in gates["vao"]:
    m = take("vao", v["x"], v["z"])
    assert m[7]["ma"] == v["ma"]
    a = math.radians(m[3])
    v.update(x=m[1], z=m[2], nhin=[m[1]+30*math.sin(a), m[2]-30*math.cos(a)])
for v, t in zip(gates["rut"], camps, strict=True):
    m = take("rut", v["x"], v["z"])
    assert t["ma"] == v["ma"] == m[7]["ma"]
    t.update(x=m[1], z=m[2])
    t["vong"] = tram.ra_map(t, *tram.VONG)

routes = iter(plan["tuan"])
counts = {"hom": 0, "linh": 0, "quai": 0}
for n in sites["noi"]:
    key = n["ma"]
    pt = points[key]
    n.update(x=pt["x"], z=pt["z"])
    for h in n["hom"] or []:
        m = take(h["mon"], h["x"], h["z"], key)
        if h.get("ung"):
            dx, dz = h["ket"][0]-h["x"], h["ket"][1]-h["z"]
            a = math.radians(m[3]+h["rot"])
            h["ket"] = [m[1]+math.cos(a)*dx-math.sin(a)*dz, m[2]+math.sin(a)*dx+math.cos(a)*dz]
        h.update(x=m[1], z=m[2], rot=-m[3], y=m[4])
        counts["hom"] += 1
    kind = "quai" if n["loai"] in ("o", "rung") else "linh"
    for g in n["nhom"]:
        for post in g["cho"]:
            post["diem"] = [take(kind, x, z, key)[1:3] for x, z in post["diem"]]
            counts[kind] += len(post["diem"])
            if post.get("tuan"):
                route = next(routes)
                assert route["ten"] == key+" "+post["ten"]
                post["tuan"] = route["diem"]
assert i == len(old) and next(routes, None) is None
assert counts == {"hom": 280, "linh": 558, "quai": 72}
print("Layout OK", counts, len(parts), "groups")
shutil.copytree("src", OUT/"src", dirs_exist_ok=True)
shutil.copytree("ServerPackages", OUT/"ServerPackages", dirs_exist_ok=True)
shutil.copyfile("default.project.json", OUT/"default.project.json")
target = OUT/"src/Shared/Config/Marlow2Sites.luau"
xuat_luau.main(save("sites.json", sites), save("gates.json", gates), save("camps.json", camps), target)
# Không giữ chú thích cự ly của bản cũ.
text = re.sub(r": đi bộ \d+ và \d+ stud", "", target.read_text("utf8"))
text = re.sub(r"-- TỆP SINH TỪ .*", "-- Sinh từ bản 2D bằng tools/marlow2/dung.py. Giữ Map08NewSites cho bản đầu.", text)
target.write_text(text.replace("--!strict", "--!strict\n-- Marlow Lake 2 • 78227367823729 • tools/marlow2/dung.py"), "utf8")
# Dùng nguyên trình dựng chính, khóa riêng place thử và thêm mã kiểm vị trí.
tool = (MAP/"dung/dung_map.luau").read_text("utf8")
assert tool.count("136080559577270") == 1
tool = tool.replace("136080559577270", "78227367823729").replace("if m[6] then", 'p:SetAttribute("Marlow2Id", m[7])\n\t\tif m[6] then')
(OUT/"studio.luau").write_text(tool, "utf8")
subprocess.run(["stylua", str(target)], check=True)
if "--update-sites" in sys.argv:
    shutil.copyfile(target, "src/Shared/Config/Marlow2Sites.luau")
subprocess.run(["rojo", "build", str(OUT/"default.project.json"), "--output", str(OUT/"game.rbxl")], check=True)
subprocess.run(["lune", "run", "tools/marlow2/goi", str(OUT/"game.rbxl"), "rojo"], check=True)
# Chỉ phủ từ mốc chung trước đến mốc chung sau mỗi đoạn đã dời.
roads = []
for a, b in zip(source["duong"], plan["duong"], strict=True):
    assert a["ten"] == b["ten"] and a["rong"] == b["rong"]
    changed = [i for i, (x, y) in enumerate(zip(a["diem"], b["diem"], strict=True)) if x != y]
    if changed:
        section = slice(min(changed)-1, max(changed)+2)
        roads.append(dict(before=a["diem"][section], after=b["diem"][section],
                          width=b["rong"], asphalt=b["ten"] == "Trục bắc"))
assert len(roads) == 3
save("roads.json", roads)
