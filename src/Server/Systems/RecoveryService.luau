--!strict
-- Trả lại đồ còn kẹt ở khay tạm của một tính năng khi người chơi vào lại server: khay giao dịch (GĐ4.6) và khay
-- bán hàng. Server sập hay người chơi thoát giữa chừng thì đồ còn nằm ở `pendingTrade`, `pendingSale` trong hồ sơ;
-- lần nạp túi đồ kế tiếp trả về túi, không vừa thì vào hòm nhận đồ. Hệ thống vệ tinh: nghe bước "InventoryRecover"
-- của InventoryService, lõi không gọi tới đây (docs/kien-truc.md mục 3.5).
-- Chạy ở cả hai place, vì người chơi có thể vào lại thẳng place trận; ShopService và TradeService chỉ chạy ở căn cứ.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Profile = require(ReplicatedStorage.Shared.Core.Profile)
local Shop = require(ReplicatedStorage.Shared.Systems.Shop)
local Trade = require(ReplicatedStorage.Shared.Systems.Trade)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local Events = require(script.Parent.Parent.Core.Events)
local TransactionService = require(script.Parent.Parent.Core.TransactionService)

local RecoveryService = {}

local function onInventoryRecover(info: { player: Player, data: Profile.Data, inventory: Types.Inventory })
	local player, data, loaded = info.player, info.data, info.inventory
	local tray = data.pendingTrade
	if tray and #tray > 0 then
		TransactionService.run(player, "trade_recover", {
			TransactionService.body(player, loaded),
			TransactionService.stacks("pendingTrade", tray),
			TransactionService.stacks("mailbox", data.mailbox),
		}, function()
			Trade.restore(loaded, tray, data.mailbox)
			return true, nil
		end)
	end
	local pending = data.pendingSale
	if pending and #pending > 0 then
		TransactionService.run(player, "shop_recover", {
			TransactionService.body(player, loaded),
			TransactionService.stacks("pendingSale", pending),
			TransactionService.stacks("mailbox", data.mailbox),
		}, function()
			Shop.restore(loaded, pending, data.mailbox)
			return true, nil
		end)
	end
end

function RecoveryService:Init()
	Events.onStep("InventoryRecover", onInventoryRecover)
end

return RecoveryService
