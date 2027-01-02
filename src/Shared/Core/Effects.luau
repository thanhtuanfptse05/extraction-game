--!strict
-- Cửa duy nhất ghi trạng thái xấu, thuốc tăng lực và hồi máu dần (docs/kien-truc.md mục 3.3, phiếu GĐ0.8 phần A).
-- Logic thuần, test bằng Lune (tests/Effects.spec.luau). Server bọc lại ở Server/Core/EffectService.
--
-- Luật của từng thứ vẫn nằm nguyên ở Status (leo mức, thời hạn, căn cứ tạm dừng), ConsumableBuffs (chồng theo nhóm,
-- mệt sau khi hết ống) và HealOverTime (các bể hồi máu). Tệp này là nơi DUY NHẤT gọi các hàm ghi của ba module đó:
-- máy kiểm (tools/kien-truc) chặn mọi tệp khác.
--
-- Mỗi thay đổi là một lệnh đi qua đường ống (Pipeline): kiểm, điều chỉnh, ghi, phát tin.
--   Effects.run(gate, { kind = "inflict", subject = player, ids = { "bleeding" }, now = os.clock() })
-- Hệ thống khác thêm bước kiểm và bước điều chỉnh vào `gate.pipeline` (Pipeline.addValidator, addModifier),
-- không ghi thẳng. Thời gian trôi (chảy máu, choáng đếm lùi, bể hồi máu, ống hết giờ) không phải lệnh của ai:
-- cửa tự chạy bằng các hàm `tick...` bên dưới.
--
-- `subject` là khóa của một nhân vật, cửa không cần biết nó là gì: server dùng Player cho người chơi và Model cho địch.

local ConsumableBuffs = require("./ConsumableBuffs")
local Consumables = require("../Config/Consumables")
local EventBus = require("./EventBus")
local HealOverTime = require("./HealOverTime")
local Pipeline = require("./Pipeline")
local Status = require("./Status")

export type State = {
	status: Status.State,
	buffs: ConsumableBuffs.State,
	hot: HealOverTime.State,
}

export type Kind =
	"inflict" -- gây trạng thái xấu: ids, stunSeconds?, now
	| "cure" -- chữa: ids (nil là chữa hết)
	| "clear_status" -- chết: xóa mọi trạng thái xấu
	| "load_status" -- đọc từ hồ sơ: list
	| "stim" -- ống tăng sức: spec, now
	| "tonic" -- buff tăng lực: now
	| "clear_buffs" -- chết hoặc rời trận: xóa thuốc và bể hồi máu
	| "heal_add" -- thêm bể hồi máu dần: amount, rate
	| "heal_clear" -- hủy phần hồi máu chưa kịp hồi

export type Command = {
	kind: Kind,
	subject: any,
	model: any?, -- nhân vật của subject lúc ra lệnh, cho bước kiểm của server
	ids: { string }?,
	stunSeconds: number?,
	list: any?,
	spec: Consumables.StimSpec?,
	amount: number?,
	rate: number?,
	now: number?,
}

-- Bản ghi kết quả, cũng là dữ liệu của bản tin `EffectChanged`.
export type Result = {
	kind: Kind,
	subject: any,
	model: any?,
	ids: { string }, -- trạng thái vừa thêm (inflict) hoặc vừa chữa (cure)
	stunned: boolean, -- lệnh inflict có choáng
}

export type Gate = {
	pipeline: Pipeline.Pipeline,
	states: { [any]: State },
	statusKeys: { [any]: string }, -- danh sách trạng thái lần phát tin gần nhất, để chỉ phát khi đổi
	bus: EventBus.Bus?,
	statusConfig: Status.Config,
}

local Effects = {}

local STATUS_KINDS: { [string]: boolean } = { inflict = true, cure = true, clear_status = true, load_status = true }
local BUFF_REASONS: { [string]: string } = { stim = "stim", tonic = "tonic", clear_buffs = "clear" }

local function newState(): State
	return { status = Status.new(), buffs = ConsumableBuffs.new(), hot = HealOverTime.new() }
