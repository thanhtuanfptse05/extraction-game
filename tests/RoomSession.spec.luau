--!strict
-- Phòng riêng trong server căn cứ (GĐ2.2; D-012, D-089): ai thấy phòng nào ở thang máy, bạn bè vào chỉ nhìn, người
-- lạ phải được mời, chủ phòng rời căn cứ thì hết mời và khách về sảnh, chỉ chủ phòng dùng đồ trong phòng.
local RoomSession = require("../src/Shared/Systems/RoomSession")

local OWNER, FRIEND, STRANGER, OTHER = 100, 200, 300, 400

-- Bạn bè Roblox: OWNER và FRIEND là bạn của nhau.
local function isFriend(a: number, b: number): boolean
	return (a == OWNER and b == FRIEND) or (a == FRIEND and b == OWNER)
end

local function base(): RoomSession.State
	local state = RoomSession.new()
	for _, userId in { OWNER, FRIEND, STRANGER, OTHER } do
		RoomSession.join(state, userId)
	end
	return state
end

local function owners(state: RoomSession.State, viewer: number): string
	local parts: { string } = {}
	for _, entry in RoomSession.list(state, viewer, isFriend) do
		table.insert(parts, `{entry.owner}:{entry.access}`)
	end
	return table.concat(parts, ",")
end

return function(t)
	t.test(
		"mỗi người một chỗ đặt phòng; rời căn cứ thì chỗ trống được cấp lại",
		function()
			local state = RoomSession.new()
			t.eq(RoomSession.join(state, OWNER), 1)
			t.eq(RoomSession.join(state, FRIEND), 2)
			t.eq(RoomSession.join(state, OWNER), 1, "vào lại khi đang có chỗ: giữ chỗ cũ")
			RoomSession.leave(state, OWNER)
			t.eq(RoomSession.join(state, STRANGER), 1, "chỗ 1 trống thì cấp lại")
		end
	)

	t.test(
		"thang máy: phòng mình trước, rồi phòng bạn bè; người lạ chỉ thấy phòng mình",
		function()
			local state = base()
			t.eq(owners(state, FRIEND), `{FRIEND}:own,{OWNER}:friend`)
			t.eq(owners(state, STRANGER), `{STRANGER}:own`)
		end
	)

	t.test(
		"chủ phòng mời người lạ: người đó thấy phòng và vào chỉ nhìn; thu lời mời thì về sảnh",
		function()
			local state = base()
			t.ok(RoomSession.invite(state, OWNER, STRANGER))
			t.eq(RoomSession.invite(state, OWNER, STRANGER), false, "mời lần hai không có gì mới")
			t.eq(RoomSession.invite(state, OWNER, OWNER), false, "không tự mời mình")
			t.eq(owners(state, STRANGER), `{STRANGER}:own,{OWNER}:invited`)
			t.eq(RoomSession.enter(state, STRANGER, OWNER, isFriend), "invited")
			t.eq(RoomSession.roomOf(state, STRANGER), OWNER)
			t.eq(RoomSession.canUse(state, STRANGER), false, "khách chỉ nhìn")
			local removed, sendBack = RoomSession.uninvite(state, OWNER, STRANGER, isFriend)
			t.eq(removed, true)
			t.eq(sendBack, true, "thu lời mời thì người đó về sảnh")
			t.eq(RoomSession.roomOf(state, STRANGER), nil)
			t.eq(RoomSession.enter(state, STRANGER, OWNER, isFriend), nil, "hết mời thì không vào được")
		end
	)

	t.test("không vào được phòng của người không ở căn cứ hay không cho phép", function()
		local state = base()
		t.eq(RoomSession.enter(state, OTHER, OWNER, isFriend), nil, "không phải bạn, không được mời")
		t.eq(RoomSession.enter(state, FRIEND, 999, isFriend), nil, "chủ phòng không ở căn cứ")
		t.eq(RoomSession.roomOf(state, OTHER), nil)
	end)

	t.test("chủ phòng rời căn cứ: khách trong phòng về sảnh, lời mời hết", function()
		local state = base()
		RoomSession.invite(state, OWNER, STRANGER)
		RoomSession.enter(state, OWNER, OWNER, isFriend)
		RoomSession.enter(state, FRIEND, OWNER, isFriend)
		RoomSession.enter(state, STRANGER, OWNER, isFriend)
		local sendBack = RoomSession.leave(state, OWNER)
		t.eq(#sendBack, 2, "bạn và khách được mời về sảnh")
		t.eq(RoomSession.roomOf(state, FRIEND), nil)
		t.eq(RoomSession.roomOf(state, STRANGER), nil)
		RoomSession.join(state, OWNER)
		t.eq(owners(state, STRANGER), `{STRANGER}:own`, "vào lại căn cứ: lời mời cũ không còn")
	end)

	t.test("chỉ chủ phòng đứng trong phòng mình mới dùng đồ trong phòng", function()
		local state = base()
		t.eq(RoomSession.canUse(state, OWNER), false, "ở sảnh thì chưa dùng được")
		RoomSession.enter(state, OWNER, OWNER, isFriend)
		t.eq(RoomSession.canUse(state, OWNER), true)
		RoomSession.enter(state, FRIEND, OWNER, isFriend)
		t.eq(RoomSession.canUse(state, FRIEND), false, "bạn bè vào chỉ nhìn")
		t.eq(#RoomSession.guestsOf(state, OWNER), 1, "chủ phòng không tính là khách")
		RoomSession.exit(state, OWNER)
		t.eq(RoomSession.canUse(state, OWNER), false, "ra sảnh thì thôi")
	end)

	t.test(
		"thu lời mời của bạn bè không đẩy bạn bè ra (bạn bè vào được nhờ là bạn)",
		function()
			local state = base()
			RoomSession.invite(state, OWNER, FRIEND)
			RoomSession.enter(state, FRIEND, OWNER, isFriend)
			local removed, sendBack = RoomSession.uninvite(state, OWNER, FRIEND, isFriend)
			t.eq(removed, true)
			t.eq(sendBack, false)
			t.eq(RoomSession.roomOf(state, FRIEND), OWNER)
		end
	)
	t.test(
		"bảng mời: bạn bè tự thấy phòng, người đã mời có Thôi mời, người khác có Mời",
		function()
			local state = base()
			RoomSession.invite(state, OWNER, OTHER)
			local parts: { string } = {}
			for _, person in RoomSession.people(state, OWNER, isFriend) do
				table.insert(parts, `{person.userId}:{person.status}`)
			end
			t.eq(table.concat(parts, ","), `{FRIEND}:friend,{OTHER}:invited,{STRANGER}:none`)
			RoomSession.leave(state, OTHER)
			parts = {}
			for _, person in RoomSession.people(state, OWNER, isFriend) do
				table.insert(parts, `{person.userId}:{person.status}`)
			end
			t.eq(
				table.concat(parts, ","),
				`{FRIEND}:friend,{STRANGER}:none`,
				"người rời căn cứ không còn trong bảng"
			)
		end
	)
end
