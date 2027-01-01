--!strict
local GunDefs = require("../GunDefs")
local trade = require("../DevLoot").trade
local Types = require("../../Contracts/Types")

local list: { Types.ItemDef } = {
	{
		id = "wpn_knife",
		kind = "melee",
		nameKey = "item.wpn_knife.name",
		model = "wpn_knife",
		weight = 0.3,
		value = 30,
		stack = 1,
		rank = 1,
		weapon = "wpn_knife",
	},
}

for i, gun in GunDefs do
	table.insert(list, {
		id = gun.id,
		kind = "gun",
		nameKey = `item.{gun.id}.name`,
		model = "wpn_" .. gun.group .. "_sample", -- khối tạm lúc model thật (Config/Guns.byItem) chưa nạp xong
		weight = gun.weight,
		value = trade["S" .. i].value,
		stack = 1,
		weapon = gun.id,
		big = gun.group ~= "pistol", -- D-178
	})
end

return list
