--!strict
-- Đồ sửa giáp (D-019, phiếu GĐ1.2 mục 8): dùng từ ô dùng nhanh hay nút Dùng của màn túi đồ để sửa giáp thân
-- hay giáp đầu đang mặc, ngay trong trận.
--   * Có thanh tiến trình (thời gian là `use.duration` của món), bị ngắt như dùng đồ khác. Bị ngắt thì không mất gì.
--   * Hồi và mất độ bền tối đa theo Shared/Core/Armor; sửa thừa thì điểm thừa ở lại trong đồ sửa (Shared/Core/RepairKit).
--   * Không mặc món đúng loại, món còn nguyên, đồ sửa thấp hơn từ 3 cấp: không dùng, không mất đồ, báo ngắn.
--   * Đổi đồ qua TransactionService.run.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Combat)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local RepairKit = require(ReplicatedStorage.Shared.Core.RepairKit)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local ActionService = require(script.Parent.Parent.Core.ActionService)
local CombatService = require(script.Parent.Parent.Core.CombatService)
local InventoryService = require(script.Parent.Parent.Core.InventoryService)
local ItemUseService = require(script.Parent.Parent.Core.ItemUseService)
local TransactionService = require(script.Parent.Parent.Core.TransactionService)

local RepairService = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

-- Khóa chuỗi báo ngắn theo lý do không sửa được.
local REASON_KEYS: { [string]: string } = {
	no_piece_armor = "hud.notice.repair_no_armor",
	no_piece_helmet = "hud.notice.repair_no_helmet",
	full = "hud.notice.repair_full",
	tier_low = "hud.notice.repair_tier_low",
	no_gain = "hud.notice.repair_no_gain",
}

local function notify(player: Player, key: string, args: { [string]: any }?)
	Net.event("Notice"):FireClient(player, { key = key, args = args })
end

local function refuse(player: Player, def: Types.ItemDef, reason: string?)
	local spec = def.repair
	local name = if reason == "no_piece" and spec then `no_piece_{spec.target}` else reason
	local key = if name then REASON_KEYS[name] else nil
	if key then
		notify(player, key)
	end
end

-- Thanh tiến trình chạy xong: tính lại theo túi đồ lúc này (giáp có thể đã mòn thêm), rồi ghi bằng giao dịch.
local function finish(player: Player, def: Types.ItemDef, slot: string, pieceUid: string, kitUid: string)
	local inv = InventoryService.get(player)
	if inv == nil or not CombatService.isAlive(player.Character) then
		return
	end
	local piece = inv.equipment[slot]
	if piece == nil or piece.uid ~= pieceUid then
		return
	end
	local plan, reason = RepairKit.plan(inv, def, Items.byId, Config.armor, kitUid)
	if plan == nil then
		refuse(player, def, reason)
		return
	end
	local usedUp = false
	local ok = TransactionService.run(player, "sửa giáp", { TransactionService.body(player, inv) }, function(tx)
		usedUp = RepairKit.apply(inv, plan)
		if usedUp then
			tx:destroy(def.id, 1, "đồ sửa giáp hết điểm")
		end
		return true
	end)
	if not ok then
		return
	end
	InventoryService.changed(player)
	local result = plan.repair
	Log.info(
		`{player.Name} sửa {plan.piece.id} bằng {def.id}: +{result.restored} độ bền, tối đa -{result.maxLoss}, đồ sửa còn {plan.pointsLeft} điểm`
	)
	if usedUp then
		notify(player, "hud.notice.repair_done_used_up", { restored = result.restored, loss = result.maxLoss })
	else
		notify(
			player,
			"hud.notice.repair_done",
			{ restored = result.restored, loss = result.maxLoss, left = plan.pointsLeft }
		)
	end
end

-- `source`: bấm phím của một ngăn dùng nhanh thì dùng đúng đồ sửa trong ngăn đó (hợp đồng v5); nil (nút Dùng)
-- hay ngăn không còn món đó thì dùng đồ sửa cùng loại còn ít điểm nhất (RepairKit.pick).
local function onRepair(player: Player, def: Types.ItemDef, source: ItemUseService.Source?)
	local inv = InventoryService.get(player)
	local use = def.use
	if inv == nil or use == nil then
		return
	end
	local preferred: string? = nil
	if source then
		local list: { [number]: Types.Stack }? = if source.place == "quick"
			then inv.quick
			elseif source.place == "cell" then inv.cells
			else nil
		local stack = if list then list[source.key] else nil
		if stack and stack.id == def.id and RepairKit.pointsOf(stack, def) > 0 then
			preferred = stack.uid
		end
	end
	local plan, reason = RepairKit.plan(inv, def, Items.byId, Config.armor, preferred)
	if plan == nil then
		refuse(player, def, reason)
		return
	end
	local slot, pieceUid, kitUid = plan.slot, plan.piece.uid, plan.kit.uid
	ActionService.start(player, {
		kind = "use",
		labelKey = def.nameKey,
		duration = use.duration,
		onTick = function(): boolean
			-- Cởi hay đổi món đang sửa giữa chừng thì ngắt.
			local current = InventoryService.get(player)
			local piece = if current then current.equipment[slot] else nil
			return piece ~= nil and piece.uid == pieceUid
		end,
		onDone = function()
			finish(player, def, slot, pieceUid, kitUid)
		end,
	})
end

function RepairService:Init()
	Net.event("Notice")
	ItemUseService.registerUse("repair", { replace = onRepair })
end

return RepairService
