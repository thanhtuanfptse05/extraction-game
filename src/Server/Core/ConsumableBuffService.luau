--!strict
-- Quản lý Hồi máu dần (HoT) từ Đồ cứu thương và Buff từ Ống tiêm tăng sức (TS1–TS9) + Đồ tăng lực + Mệt
-- (D-112 T4, T12, T13; CX-027 A1–A5). Chạy ở cả place căn cứ và place trận.
--   * Ở căn cứ vẫn chạy HoT; gọi `clearHeal` khi chuyển sang trận (CX-027 A1).
--   * Bị gục: tắt sạch HoT cứu thương (T13), vẫn giữ các buff ống tăng sức đang chạy (CX-027 A3).
--   * Chết hoặc rời server: xóa sạch cả HoT lẫn buff ống tăng sức.
--   * Ghi các thuộc tính `Attributes.Buff*` lên nhân vật cho MovementController, CombatController, WeaponService,
--     StatusService đọc.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Consumables = require(ReplicatedStorage.Shared.Config.Consumables)
local ConsumableBuffs = require(ReplicatedStorage.Shared.Core.ConsumableBuffs)
local HealOverTime = require(ReplicatedStorage.Shared.Core.HealOverTime)

local CombatService = require(script.Parent.CombatService)
local Events = require(script.Parent.Events)

type Entry = {
	hot: HealOverTime.State,
	buffs: ConsumableBuffs.State,
}

local ConsumableBuffService = { Places = { "base", "raid" } }

local entries: { [Player]: Entry } = {}

local function getOrCreate(player: Player): Entry
	local entry = entries[player]
	if entry == nil then
		entry = {
			hot = HealOverTime.new(),
			buffs = ConsumableBuffs.new(),
		}
		entries[player] = entry
	end
	return entry
end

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

function ConsumableBuffService.addMedHeal(player: Player, amount: number, rate: number)
	if amount <= 0 or rate <= 0 then
		return
	end
	local entry = getOrCreate(player)
	HealOverTime.add(entry.hot, amount, rate)
end

function ConsumableBuffService.pendingHeal(player: Player): number
	local entry = entries[player]
	return if entry then HealOverTime.pending(entry.hot) else 0
end

function ConsumableBuffService.clearHeal(player: Player)
	local entry = entries[player]
	if entry then
		HealOverTime.clear(entry.hot)
	end
end

function ConsumableBuffService.applyStim(player: Player, spec: Consumables.StimSpec)
	local entry = getOrCreate(player)
	local now = os.clock()
	ConsumableBuffs.applyStim(entry.buffs, spec, now)
	local char = player.Character
	if char then
		syncAttributes(char, ConsumableBuffs.compute(entry.buffs, now))
	end
	Events.emit("BuffChanged", { player = player, reason = "stim" })
end

function ConsumableBuffService.applyEnergyTonic(player: Player)
	local entry = getOrCreate(player)
	local now = os.clock()
	ConsumableBuffs.applyEnergyTonic(entry.buffs, now)
	local char = player.Character
	if char then
		syncAttributes(char, ConsumableBuffs.compute(entry.buffs, now))
	end
	Events.emit("BuffChanged", { player = player, reason = "tonic" })
end

function ConsumableBuffService.clearAll(player: Player)
	local entry = entries[player]
	if entry then
		HealOverTime.clear(entry.hot)
		ConsumableBuffs.clearAll(entry.buffs)
		local char = player.Character
		if char then
			syncAttributes(char, ConsumableBuffs.compute(entry.buffs, os.clock()))
		end
		Events.emit("BuffChanged", { player = player, reason = "clear" })
	end
end

function ConsumableBuffService.effectsOf(player: Player): ConsumableBuffs.Effects
	local entry = getOrCreate(player)
	return ConsumableBuffs.compute(entry.buffs, os.clock())
end

function ConsumableBuffService:Start()
	local function watchCharacter(player: Player, character: Model)
		local hum = character:WaitForChild("Humanoid", 10)
		if hum and hum:IsA("Humanoid") then
			hum.Died:Connect(function()
				ConsumableBuffService.clearAll(player)
			end)
		end
	end

	local function onPlayer(player: Player)
		getOrCreate(player)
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
	Players.PlayerRemoving:Connect(function(player: Player)
		entries[player] = nil
	end)

	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(Consumables.tickInterval)
			local now = os.clock()
			local dt = now - last
			last = now
			for player, entry in entries do
				local char = player.Character
				if char == nil or char.Parent == nil then
					continue
				end
				local effects = ConsumableBuffs.compute(entry.buffs, now)
				syncAttributes(char, effects)

				if CombatService.isDowned(char) then
					-- T13 & CX-027 A3: gục hủy phần HoT cứu thương nhưng vẫn giữ buff ống tăng sức.
					HealOverTime.clear(entry.hot)
					continue
				end
				if not CombatService.isAlive(char) then
					HealOverTime.clear(entry.hot)
					continue
				end
				local hum = CombatService.humanoidOf(char)
				if hum then
					local gain = HealOverTime.step(entry.hot, dt, hum.Health, hum.MaxHealth, effects.regenPerSec)
					if gain > 0 then
						CombatService.heal(char, gain)
					end
				end
			end
		end
	end)
end

return ConsumableBuffService
