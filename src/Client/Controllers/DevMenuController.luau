--!strict
-- Một menu F4 cho cả ba phần. GunTuningController mở quyền từ trạng thái server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DevEconomy = require(ReplicatedStorage.Shared.Util.DevEconomy)
local InputActions = require(ReplicatedStorage.Shared.Util.InputActions)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Places = require(ReplicatedStorage.Shared.Config.Places)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Travel = require(ReplicatedStorage.Shared.Util.Travel)

local DevMenu = require(script.Parent.Parent.UI.DevMenu)
local Panels = require(script.Parent.Parent.UI.DevItemPanels)

local Controller = {}
local menu: DevMenu.Menu? = nil
local inDev = Travel.isDev(Places, game.PlaceId, RunService:IsStudio())
local view: Panels.View = { ready = false, canSave = false, slots = {}, selected = 0, enabled = true }

local function send(action: string, payload: string?, count: number?)
	Net.event("DevItems"):FireServer(action, payload, count)
end

function Controller.authorize(guns: DevMenu.Section, onOpen: () -> ()): DevMenu.Menu
	if menu then
		return menu
	end
	local made = DevMenu.create(onOpen)
	menu = made
	made.addSection({
		key = "items",
		titleKey = "dev.items",
		build = function(host)
			return Panels.items(host, send, view)
		end,
	})
	made.addSection(guns)
	made.addSection({
		key = "economy",
		titleKey = "dev.economy",
		build = function(host)
			return Panels.economy(host, send, view)
		end,
	})
	InputActions.bind("dev_menu", function(state)
		if state == "begin" then
			made.setOpen(not made.isOpen())
		end
	end)
	Text.onLanguageChanged(made.refresh)
	return made
end

function Controller:Init()
	if inDev then
		Items.enableDevLoot()
	end
end

function Controller:Start()
	if not inDev then
		return
	end
	Net.event("DevEconomyState").OnClientEvent:Connect(function(raw, ready, canSave, slots, selected, enabled)
		local draft = DevEconomy.clean(raw)
		if draft then
			DevEconomy.apply(draft, enabled == true)
		end
		view.ready = ready == true
		view.canSave = canSave == true
		view.slots = slots
		view.selected = selected
		view.enabled = enabled == true
		if menu then
			menu.refresh()
		end
	end)
	Net.event("DevItemResult").OnClientEvent:Connect(function(result)
		view.result = result
		if menu then
			menu.refresh()
		end
	end)
	send("hello")
end

return Controller
