--!strict
-- Lấy item và chỉnh bộ số GĐ4.0 trong Dev. Studio chỉ dùng bản đang chạy trong bộ nhớ.

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Loadouts = require(ReplicatedStorage.Shared.Config.DevLoadouts)
local BagSnapshot = require(ReplicatedStorage.Shared.Systems.DevBagSnapshot)
local LiveConfig = require(script.Parent.Parent.Core.LiveConfig)
local Schema = require(ReplicatedStorage.Shared.Config.DevSchema)
local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local DevEconomy = require(ReplicatedStorage.Shared.Core.DevEconomy)
local GunTuning = require(ReplicatedStorage.Shared.Core.GunTuning)
local GunConfig = require(ReplicatedStorage.Shared.Config.GunTuning)
local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Places = require(ReplicatedStorage.Shared.Config.Places)
local Travel = require(ReplicatedStorage.Shared.Core.Travel)

local DataService = require(script.Parent.Parent.Core.DataService)
local CombatService = require(script.Parent.Parent.Core.CombatService)
local ContainerService = require(script.Parent.Parent.Core.ContainerService)
local InventoryService = require(script.Parent.Parent.Core.InventoryService)
local TransactionService = require(script.Parent.Parent.Core.TransactionService)

local Service = {}
local studio = RunService:IsStudio()
local inDev = Travel.isDev(Places, game.PlaceId, studio)
local store: DataStore? = nil
local ready = false
local baseline = Schema.baseline("economy")
local saving = false
local STORE = "ItemEconomy_Dev_v1"
local KEY = "presets_schema1"
local MAX_PRESETS = 5
local presets: { [string]: DevEconomy.Draft } = {}
local selected = 0
local enabled = true

local function reply(player: Player, result: string)
	Net.event("DevItemResult"):FireClient(player, result)
end

local function slots(): { number }
	local list = {}
	for index = 1, MAX_PRESETS do
		if presets[tostring(index)] then
			table.insert(list, index)
		end
	end
	return list
end

local function broadcast()
	local diff: { [string]: number | string | boolean } = {}
	if enabled then
		local draft = DevEconomy.get()
		for _, key in Schema.economyKeys do
			local value = (draft :: any)[key]
			local field = Schema.economy(key)
			if field and value ~= nil and value ~= field.base then
				diff[field.key] = value
			end
		end
		for code, edit in draft.rieng do
			if edit.v ~= nil then
				diff[`items.{code}.value`] = edit.v
			end
			if edit.kg ~= nil then
				diff[`items.{code}.weight`] = edit.kg
			end
			local rule = DevEconomy.tradeFor(code)
			local recipe = if rule then rule.recipe else nil
			local salvage = if rule then rule.salvage else nil
			for index, value in (edit.che or {}) :: { number } do
				if recipe and recipe[index] and value ~= recipe[index].count then
					diff[`items.{code}.recipe.{index}`] = value
				end
			end
			for index, value in (edit.thao or {}) :: { number } do
				if salvage and salvage[index] and value ~= salvage[index].count then
					diff[`items.{code}.salvage.{index}`] = value
				end
			end
		end
	end
	LiveConfig.publish("economy", diff)
	Net.event("DevEconomyState"):FireAllClients(DevEconomy.get(), ready, store ~= nil, slots(), selected, enabled)
end

local function cleanPresets(raw: any): { [string]: DevEconomy.Draft }
	local clean: { [string]: DevEconomy.Draft } = {}
	if type(raw) == "table" then
		for index = 1, MAX_PRESETS do
			local key = tostring(index)
			local draft = DevEconomy.clean(raw[key])
			if draft then
				clean[key] = draft
			end
		end
	end
	return clean
end

