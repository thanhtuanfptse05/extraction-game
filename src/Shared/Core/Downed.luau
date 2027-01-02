--!strict
-- Logic thuần của gục và cứu trong một tổ đội (phiếu GĐ3.5; luật Tuán chốt 23/12: D-101, D-102). Test bằng Lune.
--   * Hết máu khi còn ít nhất một đồng đội đang đứng và chưa gục quá `maxDowns` lần: gục. Ngược lại chết ngay
--     (đi một mình, đồng đội đã gục, chết hay rút, hoặc lần hết máu thứ ba).
--   * Người gục nằm yên, không bắn, không dùng đồ, địch bỏ qua, không mất máu thêm.
--   * Còn cứu được trong `bleedOut` giây; đồng hồ dừng khi đang được cứu, dừng cứu thì chạy tiếp từ chỗ đó.
--   * Người gục chết khi: hết giờ; không còn đồng đội nào đứng (gục, chết, rút); thoát game; tự giữ phím bỏ cuộc.
--   * Cứu mất `reviveTime` giây, người cứu đứng yên; thả ra hoặc nhích đi thì lần sau cứu lại từ đầu. Bị bắn vẫn cứu.
-- Tổ đội GĐ3 có 2 người; "không còn ai đứng" là cách viết chung để tổ đội 3 người sau này dùng lại.
-- Module này chỉ giữ trạng thái và trả về sự kiện; server (RaidService) áp sự kiện lên nhân vật, túi đồ, màn hình.

local Fsm = require("./Fsm")
local States = require("./States")

export type State = "up" | "down" | "dead" | "out" -- đứng, gục, chết, đã rút
export type DeathReason =
	"alone" -- hết máu khi không còn đồng đội nào đứng (gồm đi một mình)
	| "max_downs" -- hết máu lần thứ maxDowns + 1
	| "bleed_out" -- hết thời gian còn cứu được
	| "mates_gone" -- đang gục thì đồng đội cuối cùng gục, chết hoặc rút
	| "give_up" -- người gục tự bỏ cuộc
	| "left" -- thoát game giữa trận
	| "killed" -- server báo chết theo đường khác (không qua hết máu của module này)

export type Rules = {
	bleedOut: number,
	reviveTime: number,
	reviveHealth: number,
	maxDowns: number,
	giveUpHold: number,
	reviveRange: number,
	reviveMove: number,
}

export type Member = {
	state: State,
	downs: number, -- số lần đã gục trong trận
	bleed: number, -- giây còn cứu được (chỉ có nghĩa khi gục)
	reviver: string?, -- ai đang cứu người này
	revive: number, -- giây đã cứu liên tục
	giveUp: number, -- giây đã giữ phím bỏ cuộc liên tục
}

export type Squad = { order: { string }, members: { [string]: Member } }

export type Event = {
	kind: "down" | "dead" | "revived" | "revive_stopped",
	id: string, -- người bị ảnh hưởng
	reason: DeathReason?, -- khi kind = "dead"
	by: string?, -- người cứu, khi kind = "revived" hoặc "revive_stopped"
}

export type Point = { x: number, y: number, z: number }

local Downed = {}

-- Mọi lần đổi trạng thái của một người đi qua đây: chỉ theo mũi tên của `States.life`. Trả về false khi không có
-- mũi tên (ví dụ người đã chết), trạng thái giữ nguyên.
local function move(member: Member, to: State): boolean
	if Fsm.change(States.life, member.state, to) == nil then
		return false
	end
	member.state = to
	return true
end

-- Tổ đội mới lúc vào trận: mọi người đứng, chưa gục lần nào. Một người là đi một mình.
function Downed.new(ids: { string }): Squad
	local squad: Squad = { order = table.clone(ids), members = {} }
	for _, id in ids do
		squad.members[id] = { state = "up", downs = 0, bleed = 0, reviver = nil, revive = 0, giveUp = 0 }
	end
	return squad
end

-- Thêm người vào tổ đội (vào trận muộn, hay chuyển từ tổ đội khác). Có sẵn `member` thì giữ nguyên trạng thái đó
-- (chuyển tổ đội), không thì đứng, chưa gục lần nào (vào trận mới).
function Downed.add(squad: Squad, id: string, member: Member?)
	if squad.members[id] == nil then
		table.insert(squad.order, id)
	end
	squad.members[id] = member or { state = "up", downs = 0, bleed = 0, reviver = nil, revive = 0, giveUp = 0 }
end

