--!strict
-- Nội dung bảng điều khiển ở bãi xe (GĐ3.2 đến 3.4; bản vẽ GĐ3.1-1a, 1b, 2): ai chọn được trận, mức nào chọn được,
-- dòng điều kiện kèm số của mình, ai thiếu gì, nút Vào trận hay Sẵn sàng và khi nào mở.
local SquadPanel = require("../src/Shared/View/SquadPanel")
local RaidPick = require("../src/Shared/Systems/RaidPick")
local Types = require("../src/Shared/Contracts/Types")

local CATALOG: RaidPick.Catalog = {
	maps = {
		map08 = { nameKey = "squad.map_first", levels = { easy = { maxSquad = 2, tierMax = 3, valueCap = 12000 } } },
		test = {
			nameKey = "squad.map_test",
			devOnly = true,
			levels = {
				normal = { maxSquad = 2, tierMax = 4 },
				hard = { maxSquad = 2, tierMin = 3, tierMax = 5, valueFloor = 5000, valueCap = 60000 },
			},
		},
	},
	panel = { "map08", "test" },
}

local ME, MATE = 100, 200

-- Dịch giả: "khóa{a=1,b=2}" theo thứ tự tên tham số, để so được.
local function t(key: string, args: { [string]: any }?): string
	if args == nil then
		return key
	end
	local names = {}
	for name in args do
		table.insert(names, name)
	end
	table.sort(names)
	local parts = {}
	for _, name in names do
		table.insert(parts, `{name}={args[name]}`)
	end
	return `{key}\{{table.concat(parts, ",")}}`
end

local function member(userId: number, name: string, extra: { [string]: any }?): Types.SquadMemberView
	local m: Types.SquadMemberView = { userId = userId, name = name, ready = false, where = "here" }
	for key, value in extra or {} do
		(m :: any)[key] = value
	end
	return m
end

local function view(extra: { [string]: any }?): Types.SquadView
	local v: Types.SquadView = {
		id = "s1",
		leader = ME,
		maxSquad = 2,
		pick = { map = "map08", level = "easy", mode = "pve" },
		members = { member(ME, "Khoa") },
		fails = {},
	}
	for key, value in extra or {} do
		(v :: any)[key] = value
	end
	return v
end

local MINE: SquadPanel.Mine = { tier = 3, armorTier = 2, worn = 4000, carried = 8450 }

local function build(v: Types.SquadView, me: number?, isDev: boolean?): SquadPanel.Model
	return SquadPanel.build({
		view = v,
		me = me or ME,
		catalog = CATALOG,
		isDev = isDev == true,
		mine = MINE,
		t = t,
		itemName = function(id: string): string
			return `name:{id}`
		end,
		number = function(n: number): string
			return tostring(n)
		end,
	})
end

