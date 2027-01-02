--!strict
-- Dùng đồ từ ngăn dùng nhanh, phím 4, 5, 6... (bản giao phần 5, D-009, D-084; kế hoạch A6), và nút Dùng của màn
-- túi đồ (GĐ1.1). Phím dùng món nằm trong ngăn của phím đó (hợp đồng v5); phím vào món không dùng được thì
-- không làm gì (D-087 T8). Nút Dùng dùng theo id: ô balo trước, rồi ngăn dùng nhanh.
--   * Băng cá nhân hồi 30 máu trong 3 giây; nước tăng lực hồi 40 thể lực trong 2 giây.
--   * Đồ ăn (A8) hồi đói, khát qua SurvivalService.
--   * Đi chậm lại khi đang dùng.
--   * Bị ngắt khi chạy nhanh, lăn né, bắn, đổi vũ khí; bị trúng đòn không ngắt (câu hỏi 6). Hủy bằng nút hay phím X
--     (bản vẽ GĐ1.6-9e: "hủy xong món không bị trừ").
--   * D-098 (Tuán chốt 22/12): món chỉ bị trừ khi dùng đủ thời gian, lúc đó mới có trọn tác dụng; hủy hay bị ngắt thì giữ
--     món, không có tác dụng gì. (Thay luật tạm cũ: trừ món lúc bắt đầu, tác dụng rải đều.)
-- Thể lực tính ở máy người chơi (A2), nên server gửi phần thể lực qua Remote ItemEffect.
--
-- Móc theo nhóm món (GĐ1.0): luồng khác gắn cách dùng riêng bằng ItemUseService.registerUse(kind, handler)
-- trong Init của Service mình, không sửa file này. Đồ y tế chữa trạng thái xấu (luồng trạng thái xấu)
-- dùng `onDone`; đồ sửa giáp (luồng giáp) và đèn pin dùng `replace` để tự chạy cả luồng dùng.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local Consumables = require(ReplicatedStorage.Shared.Config.Consumables)
local MovementConfig = require(ReplicatedStorage.Shared.Config.Movement)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local MedDurability = require(ReplicatedStorage.Shared.Core.MedDurability)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local Status = require(ReplicatedStorage.Shared.Core.Status)

local ActionService = require(script.Parent.ActionService)
local CombatService = require(script.Parent.CombatService)
local ConsumableBuffService = require(script.Parent.ConsumableBuffService)
local InventoryService = require(script.Parent.InventoryService)
local SurvivalService = require(script.Parent.SurvivalService)
local TransactionService = require(script.Parent.TransactionService)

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

export type StatusProvider = {
	getState: (player: Player) -> Status.State?,
	cure: (player: Player, ids: { string }) -> (),
}

local lowStamina: { [Player]: Model? } = setmetatable({}, { __mode = "k" }) :: any
local handlers: { [string]: UseHandler } = {}
local statusProvider: StatusProvider? = nil

-- StatusService (trận) và StatusBaseService (căn cứ) đăng ký cầu đọc/chữa trạng thái cho MedDurability (D-112).
function ItemUseService.setStatusProvider(provider: StatusProvider)
	statusProvider = provider
end

-- Gắn cách dùng riêng cho một nhóm món. Mỗi nhóm một bên giữ; gắn hai lần là lỗi.
function ItemUseService.registerUse(kind: Types.ItemKind, handler: UseHandler)
	assert(handlers[kind] == nil, `ItemUseService: nhóm {kind} đã có cách dùng riêng`)
	handlers[kind] = handler
end