-- Bỏ người khỏi tổ đội, không kéo theo ai (dùng khi chuyển tổ đội). Trả về bản ghi để đưa sang tổ đội mới.
function Downed.remove(squad: Squad, id: string): Member?
	local member = squad.members[id]
	if member == nil then
		return nil
	end
	squad.members[id] = nil
	local index = table.find(squad.order, id)
	if index then
		table.remove(squad.order, index)
	end
	for _, other in squad.members do
		if other.reviver == id then
			other.reviver = nil
			other.revive = 0
		end
	end
	return member
end

-- Trạng thái như đồng đội thấy (hợp đồng GĐ3.0, Types.MateState).
function Downed.mateState(state: State): "alive" | "down" | "dead" | "out"
	return if state == "up" then "alive" else state
end

function Downed.state(squad: Squad, id: string): State?
	local member = squad.members[id]
	return if member then member.state else nil
end

-- Số đồng đội (trừ `id`) đang đứng.
function Downed.standing(squad: Squad, id: string): number
	local count = 0
	for other, member in squad.members do
		if other ~= id and member.state == "up" then
			count += 1
		end
	end
	return count
end

-- Đang đứng thì bắn, dùng đồ, rút được, và là mục tiêu của địch. Người gục, chết, đã rút thì không.
function Downed.canAct(squad: Squad, id: string): boolean
	return Downed.state(squad, id) == "up"
end

-- Máu người được cứu dậy: phần `reviveHealth` của máu tối đa, ít nhất 1.
function Downed.reviveHealth(maxHealth: number, rules: Rules): number
	return math.max(1, maxHealth * rules.reviveHealth)
end

-- Giây còn cứu được, làm tròn lên để hiện "42 s".
function Downed.secondsLeft(squad: Squad, id: string): number
	local member = squad.members[id]
	if member == nil or member.state ~= "down" then
		return 0
	end
	return math.max(0, math.ceil(member.bleed - 1e-6))
end

-- Phần đã cứu, 0..1, cho thanh tiến độ.
function Downed.reviveProgress(squad: Squad, id: string, rules: Rules): number
	local member = squad.members[id]
	if member == nil or member.state ~= "down" or member.reviver == nil then
		return 0
	end
	return math.clamp(member.revive / rules.reviveTime, 0, 1)
end

local function stopRevive(member: Member, id: string, events: { Event })
	if member.reviver ~= nil then
		table.insert(events, { kind = "revive_stopped", id = id, by = member.reviver })
	end
	member.reviver = nil
	member.revive = 0
end

local function kill(squad: Squad, id: string, reason: DeathReason, events: { Event })
	local member = squad.members[id]
	if member == nil or member.state == "dead" or member.state == "out" then
		return
	end
	stopRevive(member, id, events)
	if not move(member, "dead") then
		return
	end
	member.giveUp = 0
	table.insert(events, { kind = "dead", id = id, reason = reason })
end

-- Sau khi một người thôi đứng (gục, chết, rút): dừng mọi lần cứu do người không còn đứng làm, và người gục nào
-- không còn đồng đội đứng thì chết. Chạy theo `order` để thứ tự sự kiện cố định.
local function settle(squad: Squad, events: { Event })
	for _, id in squad.order do
		local member = squad.members[id]
		if member.state == "down" and member.reviver ~= nil and Downed.state(squad, member.reviver) ~= "up" then
			stopRevive(member, id, events)
		end
	end
	for _, id in squad.order do
		local member = squad.members[id]
		if member.state == "down" and Downed.standing(squad, id) == 0 then
			kill(squad, id, "mates_gone", events)
		end
	end
end

-- Người đang đứng hết máu. Trả về "down" hoặc "dead" kèm các sự kiện (có thể kéo theo đồng đội đang gục chết).
-- Người không đứng (đã gục, chết, rút) thì không có gì xảy ra: người gục không mất máu thêm.
function Downed.zeroHealth(squad: Squad, id: string, rules: Rules): { Event }
	local events: { Event } = {}
	local member = squad.members[id]
	if member == nil or member.state ~= "up" then
		return events
	end
	if Downed.standing(squad, id) == 0 then
		kill(squad, id, "alone", events)
	elseif member.downs >= rules.maxDowns then
		kill(squad, id, "max_downs", events)
	elseif move(member, "down") then
		member.downs += 1
		member.bleed = rules.bleedOut
		member.reviver = nil
		member.revive = 0
		member.giveUp = 0
		table.insert(events, { kind = "down", id = id })
	end
	-- Người cứu vừa thôi đứng thì lần cứu của họ dừng; người gục còn lại chết nếu không còn ai đứng.
	settle(squad, events)
	return events
end

