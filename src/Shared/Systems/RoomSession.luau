--!strict
-- Phòng riêng trong một server căn cứ (phiếu GĐ2.2; D-012, D-089): chỗ đặt phòng, ai được vào phòng nào, lời mời,
-- ai đang đứng trong phòng nào. Logic thuần, test bằng tests/RoomSession.spec.luau. Mọi người chơi tính theo userId.
--
-- Luật thiết kế:
--   * Thang máy: bấm F hiện danh sách phòng mình được vào: phòng của mình, phòng của bạn (D-012).
--   * Bạn bè Roblox đang ở cùng căn cứ thấy phòng của nhau và vào chỉ nhìn; người không phải bạn bè thì chủ phòng
--     mời từng người (D-089). Người được mời chỉ nhìn (D-012).
--   * Phòng người khác chỉ vào được khi chủ phòng đang online và ở cùng căn cứ (D-012).
--   * Rương của ai chỉ mở được khi đứng trong phòng người đó (D-012), và chỉ chủ phòng mở (khách chỉ nhìn).
-- Cách làm Claude theo (phiếu GĐ2.2):
--   * Lời mời chỉ có hiệu lực trong lần chủ phòng đang ở căn cứ này; chủ phòng rời căn cứ thì hết mời, và người
--     đang ở trong phòng đó về sảnh thang máy.
--   * Chủ phòng thu lời mời thì người đó, nếu đang ở trong phòng, về sảnh thang máy.
--   * Mỗi người một chỗ đặt phòng (số thứ tự nhỏ nhất còn trống); rời căn cứ thì trả chỗ.

local Fsm = require("../Core/Fsm")
local Types = require("../Contracts/Types")

export type Access = Types.RoomAccess
export type IsFriend = (a: number, b: number) -> boolean

export type State = {
	slotOwner: { [number]: number }, -- chỗ đặt phòng -> userId chủ phòng
	slotOf: { [number]: number }, -- userId -> chỗ đặt phòng
	invites: { [number]: { [number]: boolean } }, -- chủ phòng -> những người được mời
	inside: { [number]: number }, -- userId -> chủ của phòng người đó đang đứng
	moves: { Move }, -- các lần đổi chỗ đứng chưa được báo ra ngoài (RoomSession.takeMoves)
}

-- Một lần đổi chỗ đứng: từ sảnh vào phòng, từ phòng ra sảnh, hay từ phòng này sang phòng khác.
export type Move = { userId: number, from: string, to: string, owner: number? }

export type Entry = { owner: number, access: Access }

local RoomSession = {}

local ACCESS_ORDER: { [Access]: number } = { own = 1, friend = 2, invited = 3 }

-- Chỗ đứng của một người ở căn cứ (docs/kien-truc.md mục 3.4): ngoài sảnh, hoặc trong một phòng riêng.
RoomSession.places = Fsm.define({
	name = "RoomPlace",
	initial = "hall",
	transitions = {
		hall = { "room" },
		room = { "hall", "room" },
	},
})

function RoomSession.new(): State
	return { slotOwner = {}, slotOf = {}, invites = {}, inside = {}, moves = {} }
end

-- Nơi duy nhất ghi `state.inside`. `owner` nil là ra sảnh. Không đổi gì thì không ghi lại.
local function place(state: State, userId: number, owner: number?)
	local current = state.inside[userId]
	if current == owner then
		return
	end
	local from = if current then "room" else "hall"
	local to = if owner then "room" else "hall"
	if Fsm.change(RoomSession.places, from, to) == nil then
		return
	end
	if owner then
		state.inside[userId] = owner
	else
		state.inside[userId] = nil
	end
	table.insert(state.moves, { userId = userId, from = from, to = to, owner = owner })
end

-- Lấy các lần đổi chỗ đứng từ lần gọi trước, theo thứ tự xảy ra, và xóa sổ. Server dùng để phát `StateChanged`.
function RoomSession.takeMoves(state: State): { Move }
	local moves = state.moves
	state.moves = {}
	return moves
end

-- Người chơi vào server căn cứ: cấp chỗ đặt phòng. Gọi lại khi đã có chỗ thì trả về chỗ cũ.
function RoomSession.join(state: State, userId: number): number
	local current = state.slotOf[userId]
	if current then
		return current
	end
	local slot = 1
	while state.slotOwner[slot] ~= nil do
		slot += 1
	end
	state.slotOwner[slot] = userId
	state.slotOf[userId] = slot
	return slot
end

function RoomSession.slot(state: State, userId: number): number?
	return state.slotOf[userId]
end

function RoomSession.online(state: State, userId: number): boolean
	return state.slotOf[userId] ~= nil
end

-- Những người đang đứng trong phòng của `owner` (không tính chủ phòng).
function RoomSession.guestsOf(state: State, owner: number): { number }
	local result: { number } = {}
	for userId, roomOwner in state.inside do
		if roomOwner == owner and userId ~= owner then
			table.insert(result, userId)
		end
	end
	table.sort(result)
	return result
end

