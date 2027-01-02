--!strict
-- CX-048. Chỉ dùng đúng uid mà chủ hồ sơ chọn.
local RS = game:GetService("ReplicatedStorage").Shared
local Blueprints = require(RS.Systems.Blueprints)
local Net = require(RS.Util.Net)
local Types = require(RS.Contracts.Types)
local Data = require(script.Parent.Parent.Core.DataService)
local Bags = require(script.Parent.Parent.Core.InventoryService)
local Room = require(script.Parent.Parent.Core.StationHost)
local Container = require(script.Parent.Parent.Core.ContainerService)
local Tx = require(script.Parent.Parent.Core.TransactionService)
local Service = { Places = { "base" } }
function Service:Start()
	Net.on("LearnBlueprint", function(player: Player, from: any, key: any, uid: any)
		if Data.isTraveling(player) or not Net.isInt(key, 1, 64) or type(uid) ~= "string" then
			return
		end
		local d = Data.get(player)
		local bag = Bags.get(player)
		if not d or not bag then
			return
		end
		local cells: { [number]: Types.Stack }
		local places = { Tx.body(player, bag) }
		if from == "container" and Room.canUse(player) then
			local chestCells = Container.openChestCells(player)
			if not chestCells then
				return
			end
			cells = chestCells
			table.insert(places, Tx.stacks("chest:blueprint", cells))
		elseif from == "cell" then
			cells = bag.cells
		elseif from == "quick" then
			cells = bag.quick
		else
			return
		end
		local stack = cells[key]
		if not stack or stack.uid ~= uid or stack.lock or stack.quest or stack.count ~= 1 then
			return
		end
		local learned = d.blueprints or {}
		local ok, recipe = Blueprints.canLearn(learned, stack.id)
		if not ok or not recipe then
			if recipe == "already_learned" then
				Net.event("Notice"):FireClient(player, { key = "blueprint.already_learned" })
			end
			return
		end
		local done = Tx.run(player, "learn_blueprint", places, function(tx)
			cells[key] = nil
			tx:destroy(stack.id, 1, "learn_blueprint")
			return true, nil
		end)
		if not done then
			return
		end
		local learnedId = recipe
		Data.update(player, "learn_blueprint", function(profile)
			local list = profile.blueprints or {}
			list[learnedId] = true
			profile.blueprints = list
		end)
		if from == "container" then
			Container.saveOpenChest(player)
		end
		Data.saveBody(player, bag)
		Bags.changed(player)
		Net.event("Notice"):FireClient(player, { key = "blueprint.learned" })
	end)
end
return Service
