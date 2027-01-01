--!strict
-- Dòng chờ khi ngồi một mình ở bàn giao dịch (bản vẽ GD4-ghe-giao-dich.png khung 2): giữa mép trên, nền tối, chữ trắng,
-- "Đang chờ người ngồi đối diện [F] Đứng dậy". Máy chỉ có cảm ứng: bỏ phần phím, nút tương tác làm việc đó.

local Players = game:GetService("Players")

local ChatSpace = require(script.Parent.ChatSpace)
local InputMode = require(script.Parent.InputMode)
local KeyLabel = require(script.Parent.KeyLabel)
local Label = require(script.Parent.Kit.Label)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)

local BACK = Color3.fromHex("2C323D")
local RIM = Color3.fromHex("151E29")
local LIGHT = Color3.fromHex("F5F5F0")
local TOP = 18
local BELOW_CHAT = 8
-- Cảm ứng: khung hẹp, chữ nhỏ và tự xuống dòng, để chừa chỗ cho nút Đứng dậy bên phải kể cả với ngôn ngữ dài.
local TOUCH_TEXT_WIDTH = 210
local TOUCH_TEXT_SIZE = 13

export type Chip = { setVisible: (boolean) -> () }

return function(): Chip
	local gui = Instance.new("ScreenGui")
	gui.Name = "SeatHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 13
	gui.Enabled = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	local scale = Scale.attach(gui)

	local body = Instance.new("Frame")
	body.Name = "Waiting"
	body.AnchorPoint = Vector2.new(0.5, 0)
	body.Size = UDim2.fromOffset(0, 42)
	body.AutomaticSize = Enum.AutomaticSize.XY
	body.BackgroundColor3 = BACK
	body.BackgroundTransparency = 0.07
	body.BorderSizePixel = 0
	body.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 9)
	corner.Parent = body
	local rim = Instance.new("UIStroke")
	rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	rim.Color = RIM
	rim.Thickness = 2
	rim.Parent = body
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 14)
	pad.PaddingRight = UDim.new(0, 14)
	pad.Parent = body
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 10)
	list.Parent = body

	local waiting =
		Label.create({ name = "Text", style = "count", color = LIGHT, key = "trade.seat.waiting", parent = body })
	waiting.instance.LayoutOrder = 1
	local textSize = waiting.instance.TextSize
	local limit = Instance.new("UISizeConstraint")
	limit.Parent = waiting.instance

	local key = Instance.new("Frame")
	key.Name = "Key"
	key.LayoutOrder = 2
	key.Size = UDim2.fromOffset(28, 28)
	key.AutomaticSize = Enum.AutomaticSize.X
	key.BackgroundColor3 = Color3.new(1, 1, 1)
	key.BorderSizePixel = 0
	key.Parent = body
	local keyCorner = Instance.new("UICorner")
	keyCorner.CornerRadius = UDim.new(0, 6)
	keyCorner.Parent = key
	local keyRim = Instance.new("UIStroke")
	keyRim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	keyRim.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	keyRim.Color = Color3.fromHex(Tokens.color.outline)
	keyRim.Thickness = 2
	keyRim.Parent = key
	local letter = Label.create({
		name = "Text",
		style = "stat",
		color = Color3.fromHex("111111"),
		xAlign = Enum.TextXAlignment.Center,
		parent = key,
	})
	letter.instance.Size = UDim2.fromScale(1, 1)
	letter.instance.AutomaticSize = Enum.AutomaticSize.None
	letter.setValue(KeyLabel(Enum.KeyCode.F))

	local stand =
		Label.create({ name = "Stand", style = "count", color = LIGHT, key = "trade.seat.stand", parent = body })
	stand.instance.LayoutOrder = 3

	local function layout()
		local touch = InputMode.touchOnly()
		key.Visible = not touch
		stand.instance.Visible = not touch
		waiting.instance.TextWrapped = touch
		waiting.instance.TextSize = if touch then TOUCH_TEXT_SIZE else textSize
		limit.MaxSize = Vector2.new(if touch then TOUCH_TEXT_WIDTH else math.huge, math.huge)
		local chat = ChatSpace.bottomIn(gui) / math.max(scale.Scale, 0.01)
		body.Position = UDim2.new(0.5, 0, 0, if chat > 0 then math.max(TOP, chat + BELOW_CHAT) else TOP)
	end
	layout()
	InputMode.onChanged(layout)
	ChatSpace.onChanged(layout)
	scale:GetPropertyChangedSignal("Scale"):Connect(layout)
	gui.Parent = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")

	return {
		setVisible = function(value: boolean)
			if value then
				layout()
			end
			gui.Enabled = value
		end,
	}
end
