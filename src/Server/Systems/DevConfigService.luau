--!strict

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config.GunTuning)
local Places = require(Shared.Config.Places)
local Schema = require(Shared.Config.DevSchema)
local Bag = require(Shared.Systems.DevBagSnapshot)
local GunTuning = require(Shared.Core.GunTuning)
local Log = require(Shared.Util.Log)
local Net = require(Shared.Util.Net)
local Travel = require(Shared.Core.Travel)

local Combat = require(script.Parent.Parent.Core.CombatService)
local Containers = require(script.Parent.Parent.Core.ContainerService)
local Data = require(script.Parent.Parent.Core.DataService)
local Economy = require(script.Parent.DevEconomyService)
local Guns = require(script.Parent.GunTuningService)
local Inventory = require(script.Parent.Parent.Core.InventoryService)
local LiveConfig = require(script.Parent.Parent.Core.LiveConfig)
local Weapons = require(script.Parent.Parent.Core.WeaponService)

local Service = { Places = { "base", "raid" } }
local pending: { [Player]: { nonce: string, snapshot: string, untilTime: number } } = {}

local function allowed(player: Player): boolean
	local owner = if game.CreatorType == Enum.CreatorType.User then game.CreatorId else 0
	return GunTuning.allowed(Places, Config, game.PlaceId, RunService:IsStudio(), owner, player.UserId)
end

type Change = { key: string, before: number, after: number }
type History = { undo: { { Change } }, redo: { { Change } }, revision: number }
local histories: { [Player]: History } = {}
local maxHistory = 20
local telemetry: { [Player]: boolean } = {}

local function applyField(player: Player, field: Schema.Field, value: number)
	if field.group == "gun" then
		Guns.setField(player, field.target, field.action, value)
	else
		Economy.setField(player, field, value)
	end
end

local function record(player: Player, version: number, changes: { Change })
	local _, revision = LiveConfig.snapshot()
	local history = histories[player]
	if not history or history.revision ~= version then
		local fresh: History = { undo = {}, redo = {}, revision = revision }
		histories[player] = fresh
		history = fresh
	end
	history.revision = revision
	if #changes > 0 then
		table.insert(history.undo, changes)
		if #history.undo > maxHistory then
			table.remove(history.undo, 1)
		end
		table.clear(history.redo)
	end
end

local function applyChanges(player: Player, changes: { Change }, undo: boolean)
	LiveConfig.batch(function()
		for _, change in changes do
			local field = Schema.resolve(change.key)
			if field then
				applyField(player, field, if undo then change.before else change.after)
			end
		end
	end)
end

local function restoreHistory(player: Player, undo: boolean, version: number): boolean
	local history = histories[player]
	if not history or history.revision ~= version then
		return false
	end
	local source = if undo then history.undo else history.redo
	local target = if undo then history.redo else history.undo
	local changes = table.remove(source)
	if not changes then
		return false
	end
	applyChanges(player, changes, undo)
	table.insert(target, changes)
	local _, revision = LiveConfig.snapshot()
	history.revision = revision
	return true
end

local function importConfig(
	player: Player,
	text: string,
	version: number,
	before: { [string]: number | string | boolean }
): boolean
	if #text > 16384 then
		return false
	end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, text)
	if not ok or type(data) ~= "table" or data.schema ~= 1 or type(data.values) ~= "table" then
		return false
	end
	local changes: { Change } = {}
	for key, entry in data.values do
		local field = if type(key) == "string" and #key <= 160 then Schema.resolve(key) else nil
		if not field or type(entry) ~= "table" or entry.base ~= field.base then
			return false
		end
		local value = entry.value
		if type(value) ~= "number" or value ~= value or value < field.min or value > field.max then
			return false
		end
		local previous = before[key]
		local old = if type(previous) == "number" then previous else field.base
		table.insert(changes, { key = key, before = old, after = value })
		if #changes > 100 then
			return false
		end
	end
	if data.replace == true then
		for key, value in before do
			local field = Schema.resolve(key)
			if field and type(value) == "number" and data.values[key] == nil then
				table.insert(changes, { key = key, before = value, after = field.base })
				if #changes > 100 then
					return false
				end
			end
		end
	end
	applyChanges(player, changes, false)
	record(player, version, changes)
	return true
end