local function savePreset(player: Player, new: boolean)
	if saving then
		return
	end
	local draft = DevEconomy.get()
	local requested = if new then 0 else selected
	local chosen = 0
	local function update(raw: any): { [string]: DevEconomy.Draft }?
		local nextPresets = cleanPresets(raw)
		chosen = requested
		if chosen == 0 then
			for index = 1, MAX_PRESETS do
				if not nextPresets[tostring(index)] then
					chosen = index
					break
				end
			end
		end
		if chosen == 0 then
			return nil
		end
		nextPresets[tostring(chosen)] = draft
		return nextPresets
	end
	local target = store
	local result
	if target then
		saving = true
		local ok, response = pcall(function()
			return target:UpdateAsync(KEY, function(old)
				if old ~= nil and (type(old) ~= "table" or old.baseline ~= baseline) then
					return nil
				end
				local savedSlots = update(if old then old.presets else nil)
				return if savedSlots then { baseline = baseline, presets = savedSlots } else nil
			end)
		end)
		saving = false
		if not ok then
			Log.warn(`Không lưu được bộ số vật phẩm Dev: {response}`)
			reply(player, "unavailable")
			return
		end
		result = if type(response) == "table" then response.presets else nil
	else
		result = update(presets)
	end
	if not result or chosen == 0 then
		reply(player, "unavailable")
		return
	end
	presets = cleanPresets(result)
	selected = chosen
	broadcast()
	reply(player, "saved")
end

function Service.giveItem(player: Player, id: string, count: number, ground: boolean): boolean
	local character = player.Character
	if
		not inDev
		or not DataService.isTestSession(player)
		or not character
		or not CombatService.isAlive(character)
		or character:GetAttribute(Attributes.Downed)
	then
		return false
	end
	local def = Items.byId[id]
	local inv = InventoryService.get(player)
	if not def or not inv then
		return false
	end
	if ground then
		local drop = ContainerService.newDrop(player)
		if not drop then
			return false
		end
		local ok = TransactionService.run(player, "dev_item_drop", { drop.place }, function(tx)
			local remaining = count
			while remaining > 0 do
				local quantity = math.min(remaining, def.stack)
				table.insert(drop.list, Inventory.newStack(def, quantity))
				remaining -= quantity
			end
			tx:create(def.id, count, "menu dev")
			return true
		end)
		if ok then
			drop.open()
		end
		return ok
	end
	local ok = TransactionService.run(player, "dev_item_take", { TransactionService.body(player, inv) }, function(tx)
		if Inventory.add(inv, Items.byId, Config.baseCells, def.id, count) ~= count then
			return false
		end
		tx:create(def.id, count, "menu dev")
		return true
	end)
	if ok then
		InventoryService.changed(player)
	end
	return ok
end

function Service.giveLoadout(player: Player, key: string): boolean
	local preset = Loadouts[key]
	local inv = InventoryService.get(player)
	local character = player.Character
	if
		not DataService.isTestSession(player)
		or not preset
		or not inv
		or not character
		or not CombatService.isTargetable(character)
	then
		return false
	end
	local ok = TransactionService.run(player, "dev_loadout", { TransactionService.body(player, inv) }, function(tx)
		for _, item in preset.items do
			if Inventory.add(inv, Items.byId, Config.baseCells, item.id, item.count) ~= item.count then
				return false
			end
			tx:create(item.id, item.count, "dev loadout")
		end
		return true
	end)
	if ok then
		InventoryService.changed(player)
	end
	return ok
end

function Service.clearTestBag(player: Player, expected: string): boolean
	if not DataService.isTestSession(player) then
		return false
	end
	local inv = InventoryService.get(player)
	if not inv then
		return false
	end
	local ok = TransactionService.run(player, "dev_clear_bag", { TransactionService.body(player, inv) }, function(tx)
		if BagSnapshot.key(inv.cells) ~= expected then
			return false
		end
		for _, stack in inv.cells do
			if stack.lock or stack.quest then
				return false
			end
		end
		for _, stack in inv.cells do
			tx:destroy(stack.id, stack.count, "dev clear bag")
			for _, part in (stack.attachments or {}) :: { [string]: Types.MountedAttachment } do
				tx:destroy(part.id, 1, "dev clear bag")
			end
		end
		table.clear(inv.cells)
		return true
	end)
	if ok then
		InventoryService.changed(player)
	end
	return ok
end

function Service.disableOverrides()
	enabled = false
	selected = 0
	DevEconomy.apply({ rieng = {} }, false)
	broadcast()
end

