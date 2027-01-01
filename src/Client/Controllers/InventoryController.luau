--!strict
-- Bản sao túi đồ phía máy người chơi (server giữ bản gốc, A6). Cập nhật trọng lượng cho di chuyển.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local MovementController = require(script.Parent.MovementController)

-- `quick`: số ngăn dùng nhanh (ô cố định cộng ngăn của túi đeo ngực, hợp đồng v5).
export type Info = { cells: number, quick: number, capacity: number, weight: number, staminaMul: number? }

local InventoryController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local inventory: Types.Inventory = { equipment = {}, cells = {}, safe = {}, quick = {} }
local info: Info = { cells = 6, quick = Config.quickSlots, capacity = 30, weight = 0 }
local listeners: { () -> () } = {}

function InventoryController.get(): (Types.Inventory, Info)
	return inventory, info
end

function InventoryController.onChanged(callback: () -> ())
	table.insert(listeners, callback)
end

-- Số lượng một loại đồ trong balo và ngăn dùng nhanh.
function InventoryController.countOf(id: string): number
	local total = 0
	for _, list in { inventory.cells, inventory.quick } do
		for _, stack in list do
			if stack.id == id then
				total += stack.count
			end
		end
	end
	return total
end

function InventoryController:Start()
	Net.event("Inventory").OnClientEvent:Connect(function(newInventory: any, newInfo: any)
		if type(newInventory) ~= "table" or type(newInfo) ~= "table" then
			return
		end
		-- Remote đổi khóa số thành chuỗi khi bảng thưa; đổi lại thành số.
		local function numbered(list: any): { [number]: Types.Stack }
			local result: { [number]: Types.Stack } = {}
			for key, stack in list or {} do
				local index = tonumber(key)
				if index then
					result[index] = stack
				end
			end
			return result
		end
		local cells = numbered(newInventory.cells)
		local safe = numbered(newInventory.safe)
		local quick = numbered(newInventory.quick)
		inventory = { equipment = newInventory.equipment or {}, cells = cells, safe = safe, quick = quick }
		info = newInfo :: Info
		if type(info.quick) ~= "number" then
			info.quick = Config.quickSlots
		end
		MovementController.setWeight(info.weight, info.capacity, info.staminaMul)
		for _, callback in listeners do
			task.spawn(callback)
		end
	end)
end

return InventoryController
