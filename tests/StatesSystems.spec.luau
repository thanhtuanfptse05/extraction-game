--!strict
-- Bốn máy trạng thái của phiếu GĐ0.8 phần C: bàn trao đổi, hàng chờ PvP, trận PvP, chỗ đứng ở căn cứ.
-- Mỗi bảng: đủ từng mũi tên có, và mọi cặp còn lại đều bị từ chối.
local Fsm = require("../src/Shared/Core/Fsm")
local PvpQueue = require("../src/Shared/Systems/PvpQueue")
local RoomSession = require("../src/Shared/Systems/RoomSession")
local States = require("../src/Shared/Core/States")
local Trade = require("../src/Shared/Systems/Trade")

-- So bảng với danh sách mũi tên "từ>tới" mong đợi: không thừa, không thiếu.
local function arrows(def: Fsm.Def): string
	local names = {}
	for name in def.transitions do
		table.insert(names, name)
	end
	table.sort(names)
	local out = {}
	for _, from in names do
		for _, to in names do
			if Fsm.allows(def, from, to) then
				table.insert(out, `{from}>{to}`)
			end
		end
	end
	return table.concat(out, " ")
end

local function noFriend(): boolean
	return false
end

return function(t)
	t.test(
		"bàn trao đổi: xếp đồ, đếm ngược, xong hoặc đóng; xong và đóng là điểm cuối",
		function()
			t.eq(Trade.phases.initial, "editing")
			t.eq(
				arrows(Trade.phases),
				"countdown>closed countdown>done countdown>editing editing>closed editing>countdown"
			)
			t.eq(Fsm.change(Trade.phases, "editing", "done"), nil, "chưa đếm ngược thì chưa đổi được")
			t.eq(Fsm.change(Trade.phases, "done", "editing"), nil)
			t.eq(Fsm.change(Trade.phases, "closed", "countdown"), nil)
		end
	)

	t.test(
		"hàng chờ PvP của một tổ đội: phải xếp hàng rồi mới được đưa vào trận",
		function()
			t.eq(PvpQueue.phases.initial, "idle")
			t.eq(arrows(PvpQueue.phases), "idle>queued launching>idle queued>idle queued>launching")
			t.eq(Fsm.change(PvpQueue.phases, "idle", "launching"), nil)
			t.eq(Fsm.change(PvpQueue.phases, "launching", "queued"), nil)
		end
	)

	t.test("trận PvP: chạy rồi mới hết giờ; ván mới bắt đầu lại từ đầu", function()
		t.eq(States.pvp.initial, "idle")
		t.eq(arrows(States.pvp), "ended>idle idle>running running>ended running>idle")
		t.eq(Fsm.change(States.pvp, "idle", "ended"), nil)
		t.eq(Fsm.change(States.pvp, "ended", "running"), nil)
	end)

	t.test(
		"chỗ đứng ở căn cứ: sảnh và phòng; từ phòng sang phòng khác được, sảnh sang sảnh không phải lần đổi",
		function()
			t.eq(RoomSession.places.initial, "hall")
			t.eq(arrows(RoomSession.places), "hall>room room>hall room>room")
		end
	)

	t.test("phòng riêng ghi lại đúng từng lần đổi chỗ đứng, theo thứ tự", function()
		local state = RoomSession.new()
		RoomSession.join(state, 1)
		RoomSession.join(state, 2)
		RoomSession.join(state, 3)
		t.eq(#RoomSession.takeMoves(state), 0)

		-- Chủ phòng vào phòng mình; khách chưa được mời thì không vào được và không có lần đổi nào.
		t.eq(RoomSession.enter(state, 1, 1, noFriend), "own")
		t.eq(RoomSession.enter(state, 2, 1, noFriend), nil)
		RoomSession.invite(state, 1, 2)
		t.eq(RoomSession.enter(state, 2, 1, noFriend), "invited")
		-- Vào lại đúng phòng đang đứng và ra sảnh khi đang ở sảnh: không phải lần đổi.
		RoomSession.enter(state, 2, 1, noFriend)
		RoomSession.exit(state, 3)
		local moves = RoomSession.takeMoves(state)
		t.eq(#moves, 2)
		t.eq(moves[1].userId, 1)
		t.eq(moves[1].from, "hall")
		t.eq(moves[1].to, "room")
		t.eq(moves[1].owner, 1)
		t.eq(moves[2].userId, 2)
		t.eq(moves[2].owner, 1)
		t.eq(#RoomSession.takeMoves(state), 0, "lấy rồi thì sổ rỗng")

		-- Khách sang phòng của chính mình: phòng sang phòng.
		t.eq(RoomSession.enter(state, 2, 2, noFriend), "own")
		local hop = RoomSession.takeMoves(state)
		t.eq(#hop, 1)
		t.eq(hop[1].from, "room")
		t.eq(hop[1].to, "room")
		t.eq(hop[1].owner, 2)

		-- Thu lời mời lúc khách đang trong phòng: khách về sảnh.
		RoomSession.enter(state, 2, 1, noFriend)
		RoomSession.takeMoves(state)
		local removed, sendBack = RoomSession.uninvite(state, 1, 2, noFriend)
		t.eq(removed, true)
		t.eq(sendBack, true)
		local back = RoomSession.takeMoves(state)
		t.eq(#back, 1)
		t.eq(back[1].userId, 2)
		t.eq(back[1].to, "hall")
		t.eq(back[1].owner, nil)

		-- Chủ phòng rời căn cứ: khách đang trong phòng và chính chủ đều về sảnh.
		RoomSession.invite(state, 1, 3)
		RoomSession.enter(state, 3, 1, noFriend)
		RoomSession.takeMoves(state)
		RoomSession.leave(state, 1)
		local out = RoomSession.takeMoves(state)
		t.eq(#out, 2)
		t.eq(out[1].userId, 3)
		t.eq(out[2].userId, 1)
		t.eq(RoomSession.roomOf(state, 3), nil)
	end)
end