local function configCommand(player: Player, action: any, key: any, value: any, revision: any)
	if not allowed(player) then
		return
	end
	local before, version = LiveConfig.snapshot()
	if action == "hello" or revision ~= version then
		if action ~= "hello" then
			Net.event("DevQuickState"):FireClient(player, "stale")
		end
		LiveConfig.send(player)
		return
	end
	if action == "undo" or action == "redo" then
		local ok = restoreHistory(player, action == "undo", version)
		Net.event("DevQuickState"):FireClient(player, if ok then "applied" else "history_empty")
		return
	elseif action == "import" and type(key) == "string" then
		local ok = importConfig(player, key, version, before)
		Net.event("DevQuickState"):FireClient(player, if ok then "applied" else "invalid_preset")
		return
	end
	if action == "disable" then
		histories[player] = nil
		LiveConfig.batch(function()
			Guns.disableOverrides()
			Economy.disableOverrides()
		end)
		Log.info(`Dev config: {player.UserId} cleared overrides at revision {version}`)
		return
	end
	if action ~= "set" or type(key) ~= "string" or #key > 160 or type(value) ~= "number" or value ~= value then
		return
	end
	local field = Schema.resolve(key)
	if not field or value < field.min or value > field.max then
		Net.event("DevQuickState"):FireClient(player, "unavailable")
		return
	end
	local normalized = math.clamp(math.round(value / field.step) * field.step, field.min, field.max)
	applyField(player, field, normalized)
	local after = LiveConfig.snapshot()
	local oldValue = before[key]
	local newValue = after[key]
	local previous = if type(oldValue) == "number" then oldValue else field.base
	local current = if type(newValue) == "number" then newValue else field.base
	record(player, version, if previous ~= current then { { key = key, before = previous, after = current } } else {})
	Net.event("DevQuickState"):FireClient(player, "applied")
	Log.info(`Dev config: {player.UserId} {field.key} {before[key] or field.base} -> {after[key] or field.base}`)
end

local function quick(player: Player, action: any, token: any)
	if not allowed(player) or not Data.isTestSession(player) then
		Net.event("DevQuickState"):FireClient(player, "test_only")
		return
	end
	local event = Net.event("DevQuickState")
	if action == "loadout" then
		local ok = type(token) == "string" and #token <= 16 and Economy.giveLoadout(player, token)
		Net.event("DevItemResult"):FireClient(player, if ok then "ok" else "unavailable")
		return
	elseif action == "telemetry" then
		telemetry[player] = not telemetry[player]
		event:FireClient(player, if telemetry[player] then "telemetry_on" else "telemetry_off")
		return
	elseif action == "ask_clear" then
		local inv = Inventory.get(player)
		if not inv then
			return
		end
		local count = 0
		for _, stack in inv.cells do
			if stack.lock or stack.quest then
				event:FireClient(player, "protected")
				return
			end
			count += stack.count
		end
		local nonce = HttpService:GenerateGUID(false)
		pending[player] = { nonce = nonce, snapshot = Bag.key(inv.cells), untilTime = os.clock() + 15 }
		event:FireClient(player, "confirm", nonce, count)
		return
	elseif action == "clear" then
		local approval = pending[player]
		pending[player] = nil
		local ok = approval
			and token == approval.nonce
			and os.clock() <= approval.untilTime
			and Economy.clearTestBag(player, approval.snapshot)
		event:FireClient(player, if ok then "ok" else "unavailable")
		return
	end
	local character = player.Character
	if not character or not Combat.isTargetable(character) then
		event:FireClient(player, "unavailable")
		return
	end
	local ok = false
	if action == "heal" then
		local humanoid = Combat.humanoidOf(character)
		if humanoid then
			Combat.heal(character, humanoid.MaxHealth)
			ok = true
		end
	elseif action == "god" then
		event:FireClient(player, if Combat.toggleDevInvulnerability(player) then "god_on" else "god_off")
		return
	elseif action == "ammo" then
		event:FireClient(player, if Weapons.toggleDevAmmo(player) then "ammo_on" else "ammo_off")
		return
	elseif action == "redraw" then
		ok = Weapons.redrawDevWeapon(player)
	elseif action == "chest" or action == "respawn_chest" then
		ok = Containers.devChest(player, action == "respawn_chest")
	elseif action == "move" or action == "extract" then
		ok = LiveConfig.extract(player, action == "move")
	end
	event:FireClient(player, if ok then "ok" else "unavailable")
end

function Service:Start()
	if Travel.isDev(Places, game.PlaceId, RunService:IsStudio()) then
		Net.on("DevConfigCommand", configCommand)
		Net.on("DevQuick", quick)
		Combat.onHit(function(hit)
			local source = hit.source
			local player = if source then Players:GetPlayerFromCharacter(source) else nil
			if player and telemetry[player] and source then
				local distance = (source:GetPivot().Position - hit.target:GetPivot().Position).Magnitude
				Net.event("DevCombatTelemetry"):FireClient(player, hit.damage, distance)
			end
		end)
		Players.PlayerRemoving:Connect(function(player)
			pending[player] = nil
			histories[player] = nil
			telemetry[player] = nil
		end)
	end
end

return Service
