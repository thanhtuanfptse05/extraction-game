--!strict
local IdCheck = require("../src/Shared/Util/IdCheck")

return function(t)
	t.test("ID đúng quy ước được chấp nhận", function()
		for _, id in { "char_player", "wpn_m4a1", "enemy_soldier_basic", "prop_loot_crate", "ammo_rifle" } do
			t.ok(IdCheck.isValid(id), `{id} phải hợp lệ`)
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
			t.ok(not IdCheck.isValid(id), `{id} phải bị từ chối`)
		end
	end)

	t.test("kindOf trả đúng loại", function()
		t.eq(IdCheck.kindOf("wpn_knife"), "wpn")
		t.eq(IdCheck.kindOf("enemy_beast_basic"), "enemy")
		t.eq(IdCheck.kindOf("sai"), nil)
	end)
end
