--!strict
-- Dùng đồ từ ngăn dùng nhanh, phím 4, 5, 6... (bản giao phần 5, D-009, D-084; kế hoạch A6), và nút Dùng của màn
-- túi đồ (GĐ1.1). Phím dùng món nằm trong ngăn của phím đó (hợp đồng v5); phím vào món không dùng được thì
-- không làm gì (D-087 T8). Nút Dùng dùng theo id: ô balo trước, rồi ngăn dùng nhanh.
--   * Băng cá nhân hồi 30 máu trong 3 giây; nước tăng lực hồi 40 thể lực trong 2 giây.
--   * Đồ ăn (A8) hồi đói, khát qua SurvivalService.
--   * Tác dụng rải đều trong thời gian dùng; đi chậm lại khi đang dùng.
--   * Bị ngắt khi chạy nhanh, lăn né, bắn, đổi vũ khí; bị trúng đòn không ngắt (câu hỏi 6).
--   * TẠM (chưa có trong thiết kế, xem khi chơi thử): món đồ bị trừ ngay khi bắt đầu dùng; bị ngắt thì
--     phần tác dụng còn lại mất.
-- Thể lực tính ở máy người chơi (A2), nên server gửi phần thể lực qua Remote ItemEffect.
--
-- Móc theo nhóm món (GĐ1.0): luồng khác gắn cách dùng riêng bằng ItemUseService.registerUse(kind, handler)
-- trong Init của Service mình, không sửa file này. Đồ y tế chữa trạng thái xấu (luồng trạng thái xấu)
-- dùng `onDone`; đồ sửa giáp (luồng giáp) và đèn pin dùng `replace` để tự chạy cả luồng dùng.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Inventory = require(ReplicatedStorage.Shared.Util.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Net = require(ReplicatedStorage.Shared.Util.Net)

local ActionService = require(script.Parent.ActionService)
local CombatService = require(script.Parent.CombatService)
local InventoryService = require(script.Parent.InventoryService)
local SurvivalService = require(script.Parent.SurvivalService)
local TransactionService = require(script.Parent.TransactionService)

local STAMINA_SEND_STEP = 2 -- gửi thể lực theo từng gói nhỏ, đỡ tốn mạng

local ItemUseService = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

-- Cách dùng riêng của một nhóm món (ItemDef.kind). Mọi hàm chạy ở server, sau khi đã kiểm người chơi còn sống,
-- món có trong túi.
export type UseHandler = {
	-- Trước khi trừ món: trả về false để từ chối (ví dụ đang không mặc giáp cần sửa).
	canUse: ((player: Player, def: Types.ItemDef) -> boolean)?,
	-- Dùng xong trọn thời gian `use.duration` (không bị ngắt). Bị ngắt thì không gọi.
	onDone: ((player: Player, def: Types.ItemDef) -> ())?,
	-- Thay hẳn cách dùng mặc định: không trừ món, không chạy thanh dùng, không cần `def.use`.
	-- Bên đăng ký tự làm hết, đổi đồ thì qua TransactionService.run. `source`: món người chơi bấm dùng
	-- (phím dùng nhanh: { place = "quick", key = số ngăn }); nil = nút Dùng, tự chọn món theo id.
	replace: ((player: Player, def: Types.ItemDef, source: Source?) -> ())?,
}

-- Chỗ của món được bấm dùng.
export type Source = { place: string, key: number }

local handlers: { [string]: UseHandler } = {}

-- Gắn cách dùng riêng cho một nhóm món. Mỗi nhóm một bên giữ; gắn hai lần là lỗi.
function ItemUseService.registerUse(kind: Types.ItemKind, handler: UseHandler)
	assert(handlers[kind] == nil, `ItemUseService: nhóm {kind} đã có cách dùng riêng`)
	handlers[kind] = handler
end

-- Dùng một món theo id (ngăn dùng nhanh và nút Dùng của màn túi đồ đi chung đường này). `source` có thì
-- trừ đúng món ở chỗ đó (phím dùng nhanh), không thì trừ theo id (Inventory.consume).
local function useItem(player: Player, id: string, source: Source?)
	local inv = InventoryService.get(player)
	local character = player.Character
	if inv == nil or character == nil or not CombatService.isAlive(character) then
		return
	end
	local def = Items.byId[id]
	if def == nil or ActionService.current(player) == "use" then
		return
	end
	local handler = handlers[def.kind]
	if handler and handler.replace then
		if Inventory.countOf(inv, id) > 0 then
			handler.replace(player, def, source)
		end
		return
	end
	local use = def.use
	if use == nil or (handler and handler.canUse and not handler.canUse(player, def)) then
		return
	end
	local used = TransactionService.run(player, "use", { TransactionService.body(player, inv) }, function(tx)
		local taken = if source
			then Inventory.consumeAt(inv, source.place, source.key, 1)
			else Inventory.consume(inv, id, 1)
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
		labelKey = def.nameKey,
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
		onDone = function()
			flush()
			if handler and handler.onDone then
				handler.onDone(player, def)
			end
		end,
		onCancel = flush,
	})
end

function ItemUseService:Init()
	Net.event("ItemEffect")
end

function ItemUseService:Start()
	Net.on("UseQuick", function(player: Player, slot: any)
		if not Net.isInt(slot, 1, Config.quickMax) then
			return
		end
		local inv = InventoryService.get(player)
		local stack = if inv then inv.quick[slot] else nil
		if stack then
			useItem(player, stack.id, { place = "quick", key = slot })
		end
	end)
	-- Nút Dùng trong màn túi đồ (GĐ1.1): món phải có trong túi (kiểm trong useItem qua Inventory.consume).
	Net.on("UseItem", function(player: Player, id: any)
		if type(id) == "string" and Items.byId[id] ~= nil then
			useItem(player, id)
		end
	end)
end

return ItemUseService