end

local function stateOf(gate: Gate, subject: any): State
	local state = gate.states[subject]
	if state == nil then
		state = newState()
		gate.states[subject] = state
	end
	return state
end

local function statusKey(state: State): string
	return table.concat(Status.list(state.status), ",")
end

-- Phát `StatusChanged` khi danh sách trạng thái xấu của một nhân vật đổi, hoặc khi `force` (vừa dính lại choáng).
local function announceStatus(gate: Gate, subject: any, force: boolean)
	local state = gate.states[subject]
	local key = if state then statusKey(state) else ""
	if not force and key == (gate.statusKeys[subject] or "") then
		return
	end
	gate.statusKeys[subject] = key
	if gate.bus then
		local stunLeft = if state and state.status.stunLeft > 0 then state.status.stunLeft else nil
		EventBus.emit(gate.bus, "StatusChanged", {
			subject = subject,
			player = subject, -- tên cũ của trường này; với địch là Model
			ids = if state then Status.list(state.status) else {},
			stunLeft = stunLeft,
		})
	end
end

local function validate(gate: Gate, command: Command): string?
	local kind = command.kind
	if command.subject == nil then
		return "no_subject"
	end
	if kind == "inflict" then
		if command.ids == nil or #command.ids == 0 then
			return "empty"
		end
		if command.now == nil then
			return "no_time"
		end
	elseif kind == "cure" or kind == "clear_status" or kind == "clear_buffs" then
		if gate.states[command.subject] == nil then
			return "nothing"
		end
	elseif kind == "load_status" then
		return nil
	elseif kind == "stim" then
		if command.spec == nil or command.now == nil then
			return "no_spec"
		end
	elseif kind == "tonic" then
		if command.now == nil then
			return "no_time"
		end
	elseif kind == "heal_add" then
		if (command.amount or 0) <= 0 or (command.rate or 0) <= 0 then
			return "no_heal"
		end
	elseif kind == "heal_clear" then
		local state = gate.states[command.subject]
		if state == nil or HealOverTime.pending(state.hot) <= 0 then
			return "nothing"
		end
	else
		return "unknown_kind"
	end
	return nil
end

-- Miễn nhiễm (D-112, CX-027): ống giảm đau chặn "đau", ống cầm máu chặn "chảy máu". Bước điều chỉnh có sẵn của cửa.
local function immunity(gate: Gate, command: Command)
	if command.kind ~= "inflict" or command.ids == nil then
		return
	end
	local state = gate.states[command.subject]
	if state == nil then
		return
	end
	local buffs = ConsumableBuffs.compute(state.buffs, command.now :: number)
	if not buffs.painGuard and not buffs.clotting then
		return
	end
	local kept: { string } = {}
	for _, id in command.ids do
		if not ((id == "pain" and buffs.painGuard) or (id == "bleeding" and buffs.clotting)) then
			table.insert(kept, id)
		end
	end
	command.ids = kept
end

local function commit(gate: Gate, command: Command): Result
	local kind: Kind = command.kind
	local state = stateOf(gate, command.subject)
	local result: Result = { kind = kind, subject = command.subject, model = command.model, ids = {}, stunned = false }
	if kind == "inflict" then
		for _, id in command.ids :: { string } do
			local previous = state.status.stunLeft
			if Status.apply(state.status, id, gate.statusConfig) then
				table.insert(result.ids, id)
			end
			if id == "stun" then
				result.stunned = true
				if command.stunSeconds then
					state.status.stunLeft = math.max(previous, command.stunSeconds)
				end
			end
		end
	elseif kind == "cure" then
		result.ids = if command.ids then Status.cure(state.status, command.ids) else Status.cureAll(state.status)
	elseif kind == "clear_status" then
		Status.clear(state.status)
	elseif kind == "load_status" then
		state.status = Status.unpack(command.list)
	elseif kind == "stim" then
		ConsumableBuffs.applyStim(state.buffs, command.spec :: Consumables.StimSpec, command.now :: number)
	elseif kind == "tonic" then
		ConsumableBuffs.applyEnergyTonic(state.buffs, command.now :: number)
	elseif kind == "clear_buffs" then
		HealOverTime.clear(state.hot)
		ConsumableBuffs.clearAll(state.buffs)
	elseif kind == "heal_add" then
		HealOverTime.add(state.hot, command.amount :: number, command.rate :: number)
	elseif kind == "heal_clear" then
		HealOverTime.clear(state.hot)
	end
	return result
