--!strict
local Ids = require("../src/Shared/Contracts/Ids")

return function(t)
	t.test("ID đúng quy ước được chấp nhận", function()
		for _, id in { "char_player", "wpn_rifle_sample", "enemy_soldier_basic", "prop_loot_crate", "ammo_rifle" } do
			t.ok(Ids.isValid(id), `{id} phải hợp lệ`)
		end
	end)

	t.test("ID sai quy ước bị từ chối", function()
		for _, id in
			{
				"",
				"player",
				"Char_player",
				"char-player",
				"char_",
				"char__player",
				"char_player_",
				"rifle_sample",
				"wpn_Rifle",
				"wpn rifle",
				string.rep("a", 50),
			}
		do
			t.ok(not Ids.isValid(id), `{id} phải bị từ chối`)
		end
	end)

	t.test("kindOf trả đúng loại", function()
		t.eq(Ids.kindOf("wpn_knife"), "wpn")
		t.eq(Ids.kindOf("enemy_beast_basic"), "enemy")
		t.eq(Ids.kindOf("sai"), nil)
	end)
end
