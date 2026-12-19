--!strict
-- Dùng đồ từ ô dùng nhanh, phím 4 đến 7 (bản giao phần 5, D-009; kế hoạch A6).
--   * Băng cá nhân hồi 30 máu trong 3 giây; nước tăng lực hồi 40 thể lực trong 2 giây.
--   * Đồ ăn (A8) hồi đói, khát qua SurvivalService.
--   * Tác dụng rải đều trong thời gian dùng; đi chậm lại khi đang dùng.
--   * Bị ngắt khi chạy nhanh, lăn né, bắn, đổi vũ khí; bị trúng đòn không ngắt (câu hỏi 6).
--   * TẠM (chưa có trong thiết kế, xem khi chơi thử): món đồ bị trừ ngay khi bắt đầu dùng; bị ngắt thì
--     phần tác dụng còn lại mất.
-- Thể lực tính ở máy người chơi (A2), nên server gửi phần thể lực qua Remote ItemEffect.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local Inventory = require(ReplicatedStorage.Shared.Util.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Net = require(ReplicatedStorage.Shared.Util.Net)

local ActionService = require(script.Parent.ActionService)
local CombatService = require(script.Parent.CombatService)
local InventoryService = require(script.Parent.InventoryService)
local SurvivalService = require(script.Parent.SurvivalService)
local TransactionService = require(script.Parent.TransactionService)

local STAMINA_SEND_STEP = 2 -- gửi thể lực theo từng gói nhỏ, đỡ tốn mạng

local ItemUseService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local function onUse(player: Player, slot: any)
	if not Net.isInt(slot, 1, Config.quickSlots) then
		return
	end
	local inv = InventoryService.get(player)
	local character = player.Character
	if inv == nil or character == nil or not CombatService.isAlive(character) then
		return
	end
	local id = inv.quick[slot]
	local def = if id then Items.byId[id] else nil
	local use = def and def.use
	if id == nil or use == nil or ActionService.current(player) == "use" then
		return
	end
	local used = TransactionService.run(player, "use", { TransactionService.body(player, inv) }, function(tx)
		local taken = Inventory.consume(inv, id, 1)
		tx:destroy(id, taken, "dùng")
		return taken == 1
	end)
	if not used then
		return
	end
	InventoryService.changed(player)

	local healRate = (use.health or 0) / use.duration
	local staminaRate = (use.stamina or 0) / use.duration
	local hungerRate = (use.hunger or 0) / use.duration
	local thirstRate = (use.thirst or 0) / use.duration
	local applied = 0
	local pendingStamina = 0
	local itemEffect = Net.event("ItemEffect")

	local function flush()
		if pendingStamina > 0 then
			itemEffect:FireClient(player, { stamina = pendingStamina })
			pendingStamina = 0
		end
	end

	ActionService.start(player, {
		kind = "use",
		labelKey = (def :: any).nameKey,
		duration = use.duration,
		onTick = function(dt: number): boolean
			local step = math.min(dt, use.duration - applied)
			if step <= 0 then
				return true
			end
			applied += step
			if healRate > 0 then
				CombatService.heal(character, healRate * step)
			end
			if hungerRate > 0 or thirstRate > 0 then
				SurvivalService.restore(player, hungerRate * step, thirstRate * step)
			end
			if staminaRate > 0 then
				pendingStamina += staminaRate * step
				if pendingStamina >= STAMINA_SEND_STEP then
					flush()
				end
			end
			return true
		end,
		onDone = flush,
		onCancel = flush,
	})
end

function ItemUseService:Init()
	Net.event("ItemEffect")
end

function ItemUseService:Start()
	Net.on("UseQuick", onUse)
end

return ItemUseService
