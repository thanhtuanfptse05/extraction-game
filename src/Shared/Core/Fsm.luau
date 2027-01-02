--!strict
-- Máy trạng thái loại trừ (docs/kien-truc.md nguyên lý 4, phiếu GĐ0.7 đợt 1). Logic thuần, test bằng Lune.
-- Mỗi lúc một máy ở đúng một trạng thái và chỉ đổi theo mũi tên đã khai báo. Đổi sai là bị từ chối kèm lý do,
-- không âm thầm ghi đè.
--   local Life = Fsm.define({
--       name = "Life",
--       initial = "up",
--       transitions = { up = { "down", "dead", "out" }, down = { "up", "dead" }, dead = {}, out = {} },
--   })
--   local machine = Fsm.new(Life, now)
--   local change = Fsm.go(machine, "down", now) -- { machine = "Life", from = "up", to = "down", at = now } hoặc nil
-- Module này không phát sự kiện: nơi gọi nhận `change` rồi tự phát `StateChanged` lên bus.

export type Def = {
	name: string,
	initial: string,
	transitions: { [string]: { string } }, -- trạng thái -> các trạng thái được chuyển tới
}

export type Machine = {
	def: Def,
	state: string,
	since: number, -- thời điểm vào trạng thái hiện tại
}

export type Change = { machine: string, from: string, to: string, at: number }

local Fsm = {}

-- Kiểm định nghĩa lúc nạp: trạng thái đầu và mọi đích phải được khai báo. Sai là lỗi ngay.
function Fsm.define(def: Def): Def
	if def.transitions[def.initial] == nil then
		error(`Fsm {def.name}: trạng thái đầu "{def.initial}" chưa khai báo`, 2)
	end
	for from, targets in def.transitions do
		for _, to in targets do
			if def.transitions[to] == nil then
				error(`Fsm {def.name}: "{from}" trỏ tới trạng thái chưa khai báo "{to}"`, 2)
			end
		end
	end
	return def
end

function Fsm.new(def: Def, now: number?): Machine
	return { def = def, state = def.initial, since = now or 0 }
end

function Fsm.is(machine: Machine, state: string): boolean
	return machine.state == state
end

-- Có mũi tên từ trạng thái hiện tại tới `to` không.
function Fsm.can(machine: Machine, to: string): boolean
	local targets = machine.def.transitions[machine.state]
	return targets ~= nil and table.find(targets, to) ~= nil
end

-- Các trạng thái đi tới được từ trạng thái hiện tại.
function Fsm.targets(machine: Machine): { string }
	return table.clone(machine.def.transitions[machine.state] or {})
end

-- Có mũi tên từ `from` tới `to` trong định nghĩa không. Dùng cho nơi giữ trạng thái trong trường riêng của mình.
function Fsm.allows(def: Def, from: string, to: string): boolean
	local targets = def.transitions[from]
	return targets ~= nil and def.transitions[to] ~= nil and table.find(targets, to) ~= nil
end

-- Xét một lần chuyển mà không cần máy: được thì trả về bản ghi thay đổi, không thì nil và lý do. Nơi gọi tự ghi
-- trạng thái mới vào chỗ nó đang giữ (ví dụ `member.state`) sau khi nhận được bản ghi.
function Fsm.change(def: Def, from: string, to: string, now: number?): (Change?, string?)
	if def.transitions[to] == nil then
		return nil, `{def.name}: không có trạng thái "{to}"`
	end
	if not Fsm.allows(def, from, to) then
		return nil, `{def.name}: không được chuyển từ "{from}" sang "{to}"`
	end
	return { machine = def.name, from = from, to = to, at = now or 0 }, nil
end

-- Chuyển trạng thái. Được thì trả về bản ghi thay đổi; không có mũi tên thì trả về nil và lý do, máy giữ nguyên.
function Fsm.go(machine: Machine, to: string, now: number?): (Change?, string?)
	local change, reason = Fsm.change(machine.def, machine.state, to, now or machine.since)
	if change == nil then
		return nil, reason
	end
	machine.state = to
	machine.since = change.at
	return change, nil
end

-- Đã ở trạng thái hiện tại bao lâu.
function Fsm.elapsed(machine: Machine, now: number): number
	return now - machine.since
end

return Fsm
