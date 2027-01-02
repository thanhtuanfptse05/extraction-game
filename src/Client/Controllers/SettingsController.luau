--!strict
-- Controller & khung tối giản màn Cài đặt GĐ6.4 (D-027, D-061, CX-025).
-- Lưu bền vững vào Profile.data.settings qua SettingsSave/SettingsState; áp ngay độ nhạy, 4 kênh âm lượng,
-- đổi phím PC, ngôn ngữ en/vi, công tắc HUD và Hỗ trợ ngắm ĐT.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local SettingsConfig = require(ReplicatedStorage.Shared.Config.Settings)
local InputActions = require(ReplicatedStorage.Shared.View.InputActions)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Settings = require(ReplicatedStorage.Shared.Systems.Settings)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local AudioController = require(script.Parent.AudioController)
local CameraController = require(script.Parent.CameraController)
local KeyboardController = require(script.Parent.KeyboardController)
local InputMode = require(script.Parent.Parent.UI.InputMode)
local U = require(script.Parent.Parent.UI.UIComponents)
local P = require(script.Parent.Parent.UI.UITheme).Palette
local Theme = require(script.Parent.Parent.UI.Theme)
local TopbarGap = require(script.Parent.Parent.UI.TopbarGap)
local UIState = require(script.Parent.Parent.UI.UIState)

local actionKeys: { [string]: string } = {
	reload = "settings.action_reload",
	crouch = "settings.action_crouch",
	interact = "settings.action_interact",
	bag = "settings.action_bag",
	map = "settings.action_map",
	ping = "settings.action_ping",
	settings = "settings.action_settings",
	fire_mode = "settings.action_fire_mode",
	ammo_tier = "settings.action_ammo_tier",
}
local SettingsController = {}

local current: Settings.PlayerSettings = Settings.defaults()
local listeners: { (Settings.PlayerSettings) -> () } = {}

function SettingsController.get(): Settings.PlayerSettings
	return current
end

function SettingsController.onChanged(cb: (Settings.PlayerSettings) -> ())
	table.insert(listeners, cb)
end

local function applyAll(s: Settings.PlayerSettings)
	current = s
	CameraController.setSensitivity(s.sensitivity, s.aimSensitivity)
	CameraController.setAimAssistEnabled(s.aimAssist)
	AudioController.setVolumes(s.volumeSfx, s.volumeAmbient, s.volumeUi, s.volumeMusic)
	KeyboardController.setOverrides(s.keybinds)
	Text.setLanguage(if s.language == "auto" then nil else s.language)
	for _, cb in listeners do
		task.spawn(cb, current)
	end
end

