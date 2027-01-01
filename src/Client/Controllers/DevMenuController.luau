--!strict
-- Một menu F4 cho cả ba phần. GunTuningController mở quyền từ trạng thái server.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DevEconomy = require(ReplicatedStorage.Shared.Util.DevEconomy)
local InputActions = require(ReplicatedStorage.Shared.Util.InputActions)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Places = require(ReplicatedStorage.Shared.Config.Places)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Travel = require(ReplicatedStorage.Shared.Util.Travel)

local DevMenu = require(script.Parent.Parent.UI.DevMenu)
local MiniHud = require(script.Parent.Parent.UI.DevMiniHud)
local ConfigPanel = require(script.Parent.Parent.UI.DevConfigPanel)
local Bits = require(script.Parent.Parent.UI.DevBits)
local Schema = require(ReplicatedStorage.Shared.Config.DevSchema)
local Panels = require(script.Parent.Parent.UI.DevItemPanels)

local Controller = {}
local menu: DevMenu.Menu? = nil
local inDev = Travel.isDev(Places, game.PlaceId, RunService:IsStudio())
local view: Panels.View = { ready = false, canSave = false, slots = {}, selected = 0, enabled = true }

local live: ConfigPanel.View = { diff = {}, revision = -1, item = "M5" }
local warning: Frame? = nil
local warningLabel: TextLabel? = nil
local lightOriginal: number? = nil

local function config(action: string, key: string?, value: number?, revision: number?)
	Net.event("DevConfigCommand"):FireServer(action, key, value, revision)
end

local clearPending = false

local function quick(action: string, token: string?)
	if action == "ask_clear" or action == "clear" then
		clearPending = true
		live.clearResult = nil
	end
	Net.event("DevQuick"):FireServer(action, token)
end

local function refreshWarning()
	local count = 0
	for _ in live.diff do
		count += 1
	end
	if warning and warningLabel then
		warning.Visible = count > 0
		warningLabel.Text = Text.get("dev.override", { count = count })
	end
end

Players.LocalPlayer.CharacterRemoving:Connect(function()
	if lightOriginal then
		Lighting.ClockTime = lightOriginal
		lightOriginal = nil
	end
end)

local function makeWarning()
	local layer = Instance.new("ScreenGui")
	layer.AutoLocalize = false -- chữ đã dịch qua Text.get
	layer.Name = "DevOverride"
	layer.ResetOnSpawn = false
	layer.DisplayOrder = 80
	layer.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	layer.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local row = Bits.row("OverrideRow", 1, 5, false, layer)
	row.Position = UDim2.fromOffset(8, 4)
	row.Active = false
	local label = Instance.new("TextLabel")
	label.Font = Enum.Font.BuilderSansBold
	label.BackgroundColor3 = Color3.fromRGB(47, 36, 25)
	label.TextColor3 = Color3.fromRGB(255, 201, 134)
	label.TextSize = 14
	label.Size = UDim2.fromOffset(223, 38)
	label.TextWrapped = true
	label.Active = false
	label.Parent = row
	Bits.chip({
		name = "DisableAll",
		key = "dev.disable_all",
		order = 2,
		parent = row,
		height = 38,
		onPress = function()
			config("disable", nil, nil, live.revision)
		end,
	})
	warning, warningLabel = row, label
	refreshWarning()
end

local function send(action: string, payload: string?, count: number?)
	Net.event("DevItems"):FireServer(action, payload, count)
end

function Controller.authorize(guns: DevMenu.Section, onOpen: () -> ()): DevMenu.Menu
	if menu then
		return menu
	end
	local made = DevMenu.create(onOpen)
	menu = made
	local function applyField(field: Schema.Field, value: number, revision: number)
		config("set", field.key, value, revision)
	end
	local hud = MiniHud.create(live, applyField)
	Net.event("DevCombatTelemetry").OnClientEvent:Connect(hud.hit)
	Net.event("DevQuickState").OnClientEvent:Connect(function(result)
		if result == "telemetry_on" or result == "telemetry_off" then
			hud.setTelemetry(result == "telemetry_on")
		end
	end)
	made.addSection({
		key = "items",
		titleKey = "dev.items",
		build = function(host)
			return Panels.items(host, send, view, function(code)
				live.item = code
				live.itemRequest = (live.itemRequest or 0) + 1
				made.select("tune")
				made.refresh()
			end, function()
				quick("ask_clear")
			end, function(parent)
				return ConfigPanel.clearRow(parent, live, quick)
			end, function(key)
				quick("loadout", key)
			end)
		end,
	})
	made.addSection({
		key = "tune",
		titleKey = "dev.tune_values",
		build = function(host)
			return ConfigPanel.tune(host, live, applyField, quick, {
				guns,
				{
					key = "economy",
					titleKey = "dev.economy",
					build = function(legacyHost)
						return Panels.economy(legacyHost, send, view)
					end,
				},
			}, hud.toggle)
		end,
	})
	made.addSection({
		key = "quick",
		titleKey = "dev.quick_tab",
		build = function(host)
			return ConfigPanel.quick(host, live, quick, function()
				if lightOriginal then
					Lighting.ClockTime = lightOriginal
					lightOriginal = nil
					live.result = "light_off"
				else
					lightOriginal = Lighting.ClockTime
					Lighting.ClockTime = 0
					live.result = "light_on"
				end
				made.refresh()
			end)
		end,
	})
	made.addSection({
		key = "saves",
		titleKey = "dev.saves_tab",
		build = function(host)
			return ConfigPanel.saves(host, live, function()
				config("disable", nil, nil, live.revision)
			end, function(action, payload)
				config(action, payload, nil, live.revision)
			end)
		end,
	})
	makeWarning()
	config("hello")
	InputActions.bind("dev_menu", function(state)
		if state == "begin" and not UserInputService:GetFocusedTextBox() then
			made.setOpen(not made.isOpen())
		end
	end)
	Text.onLanguageChanged(function()
		made.refresh()
		refreshWarning()
	end)
	return made
end

function Controller:Init() end

function Controller:Start()
	if not inDev then
		return
	end
	Net.event("DevConfigState").OnClientEvent:Connect(function(diff, revision)
		if revision >= live.revision then
			live.diff, live.revision = diff, revision
			refreshWarning()
			if menu then
				menu.refresh()
			end
		end
	end)
	Net.event("DevQuickState").OnClientEvent:Connect(function(result, token, count)
		if
			clearPending
			and (
				result == "confirm"
				or result == "ok"
				or result == "protected"
				or result == "test_only"
				or result == "unavailable"
			)
		then
			clearPending = false
			live.clearToken, live.clearCount = token, count
			live.clearResult = if result == "confirm" then nil else result
		else
			live.result = result
		end
		if menu then
			menu.refresh()
		end
	end)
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
