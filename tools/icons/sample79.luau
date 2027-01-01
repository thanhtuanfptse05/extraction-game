-- Export the actual placement transforms for the icon proof.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local gl = require("../../src/Shared/Models/GunLoadout")
local common = require("../../src/Shared/Models/GunParts/chung")
local clips = require("../../src/Shared/Models/GunClip")
local out = {}
local function add(id, g, look)
	local parts = require("../../src/Shared/Models/GunParts/" .. g)
	local lib = require("../../src/Shared/Models/GunClips/" .. g)
	local wanted = gl.clean(parts, nil)
	for k, v in look or {} do
		wanted[k] = v
	end
	local tableOut = {}
	for _, item in gl.place(parts, common, wanted) do
		local keep = look == nil
		for slot, choice in look or {} do
			local key = slot .. "_" .. choice
			if item.name == key or item.info.owner == key or string.find(item.name, key .. "_", 1, true) then
				keep = true
			end
		end
		if not keep then
			continue
		end
		local hidden = false
		for _, entry in lib.clips.fire.hidden do
			if gl.actual(parts, wanted, entry[1]) == item.name and clips.isHidden(entry, 0) then
				hidden = true
			end
		end
		if hidden then
			continue
		end
		local pose = nil
		for _, tr in lib.clips.fire.parts do
			if gl.actual(parts, wanted, tr[1]) == item.name then
				pose = clips.sample(lib, tr, 0)
			end
		end
		table.insert(tableOut, {
			file = if item.shared then "chung" else g,
			mesh = item.mesh,
			at = item.at,
			scale = item.scale,
			pose = pose,
		})
	end
	assert(#tableOut > 0, id)
	out[id] = tableOut
	print(id, #tableOut)
end
local all = require("@lune/process").args[1] == "all"
if all then
	local a = require("../../src/Shared/Data/ItemGroups/AttachmentItems")
	for _, gun in require("../../src/Shared/Data/Weapons").order do
		add(gun, gun:sub(5))
	end
	for _, d in a.list do
		local v = assert(a.visual(d.id), d.id)
		add(d.id, v.gun:sub(5), v.look)
	end
else
	add("wpn_ak_47", "ak_47")
	add("wpn_m134", "m134")
	add("wpn_glock_17", "glock_17")
	add("item_att_sight_long_scope", "uzi", { kinh = "ong_dai" })
	add("item_att_magazine_drum_60_wpn_m4a1", "m4a1", { dan = "trong" })
	add("item_att_muzzle_suppressor", "glock_17", { dau = "giam_thanh" })
end
fs.writeFile(if all then "build/all79.json" else "build/sample79.json", serde.encode("json", out))
