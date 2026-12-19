--!strict
-- Túi đồ của người chơi trong trận (bản giao phần 5, D-009; kế hoạch A6). Server giữ bản gốc.
--   * Đồ trên người đọc từ hồ sơ khi vào game và ghi lại vào hồ sơ sau mỗi giao dịch (GĐ0.4):
--     rút thì đồ còn nguyên cho trận sau, thoát game ngoài trận cũng giữ nguyên (D-010, D-012).
--   * Vào trận khi quyền nhận gói khởi đầu đang bật (người mới, hoặc vừa chết; D-012, D-051):
--     nhận bộ đồ mẫu. TẠM tới GĐ2.4: chưa có NPC và gói khởi đầu thật nên tự nhận lúc vào trận.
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
local Profile = require(ReplicatedStorage.Shared.Util.Profile)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local DataService = require(script.Parent.DataService)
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

-- Đọc túi đồ từ hồ sơ (một lần mỗi lượt vào server). nil: hồ sơ chưa mở.
function InventoryService.load(player: Player): Types.Inventory?
	local inv = inventories[player]
	if inv then
		return inv
	end
	local data = DataService.get(player)
	if data == nil then
		return nil
	end
	local loaded, orphans = Profile.unpackInventory(data.body, Items.byId)
	DataService.keepOrphans(player, orphans)
	inventories[player] = loaded
	InventoryService.changed(player)
	return loaded
end

-- Bộ đồ mẫu thay cho gói khởi đầu (TẠM tới GĐ2.4). Thêm vào đồ đang có: món trang bị vào ô trang bị
-- nếu ô trống, không thì vào balo; hết chỗ thì món đó không được phát. Đồ sinh ra ghi vào nhật ký.
local function giveKit(player: Player, inv: Types.Inventory): boolean
	return TransactionService.run(player, "kit", { TransactionService.body(player, inv) }, function(tx)
		for _, id in Kit.equipment do
			local added = Inventory.add(inv, Items.byId, Config.baseCells, id, 1, fullMag(id), true)
			if added > 0 then
				tx:create(id, added, "bộ đồ mẫu")
			end
		end
		for _, entry in Kit.items do
			local added = Inventory.add(inv, Items.byId, Config.baseCells, entry.item, entry.count)
			if added > 0 then
				tx:create(entry.item, added, "bộ đồ mẫu")
			end
		end
		-- Ô dùng nhanh: gán các món dùng được theo thứ tự trong bộ đồ vào ô còn trống.
		for _, entry in Kit.items do
			local def = Items.byId[entry.item]
			if def and def.use and table.find(inv.quick, entry.item) == nil then
				for slot = 1, Config.quickSlots do
					if inv.quick[slot] == nil then
						inv.quick[slot] = entry.item
						break
					end
				end
			end
		end
		return true
	end)
end

-- Chuẩn bị đồ khi vào trận: nhận bộ đồ mẫu nếu quyền nhận đang bật, ghi lại đồ mang vào
-- (tổng kết chỉ tính phần kiếm thêm). Trả về false nếu hồ sơ chưa mở.
function InventoryService.prepareRaid(player: Player): boolean
	local inv = InventoryService.load(player)
	if inv == nil then
		return false
	end
	if DataService.takeStarterClaim(player) then
		if giveKit(player, inv) then
			Log.info(`{player.Name}: nhận bộ đồ mẫu (quyền nhận gói khởi đầu)`)
		end
	end
	startTotals[player] = Inventory.totals(inv)
	DataService.saveBody(player, inv)
	InventoryService.changed(player)
	return true
end

-- Số mỗi loại đồ lúc vào trận; tổng kết chỉ tính phần kiếm thêm.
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
	-- Mỗi giao dịch xong của người chơi: ghi đồ trên người vào hồ sơ.
	-- Giao dịch đụng tới túi đồ của người khác (trao đổi, GĐ4.6) phải ghi cả túi đồ đó.
	TransactionService.onCommit(function(player: Player)
		local inv = inventories[player]
		if inv then
			DataService.saveBody(player, inv)
		end
	end)

	local function onPlayer(player: Player)
		if DataService.waitFor(player) then
			InventoryService.load(player)
		end
	end
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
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
		DataService.saveBody(player, inv)
		InventoryService.changed(player)
	end)
end

return InventoryService
