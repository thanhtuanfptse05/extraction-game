--!strict
-- Lời mời vào tổ đội (phiếu GĐ3.2; D-013, D-101). Logic thuần, test bằng tests/SquadInvites.spec.luau. Mọi người
-- chơi tính theo userId, thời gian là giây (os.time ở server) truyền vào từ ngoài.
--
-- Luật thiết kế:
--   * Mời từ danh sách bạn bè và từ người đang ở cùng căn cứ. Chỉ mời tay, không ghép tự động (D-013).
--   * Lời mời hết hạn sau 30 giây (D-101; Config/Squad.inviteSeconds).
--   * Bạn ở căn cứ khác nhận lời thì được chuyển sang căn cứ của người mời (D-013): lời mời mang theo căn cứ của
--     người mời (`fromBase`), phần chuyển server ở service.
-- Cách làm Claude theo (phiếu GĐ3 mục "Cách làm"; GD3-can-quyet-dinh.md):
--   * Người đang trong trận, không mở game, hoặc đã ở tổ đội có người khác thì không mời được.
--   * Chỉ trưởng mời. Tổ đội đã đủ người theo trận đang chọn thì không mời thêm.
--   * Một người nhận được nhiều lời mời cùng lúc; nhận một lời thì các lời khác bỏ đi.

local Squad = require("./Squad")
local Types = require("../Contracts/Types")

local SquadInvites = {}

-- squad: id tổ đội của người mời; expires: giây (os.time) lúc hết hạn; fromBase: số căn cứ của người mời, khi mời
-- sang căn cứ khác (hợp đồng GĐ3.0).
export type Invite = Types.SquadInvite

-- Người được mời đang ở đâu (server căn cứ tra bằng danh sách người chơi và chỗ ở của bạn bè).
export type Where = Types.SquadWhere

-- Trạng thái của một người trong danh sách mời. "ok" là mời được; còn lại là lý do không mời được, bảng điều khiển
-- đổi thành khóa chuỗi (squad.where_raid, squad.where_off, squad.where_squad...).
export type Status = "ok" | "self" | "not_leader" | "full" | "raid" | "off" | "in_squad" | "invited"

export type State = {
	byTarget: { [number]: { [number]: Invite } }, -- người được mời -> người mời -> lời mời
}

function SquadInvites.new(): State
	return { byTarget = {} }
end

local function live(invite: Invite?, now: number): Invite?
	if invite and now < invite.expires then
		return invite
	end
	return nil
end

-- Lời mời còn hạn từ `from` tới `to`, nếu có.
function SquadInvites.get(state: State, to: number, from: number, now: number): Invite?
	local list = state.byTarget[to]
	return live(list and list[from], now)
end

-- Xét `to` có mời được không. `squad`: tổ đội của người mời; `max`: số người tối đa của trận đang chọn;
-- `targetSquadSize`: số người trong tổ đội hiện tại của người được mời (1 = đang đi một mình).
function SquadInvites.check(
	state: State,
	squad: Squad.Squad,
	from: number,
	to: number,
	max: number,
	where: Where,
	targetSquadSize: number,
	now: number
): Status
	if from == to then
		return "self"
	end
	if not Squad.isLeader(squad, from) then
		return "not_leader"
	end
	if Squad.size(squad) >= max then
		return "full"
	end
	if where == "raid" then
		return "raid"
	end
	if where == "off" then
		return "off"
	end
	if Squad.has(squad, to) or targetSquadSize > 1 then
		return "in_squad"
	end
	if SquadInvites.get(state, to, from, now) then
		return "invited"
	end
	return "ok"
end

-- Ghi lời mời (sau khi `check` trả "ok"). Lời mời cũ cùng người mời và người được mời bị thay.
function SquadInvites.add(
	state: State,
	from: number,
	to: number,
	squadId: string,
	now: number,
	seconds: number,
	fromBase: number?
): Invite
	local invite: Invite = {
		from = from,
		to = to,
		squad = squadId,
		expires = now + seconds,
		fromBase = fromBase,
	}
	local list = state.byTarget[to]
	if list == nil then
		list = {}
		state.byTarget[to] = list
	end
	list[from] = invite
	return invite
end

-- Bỏ một lời mời (từ chối, người mời thu lại). Trả về lời mời đã bỏ, nếu có.
function SquadInvites.remove(state: State, to: number, from: number): Invite?
	local list = state.byTarget[to]
	local invite = list and list[from]
	if list and invite then
		list[from] = nil
		if next(list) == nil then
			state.byTarget[to] = nil
		end
	end
	return invite
end

-- Người được mời nhận lời từ `from`. Trả về lời mời (còn hạn) và bỏ mọi lời mời khác gửi tới người đó; nil khi
-- lời mời không còn (hết hạn, đã bị thu). Thêm người vào tổ đội là việc của người gọi (Squad.add).
function SquadInvites.accept(state: State, to: number, from: number, now: number): Invite?
	local invite = SquadInvites.get(state, to, from, now)
	state.byTarget[to] = nil
	return invite
end

-- Lời mời còn hạn gửi tới `to`, hết hạn sớm nhất trước.
function SquadInvites.forTarget(state: State, to: number, now: number): { Invite }
	local result: { Invite } = {}
	local list = state.byTarget[to]
	if list then
		for _, invite in list do
			if live(invite, now) then
				table.insert(result, invite)
			end
		end
	end
	table.sort(result, function(a: Invite, b: Invite): boolean
		if a.expires ~= b.expires then
			return a.expires < b.expires
		end
		return a.from < b.from
	end)
	return result
end

-- Bỏ mọi lời mời liên quan tới một người (thoát game, vào trận). Trả về các lời mời đã bỏ.
function SquadInvites.dropUser(state: State, userId: number): { Invite }
	local dropped: { Invite } = {}
	local received = state.byTarget[userId]
	if received then
		for _, invite in received do
			table.insert(dropped, invite)
		end
	end
	state.byTarget[userId] = nil
	for to, list in state.byTarget do
		local invite = list[userId]
		if invite then
			table.insert(dropped, invite)
			list[userId] = nil
			if next(list) == nil then
				state.byTarget[to] = nil
			end
		end
	end
	return dropped
end

-- Bỏ các lời mời đã hết hạn lúc `now`. Trả về các lời mời đã bỏ (để báo người mời).
function SquadInvites.expire(state: State, now: number): { Invite }
	local dropped: { Invite } = {}
	for to, list in state.byTarget do
		for from, invite in list do
			if now >= invite.expires then
				table.insert(dropped, invite)
				list[from] = nil
			end
		end
		if next(list) == nil then
			state.byTarget[to] = nil
		end
	end
	return dropped
end

return SquadInvites