local function onCommand(player: Player, action: any, payload: any, count: any)
	if action == "hello" then
		Net.event("DevEconomyState")
			:FireClient(player, DevEconomy.get(), ready, store ~= nil, slots(), selected, enabled)
		return
	end
	local owner = if game.CreatorType == Enum.CreatorType.User then game.CreatorId else 0
	if not GunTuning.allowed(Places, GunConfig, game.PlaceId, studio, owner, player.UserId) or not ready then
		return
	end
	if action == "take" or action == "drop" then
		if type(payload) == "string" and #payload <= 16 and Net.isInt(count, 1, 30) then
			local entry = DevEconomy.byCode[payload]
			local taken = entry ~= nil and Service.giveItem(player, entry.def.id, count, action == "drop")
			reply(
				player,
				if taken then "ok" elseif not DataService.isTestSession(player) then "test_only" else "unavailable"
			)
		end
	elseif action == "apply" then
		if type(payload) ~= "string" or #payload > DevEconomy.maxJson then
			reply(player, "invalid")
			return
		end
		local ok, raw = pcall(HttpService.JSONDecode, HttpService, payload)
		local draft = if ok then DevEconomy.clean(raw) else nil
		if not draft then
			reply(player, "invalid")
			return
		end
		DevEconomy.apply(draft)
		broadcast()
		reply(player, "ok")
	elseif (action == "set" or action == "set_weight") and type(payload) == "string" and type(count) == "number" then
		local current = DevEconomy.get()
		local nextDraft = table.clone(current)
		nextDraft.rieng = table.clone(current.rieng)
		if
			action == "set"
			and (payload == "phanST" or payload == "phanTien" or payload == "phanTheoThe" or payload == "nhan")
		then
			nextDraft[payload] = count
		elseif DevEconomy.byCode[payload] then
			local edit = table.clone(nextDraft.rieng[payload] or {})
			if action == "set_weight" then
				edit.kg = count
			else
				edit.v = count
			end
			nextDraft.rieng[payload] = edit
		else
			return
		end
		local clean = DevEconomy.clean(nextDraft)
		if clean then
			enabled = true
			DevEconomy.apply(clean, true)
			broadcast()
		else
			reply(player, "invalid")
		end
	elseif action == "set_part" and type(payload) == "string" and #payload <= 30 and Net.isInt(count, 0, 100) then
		local code, field, indexText = string.match(payload, "^([^:]+):([a-z]+):(%d+)$")
		local index = if indexText then tonumber(indexText) else nil
		local rule = if code then DevEconomy.tradeFor(code) else nil
		local parts = if rule and field == "che"
			then rule.recipe
			elseif rule and field == "thao" then rule.salvage
			else nil
		if not code or not parts or not index or not parts[index] or not DevEconomy.byCode[code] then
			return
		end
		local nextDraft = table.clone(DevEconomy.get())
		nextDraft.rieng = table.clone(nextDraft.rieng)
		local edit = table.clone(nextDraft.rieng[code] or {})
		local existing = if field == "che" then edit.che else edit.thao
		local quantities: { number } = {}
		for slot, part in parts :: { DevEconomy.Part } do
			quantities[slot] = if existing then (existing :: { number })[slot] else part.count
		end
		quantities[index] = count
		if field == "che" then
			edit.che = quantities
		else
			edit.thao = quantities
		end
		nextDraft.rieng[code] = edit
		local clean = DevEconomy.clean(nextDraft)
		if clean then
			DevEconomy.apply(clean)
			broadcast()
		end
	elseif action == "enable" and (payload == "on" or payload == "off") then
		enabled = payload == "on"
		DevEconomy.apply(DevEconomy.get(), enabled)
		broadcast()
	elseif action == "reset" then
		selected = 0
		DevEconomy.apply({ rieng = {} })
		broadcast()
		reply(player, "ok")
	elseif action == "select" and Net.isInt(count, 1, MAX_PRESETS) then
		local draft = presets[tostring(count)]
		if draft then
			selected = count
			DevEconomy.apply(draft)
			broadcast()
		end
	elseif action == "save" or action == "new" then
		savePreset(player, action == "new")
	end
end

function Service.setField(player: Player, field: Schema.Field, value: number)
	onCommand(player, field.action, field.target, value)
end

function Service:Start()
	if not inDev then
		return
	end
	Net.on("DevItems", onCommand)
	if not studio then
		local ok, problem = pcall(function()
			local target = DataStoreService:GetDataStore(STORE)
			local saved = target:GetAsync(KEY)
			if saved == nil or (type(saved) == "table" and saved.baseline == baseline) then
				presets = cleanPresets(if saved then saved.presets else nil)
				store = target
			else
				Log.warn("Menu DEV: bản lưu kinh tế khác cấu hình gốc, phiên này chỉ xuất Diff.")
			end
		end)
		if not ok then
			Log.warn(`Không tải được bộ số vật phẩm Dev: {problem}`)
		end
	end
	ready = true
	broadcast()
end

return Service