return function(test)
	test.test(
		"đi một mình: chọn được trận, Vào trận mở, một chỗ trống có nút Mời, không có nút rời tổ đội",
		function()
			local model = build(view())
			test.eq(model.leader, true)
			test.eq(model.footer.button, "enter")
			test.eq(model.footer.enabled, true)
			test.eq(model.footer.line, nil)
			test.eq(model.empty, 1)
			test.eq(model.canInvite, true)
			test.eq(model.canLeave, false)
			test.eq(model.squadTitle, "squad.title{max=2,n=1}")
			test.eq(
				model.members[1].role,
				"squad.leader",
				"bản vẽ 1a: đi một mình vẫn ghi Trưởng tổ đội"
			)
			test.eq(model.members[1].pill, nil)
		end
	)

	test.test(
		"map thử chỉ ở game Dev; map đang chọn viền đỏ, nhãn mức đầu tiên của map",
		function()
			test.eq(#build(view()).maps, 1)
			local maps = build(view(), nil, true).maps
			test.eq(#maps, 2)
			test.eq(maps[1].state, "on")
			test.eq(maps[1].tag, "squad.level_easy")
			test.eq(maps[2].state, "off")
			test.eq(maps[2].tag, "squad.level_normal")
			test.eq(maps[2].note, "squad.dev_only")
		end
	)

	test.test(
		"mức map không có thì nét đứt; map một mức có dòng nói rõ; PvP đã mở ở GĐ7",
		function()
			local model = build(view())
			test.eq(model.levels[1].state, "on")
			test.eq(model.levels[2].state, "dis")
			test.eq(model.levels[3].state, "dis")
			test.eq(model.levelNote, "squad.level_only{level=squad.level_easy}")
			test.eq(model.modes[1].state, "on")
			test.eq(model.modes[2].state, "off")
			test.eq(model.modes[2].soon, nil)
			local hard = build(view({ pick = { map = "test", level = "hard", mode = "pve" } }), nil, true)
			test.eq(hard.levels[2].state, "off")
			test.eq(hard.levelNote, nil)
		end
	)

	test.test(
		"điều kiện map dễ: trần cấp, trần giá trị, không có sàn; kèm số của mình",
		function()
			local rules = build(view()).rules
			test.eq(#rules, 3)
			test.eq(rules[1].text, "squad.rule_tier{max=3}")
			test.eq(rules[1].you, "squad.you_have{value=squad.tier_n{n=3}}")
			test.eq(rules[1].state, "ok")
			test.eq(rules[2].text, "squad.rule_cap{max=12000}")
			test.eq(rules[2].you, "squad.you_have{value=8450}")
			test.eq(rules[3].text, "squad.rule_no_floor")
			test.eq(rules[3].state, "none")
		end
	)

	test.test(
		"map khó: giáp thân tối thiểu là dòng riêng (chỉ xét giáp thân), sàn tính đồ đang mặc",
		function()
			local rules = build(view({ pick = { map = "test", level = "hard", mode = "pve" } }), nil, true).rules
			test.eq(#rules, 4)
			test.eq(rules[2].text, "squad.rule_armor_min{min=3}")
			test.eq(rules[2].you, "squad.you_have{value=squad.tier_n{n=2}}")
			test.eq(rules[4].text, "squad.rule_floor{min=5000}")
			test.eq(rules[4].you, "squad.you_have{value=4000}")
		end
	)

	test.test(
		"trưởng chờ đồng đội sẵn sàng: Vào trận khóa, dòng nói chờ ai; có nút trao quyền và rời",
		function()
			local model = build(view({ members = { member(ME, "Khoa"), member(MATE, "Minh") } }))
			test.eq(model.footer.enabled, false)
			test.eq(model.footer.line, "squad.wait_ready{name=Minh}")
			test.eq(model.footer.bad, false)
			test.eq(model.giveLeadTo, MATE)
			test.eq(model.canLeave, true)
			test.eq(model.canInvite, false)
			test.eq(model.empty, 0)
			test.eq(model.members[1].role, "squad.leader")
			test.eq(model.members[1].pill, nil)
			test.eq(model.members[2].pill, "not_ready")
		end
	)

	test.test("cả tổ đội sẵn sàng: Vào trận mở", function()
		local model = build(view({ members = { member(ME, "Khoa"), member(MATE, "Minh", { ready = true }) } }))
		test.eq(model.footer.enabled, true)
		test.eq(model.footer.line, "squad.all_ready")
		test.eq(model.members[2].pill, "ready")
	end)

	test.test(
		"thành viên chỉ xem: nút Sẵn sàng, rồi Hủy sẵn sàng; không trao quyền, không mời",
		function()
			local members = { member(MATE, "Minh"), member(ME, "Khoa") }
			local model = build(view({ leader = MATE, members = members }))
			test.eq(model.leader, false)
			test.eq(model.footer.button, "ready")
			test.eq(model.footer.enabled, true)
			test.eq(model.footer.line, "squad.leader_picks{name=Minh}")
			test.eq(model.giveLeadTo, nil)
			test.eq(model.canInvite, false)
			test.eq(model.canLeave, true)
			members[2].ready = true
			local ready = build(view({ leader = MATE, members = members }))
			test.eq(ready.footer.button, "unready")
			test.eq(ready.footer.text, "squad.unready")
			test.eq(ready.footer.line, "squad.leader_starts{name=Minh}")
		end
	)

	test.test(
		"thiếu điều kiện: khung đỏ nói ai thiếu gì, thẻ người đó đỏ, dòng luật đỏ, Vào trận khóa",
		function()
			local fails: { Types.EntryFail } = {
				{ userId = MATE, kind = "tier", item = "vest5", tier = 5, limit = 3 },
				{ userId = MATE, kind = "tier", item = "ammo4", tier = 4, limit = 3, safe = true },
				{ userId = ME, kind = "cap", limit = 12000, value = 14200 },
			}
			local members = { member(ME, "Khoa"), member(MATE, "Minh", { ready = true }) }
			local model = build(view({ members = members, fails = fails }))
			test.eq(model.footer.enabled, false)
			test.eq(model.footer.bad, true)
			test.eq(model.footer.line, "squad.blocked_hint")
			test.eq(#model.fails, 3)
			test.eq(
				model.fails[1].text,
				"squad.fail_who{name=Minh,reason=squad.fail_tier{item=name:vest5,max=3,tier=5}}"
			)
			test.eq(
				model.fails[2].text,
				"squad.fail_who{name=Minh,reason=squad.fail_tier_safe{item=name:ammo4,max=3,tier=4}}"
			)
			test.eq(model.fails[3].text, "squad.fail_who{name=squad.you,reason=squad.fail_cap{over=2200,value=14200}}")
			test.eq(model.members[1].pill, "blocked")
			test.eq(model.members[1].bad, true)
			test.eq(model.members[2].pill, "blocked")
			test.eq(model.rules[1].state, "bad")
			test.eq(model.rules[2].state, "bad")
		end
	)

	test.test("lý do giáp thân: không mặc, cấp thấp; sàn: thiếu bao nhiêu", function()
		local model = build(
			view({
				pick = { map = "test", level = "hard", mode = "pve" },
				fails = {
					{ userId = ME, kind = "armor_min", limit = 3 },
					{ userId = ME, kind = "armor_min", limit = 3, item = "vest2", tier = 2 },
					{ userId = ME, kind = "floor", limit = 5000, value = 4000 },
				},
			}),
			nil,
			true
		)
		test.eq(model.fails[1].text, "squad.fail_who{name=squad.you,reason=squad.fail_no_armor{min=3}}")
		test.eq(model.fails[2].text, "squad.fail_who{name=squad.you,reason=squad.fail_armor_min{min=3,tier=2}}")
		test.eq(model.fails[3].text, "squad.fail_who{name=squad.you,reason=squad.fail_floor{under=1000,value=4000}}")
	end)

	test.test(
		"đồng đội còn trong trận: chờ người đó về, Vào trận khóa; thẻ ghi Đang trong trận",
		function()
			local members = { member(ME, "Khoa"), member(MATE, "Minh", { where = "raid" }) }
			local model = build(view({ members = members }))
			test.eq(model.footer.enabled, false)
			test.eq(model.footer.line, "squad.wait_back{name=Minh}")
			test.eq(model.members[2].pill, "away")
			test.eq(model.members[2].pillText, "squad.where_raid")
			local asMember = build(
				view({ leader = MATE, members = { member(MATE, "Minh", { where = "raid" }), member(ME, "Khoa") } })
			)
			test.eq(asMember.footer.line, "squad.wait_back{name=Minh}")
		end
	)

	test.test("đồng đội ở căn cứ khác: Vào trận khóa, dòng đỏ", function()
		local members = { member(ME, "Khoa"), member(MATE, "Minh", { where = "other", ready = true }) }
		local model = build(view({ members = members }))
		test.eq(model.footer.enabled, false)
		test.eq(model.footer.line, "squad.not_all_here")
		test.eq(model.footer.bad, true)
	end)

	test.test(
		"chọn map, mức, chế độ: giữ mức nếu map mới có; ô không chọn được thì nil",
		function()
			local pick: Types.RaidPick = { map = "map08", level = "easy", mode = "pve" }
			local moved = SquadPanel.pickMap(CATALOG, pick, "test")
			test.eq(moved and moved.level, "normal")
			test.eq(SquadPanel.pickMap(CATALOG, pick, "map08"), nil)
			test.eq(SquadPanel.pickMap(CATALOG, pick, "nope"), nil)
			test.eq(SquadPanel.pickLevel(CATALOG, pick, "hard"), nil)
			local onTest: Types.RaidPick = { map = "test", level = "normal", mode = "pve" }
			local hard = SquadPanel.pickLevel(CATALOG, onTest, "hard")
			test.eq(hard and hard.level, "hard")
			local pvp = SquadPanel.pickMode(pick, "pvp")
			test.eq(pvp and pvp.mode, "pvp")
			test.eq(SquadPanel.pickMode(pick, "pve"), nil)
		end
	)
	test.test(
		"danh sách mời: hai thẻ đếm người, ai mời được, đã mời đếm giây, người trong trận mờ",
		function()
			local targets: { Types.InviteTarget } = {
				{ userId = 1, name = "Minh", friend = true, where = "here" },
				{ userId = 2, name = "Lan", friend = true, where = "other", base = 7 },
				{ userId = 3, name = "Huy", friend = true, where = "raid" },
				{ userId = 4, name = "Thu", friend = true, where = "off" },
				{ userId = 5, name = "An", friend = false, where = "here" },
				{ userId = 6, name = "Bo", friend = false, where = "squad" },
			}
			local list = SquadPanel.inviteList(targets, "friends", 100, { [1] = 123.4 }, t)
			test.eq(list.friends, "squad.tab_friends{n=4}")
			test.eq(list.base, "squad.tab_base{n=2}")
			test.eq(#list.rows, 4)
			test.eq(list.rows[1].state, "invited")
			test.eq(list.rows[1].invited, "squad.invited{seconds=24}")
			test.eq(list.rows[2].state, "invite")
			test.eq(list.rows[2].where, "squad.where_other{base=squad.base_name{n=7}}")
			test.eq(list.rows[3].state, "off")
			test.eq(list.rows[4].where, "squad.where_off")
			local base = SquadPanel.inviteList(targets, "base", 130, { [1] = 123.4 }, t)
			test.eq(#base.rows, 2)
			test.eq(base.rows[1].state, "invite", "hết 30 giây thì mời lại được")
			test.eq(base.rows[2].name, "An")
		end
	)

	test.test(
		"server báo đã mời mà máy này không đếm (mở lại danh sách): vẫn hiện đã mời",
		function()
			local list = SquadPanel.inviteList(
				{ { userId = 1, name = "Minh", friend = true, where = "here", invited = true } },
				"friends",
				0,
				{},
				t
			)
			test.eq(list.rows[1].state, "invited")
			test.eq(list.rows[1].invited, "squad.invited{seconds=0}")
		end
	)

	test.test("vạch thời gian lời mời: đầy lúc mới mời, cạn khi hết hạn", function()
		test.eq(SquadPanel.inviteLeft(130, 100, 30), 1)
		test.eq(SquadPanel.inviteLeft(130, 115, 30), 0.5)
		test.eq(SquadPanel.inviteLeft(130, 200, 30), 0)
	end)
	test.test(
		"thẻ tổ đội ở căn cứ: đồng đội trừ mình, có dấu trưởng; một mình thì không có thẻ",
		function()
			test.eq(#SquadPanel.mates(view(), ME), 0)
			test.eq(#SquadPanel.mates(nil, ME), 0)
			local mates =
				SquadPanel.mates(view({ leader = MATE, members = { member(MATE, "Minh"), member(ME, "Khoa") } }), ME)
			test.eq(#mates, 1)
			test.eq(mates[1].name, "Minh")
			test.eq(mates[1].leader, true)
			local led = SquadPanel.mates(view({ members = { member(ME, "Khoa"), member(MATE, "Minh") } }), ME)
			test.eq(led[1].leader, false)
		end
	)

	test.test(
		"thu nhỏ bảng: hai tỉ lệ sát nhau kéo qua kéo lại thì dừng ở tỉ lệ nhỏ",
		function()
			-- Ở 0,867 thì đo ra vừa 0,875, ở 0,875 lại đo ra 0,867 (chữ xuống dòng khác nhau).
			local scale, changes = 1, 0
			for _ = 1, 80 do
				local wanted = if scale <= 0.87 then 0.875 else 0.867
				local after = SquadPanel.fitScale(scale, wanted)
				changes += if after ~= scale then 1 else 0
				scale = after
			end
			test.eq(scale, 0.867)
			test.eq(changes, 1)
		end
	)
	test.test("thu nhỏ bảng: màn rộng ra rõ thì bảng to lại", function()
		test.eq(SquadPanel.fitScale(0.8, 0.9), 0.9)
		test.eq(SquadPanel.fitScale(0.8, 1), 1)
		test.eq(SquadPanel.fitScale(0.99, 1), 0.99)
		test.eq(SquadPanel.fitScale(1, 1), 1)
	end)
end