-- Rút thành công. Người gục không rút được (server kiểm `canAct` trước khi tính vòng rút).
function Downed.extracted(squad: Squad, id: string): { Event }
	local events: { Event } = {}
	local member = squad.members[id]
	if member == nil or member.state ~= "up" then
		return events
	end
	if move(member, "out") then
		settle(squad, events)
	end
	return events
end

-- Chết vì lý do ngoài hết máu: thoát game ("left"), hay server buộc chết. Người gục thoát game cũng chết.
function Downed.die(squad: Squad, id: string, reason: DeathReason): { Event }
	local events: { Event } = {}
	kill(squad, id, reason, events)
	settle(squad, events)
	return events
end

-- Bắt đầu cứu: người cứu đang đứng, người kia đang gục, chưa có ai khác cứu, người cứu không đang cứu người khác.
-- Khoảng cách và đứng yên do server kiểm bằng `Downed.reviveHolds`.
function Downed.startRevive(squad: Squad, reviver: string, target: string): boolean
	if reviver == target then
		return false
	end
	local helper = squad.members[reviver]
	local member = squad.members[target]
	if helper == nil or member == nil or helper.state ~= "up" or member.state ~= "down" then
		return false
	end
	if member.reviver ~= nil then
		return member.reviver == reviver
	end
	for _, other in squad.members do
		if other.reviver == reviver then
			return false
		end
	end
	member.reviver = reviver
	member.revive = 0
	return true
end

-- Thả phím, nhích đi, hay ra xa: dừng cứu, lần sau tính lại từ đầu. Đồng hồ còn cứu được chạy tiếp từ chỗ đó.
function Downed.stopRevive(squad: Squad, target: string): { Event }
	local events: { Event } = {}
	local member = squad.members[target]
	if member and member.state == "down" then
		stopRevive(member, target, events)
	end
	return events
end

-- Người cứu có đủ gần để bắt đầu cứu không: cách người gục không quá `range` stud đo theo mặt đất và không lệch
-- cao quá `height` stud (không cứu xuyên sàn). Server dùng để nhận lệnh cứu, client dùng để hiện nút cứu.
function Downed.reviveReach(from: Point, target: Point, range: number, height: number): boolean
	local dx, dz = target.x - from.x, target.z - from.z
	return dx * dx + dz * dz <= range * range and math.abs(target.y - from.y) <= height
end

-- Việc cứu còn giữ được không: người cứu lệch khỏi chỗ đứng lúc bắt đầu không quá `reviveMove` stud và cách
-- người gục không quá `reviveRange` stud. Đo theo mặt đất (x, z).
function Downed.reviveHolds(start: Point, now: Point, target: Point, rules: Rules): boolean
	local mx, mz = now.x - start.x, now.z - start.z
	local tx, tz = target.x - now.x, target.z - now.z
	return mx * mx + mz * mz <= rules.reviveMove * rules.reviveMove
		and tx * tx + tz * tz <= rules.reviveRange * rules.reviveRange
end

-- Người gục giữ (hay thả) phím bỏ cuộc trong `dt` giây. Giữ đủ `giveUpHold` giây liên tục thì chết.
function Downed.holdGiveUp(squad: Squad, id: string, holding: boolean, dt: number, rules: Rules): { Event }
	local events: { Event } = {}
	local member = squad.members[id]
	if member == nil or member.state ~= "down" then
		return events
	end
	if not holding then
		member.giveUp = 0
		return events
	end
	member.giveUp += dt
	if member.giveUp >= rules.giveUpHold - 1e-6 then
		kill(squad, id, "give_up", events)
		settle(squad, events)
	end
	return events
end

-- Một nhịp thời gian: người đang được cứu thì cộng tiến độ (đủ thì đứng dậy), người không được cứu thì đếm lùi
-- thời gian còn cứu được (hết thì chết).
function Downed.step(squad: Squad, dt: number, rules: Rules): { Event }
	local events: { Event } = {}
	for _, id in squad.order do
		local member = squad.members[id]
		if member.state ~= "down" then
			continue
		end
		if member.reviver ~= nil then
			member.revive += dt
			if member.revive >= rules.reviveTime - 1e-6 and move(member, "up") then
				local by = member.reviver
				member.reviver = nil
				member.revive = 0
				member.bleed = 0
				member.giveUp = 0
				table.insert(events, { kind = "revived", id = id, by = by })
			end
		else
			member.bleed -= dt
			if member.bleed <= 1e-6 then
				member.bleed = 0
				kill(squad, id, "bleed_out", events)
			end
		end
	end
	settle(squad, events)
	return events
end

return Downed