function SettingsController:Start()
	local player = Players.LocalPlayer :: Player
	local playerGui = player:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "SettingsHud"
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false
	gui.DisplayOrder = 40
	gui.Parent = playerGui

	-- Nút mở Cài đặt trên HUD (trên PC kèm ghi chú phím [O])
	local openBtn = Instance.new("TextButton")
	openBtn.Name = "SettingsBtn"
	openBtn.AnchorPoint = Vector2.new(1, 0)
	openBtn.Position = UDim2.new(1, -134, 0, 12)
	openBtn.Size = UDim2.fromOffset(118, 30)
	openBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 52)
	openBtn.BorderSizePixel = 0
	openBtn.Font = Enum.Font.BuilderSansBold
	openBtn.TextSize = 12
	openBtn.TextColor3 = Color3.fromRGB(245, 245, 240)
	openBtn.Text = ""
	openBtn.Parent = gui
	local function refreshButton()
		openBtn.Visible = not InputMode.touchOnly() and not UIState.anyOpen()
	end
	UIState.onChanged(refreshButton)
	refreshButton()
	local openCorner = Instance.new("UICorner")
	openCorner.CornerRadius = UDim.new(0, 6)
	openCorner.Parent = openBtn

	-- Cài đặt
	local backdrop = Instance.new("Frame")
	backdrop.Name = "SettingsBackdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	backdrop.BackgroundTransparency = 0.35
	backdrop.BorderSizePixel = 0
	backdrop.Active = true
	backdrop.Visible = false
	backdrop.Parent = gui
	Theme.freeMouse(backdrop)

	local panel = Instance.new("Frame")
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.new(1, -24, 1, -24)
	local limits = Instance.new("UISizeConstraint")
	limits.MaxSize = Vector2.new(540, 480)
	limits.Parent = panel
	panel.BackgroundTransparency = 1
	panel.BorderSizePixel = 0
	panel.Parent = backdrop
	local backing = Instance.new("Frame")
	backing.Name = "Shell"
	backing.BackgroundTransparency = 1
	backing.ZIndex = 0
	backing.Size = UDim2.fromScale(1, 1)
	backing.Parent = panel
	local function fit()
		local size = panel.AbsoluteSize
		if size.X < 100 or size.Y < 120 then
			return
		end
		backing:ClearAllChildren()
		U.Window(backing, math.round(size.X), math.round(size.Y), 44, true)
	end
	panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	local function outline(button: TextButton)
		if not button:FindFirstChildOfClass("UICorner") then
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 6)
			corner.Parent = button
		end
		local rim = Instance.new("UIStroke")
		rim.Color = P.InkBorder
		rim.Thickness = 1.5
		rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		rim.Parent = button
	end
	outline(openBtn)
	local title = Instance.new("TextLabel")
	title.Position = UDim2.fromOffset(18, 26)
	title.Size = UDim2.fromOffset(220, 28)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.BuilderSansBold
	title.TextSize = 18
	title.TextColor3 = Color3.fromRGB(245, 245, 240)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = ""
	title.Parent = panel
	TopbarGap.avoid(title)

	local closeBtn = Instance.new("TextButton")
	closeBtn.AnchorPoint = Vector2.new(1, 0)
	closeBtn.Position = UDim2.new(1, -16, 0, 22)
	closeBtn.Size = UDim2.fromOffset(84, 36)
	closeBtn.BackgroundColor3 = Color3.fromRGB(201, 55, 55)
	closeBtn.BorderSizePixel = 0
	closeBtn.Font = Enum.Font.BuilderSansBold
	closeBtn.TextSize = 12
	closeBtn.TextColor3 = Color3.fromRGB(245, 245, 240)
	closeBtn.Text = ""
	closeBtn.Parent = panel
	local cCorner = Instance.new("UICorner")
	cCorner.CornerRadius = UDim.new(0, 6)
	cCorner.Parent = closeBtn
	outline(closeBtn)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Position = UDim2.fromOffset(18, 80)
	scroll.Size = UDim2.new(1, -36, 1, -146)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.fromOffset(0, 0)
	scroll.ScrollBarThickness = 6
	scroll.Parent = panel

	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 6)
	list.Parent = scroll

	local resetBtn = Instance.new("TextButton")
	resetBtn.AnchorPoint = Vector2.new(0, 1)
	resetBtn.Position = UDim2.new(0, 18, 1, -16)
	resetBtn.Size = UDim2.fromOffset(160, 40)
	resetBtn.BackgroundColor3 = Color3.new(1, 1, 1)
	resetBtn.BorderSizePixel = 0
	resetBtn.Font = Enum.Font.BuilderSansBold
	resetBtn.TextSize = 12
	resetBtn.TextColor3 = P.TextDark
	resetBtn.Text = ""
	resetBtn.Parent = panel
	local rCorner = Instance.new("UICorner")
	rCorner.CornerRadius = UDim.new(0, 6)
	rCorner.Parent = resetBtn
	outline(resetBtn)

	local open = false
	local listeningAction: string? = nil

	local pending: thread? = nil
	local function save(nextSettings: Settings.PlayerSettings)
		local clean = Settings.sanitize(nextSettings)
		applyAll(clean)
		if pending then
			task.cancel(pending)
		end
		pending = task.delay(0.28, function()
			pending = nil
			Net.event("SettingsSave"):FireServer(clean)
		end)
	end

	local render: () -> ()
	local setOpen: (boolean) -> ()
	local Surface = require(script.Parent.Parent.UI.Touch.Surface)
	SettingsController.onChanged(function(v)
		Surface.setProfiles(v.hud)
	end)
	Surface.setProfiles(current.hud)

	local function addStepper(order: number, labelText: string, onDelta: (number) -> ())
		local row = Instance.new("Frame")
		row.LayoutOrder = order
		row.Size = UDim2.new(1, -8, 0, 44)
		row.BackgroundColor3 = Color3.fromHex("E1DDD1")
		row.BorderSizePixel = 0
		row.Parent = scroll
		local rc = Instance.new("UICorner")
		rc.CornerRadius = UDim.new(0, 5)
		rc.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.Size = UDim2.new(1, -118, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.BuilderSansBold
		lbl.TextSize = 12
		lbl.TextColor3 = P.TextDark
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Text = labelText
		lbl.Parent = row

		local minus = Instance.new("TextButton")
		minus.AnchorPoint = Vector2.new(1, 0.5)
		minus.Position = UDim2.new(1, -56, 0.5, 0)
		minus.Size = UDim2.fromOffset(44, 36)
		minus.BackgroundColor3 = Color3.new(1, 1, 1)
		minus.BorderSizePixel = 0
		minus.Font = Enum.Font.BuilderSansBold
		minus.TextSize = 15
		minus.TextColor3 = P.TextDark
		minus.Text = "−"
		outline(minus)
		minus.Parent = row
		minus.Activated:Connect(function()
			onDelta(-1)
		end)

		local plus = Instance.new("TextButton")
		plus.AnchorPoint = Vector2.new(1, 0.5)
		plus.Position = UDim2.new(1, -6, 0.5, 0)
		plus.Size = UDim2.fromOffset(44, 36)
		plus.BackgroundColor3 = Color3.new(1, 1, 1)
		plus.BorderSizePixel = 0
		plus.Font = Enum.Font.BuilderSansBold
		plus.TextSize = 15
		plus.TextColor3 = P.TextDark
		plus.Text = "+"
		outline(plus)
		plus.Parent = row
		plus.Activated:Connect(function()
			onDelta(1)
		end)
	end

	local function addToggle(order: number, labelText: string, value: boolean, onToggle: () -> ())
		local row = Instance.new("Frame")
		row.LayoutOrder = order
		row.Size = UDim2.new(1, -8, 0, 44)
		row.BackgroundColor3 = Color3.fromHex("E1DDD1")
		row.BorderSizePixel = 0
		row.Parent = scroll
		local rc = Instance.new("UICorner")
		rc.CornerRadius = UDim.new(0, 5)
		rc.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.Size = UDim2.new(1, -118, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.BuilderSansBold
		lbl.TextSize = 12
		lbl.TextColor3 = P.TextDark
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Text = labelText
		lbl.Parent = row

		local btn = Instance.new("TextButton")
		btn.AnchorPoint = Vector2.new(1, 0.5)
		btn.Position = UDim2.new(1, -6, 0.5, 0)
		btn.Size = UDim2.fromOffset(94, 36)
		btn.BackgroundColor3 = if value then Color3.fromRGB(47, 138, 86) else Color3.fromRGB(110, 62, 62)
		btn.BorderSizePixel = 0
		btn.Font = Enum.Font.BuilderSansBold
		btn.TextSize = 11
		btn.TextColor3 = Color3.fromRGB(245, 245, 240)
		btn.Text = Text.get(if value then "settings.on" else "settings.off")
		outline(btn)
		btn.Parent = row
		btn.Activated:Connect(onToggle)
	end

	render = function()
		local key = KeyboardController.keyFor("settings")
		openBtn.Text = if InputMode.touchOnly()
			then Text.get("settings.button")
			else Text.get("settings.button_pc", { key = key })
		title.Text = Text.get("settings.title")
		closeBtn.Text = Text.get("settings.close")
		resetBtn.Text = Text.get("settings.reset")

		if not open then
			return
		end
		for _, child in scroll:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end

		local s = current
		local order = 1
		if InputMode.touchOnly() then
			local customize = Instance.new("TextButton")
			customize.Name = "CustomizeHUD"
			customize.Size = UDim2.new(1, -6, 0, 46)
			customize.LayoutOrder = 0
			customize.Text = Text.get("mobilehud.customize")
			customize.Font = Enum.Font.BuilderSansBold
			customize.TextSize = 15
			customize.BackgroundColor3 = Color3.fromHex("FFCA68")
			customize.TextColor3 = Color3.fromHex("182230")
			customize.Parent = scroll
			outline(customize)
			customize.Activated:Connect(function()
				setOpen(false)
				require(script.Parent.Parent.UI.Touch.Editor).open(function(profiles)
					local copy = table.clone(current)
					copy.hud = profiles
					save(copy)
				end, current.hud)
			end)
		end
		addStepper(order, Text.get("settings.sens", { val = string.format("%.1f", s.sensitivity) }), function(d)
			local copy = table.clone(s)
			copy.sensitivity += d * 0.1
			save(copy)
			render()
		end)
		order += 1
		addStepper(order, Text.get("settings.aim_sens", { val = string.format("%.1f", s.aimSensitivity) }), function(d)
			local copy = table.clone(s)
			copy.aimSensitivity += d * 0.1
			save(copy)
			render()
		end)
		order += 1
		addStepper(
			order,
			Text.get("settings.vol_sfx", { val = Text.number(math.floor(s.volumeSfx * 100 + 0.5)) }),
			function(d)
				local copy = table.clone(s)
				copy.volumeSfx += d * 0.1
				save(copy)
				render()
			end
		)
		order += 1
		addStepper(
			order,
			Text.get("settings.vol_ambient", { val = Text.number(math.floor(s.volumeAmbient * 100 + 0.5)) }),
			function(d)
				local copy = table.clone(s)
				copy.volumeAmbient += d * 0.1
				save(copy)
				render()
			end
		)
		order += 1
		addStepper(
			order,
			Text.get("settings.vol_ui", { val = Text.number(math.floor(s.volumeUi * 100 + 0.5)) }),
			function(d)
				local copy = table.clone(s)
				copy.volumeUi += d * 0.1
				save(copy)
				render()
			end
		)
		order += 1
		addStepper(
			order,
			Text.get("settings.vol_music", { val = Text.number(math.floor(s.volumeMusic * 100 + 0.5)) }),
			function(d)
				local copy = table.clone(s)
				copy.volumeMusic += d * 0.1
				save(copy)
				render()
			end
		)
		order += 1
		addToggle(order, Text.get("settings.damage_numbers"), s.showDamageNumbers, function()
			local copy = table.clone(s)
			copy.showDamageNumbers = not copy.showDamageNumbers
			save(copy)
			render()
		end)
		order += 1
		addToggle(order, Text.get("settings.damage_indicator"), s.showDamageIndicator, function()
			local copy = table.clone(s)
			copy.showDamageIndicator = not copy.showDamageIndicator
			save(copy)
			render()
		end)
		order += 1
		addToggle(order, Text.get("settings.sound_compass"), s.showSoundCompass, function()
			local copy = table.clone(s)
			copy.showSoundCompass = not copy.showSoundCompass
			save(copy)
			render()
		end)
		order += 1
		addToggle(order, Text.get("settings.aim_assist"), s.aimAssist, function()
			local copy = table.clone(s)
			copy.aimAssist = not copy.aimAssist
			save(copy)
			render()
		end)
		order += 1

		-- Nút chuyển ngôn ngữ en/vi
		local langBtn = Instance.new("TextButton")
		langBtn.LayoutOrder = order
		langBtn.Size = UDim2.new(1, -8, 0, 44)
		langBtn.BackgroundColor3 = P.BtnSecondary
		langBtn.BorderSizePixel = 0
		langBtn.Font = Enum.Font.BuilderSansBold
		langBtn.TextSize = 12
		langBtn.TextColor3 = P.TextDark
		langBtn.Text = Text.get(
			"settings.language",
			{ lang = if s.language == "auto" then Text.get("settings.auto") else string.upper(s.language) }
		)
		outline(langBtn)
		langBtn.Parent = scroll
		langBtn.Activated:Connect(function()
			local copy = table.clone(s)
			copy.language = if s.language == "en" then "vi" elseif s.language == "vi" then "auto" else "en"
			save(copy)
			render()
		end)
		order += 1

		-- Đổi phím trên PC
		if not InputMode.touchOnly() then
			for _, action in SettingsConfig.rebindable do
				local kbBtn = Instance.new("TextButton")
				kbBtn.LayoutOrder = order
				kbBtn.Size = UDim2.new(1, -8, 0, 40)
				kbBtn.BackgroundColor3 = if listeningAction == action
					then Color3.fromRGB(201, 143, 20)
					else Color3.fromHex("E1DDD1")
				kbBtn.BorderSizePixel = 0
				kbBtn.Font = Enum.Font.BuilderSansBold
				kbBtn.TextSize = 11
				kbBtn.TextColor3 = Color3.fromRGB(245, 245, 240)
				kbBtn.Text = if listeningAction == action
					then Text.get("settings.keybind_listen")
					else Text.get("settings.keybind_row", {
						action = Text.get(actionKeys[action]),
						key = KeyboardController.keyFor(action),
					})
				outline(kbBtn)
				kbBtn.Parent = scroll
				kbBtn.Activated:Connect(function()
					listeningAction = action
					render()
				end)
				order += 1
			end
		end
	end

	setOpen = function(value: boolean)
		if open == value then
			return
		end
		if value and UIState.anyOpenExcept({ "settings" }) then
			return
		end
		open = value
		listeningAction = nil
		backdrop.Visible = open
		UIState.set("settings", open)
		render()
	end

	UIState.onYield(function()
		setOpen(false)
	end)
	openBtn.Activated:Connect(function()
		setOpen(not open)
	end)
	closeBtn.Activated:Connect(function()
		setOpen(false)
	end)
	resetBtn.Activated:Connect(function()
		save(Settings.defaults())
		render()
	end)
	GuiService.MenuOpened:Connect(function()
		setOpen(false)
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, _processed: boolean)
		if listeningAction and input.UserInputType == Enum.UserInputType.Keyboard then
			local action = listeningAction
			listeningAction = nil
			if input.KeyCode ~= Enum.KeyCode.Escape then
				local copy = table.clone(current)
				copy.keybinds = table.clone(current.keybinds)
				copy.keybinds[action] = input.KeyCode.Name
				save(copy)
			end
			render()
		end
	end)

	InputActions.bind("settings", function(state: string): boolean
		if state ~= "begin" then
			return false
		end
		setOpen(not open)
		return true
	end)

	Net.event("SettingsState").OnClientEvent:Connect(function(s: Settings.PlayerSettings)
		if pending then
			return
		end
		applyAll(Settings.sanitize(s))
		render()
	end)

	InputMode.onChanged(function()
		refreshButton()
		render()
	end)
	Text.onLanguageChanged(render)
	render()
end

return SettingsController
