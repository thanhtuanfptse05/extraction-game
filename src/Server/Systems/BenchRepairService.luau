--!strict
-- Sửa giáp thân & mũ trực tiếp tại Bàn trang bị (bench_gear) bằng Tiền (D-018, D-019, CX-028 A3).
-- Luật: chỉ chủ phòng đứng cạnh Bàn trang bị trong phòng mình; tụt độ bền tối đa giảm 1/2 so với sửa ngoài trận;
-- trừ tiền trong TransactionService.run.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlueprintsConfig = require(ReplicatedStorage.Shared.Config.Blueprints)
local CombatConfig = require(ReplicatedStorage.Shared.Config.Combat)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local BenchRepair = require(ReplicatedStorage.Shared.Systems.BenchRepair)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local DataService = require(script.Parent.Parent.Core.DataService)
local InventoryService = require(script.Parent.Parent.Core.InventoryService)
local StationHost = require(script.Parent.Parent.Core.StationHost)
local TransactionService = require(script.Parent.Parent.Core.TransactionService)

local BenchRepairService = { Places = { "base" } }

local function nearGearBench(player: Player, data: any): boolean
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		return false
	end
	for _, obj in data.room.objects do
		if obj.kind == "bench_gear" then
			local part = StationHost.part(player, obj.uid)
			if part and (root.Position - part.Position).Magnitude <= BlueprintsConfig.benchRepair.interactRange then
				return true
			end
		end
	end
	return false
end

local function stackAt(inv: Types.Inventory, from: any, key: any): Types.Stack?
	if from == "equip" then
		if key == "armor" or key == "head" then
			return inv.equipment[key]
		end
		return nil
	elseif from == "cell" then
		if Net.isInt(key, 1, 64) then
			return inv.cells[key]
		end
	end
	return nil
end

function BenchRepairService:Start()
	Net.on("BenchRepair", function(player: Player, from: any, key: any)
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if
			not humanoid
			or humanoid.Health <= 0
			or not StationHost.canUse(player)
			or DataService.isTraveling(player)
		then
			return
		end
		local data = DataService.get(player)
		local inv = InventoryService.get(player)
		if data == nil or inv == nil then
			return
		end
		if not nearGearBench(player, data) then
			Net.event("Notice"):FireClient(player, { key = "interact.notice.far" })
			return
		end
		local stack = stackAt(inv, from, key)
		if stack == nil then
			return
		end
		local def = Items.byId[stack.id]
		if def == nil or (def.kind ~= "armor" and def.kind ~= "helmet") or def.durability == nil or def.rank == nil then
			return
		end
		local maxDur = stack.maxDurability or def.durability
		local curDur = stack.durability or maxDur
		local quote = BenchRepair.quote(
			{ tier = def.rank, durability = curDur, maxDurability = maxDur },
			CombatConfig.armor,
			BlueprintsConfig.benchRepair
		)
		if quote == nil then
			return
		end
		if data.money < quote.cost then
			Net.event("Notice"):FireClient(player, {
				key = "room.bench_repair_no_money",
				args = { cost = quote.cost },
			})
			return
		end

		local ok = TransactionService.run(player, "bench_repair", { TransactionService.body(player, inv) }, function(tx)
			if data.money < quote.cost then
				return false, "funds"
			end
			data.money -= quote.cost
			tx:money(-quote.cost, `sửa {stack.id} tại bàn trang bị`)
			stack.durability = quote.durability
			stack.maxDurability = quote.maxDurability
			return true, nil
		end, data)
		if not ok then
			return
		end
		DataService.saveBody(player, inv)
		InventoryService.changed(player)
		Net.event("Notice"):FireClient(player, {
			key = "room.bench_repaired",
			args = { cost = quote.cost },
		})
		Log.info(
			`{player.Name}: sửa {stack.id} tại bàn trang bị (+{quote.restored}, max -{quote.maxLoss}, giá {quote.cost})`
		)
	end)
end

return BenchRepairService
