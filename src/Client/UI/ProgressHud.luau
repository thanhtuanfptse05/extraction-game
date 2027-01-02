--!strict
-- Thanh tiến trình dưới tâm ngắm khi lục đồ, dùng đồ, thay đạn (màn 1 của docs/design/ui-chang-a.png, bản vẽ
-- GĐ1.6-9e: một bảng dùng chung, việc nào cũng đi qua UI/ProgressState),
-- và gợi ý phím tương tác khi đứng gần rương hay đồ dưới đất.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InputActions = require(ReplicatedStorage.Shared.View.InputActions)
local KeyHint = require(ReplicatedStorage.Shared.View.KeyHint)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local CancelState = require(script.Parent.CancelState)
local ProgressState = require(script.Parent.ProgressState)
local InputMode = require(script.Parent.InputMode)
local RedButton = require(script.Parent.RedButton)
local Scale = require(script.Parent.Kit.Scale)
local Bar = require(script.Parent.Kit.Bar)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Theme = require(script.Parent.Theme)
local Tokens = require(script.Parent.Kit.Tokens)

local PANEL_WIDTH = 300
-- Điện thoại (bản vẽ GĐ1.6-9e, màn 844 x 390): bảng rộng 216, góc trên trái ở (300, 214), tức lệch tâm màn (-122, 19).
local PHONE_WIDTH = 216
local PHONE_OFFSET = Vector2.new(300 - 844 / 2, 214 - 390 / 2)
local CANCEL_SIZE = 44
local CANCEL_GAP = 8
local TIME_WIDTH = 64 -- chỗ cho "0,9 s" bên phải

export type Action = ProgressState.Action

export type Hud = {
	setAction: (Action?) -> (),
	setPrompt: (key: string?, textKey: string?, args: { [string]: any }?) -> (),
	tick: () -> (),
	-- Gỡ bảng (UI/HudSwap dựng lại khi đổi kiểu máy).
	destroy: () -> (),
}

local ProgressHud = {}

local function scaled(gui: ScreenGui)
	local scale = Instance.new("UIScale")
	scale.Parent = gui
	local function rescale()
		local camera = workspace.CurrentCamera
		local height = if camera then camera.ViewportSize.Y else 900
		scale.Scale = math.clamp(height / 900, 0.8, 1.5)
	end
	rescale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end
end

