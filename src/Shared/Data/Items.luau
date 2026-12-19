--!strict
-- Vật phẩm mẫu chặng A (Claude viết, Tuán đồng ý 16/12; Codex nhận lại từ giai đoạn sau).
-- Mọi con số là thông số tạm, chỉnh khi chơi thử. Tên là khóa chuỗi, chữ nằm ở Localization/Strings.
-- Hợp đồng v3 (GĐ0.2): mọi món trừ súng có bậc `rank` 1..7 (D-020). Bậc ở đây là TẠM, đặt theo giá:
-- đồ mẫu rẻ là bậc 1, đồ loot đắt hơn bậc 2. Đạn có loại đạn `ammoType`.

local Types = require("../Contracts/Types")

local list: { Types.ItemDef } = {
	-- Vũ khí và trang bị
	{
		id = "wpn_rifle_sample",
		kind = "gun",
		nameKey = "item.wpn_rifle_sample.name",
		weight = 3.5,
		value = 300,
		stack = 1,
		weapon = "wpn_rifle_sample",
	},
	{
		id = "wpn_knife",
		kind = "melee",
		nameKey = "item.wpn_knife.name",
		weight = 0.3,
		value = 30,
		stack = 1,
		rank = 1,
		weapon = "wpn_knife",
	},
	{
		id = "gear_backpack_sample",
		kind = "backpack",
		nameKey = "item.gear_backpack_sample.name",
		weight = 1,
		value = 80,
		stack = 1,
		rank = 1,
		cells = 14,
		capacity = 15,
	},
	-- Đạn: chồng tối đa 120 viên một ô (Tuán chọn 16/12, trước là 60)
	{
		id = "ammo_rifle_sample",
		kind = "ammo",
		nameKey = "item.ammo_rifle_sample.name",
		weight = 0.02,
		value = 1.5,
		stack = 120,
		rank = 1,
		ammoType = "rifle",
	},
	-- Hồi máu, đồ ăn (A8: đồ hồi thể lực gộp vào nhóm đồ ăn)
	{
		id = "med_bandage",
		kind = "med",
		nameKey = "item.med_bandage.name",
		weight = 0.1,
		value = 40,
		stack = 1,
		rank = 1,
		use = { health = 30, duration = 3 },
	},
	{
		id = "item_energy_drink",
		kind = "food",
		nameKey = "item.item_energy_drink.name",
		weight = 0.35,
		value = 35,
		stack = 1,
		rank = 1,
		use = { stamina = 40, duration = 2 },
	},
	{
		id = "item_canned_food",
		kind = "food",
		nameKey = "item.item_canned_food.name",
		weight = 0.4,
		value = 25,
		stack = 1,
		rank = 1,
		use = { hunger = 40, thirst = 10, duration = 3 },
	},
	{
		id = "item_water_bottle",
		kind = "food",
		nameKey = "item.item_water_bottle.name",
		weight = 0.5,
		value = 20,
		stack = 1,
		rank = 1,
		use = { thirst = 40, stamina = 20, duration = 2 },
	},
	-- Đồ loot mẫu (có trọng lượng và giá trị)
	{
		id = "item_old_watch",
		kind = "loot",
		nameKey = "item.item_old_watch.name",
		weight = 0.1,
		value = 120,
		stack = 1,
		rank = 2,
	},
	{
		id = "item_parts",
		kind = "loot",
		nameKey = "item.item_parts.name",
		weight = 0.5,
		value = 60,
		stack = 1,
		rank = 1,
	},
	-- Xác quái: thịt, da, xương, răng (D-009)
	{ id = "item_meat", kind = "loot", nameKey = "item.item_meat.name", weight = 0.8, value = 20, stack = 1, rank = 1 },
	{ id = "item_hide", kind = "loot", nameKey = "item.item_hide.name", weight = 0.6, value = 35, stack = 1, rank = 1 },
	{ id = "item_bone", kind = "loot", nameKey = "item.item_bone.name", weight = 0.4, value = 15, stack = 1, rank = 1 },
	{
		id = "item_teeth",
		kind = "loot",
		nameKey = "item.item_teeth.name",
		weight = 0.1,
		value = 25,
		stack = 1,
		rank = 1,
	},
}

local byId: { [string]: Types.ItemDef } = {}
for _, def in list do
	byId[def.id] = def
end

return {
	list = list,
	byId = byId,
}
