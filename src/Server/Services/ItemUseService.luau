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
		if (use.hunger or 0) > 0 or (use.thirst or 0) > 0 then
			SurvivalService.restore(player, use.hunger or 0, use.thirst or 0)
		end
		if (use.stamina or 0) > 0 then
			-- Thể lực tính ở máy người chơi (A2); server giữ số riêng cho lăn né.
			CombatService.addStamina(player, use.stamina :: number)
			Net.event("ItemEffect"):FireClient(player, { stamina = use.stamina })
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