function ProgressHud.create(parent: Instance): Hud
	local gui = Instance.new("ScreenGui")
	gui.Name = "ProgressHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 11
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local touch = InputMode.touchOnly()
	if touch then
		Scale.attach(gui)
	else
		scaled(gui)
	end

	-- Bảng tiến độ và nút hủy cạnh nhau (bản vẽ GĐ1.6-9e): bảng giữ chỗ cũ dưới tâm ngắm, nút tròn đỏ bên phải.
	local width = if touch then PHONE_WIDTH else PANEL_WIDTH
	local row = Instance.new("Frame")
	row.Name = "ProgressRow"
	row.BackgroundTransparency = 1
	local defaultPosition = if touch
		then UDim2.new(0.5, PHONE_OFFSET.X, 0.5, PHONE_OFFSET.Y)
		else UDim2.new(0.5, -PANEL_WIDTH / 2, 0.5, 60)
	row.Size = UDim2.fromOffset(0, 0)
	row.AutomaticSize = Enum.AutomaticSize.XY
	row.Visible = false
	row.Parent = gui
	local rowList = Instance.new("UIListLayout")
	rowList.FillDirection = Enum.FillDirection.Horizontal
	rowList.VerticalAlignment = Enum.VerticalAlignment.Center
	rowList.SortOrder = Enum.SortOrder.LayoutOrder
	rowList.Padding = UDim.new(0, CANCEL_GAP)
	rowList.Parent = row

	-- Thanh tiến trình theo bản vẽ GĐ1.6 2b khung 3 (đã duyệt): khung kem của bộ khung UI, tên việc bên
	-- trái ("Đang mở · Thùng gỗ"), giây còn lại bên phải, thanh xanh lá bên dưới.
	local size = Tokens.size
	local panel = Instance.new("Frame")
	panel.Name = "Progress"
	panel.LayoutOrder = 1
	panel.Size = UDim2.fromOffset(width, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.Parent = row
	Panel.decorate(panel, size.cellCorner)
	local panelStroke = Instance.new("UIStroke")
	panelStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	panelStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	panelStroke.Color = Color3.fromHex(Tokens.color.outline)
	panelStroke.Thickness = size.stroke
	panelStroke.Parent = panel
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 8)
	padding.PaddingBottom = UDim.new(0, 10)
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingRight = UDim.new(0, 12)
	padding.Parent = panel
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 6)
	list.Parent = panel
	local top = Instance.new("Frame")
	top.Name = "Top"
	top.BackgroundTransparency = 1
	top.Size = UDim2.fromScale(1, 0)
	top.AutomaticSize = Enum.AutomaticSize.Y
	top.LayoutOrder = 1
	top.Parent = panel
	local label = Label.create({
		name = "Label",
		style = if touch then "tiny" else "small",
		bold = true,
		color = Color3.fromHex(Tokens.color.frameText),
		wrap = true,
		parent = top,
	})
	label.instance.AutomaticSize = Enum.AutomaticSize.Y
	label.instance.Size = UDim2.new(1, -TIME_WIDTH, 0, 0)
	local timeLabel = Label.create({
		name = "Time",
		style = if touch then "tiny" else "small",
		bold = true,
		color = Color3.fromHex(Tokens.color.frameText),
		xAlign = Enum.TextXAlignment.Right,
		parent = top,
	})
	timeLabel.instance.AnchorPoint = Vector2.new(1, 0)
	timeLabel.instance.Position = UDim2.fromScale(1, 0)
	local cancel = RedButton.create("Cancel", CANCEL_SIZE, KeyHint.inputFor("cancel"), row)
	cancel.instance.LayoutOrder = 2
	cancel.onClick(function()
		InputActions.trigger("cancel", "begin")
	end)

	local bar = Bar.create({
		name = "Bar",
		color = Color3.fromHex(Tokens.button.primary.bottom),
		height = 12,
		layoutOrder = 2,
		parent = panel,
	})

	-- Gợi ý phím
	local prompt = Theme.panelFrame("Prompt")
	prompt.AnchorPoint = Vector2.new(0.5, 0)
	prompt.Position = UDim2.new(0.5, 0, 0.5, 26)
	prompt.Size = UDim2.fromOffset(0, 26)
	prompt.AutomaticSize = Enum.AutomaticSize.X
	prompt.Visible = false
	prompt.Parent = gui
	local promptPadding = Instance.new("UIPadding")
	promptPadding.PaddingLeft = UDim.new(0, 4)
	promptPadding.PaddingRight = UDim.new(0, 10)
	promptPadding.Parent = prompt
	local promptList = Instance.new("UIListLayout")
	promptList.FillDirection = Enum.FillDirection.Horizontal
	promptList.VerticalAlignment = Enum.VerticalAlignment.Center
	promptList.Padding = UDim.new(0, 8)
	promptList.SortOrder = Enum.SortOrder.LayoutOrder
	promptList.Parent = prompt
	local keyBox = Instance.new("TextLabel")
	keyBox.Name = "Key"
	keyBox.LayoutOrder = 1
	keyBox.Size = UDim2.fromOffset(20, 20)
	keyBox.BackgroundColor3 = Theme.text
	keyBox.TextColor3 = Theme.panel
	keyBox.FontFace = Theme.font
	keyBox.TextSize = 12
	keyBox.Parent = prompt
	local keyCorner = Instance.new("UICorner")
	keyCorner.CornerRadius = UDim.new(0, 4)
	keyCorner.Parent = keyBox
	local promptLabel = Theme.label("Text", 12)
	promptLabel.LayoutOrder = 2
	promptLabel.AutomaticSize = Enum.AutomaticSize.X
	promptLabel.Size = UDim2.fromOffset(0, 26)
	promptLabel.TextWrapped = false
	promptLabel.Parent = prompt

	local promptState: { key: string?, textKey: string?, args: { [string]: any }? } = {}

	local function render()
		local current = ProgressState.current()
		row.Visible = current ~= nil
		row.Position = if current and current.labelKey == "bag.action.inspect"
			then UDim2.new(0.5, -(width + CANCEL_SIZE + CANCEL_GAP) / 2, 1, -64)
			else defaultPosition
		CancelState.set("progress", current ~= nil)
		if current then
			local elapsed = os.clock() - current.startedAt
			local left = math.max(0, current.duration - elapsed)
			label.setKey(current.labelKey, current.labelArgs)
			timeLabel.setKey("action.seconds_left", { seconds = Text.number(math.floor(left * 10 + 0.5) / 10) })
			bar.set(math.clamp(elapsed / current.duration, 0, 1))
		end
		local showPrompt = promptState.key ~= nil and promptState.textKey ~= nil and current == nil
		prompt.Visible = showPrompt
		if showPrompt then
			keyBox.Text = promptState.key :: string
			promptLabel.Text = Text.get(promptState.textKey :: string, promptState.args)
		end
	end

	Text.onLanguageChanged(render)
	local unsubscribe = ProgressState.onChanged(render)
	gui.Parent = parent

	return {
		setAction = function(newAction: Action?)
			ProgressState.set("action", newAction)
			render()
		end,
		setPrompt = function(key: string?, textKey: string?, args: { [string]: any }?)
			promptState = { key = key, textKey = textKey, args = args }
			render()
		end,
		tick = render,
		destroy = function()
			unsubscribe()
			gui:Destroy()
		end,
	}
end

return ProgressHud
