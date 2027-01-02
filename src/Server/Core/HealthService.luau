--!strict
-- Đường ống máu (docs/kien-truc.md mục 3.3, phiếu GĐ0.7 đợt 3): nơi DUY NHẤT ghi `Humanoid.Health` và
-- `Humanoid.MaxHealth`. Service khác gửi lệnh vào đây, không tự ghi (test tests/Layers.spec.luau chặn).
--   Kiểm      Shared/Core/Health.check (số hợp lệ, không hồi máu cho nhân vật đã hết máu)
--   Điều chỉnh chưa có luật nào; hệ thống vệ tinh thêm được bằng Pipeline.addModifier(HealthService.pipeline, ...)
--   Ghi       Humanoid.MaxHealth, Humanoid.Health
--   Phát tin  "HealthChanged" trên Events: { humanoid, model, kind, reason, before, after, max }
-- Luật ai được đánh ai, giáp, gục thay vì chết nằm ở CombatService; tệp này chỉ lo việc ghi số.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Health = require(ReplicatedStorage.Shared.Core.Health)
local Pipeline = require(ReplicatedStorage.Shared.Core.Pipeline)
local Events = require(script.Parent.Events)

type Command = Health.Command & { humanoid: Humanoid }

export type Change = {
	humanoid: Humanoid,
	model: Instance?,
	kind: Health.Kind,
	reason: string,
	before: number,
	after: number,
	max: number,
}

local HealthService = {}

local function stateOf(humanoid: Humanoid): Health.State
	return { health = humanoid.Health, max = humanoid.MaxHealth }
end

local pipeline = Pipeline.new({
	name = "Health",
	event = "HealthChanged",
	bus = Events.bus,
	validate = function(command: Command): string?
		return Health.check(stateOf(command.humanoid), command)
	end,
	commit = function(command: Command): Change
		local humanoid = command.humanoid
		local before = humanoid.Health
		local write = Health.resolve(stateOf(humanoid), command)
		if write.max ~= nil then
			humanoid.MaxHealth = write.max
		end
		if write.health ~= nil then
			humanoid.Health = write.health
		end
		return {
			humanoid = humanoid,
			model = humanoid.Parent,
			kind = command.kind,
			reason = command.reason,
			before = before,
			after = humanoid.Health,
			max = humanoid.MaxHealth,
		}
	end,
})

HealthService.pipeline = pipeline

local function run(humanoid: Humanoid, kind: Health.Kind, value: number, reason: string): boolean
	local ok = Pipeline.run(pipeline, { humanoid = humanoid, kind = kind, value = value, reason = reason })
	return ok
end

-- Đặt máu về `value` (kẹp trong 0 tới máu tối đa).
function HealthService.set(humanoid: Humanoid, value: number, reason: string): boolean
	return run(humanoid, "set", value, reason)
end

-- Cộng máu, không vượt máu tối đa. Nhân vật đã hết máu thì không hồi (trả về false).
function HealthService.heal(humanoid: Humanoid, amount: number, reason: string): boolean
	return run(humanoid, "heal", amount, reason)
end

-- Đổi máu tối đa. Máu đang có cao hơn thì engine tự hạ theo.
function HealthService.setMax(humanoid: Humanoid, max: number, reason: string): boolean
	return run(humanoid, "setMax", max, reason)
end

-- Đặt máu tối đa và máu đầy (lúc nhân vật, địch, bia tập xuất hiện).
function HealthService.reset(humanoid: Humanoid, max: number, reason: string): boolean
	return run(humanoid, "reset", max, reason)
end

return HealthService
