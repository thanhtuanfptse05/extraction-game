--!strict
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Shared
local Attributes = require(Shared.Contracts.Attributes)
local Inspect = require(Shared.Util.Inspect)
local Times = require(Shared.Config.InspectTimes)
local Net = require(Shared.Util.Net)
local Action = require(script.Parent.ActionService)
local Inventory = require(script.Parent.InventoryService)
local Combat = require(script.Parent.CombatService)
local Service = { Places = { "base", "raid" } }

local function ready(character: Model): boolean
	return Combat.isTargetable(character)
		and not Combat.isRolling(character)
		and not character:GetAttribute(Attributes.Sprinting)
		and not character:GetAttribute(Attributes.ReloadFor)
		and not character:GetAttribute(Attributes.Aiming)
end

local function cancel(player: Player)
	if Action.current(player) == "inspect" then
		Action.cancel(player)
	end
end

local function request(player: Player, uid: any)
	local character = player.Character
	if not character or Action.current(player) or not ready(character) then
		return
	end
	local code = Inspect.owned(Inventory.get(player), uid)
	if not code then
		return
	end
	local checked = 0
	local held = character:GetAttribute(Attributes.Held)
	local started = workspace:GetServerTimeNow()
	local function clear()
		if character:GetAttribute(Attributes.InspectStart) == started then
			character:SetAttribute(Attributes.InspectCode, nil)
			character:SetAttribute(Attributes.InspectStart, nil)
		end
	end
	character:SetAttribute(Attributes.InspectStart, started)
	character:SetAttribute(Attributes.InspectCode, code)
	Action.start(player, {
		kind = "inspect",
		labelKey = "bag.action.inspect",
		duration = (Times :: { [string]: number })[code],
		onTick = function(_, elapsed)
			if elapsed >= checked then
				checked = elapsed + 0.15
				if Inspect.owned(Inventory.get(player), uid) ~= code then
					return false
				end
			end
			return character == player.Character
				and ready(character)
				and character:GetAttribute(Attributes.Held) == held
		end,
		onCancel = clear,
		onDone = clear,
	})
end
function Service:Start()
	Net.gate({ "Fire", "Melee", "Reload" }, function(player)
		return Action.current(player) ~= "inspect"
	end)
	Net.on("InspectItem", request)
	Combat.onDamaged(function(model)
		local player = Players:GetPlayerFromCharacter(model)
		if player then
			cancel(player)
		end
	end)
	Combat.onRoll(cancel)
end
return Service
