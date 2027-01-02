--!strict
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Shared
local Attributes = require(Shared.Contracts.Attributes)
local GunClip = require(Shared.Models.GunClip)
local GunModels = require(Shared.Models.GunModels)
local Inspect = require(Shared.Systems.Inspect)
local Times = require(Shared.Config.InspectTimes)
local Net = require(Shared.Util.Net)
local Action = require(script.Parent.Parent.Core.ActionService)
local Inventory = require(script.Parent.Parent.Core.InventoryService)
local Combat = require(script.Parent.Parent.Core.CombatService)
local Service = { Places = { "base", "raid" } }

local function ready(character: Model): boolean
	return Combat.isTargetable(character)
		and not Combat.isRolling(character)
		and not character:GetAttribute(Attributes.Sprinting)
		and not character:GetAttribute(Attributes.ReloadFor)
		and not character:GetAttribute(Attributes.Aiming)
		and not character:GetAttribute(Attributes.Seated)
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
-- Cosmetic only. Bind the clock to the equipped instance, never a client-supplied clip or duration.
local function inspectGun(player: Player, model: any, active: any)
	local character = player.Character
	if
		not character
		or typeof(model) ~= "Instance"
		or not model:IsA("Model")
		or model ~= character:FindFirstChild("HeldItem")
		or type(active) ~= "boolean"
	then
		return
	end
	local key = Attributes.GunInspectStart
	if not active then
		model:SetAttribute(key, nil)
		return
	end
	local gun = model:GetAttribute("Gun") :: string?
	if
		not gun
		or not GunModels.known(gun)
		or character:GetAttribute(Attributes.InspectCode)
		or not ready(character)
	then
		return
	end
	local clip = GunModels.library(gun).clips.inspect
	if not clip then
		return
	end
	local stamp = workspace:GetServerTimeNow()
	model:SetAttribute(key, stamp)
	task.delay(GunClip.seconds(clip), function()
		if model.Parent and model:GetAttribute(key) == stamp then
			model:SetAttribute(key, nil)
		end
	end)
end

function Service:Start()
	Net.on("InspectGun", inspectGun)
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
