--!strict
-- Quản lý Hồi máu dần (HoT) từ Đồ cứu thương và Buff từ Ống tiêm tăng sức (TS1–TS9) + Đồ tăng lực + Mệt
-- (D-112 T4, T12, T13; CX-027 A1–A5). Chạy ở cả place căn cứ và place trận.
--   * Ở căn cứ vẫn chạy HoT; gọi `clearHeal` khi chuyển sang trận (CX-027 A1).
--   * Bị gục: tắt sạch HoT cứu thương (T13), vẫn giữ các buff ống tăng sức đang chạy (CX-027 A3).
--   * Chết hoặc rời server: xóa sạch cả HoT lẫn buff ống tăng sức.
--   * Ghi các thuộc tính `Attributes.Buff*` lên nhân vật cho MovementController, CombatController, WeaponService,
--     StatusService đọc.
--   * Thuốc và bể hồi máu nằm ở cửa chung (Server/Core/EffectService, phiếu GĐ0.8): tệp này chỉ đọc lại, đặt thuộc
--     tính khi nghe `EffectChanged`, chạy nhịp hồi máu và gửi lệnh xóa khi chết, gục.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Consumables = require(ReplicatedStorage.Shared.Config.Consumables)
local ConsumableBuffs = require(ReplicatedStorage.Shared.Core.ConsumableBuffs)

local CombatService = require(script.Parent.CombatService)
local EffectService = require(script.Parent.EffectService)
local Events = require(script.Parent.Events)

local ConsumableBuffService = { Places = { "base", "raid" } }

local function setAttr(model: Model, name: string, value: any)
	if model:GetAttribute(name) ~= value then
		model:SetAttribute(name, value)
	end
end

local function syncAttributes(model: Model, effects: ConsumableBuffs.Effects)
	setAttr(model, Attributes.BuffCapacityMul, if effects.capacityMul ~= 1 then effects.capacityMul else nil)
	setAttr(model, Attributes.BuffStaminaMaxMul, if effects.staminaMaxMul ~= 1 then effects.staminaMaxMul else nil)
	setAttr(
		model,
		Attributes.BuffStaminaRegenMul,
		if effects.staminaRegenMul ~= 1 then effects.staminaRegenMul else nil
	)
	setAttr(model, Attributes.BuffStaminaCostMul, if effects.staminaCostMul ~= 1 then effects.staminaCostMul else nil)
	setAttr(model, Attributes.BuffSpreadMul, if effects.spreadMul ~= 1 then effects.spreadMul else nil)
	setAttr(model, Attributes.BuffReloadMul, if effects.reloadMul ~= 1 then effects.reloadMul else nil)
	setAttr(model, Attributes.BuffPainGuard, if effects.painGuard then true else nil)
	setAttr(model, Attributes.BuffClotting, if effects.clotting then true else nil)
	setAttr(model, Attributes.BuffFatigued, if effects.fatigued then true else nil)
end

local BUFF_KINDS: { [string]: boolean } = { stim = true, tonic = true, clear_buffs = true }

-- Cửa vừa gắn hay xóa thuốc của một người chơi: đặt lại thuộc tính trên nhân vật ngay.
local function onEffect(result: EffectService.Result)
	local player = result.subject
	if not BUFF_KINDS[result.kind] or typeof(player) ~= "Instance" or not player:IsA("Player") then
		return
	end
	local char = player.Character
	if char then
		syncAttributes(char, EffectService.buffs(player))
	end
end

function ConsumableBuffService:Init()
	Events.on("EffectChanged", onEffect)
end

function ConsumableBuffService:Start()
	local function watchCharacter(player: Player, character: Model)
		local hum = character:WaitForChild("Humanoid", 10)
		if hum and hum:IsA("Humanoid") then
			hum.Died:Connect(function()
				EffectService.run({ kind = "clear_buffs", subject = player, model = character })
			end)
		end
	end

	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(function(char: Model)
			watchCharacter(player, char)
		end)
		if player.Character then
			task.spawn(watchCharacter, player, player.Character)
		end
	end

	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)

	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(Consumables.tickInterval)
			local now = os.clock()
			local dt = now - last
			last = now
			for _, player in Players:GetPlayers() do
				local char = player.Character
				if char == nil or char.Parent == nil then
					continue
				end
				local effects = EffectService.buffs(player)
				syncAttributes(char, effects)

				if CombatService.isDowned(char) then
					-- T13 & CX-027 A3: gục hủy phần HoT cứu thương nhưng vẫn giữ buff ống tăng sức.
					EffectService.run({ kind = "heal_clear", subject = player, model = char })
					continue
				end
				if not CombatService.isAlive(char) then
					EffectService.run({ kind = "heal_clear", subject = player, model = char })
					continue
				end
				local hum = CombatService.humanoidOf(char)
				if hum then
					local gain = EffectService.tickHeal(player, dt, hum.Health, hum.MaxHealth, effects.regenPerSec)
					if gain > 0 then
						CombatService.heal(char, gain)
					end
				end
			end
		end
	end)
end

return ConsumableBuffService