-- Người chơi rời server căn cứ: trả chỗ, hết mọi lời mời của phòng họ. Trả về những người phải về sảnh thang máy.
function RoomSession.leave(state: State, userId: number): { number }
	local sendBack = RoomSession.guestsOf(state, userId)
	for _, guest in sendBack do
		place(state, guest, nil)
	end
	place(state, userId, nil)
	state.invites[userId] = nil
	local slot = state.slotOf[userId]
	if slot then
		state.slotOwner[slot] = nil
		state.slotOf[userId] = nil
	end
	return sendBack
end

-- Quyền vào phòng của `owner`. nil: không được vào (chủ phòng không ở căn cứ, hay không phải bạn, không được mời).
function RoomSession.access(state: State, viewer: number, owner: number, isFriend: IsFriend): Access?
	if not RoomSession.online(state, owner) or not RoomSession.online(state, viewer) then
		return nil
	end
	if viewer == owner then
		return "own"
	end
	if isFriend(viewer, owner) then
		return "friend"
	end
	local list = state.invites[owner]
	if list and list[viewer] then
		return "invited"
	end
	return nil
end

-- Danh sách phòng ở thang máy: phòng của mình trước, rồi phòng của bạn, rồi phòng được mời; cùng loại thì theo userId.
function RoomSession.list(state: State, viewer: number, isFriend: IsFriend): { Entry }
	local result: { Entry } = {}
	for owner in state.slotOf do
		local access: Access? = RoomSession.access(state, viewer, owner, isFriend)
		if access then
			table.insert(result, { owner = owner, access = access :: Access })
		end
	end
	table.sort(result, function(a: Entry, b: Entry): boolean
		if a.access ~= b.access then
			return ACCESS_ORDER[a.access] < ACCESS_ORDER[b.access]
		end
		return a.owner < b.owner
	end)
	return result
end

export type Person = { userId: number, status: "friend" | "invited" | "none" }

-- Phần "Người trong căn cứ, mời vào phòng của tôi" của bảng thang máy (bản vẽ GĐ2.6 bản 3b): mọi người khác đang ở
-- căn cứ. "friend": bạn bè, tự thấy phòng, không cần mời; "invited": đã mời (nút Thôi mời); "none": nút Mời.
-- Bạn bè trước, rồi người đã mời, rồi người khác; cùng loại thì theo userId.
function RoomSession.people(state: State, viewer: number, isFriend: IsFriend): { Person }
	local order = { friend = 1, invited = 2, none = 3 }
	local invited = state.invites[viewer] or {}
	local result: { Person } = {}
	for userId in state.slotOf do
		if userId ~= viewer then
			local status: "friend" | "invited" | "none" = if isFriend(viewer, userId)
				then "friend"
				elseif invited[userId] then "invited"
				else "none"
			table.insert(result, { userId = userId, status = status })
		end
	end
	table.sort(result, function(a: Person, b: Person): boolean
		if a.status ~= b.status then
			return order[a.status] < order[b.status]
		end
		return a.userId < b.userId
	end)
	return result
end

-- Chủ phòng mời một người đang ở cùng căn cứ. Không mời chính mình. Trả về true nếu có mời mới.
function RoomSession.invite(state: State, owner: number, guest: number): boolean
	if owner == guest or not RoomSession.online(state, owner) or not RoomSession.online(state, guest) then
		return false
	end
	local list = state.invites[owner]
	if list == nil then
		list = {}
		state.invites[owner] = list
	end
	if list[guest] then
		return false
	end
	list[guest] = true
	return true
end

-- Chủ phòng thu lời mời. Trả về (có thu không, người đó có phải về sảnh không). Bạn bè vào được nhờ là bạn bè,
-- không nhờ lời mời, nên thu lời mời không đẩy bạn bè ra.
function RoomSession.uninvite(state: State, owner: number, guest: number, isFriend: IsFriend): (boolean, boolean)
	local list = state.invites[owner]
	if list == nil or not list[guest] then
		return false, false
	end
	list[guest] = nil
	if state.inside[guest] == owner and RoomSession.access(state, guest, owner, isFriend) == nil then
		place(state, guest, nil)
		return true, true
	end
	return true, false
end

-- Vào phòng của `owner` qua thang máy. Trả về quyền vào, hoặc nil nếu không được vào (không đổi gì).
function RoomSession.enter(state: State, viewer: number, owner: number, isFriend: IsFriend): Access?
	local access: Access? = RoomSession.access(state, viewer, owner, isFriend)
	if access then
		place(state, viewer, owner)
	end
	return access
end

-- Ra sảnh thang máy (hay đi khỏi phòng bằng cách khác).
function RoomSession.exit(state: State, viewer: number)
	place(state, viewer, nil)
end

-- Chủ của phòng người này đang đứng; nil: không ở trong phòng nào.
function RoomSession.roomOf(state: State, viewer: number): number?
	return state.inside[viewer]
end

-- Được dùng đồ trong phòng (mở rương, nằm giường, mặc bộ trên giá, sắp xếp lưới) khi và chỉ khi đang đứng
-- trong phòng của chính mình. Khách chỉ nhìn.
function RoomSession.canUse(state: State, viewer: number): boolean
	return state.inside[viewer] == viewer and RoomSession.online(state, viewer)
end

return RoomSession