local function findMedStack(inv: Types.Inventory, id: string, source: Source?): (Types.Stack?, string?, number?)
	if source then
		local bag = if source.place == "quick" then inv.quick else inv.cells
		local s = bag[source.key]
		if s and s.id == id then
			return s, source.place, source.key
		end
	end
	for key, s in inv.cells do
		if s.id == id then
			return s, "cell", key
		end
	end
	for key, s in inv.quick do
		if s.id == id then
			return s, "quick", key
		end
	end
	return nil, nil, nil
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
	if character:GetAttribute(Attributes.Seated) == true then
		Net.event("Notice"):FireClient(player, { key = "trade.notice.seated" })
		return
	end
	local handler = handlers[def.kind]
	if handler and handler.replace then
		if Inventory.countOf(inv, id) > 0 then
			handler.replace(player, def, source)
		end
		return
	end

	-- Ống tiêm tăng sức TS1–TS9 (D-112, CX-027): không dùng ở căn cứ, dùng 1 lần hết món.
	local stimSpec = Consumables.stims[id]
	if stimSpec then
		if Place.role() == "base" then
			Net.event("Notice"):FireClient(player, { key = "consumable.no_stim_in_base" })
			return
		end
		if Inventory.countOf(inv, id) <= 0 then
			return
		end
		ActionService.start(player, {
			kind = "use",
			labelKey = def.nameKey,
			duration = stimSpec.useDuration,
			onDone = function()
				local current = InventoryService.get(player)
				if current == nil or player.Character ~= character or not CombatService.isAlive(character) then
					return
				end
				local used = TransactionService.run(
					player,
					"use_stim",
					{ TransactionService.body(player, current) },
					function(tx)
						local taken = Inventory.consumeUsed(
							current,
							id,
							if source then source.place else nil,
							if source then source.key else nil
						)
						tx:destroy(id, taken, "dùng ống tăng sức")
						return taken == 1
					end
				)
				if not used then
					return
				end
				InventoryService.changed(player)
				ConsumableBuffService.applyStim(player, stimSpec)
				-- CX-027 A4: TS5 xóa hẳn Đau đang có; TS6 cầm ngay chảy máu.
				if statusProvider then
					if stimSpec.painGuard then
						statusProvider.cure(player, { "pain" })
					end
					if stimSpec.clotting then
						statusProvider.cure(player, { "bleeding" })
					end
				end
			end,
		})
		return
	end

	-- Đồ cứu thương có thanh độ bền & hồi máu dần HoT (D-112 T1–T6, T14; CX-027).
	local medSpec = Consumables.meds[id]
	if medSpec then
		local original = findMedStack(inv, id, source)
		if not original then
			return
		end
		local expectedUid = original.uid
		if Inventory.countOf(inv, id) <= 0 then
			return
		end
		ActionService.start(player, {
			kind = "use",
			labelKey = def.nameKey,
			duration = medSpec.duration,
			onDone = function()
				local current = InventoryService.get(player)
				local hum = CombatService.humanoidOf(character)
				if
					current == nil
					or hum == nil
					or player.Character ~= character
					or not CombatService.isAlive(character)
				then
					return
				end
				local stack, placeName, slotKey = findMedStack(current, id, source)
				if stack == nil or placeName == nil or slotKey == nil then
					return
				end
				if stack.uid ~= expectedUid then
					return
				end
				local curDur = stack.durability or medSpec.durability
				local curStatus = if statusProvider then statusProvider.getState(player) else nil
				local plan = MedDurability.planUse(
					medSpec,
					curDur,
					hum.Health,
					hum.MaxHealth,
					ConsumableBuffService.pendingHeal(player),
					if lowStamina[player] == character and Place.role() ~= "base" then 0 else MovementConfig.stamina.max,
					MovementConfig.stamina.max,
					curStatus
				)
				if plan.spent <= 0 then
					-- T14: không có gì để chữa/hồi -> mất thời gian, không mất độ bền.
					return
				end
				local changed = TransactionService.run(
					player,
					"use_med",
					{ TransactionService.body(player, current) },
					function(tx)
						if plan.destroyed then
							local taken = Inventory.consumeUsed(current, id, placeName, slotKey)
							tx:destroy(id, taken, "hết độ bền đồ cứu thương")
							return taken == 1, nil
						end
						stack.durability = plan.remaining
						stack.maxDurability = stack.maxDurability or medSpec.durability
						return true, nil
					end
				)
				if not changed then
					return
				end
				InventoryService.changed(player)
				if #plan.cured > 0 and statusProvider then
					statusProvider.cure(player, plan.cured)
				end
				if plan.healAmount > 0 then
					ConsumableBuffService.addMedHeal(player, plan.healAmount, plan.healRate)
				end
				if plan.staminaAmount > 0 then
					CombatService.addStamina(player, plan.staminaAmount)
					Net.event("ItemEffect"):FireClient(player, { stamina = plan.staminaAmount })
				end
				if plan.energyBuff then
					ConsumableBuffService.applyEnergyTonic(player)
				end
			end,
		})
		return
	end

	local use = def.use
	if use == nil or (handler and handler.canUse and not handler.canUse(player, def)) then
		return
	end
	if Inventory.countOf(inv, id) <= 0 then
		return
	end

	-- Dùng xong mới trừ món rồi cho trọn tác dụng: hủy hay bị ngắt thì món còn nguyên. Món đã bị dời hay mất
	-- trong lúc dùng thì Inventory.consumeUsed không lấy được, không có tác dụng.
	local function finish()
		local current = InventoryService.get(player)
		if current == nil or player.Character ~= character or not CombatService.isAlive(character) then
			return
		end
		local used = TransactionService.run(player, "use", { TransactionService.body(player, current) }, function(tx)
			local taken = Inventory.consumeUsed(
				current,
				id,
				if source then source.place else nil,
				if source then source.key else nil
			)
			tx:destroy(id, taken, "dùng")
			return taken == 1
		end)
		if not used then
			return
		end
		InventoryService.changed(player)
		if (use.health or 0) > 0 then
			CombatService.heal(character, use.health :: number)
		end
		if (use.hunger or 0) ~= 0 or (use.thirst or 0) ~= 0 then
			SurvivalService.restore(player, use.hunger or 0, use.thirst or 0)
		end
		if (use.stamina or 0) > 0 then
			-- Thể lực tính ở máy người chơi (A2); server giữ số riêng cho lăn né.
			CombatService.addStamina(player, use.stamina :: number)
			Net.event("ItemEffect"):FireClient(player, { stamina = use.stamina })
		end
		if Consumables.energyDrinks[id] then
			ConsumableBuffService.applyEnergyTonic(player)
		end
		if handler and handler.onDone then
			handler.onDone(player, def)
		end
	end

	ActionService.start(player, {
		kind = "use",
		labelKey = def.nameKey,
		duration = use.duration,
		onDone = finish,
	})
end

function ItemUseService:Init()
	Net.event("ItemEffect")
end

function ItemUseService:Start()
	Net.on("StaminaLow", function(player: Player, low: any)
		if type(low) == "boolean" then
			lowStamina[player] = if low then player.Character else nil
		end
	end)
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
