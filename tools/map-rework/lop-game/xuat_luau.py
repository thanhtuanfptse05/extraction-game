"""Sinh src/Shared/Config/Map08NewSites.luau từ lop_game.json.

    python3 lop-game/xuat_luau.py lop_game.json vao_rut.json tram.json ../../src/Shared/Config/Map08NewSites.luau
"""
import json
import sys

import tram

LOAI = {  # loại nơi -> cấp điểm, loại địch, khóa bốc
    "poi": ("large", "heavy", None),
    "trai": ("medium", "soldier", "camp"),
    "o": ("medium", "monster", "den"),
    "duong": ("small", "soldier", "road"),
    "rung": ("small", "monster", "forest"),
}
NONG, THUONG = 2, 1  # trọng số bốc hòm cấp 4


def so(v):
    return "%g" % round(v, 2)


def diem(p):
    return "{ x = %s, z = %s }" % (so(p[0]), so(p[1]))


def main(vao, cong, tr, ra):
    G, C, R = (json.load(open(p)) for p in (vao, cong, tr))
    o = ["""--!strict
-- Chỗ đứng của lính, quái và chỗ hòm trên map Hồ Marlow mới (bản yêu cầu Tuán chốt 25/12/2026, câu 51 đến 56).
-- TỆP SINH TỪ tools/map-rework/lop-game (dat_linh.py, hom_mau.py rồi xuat_luau.py): đổi chỗ thì sửa ở đó và sinh lại, không sửa tay.
--   * P<n>: POI, trận nào cũng có lính; các toán (`squads`) bốc chỗ đứng khác nhau trong `posts`.
--   * T<n>: trại, O<n>: ổ quái, D<n>: toán lính trên đường, Q<n>: nhóm quái trong rừng; mỗi trận bốc một phần.
--   * Hòm có `top` là ứng viên hòm cấp 4 (số là trọng số bốc, POI nóng cao hơn), `topLook` là mẫu khi trúng;
--     không trúng thì là hòm cấp 3.

local RaidLayout = require("../Util/RaidLayout")

-- Hòm có `tier` lấy đồ theo cấp, bảng `loot` chỉ để đủ trường.
local function crate(
	x: number,
	z: number,
	tier: number,
	look: string,
	turn: number,
	y: number,
	top: number?,
	topLook: string?,
	topAt: RaidLayout.Point?
): RaidLayout.Crate
	return {
		x = x, z = z, tier = tier, look = look, turn = turn, y = y, loot = "loot_crate_basic", top = top, topLook = topLook, topAt = topAt,
	}
end
"""]
    o += ["-- Điểm vào: khuất mắt và xa mọi chỗ địch. `extracts`: điểm rút xa nhất và tầm trung ở bờ bên kia theo đường đi bộ (D-103).",
          "local spawns: { RaidLayout.Spawn } = {"]
    for v in C["vao"]:
        o.append("\t{ x = %s, z = %s, lookX = %s, lookZ = %s, extracts = { %d, %d } }, -- %s: đi bộ %d và %d stud"
                 % (so(v["x"]), so(v["z"]), so(v["nhin"][0]), so(v["nhin"][1]), *v["mo"], v["ma"], v["di"][0], v["di"][1]))
    o += ["}", "", "local extracts: { RaidLayout.Extract } = {"]
    o += ["\t{ x = %s, z = %s, camp = { x = %s, z = %s, turn = %s } }, -- %s" % (*map(so, (*t["vong"], t["x"], t["z"], t["quay"])), t["ma"]) for t in R]
    o += ["}", "", "-- Trạm rút (tram.py): bố cục chung cho mọi điểm rút, theo hệ của trạm.", "local extractCamp: RaidLayout.ExtractCamp = {", '\tfolder = "MapCamp",']
    for khoa, ds in (("own", tram.RIENG), ("others", tram.KHAC)):
        o += ["\t%s = {" % khoa] + ['\t\t{ model = "%s", x = %s, z = %s, turn = %s, y = %s%s },' % (n, so(x), so(-y + 0), so(g), so(c), ", solid = true" if s else "")
                                    for n, x, y, g, c, s in ds] + ["\t},"]
    o += ["\tblocks = {"] + ["\t\t{ x = %s, z = %s, turn = %s, w = %s, d = %s, h = %s }," % tuple(map(so, (x, -y, g, w, d, h))) for x, y, g, w, d, h in tram.DAC]
    o += ["\t},", "\tbeam = { x = %s, z = %s, y = %s }," % tuple(map(so, (tram.DEN[0], -tram.DEN[1], tram.DEN[2])))]
    o += ["}", "", "local sites: { RaidLayout.Site } = {"]
    for n in G["noi"]:
        cap, dich, khoa = LOAI[n["loai"]]
        o += ["\t{", '\t\tname = "%s", -- %s' % (n["ma"], n["ten"]), '\t\tlevel = "%s",' % cap, '\t\tenemy = "%s",' % dich,
              "\t\tx = %s," % so(n["x"]), "\t\tz = %s," % so(n["z"])]
        if khoa:
            o += ["\t\tpool = true,", '\t\tpoolKey = "%s",' % khoa]
        o += ["\t\tspots = {},", "\t\tgroups = {"]
        for g in n["nhom"]:
            o += ["\t\t\t{", "\t\t\t\tsquads = { %s }," % ", ".join(map(str, g["toan"])), "\t\t\t\tposts = {"]
            for c in g["cho"]:
                o += ["\t\t\t\t\t{ -- %s" % c["ten"]] + ["\t\t\t\t\t\t%s," % diem(p) for p in c["diem"]] + ["\t\t\t\t\t},"]
            o += ["\t\t\t\t},", "\t\t\t},"]
        o.append("\t\t},")
        if n["hom"]:
            o.append("\t\tcrates = {")
            for h in n["hom"]:
                t = [so(h["x"]), so(h["z"]), str(h["cap"]), '"%s"' % h["mon"], so(h["rot"] % 360), so(h["y"])]
                if h.get("ung"):
                    t.append(str(NONG if n.get("nong") else THUONG))
                    t.append('"%s"' % h["ketmon"])
                    if [round(v, 2) for v in h["ket"]] != [round(h["x"], 2), round(h["z"], 2)]:
                        t.append(diem(h["ket"]))
                o.append("\t\t\tcrate(%s)," % ", ".join(t))
            o.append("\t\t},")
        o.append("\t},")
    m = G["mo"]
    o += ["}", "", "return {", "\tspawns = spawns,", "\textracts = extracts,", "\textractCamp = extractCamp,", "\tsites = sites,",
          "\tsitePoolUsed = { camp = %d, den = %d, road = %d, forest = %d }," % (m["trai"], m["o"], m["duong"], m["rung"]),
          '\ttopCrates = { count = %d, tier = 4 },' % G["hom4"], "}", ""]
    open(ra, "w").write("\n".join(o))


if __name__ == "__main__":
    main(*sys.argv[1:5])
