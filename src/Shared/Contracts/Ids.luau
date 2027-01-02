--!strict
-- Quy ước ID cho mọi thứ trong game: snake_case, bắt đầu bằng tiền tố theo loại.
-- Tên model trong Roblox và tên file asset trùng với ID.
-- Ví dụ: wpn_m4a1, enemy_soldier_basic, prop_loot_crate, char_player

local Ids = {}

local Prefixes: { [string]: string } = {
	char = "char_", -- nhân vật người chơi và NPC
	wpn = "wpn_", -- súng
	ammo = "ammo_", -- đạn
	med = "med_", -- đồ hồi máu
	item = "item_", -- đồ nhặt khác (linh kiện, đồ bán)
	gear = "gear_", -- giáp, balo, đồ mặc
	enemy = "enemy_", -- địch và boss
	prop = "prop_", -- vật trong map
	build = "build_", -- công trình ở Hideout (về sau)
}
table.freeze(Prefixes)
Ids.Prefixes = Prefixes

return table.freeze(Ids)
