--!strict
-- Ai làm mất máu ai (CombatMath.canDamage, dùng trong CombatService.canDamage). Ở căn cứ không ai làm hại ai
-- (D-089, GĐ2.7): người chơi bắn nhau trong khu tập bắn cũng không mất máu.
local CombatMath = require("../src/Shared/Util/CombatMath")

return function(t)
	t.test("căn cứ: không ai mất máu, kể cả người chơi bắn người chơi", function()
		t.eq(CombatMath.canDamage("base", false, "player", "player"), false, "người chơi bắn người chơi")
		t.eq(CombatMath.canDamage("base", false, "player", "dummy"), false, "bắn bia")
		t.eq(CombatMath.canDamage("base", false, nil, "player"), false, "không rõ nguồn")
	end)

	t.test(
		"trận PvE: người chơi và kẻ địch làm hại nhau; kẻ địch không làm hại nhau, người chơi cũng không",
		function()
			t.eq(CombatMath.canDamage("raid", false, "player", "enemy"), true)
			t.eq(CombatMath.canDamage("raid", false, "enemy", "player"), true)
			t.eq(
				CombatMath.canDamage("raid", false, "player", "player"),
				false,
				"PvE: đồng đội không gây sát thương cho nhau (GĐ3.5, D-023, D-051)"
			)
			t.eq(CombatMath.canDamage("raid", false, "enemy", "enemy"), false)
			t.eq(CombatMath.canDamage("raid", true, "player", "player"), false, "tự bắn mình")
			t.eq(
				CombatMath.canDamage("raid", false, nil, "player"),
				true,
				"không rõ nguồn (chảy máu, đói khát)"
			)
		end
	)
end
