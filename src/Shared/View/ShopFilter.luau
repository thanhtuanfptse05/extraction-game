--!strict
-- Only select from the server's snapshot. Never change the order of the original rows.
local Items = require("../Data/Items")
local Weapons = require("../Data/Weapons")
local Parts = require("../Data/ItemGroups/AttachmentItems")
local Filter = {}
export type State = { category: string, sub: string, tier: number, sort: string }
function Filter.new(): State
	return { category = "all", sub = "all", tier = 0, sort = "default" }
end
local function classify(id: string): (string, string, number)
	local d = Items.byId[id]
	local kind: string = d.kind
	local sub = "all"
	if kind == "gun" and d.weapon then
		sub = Weapons.guns[d.weapon].group
	elseif kind == "attachment" and Parts.byItem[id] then
		sub = Parts.byItem[id].part.slot
	elseif kind == "ammo" then
		sub = d.ammoType or "all"
	elseif kind == "med" then
		sub = if id:match("^med_ts") then "booster" elseif id:match("^med_cn") then "tube" else "aid"
	elseif id:match("^item_nu%d") then
		kind = "drink"
	elseif id:match("^item_bp_") then
		kind = "blueprint"
	elseif id == "item_room_bed_basic" then
		kind = "bed"
	elseif id == "item_room_rack_basic" then
		kind = "rack"
	end
	return kind, sub, d.rank or 1
end
function Filter.select(rows: { any }, state: State)
	local cats, subs, tiers = {}, {}, {}
	local result = {}
	local order = {}
	for index, row in rows do
		local kind, sub, tier = classify(row.stack.id)
		cats[kind] = true
		if state.category == "all" or state.category == kind then
			if state.category ~= "all" and sub ~= "all" then
				subs[sub] = true
			end
			if state.sub == "all" or state.sub == sub then
				tiers[tier] = true
				if state.tier == 0 or tier == state.tier then
					table.insert(result, row)
					order[row] = index
				end
			end
		end
	end
	if state.sort ~= "default" then
		table.sort(result, function(a, b)
			if a.price == b.price then
				return order[a] < order[b]
			end
			return if state.sort == "low" then a.price < b.price else a.price > b.price
		end)
	end
	return result, cats, subs, tiers
end
return Filter
