--!strict
-- Túi đồ của người chơi trong trận (bản giao phần 5, D-009; kế hoạch A6). Server giữ bản gốc.
--   * Mỗi lần nhân vật xuất hiện: nhận bộ đồ mẫu (D-010; A7 sẽ lo chết và rút).
--   * Mọi thay đổi đi qua lớp giao dịch (TransactionService, GĐ0.3) và Util/Inventory.
--   * Gửi bản sao cho client sau mỗi thay đổi.
--   * Trang bị, tháo, gán ô dùng nhanh xử lý ở đây; lấy, bỏ, vứt đồ ở ContainerService.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local Inventory = require(ReplicatedStorage.Shared.Util.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Kit = require(ReplicatedStorage.Shared.Data.Kit)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local TransactionService = require(script.Parent.TransactionService)

local InventoryService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

InventoryService.defs = Items.byId
InventoryService.baseCells = Config.baseCells

local inventories: { [Player]: Types.Inventory } = {}
local startTotals: { [Player]: { [string]: number } } = {}
local listeners: { (Player) -> () } = {}

-- Băng đạn đầy cho súng trong bộ đồ mẫu.
local function fullMag(id: string): number?
	local item = Items.byId[id]
	if item and item.weapon then
		local gun = Weapons.guns[item.weapon]
		if gun then
			return gun.magazine
		end
	end
	return nil
end

function InventoryService.get(player: Player): Types.Inventory?
	return inventories[player]
end

-- Gọi sau mỗi lần sửa túi đồ: kiểm hợp lệ, gửi bản sao cho client, báo các Service khác.
function InventoryService.changed(player: Player)
	local inv = inventories[player]
	if inv == nil then
		return
	end
	local problems = Inventory.validate(inv, Items.byId, Config.baseCells, Config.safeCells)
	if #problems > 0 then
		-- Không được xảy ra: logic thuần đã test. Ghi lỗi để bắt bug P0.
		Log.error(`Túi đồ của {player.Name} sai: {table.concat(problems, "; ")}`)
	end
	-- Ô trống làm bảng thưa; Remote không giữ được bảng thưa nên đổi khóa số thành chuỗi.
	local copy = Inventory.clone(inv)
	local cells: { [string]: Types.Stack } = {}
	for index, stack in copy.cells do
		cells[tostring(index)] = stack
	end
	local safe: { [string]: Types.Stack } = {}
	for index, stack in copy.safe do
		safe[tostring(index)] = stack
	end
	local quick: { [string]: string } = {}
	for index, id in copy.quick do
		quick[tostring(index)] = id
	end
	Net.event("Inventory")
		:FireClient(player, { equipment = copy.equipment, cells = cells, safe = safe, quick = quick }, {
			cells = Inventory.cellCount(inv, Items.byId, Config.baseCells),
			capacity = Inventory.capacity(inv, Items.byId, Movement.carryCapacity),
			weight = Inventory.weight(inv, Items.byId),
		})
	for _, callback in listeners do
		task.spawn(callback, player)
	end
end

function InventoryService.onChanged(callback: (Player) -> ())
	table.insert(listeners, callback)
end

-- Phát bộ đồ mẫu (mỗi lần vào trận). Đồ sinh ra được ghi vào nhật ký giao dịch.
function InventoryService.giveKit(player: Player)
	local inv = Inventory.new()
	local ok = TransactionService.run(player, "kit", { TransactionService.body(player, inv) }, function(tx)
		local kit = Inventory.fromKit(Kit, Items.byId, Config.baseCells, fullMag)
		inv.equipment = kit.equipment
		inv.cells = kit.cells
		for id, count in Inventory.totals(kit) do
			tx:create(id, count, "bộ đồ mẫu")
		end
		-- Ô dùng nhanh: gán sẵn các món dùng được theo thứ tự trong bộ đồ.
		local slot = 1
		for _, entry in Kit.items do
			local def = Items.byId[entry.item]
			if def and def.use and slot <= Config.quickSlots then
				inv.quick[slot] = entry.item
				slot += 1
			end
		end
		return true
	end)
	if not ok then
		return
	end
	inventories[player] = inv
	startTotals[player] = Inventory.totals(inv)
	InventoryService.changed(player)
end

-- Số mỗi loại đồ lúc vào trận (lúc phát bộ đồ mẫu); tổng kết chỉ tính phần kiếm thêm.
function InventoryService.startTotals(player: Player): { [string]: number }
	return startTotals[player] or {}
end

function InventoryService:Init()
	-- uid của mỗi món (hợp đồng v3): GUID bỏ gạch, 32 ký tự, không trùng giữa các server.
	Inventory.setUidSource(function(): string
		return (string.gsub(HttpService:GenerateGUID(false), "-", ""))
	end)
	Net.event("Inventory")
end

function InventoryService:Start()
	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(function()
			InventoryService.giveKit(player)
		end)
		if player.Character then
			InventoryService.giveKit(player)
		end
	end
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		inventories[player] = nil
		startTotals[player] = nil
	end)

	Net.on("EquipItem", function(player: Player, cell: any)
		local inv = inventories[player]
		if inv == nil or not Net.isInt(cell, 1, 64) then
			return
		end
		local done = TransactionService.run(player, "equip", { TransactionService.body(player, inv) }, function()
			return Inventory.equipFromCell(inv, Items.byId, Config.baseCells, cell)
		end)
		if done then
			InventoryService.changed(player)
		end
	end)

	Net.on("UnequipItem", function(player: Player, slot: any)
		local inv = inventories[player]
		if inv == nil or type(slot) ~= "string" or table.find(Inventory.EQUIP_SLOTS, slot) == nil then
			return
		end
		local done = TransactionService.run(player, "unequip", { TransactionService.body(player, inv) }, function()
			return Inventory.unequip(inv, Items.byId, Config.baseCells, slot)
		end)
		if done then
			InventoryService.changed(player)
		end
	end)

	Net.on("SetQuick", function(player: Player, slot: any, item: any)
		local inv = inventories[player]
		if inv == nil or not Net.isInt(slot, 1, Config.quickSlots) then
			return
		end
		if item == nil then
			inv.quick[slot] = nil
		elseif type(item) == "string" and Items.byId[item] and Items.byId[item].use then
			-- Một món chỉ nằm ở một ô dùng nhanh.
			for index, id in inv.quick do
				if id == item then
					inv.quick[index] = nil
				end
			end
			inv.quick[slot] = item
		else
			return
		end
		InventoryService.changed(player)
	end)
end

return InventoryService
