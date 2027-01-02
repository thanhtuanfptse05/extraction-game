--!strict
-- Cửa duy nhất ghi trạng thái xấu, thuốc tăng lực và hồi máu dần của mọi nhân vật, ở cả hai place
-- (docs/kien-truc.md mục 3.3, phiếu GĐ0.8 phần A). Luật và nơi giữ trạng thái: Shared/Core/Effects.
--
--   EffectService.inflict(model, { "bleeding" })          đòn trúng, lựu đạn choáng
--   EffectService.run({ kind = "cure", subject = player, ids = { "pain" } })
--
-- Khóa của một nhân vật: Player với người chơi (trạng thái đi theo người, không theo từng lần xuất hiện), Model với
-- địch. Service nào cần thêm điều kiện thì thêm bước kiểm vào `EffectService.pipeline` (ví dụ StatusService của place
-- trận: chỉ nhân vật còn sống và đang trong trận mới dính trạng thái mới). Hậu quả lên nhân vật (thuộc tính, máu tối
-- đa, gói gửi cho máy người chơi, ghi về hồ sơ) do StatusService, StatusBaseService, ConsumableBuffService tự làm khi
-- nghe bản tin `EffectChanged`.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConsumableBuffs = require(ReplicatedStorage.Shared.Core.ConsumableBuffs)
local Effects = require(ReplicatedStorage.Shared.Core.Effects)
local Status = require(ReplicatedStorage.Shared.Core.Status)
local StatusConfig = require(ReplicatedStorage.Shared.Config.Status)

local Events = require(script.Parent.Events)

export type Command = Effects.Command
export type Result = Effects.Result

local EffectService = { Places = { "base", "raid" } }

local gate = Effects.newGate(Events.bus, StatusConfig)

EffectService.pipeline = gate.pipeline

-- Khóa của nhân vật này trong cửa.
function EffectService.subjectOf(model: Model): Player | Model
	return Players:GetPlayerFromCharacter(model) or model
end

function EffectService.run(command: Command): (boolean, any)
	return Effects.run(gate, command)
end

-- Gây trạng thái xấu lên một nhân vật. Trả về các trạng thái vừa thêm.
function EffectService.inflict(model: Model, ids: { string }, stunSeconds: number?): { string }
	local ok, result = Effects.run(gate, {
		kind = "inflict",
		subject = EffectService.subjectOf(model),
		model = model,
		ids = table.clone(ids),
		stunSeconds = stunSeconds,
		now = os.clock(),
	})
	return if ok then (result :: Result).ids else {}
end

-- Chữa trên người chơi. `ids` nil là chữa hết. Trả về các trạng thái đã chữa.
function EffectService.cure(player: Player, ids: { string }?): { string }
	local ok, result = Effects.run(gate, { kind = "cure", subject = player, model = player.Character, ids = ids })
	return if ok then (result :: Result).ids else {}
end

-- Trạng thái xấu của một nhân vật, chỉ để đọc. nil là cửa chưa có gì về nhân vật này.
function EffectService.status(subject: Player | Model): Status.State?
	return Effects.status(gate, subject)
end

function EffectService.tickStatus(subject: Player | Model, dt: number, active: boolean): number
	return Effects.tickStatus(gate, subject, dt, active)
end

function EffectService.buffs(player: Player): ConsumableBuffs.Effects
	return Effects.buffs(gate, player, os.clock())
end

function EffectService.pendingHeal(player: Player): number
	return Effects.pendingHeal(gate, player)
end

function EffectService.tickHeal(
	player: Player,
	dt: number,
	health: number,
	maxHealth: number,
	regenPerSec: number?
): number
	return Effects.tickHeal(gate, player, dt, health, maxHealth, regenPerSec)
end

function EffectService.drop(subject: Player | Model)
	Effects.drop(gate, subject)
end

function EffectService:Start()
	Players.PlayerRemoving:Connect(function(player: Player)
		-- Chờ các service khác xử lý xong việc người chơi rời (thoát giữa trận là chết) rồi mới bỏ.
		task.defer(EffectService.drop, player)
	end)
end

return EffectService