end

-- `bus`: nơi phát `EffectChanged` (mỗi lệnh ghi xong), `StatusChanged`, `BuffChanged`. nil là không phát.
function Effects.newGate(bus: EventBus.Bus?, statusConfig: Status.Config): Gate
	local gate: Gate
	gate = {
		pipeline = Pipeline.new({
			name = "Effect",
			event = "EffectChanged",
			bus = bus,
			validate = function(command: Command): string?
				return validate(gate, command)
			end,
			commit = function(command: Command): Result
				return commit(gate, command)
			end,
		}),
		states = {},
		statusKeys = {},
		bus = bus,
		statusConfig = statusConfig,
	}
	Pipeline.addModifier(gate.pipeline, "immunity", 100, function(command: Command)
		immunity(gate, command)
	end)
	return gate
end

-- Chạy một lệnh. Được: true và bản ghi kết quả. Bị từ chối: false và lý do.
function Effects.run(gate: Gate, command: Command): (boolean, any)
	local ok, result = Pipeline.run(gate.pipeline, command)
	if not ok then
		return false, result
	end
	local done = result :: Result
	if STATUS_KINDS[done.kind] then
		announceStatus(gate, done.subject, done.stunned)
	end
	local reason = BUFF_REASONS[done.kind]
	if reason and gate.bus then
		EventBus.emit(gate.bus, "BuffChanged", { subject = done.subject, player = done.subject, reason = reason })
	end
	return true, done
end

-- Trạng thái xấu của một nhân vật, chỉ để đọc (Status.effects, Status.pack, Status.medUseful...). nil là chưa có gì.
function Effects.status(gate: Gate, subject: any): Status.State?
	local state = gate.states[subject]
	return if state then state.status else nil
end

-- Một nhịp của trạng thái xấu. Trả về số máu mất vì chảy máu. `active` = false ở căn cứ và ngoài trận.
function Effects.tickStatus(gate: Gate, subject: any, dt: number, active: boolean): number
	local state = gate.states[subject]
	if state == nil then
		return 0
	end
	local bleed = Status.step(state.status, dt, active, gate.statusConfig)
	announceStatus(gate, subject, false)
	return bleed
end

-- Hệ số của thuốc đang có hiệu lực. Gọi hàm này cũng là cho ống hết giờ rơi ra và bật "mệt" (ConsumableBuffs.step).
function Effects.buffs(gate: Gate, subject: any, now: number): ConsumableBuffs.Effects
	return ConsumableBuffs.compute(stateOf(gate, subject).buffs, now)
end

-- Máu còn chờ hồi trong các bể.
function Effects.pendingHeal(gate: Gate, subject: any): number
	local state = gate.states[subject]
	return if state then HealOverTime.pending(state.hot) else 0
end

-- Một nhịp hồi máu dần. Trả về số máu hồi trong nhịp này; nơi gọi đưa số đó vào đường ống máu.
function Effects.tickHeal(
	gate: Gate,
	subject: any,
	dt: number,
	health: number,
	maxHealth: number,
	regenPerSec: number?
): number
	local state = gate.states[subject]
	if state == nil then
		return 0
	end
	return HealOverTime.step(state.hot, dt, health, maxHealth, regenPerSec)
end

-- Bỏ hẳn một nhân vật khỏi cửa (người chơi rời server, địch bị dọn).
function Effects.drop(gate: Gate, subject: any)
	gate.states[subject] = nil
	gate.statusKeys[subject] = nil
end

return Effects
