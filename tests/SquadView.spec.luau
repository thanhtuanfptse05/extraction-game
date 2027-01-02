--!strict
-- Dữ liệu bảng điều khiển và danh sách mời gửi xuống máy người chơi (GĐ3.2, GĐ3.3).
local Squad = require("../src/Shared/Systems/Squad")
local SquadView = require("../src/Shared/Systems/SquadView")

local A, B, C, D, E = 100, 200, 300, 400, 500
local EASY: Squad.Pick = { map = "map08", level = "easy", mode = "pve" }

return function(t)
	t.test("bảng: thành viên theo thứ tự, sẵn sàng, người còn trong trận hiện 'raid'", function()
		local squad = Squad.new("s1", A, EASY)
		Squad.add(squad, B, 2)
		Squad.setReady(squad, B, true, true)
		local view = SquadView.build(squad, { [A] = { name = "Khoa", where = "here" } }, 2, {}, 12)
		t.eq(view.members[1].name, "Khoa")
		t.eq(view.members[2].where, "off", "không biết người này ở đâu")
		t.eq(view.members[2].ready, true)
		t.eq(view.base, 12)
		squad.away[B] = true
		view = SquadView.build(squad, { [B] = { name = "Minh", where = "here" } }, 2, {}, nil)
		t.eq(view.members[2].where, "raid")
	end)

	t.test(
		"danh sách mời: bỏ mình và đồng đội, người có tổ đội là 'squad', người mời được lên trước",
		function()
			local squad = Squad.new("s1", A, EASY)
			Squad.add(squad, B, 2)
			local list = SquadView.targets(A, squad, {
				{ userId = A, name = "Me", friend = false, where = "here", squadSize = 2 },
				{ userId = B, name = "Mate", friend = true, where = "here", squadSize = 2 },
				{ userId = C, name = "Zed", friend = false, where = "here", squadSize = 1 },
				{ userId = D, name = "Amy", friend = true, where = "raid", squadSize = 1 },
				{ userId = E, name = "Bob", friend = true, where = "here", squadSize = 2 },
				{ userId = C, name = "Zed", friend = true, where = "here", squadSize = 1 },
			}, { [C] = true })
			local parts: { string } = {}
			for _, target in list do
				table.insert(parts, `{target.name}:{target.where}`)
			end
			t.eq(table.concat(parts, ","), "Zed:here,Bob:squad,Amy:raid")
			t.eq(list[1].invited, true)
		end
	)
end
