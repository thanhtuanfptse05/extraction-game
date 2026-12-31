--!strict
-- Màn sau trận (màn 4 của docs/design/ui-chang-a.png): nền đen, một dòng chữ lớn
-- (xanh lá khi rút thành công, đỏ khi chết), thời gian trận, số liệu gọn, một nút: vào trận mới
-- (một place, như chặng A) hoặc về căn cứ (game có hai place, GĐ0.5 đợt 2). Chỉ đổi chữ trên nút.
-- Kinh nghiệm chỉ chừa khung. Chữ qua bảng chuỗi; khung tự giãn theo độ dài chữ.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Raid = require(ReplicatedStorage.Shared.Util.Raid)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local T = require(script.Parent.UITheme)
local P = T.Palette
local U = require(script.Parent.UIComponents)
local Theme = require(script.Parent.Theme)

export type Screen = {
	show: (Types.RaidSummary?) -> (),
}

local CONTENT_WIDTH = 460
local ROW_HEIGHT = 40

local SummaryScreen = {}

local function row(parent: Instance, order: number): (TextLabel, TextLabel)
	local frame = Instance.new("Frame")
	frame.Name = `Row{order}`
	frame.LayoutOrder = order
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.Parent = parent
	local line = Instance.new("Frame")
	line.Name = "Line"
	line.AnchorPoint = Vector2.new(0, 1)
	line.Position = UDim2.fromScale(0, 1)
	-- 2 px: đường 1 px có thể biến mất khi UIScale thu nhỏ.
	line.Size = UDim2.new(1, 0, 0, 2)
	line.BackgroundColor3 = P.TrayWellBorder
	line.BackgroundTransparency = 0.85
	line.BorderSizePixel = 0
	line.Parent = frame
	local label = Theme.label("Label", 23, true)
	label.Size = UDim2.new(0.6, 0, 0, ROW_HEIGHT)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.TextColor3 = P.TextDark
	label.Parent = frame
	local value = Theme.label("Value", 23)
	value.AnchorPoint = Vector2.new(1, 0)
	value.Position = UDim2.fromScale(1, 0)
	value.TextColor3 = P.TextDark
	value.Size = UDim2.new(0.4, 0, 0, ROW_HEIGHT)
	value.AutomaticSize = Enum.AutomaticSize.Y
	value.TextXAlignment = Enum.TextXAlignment.Right
	value.Parent = frame
	return label, value
end

-- buttonKey: khóa chuỗi của chữ trên nút (mặc định "raid.new_raid").
function SummaryScreen.create(parent: Instance, onButton: () -> (), buttonKey: string?): Screen
	local labelKey = buttonKey or "raid.new_raid"
	local gui = Instance.new("ScreenGui")
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Name = "SummaryScreen"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 50
	gui.Enabled = false

	local background = Instance.new("Frame")
	background.Name = "Background"
	background.Size = UDim2.fromScale(1, 1)
	background.BackgroundColor3 = P.ChassisDark
	background.BackgroundTransparency = 0.36
	background.BorderSizePixel = 0
	background.Active = true -- chặn bấm xuyên xuống game
	background.Parent = gui

	Theme.freeMouse(background)

	local shell = Instance.new("Frame")
	shell.Name = "Summary"
	shell.Size = UDim2.fromOffset(540, 500)
	shell.AnchorPoint = Vector2.new(0.5, 0.5)
	shell.Position = UDim2.fromScale(0.5, 0.5)
	shell.BackgroundTransparency = 1
	shell.Parent = background
	local header, body = U.Window(shell, 540, 500, 54)
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.AnchorPoint = Vector2.new(0.5, 0.5)
	content.Position = UDim2.fromScale(0.5, 0.5)
	content.Size = UDim2.fromOffset(CONTENT_WIDTH, 0)
	content.AutomaticSize = Enum.AutomaticSize.Y
	content.BackgroundTransparency = 1
	content.Parent = body
	-- Co giãn phần nội dung (không co nền đen), giữ ở giữa màn hình.
	local scale = Instance.new("UIScale")
	scale.Parent = shell
	local function rescale()
		local camera = workspace.CurrentCamera
		local size = if camera then camera.ViewportSize else Vector2.new(1600, 900)
		scale.Scale = math.min(size.Y / 570, size.X / 600, 1.35)
	end
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.Padding = UDim.new(0, 6)
	list.Parent = content

	-- Chữ lớn: co lại khi bản dịch dài (tiếng Đức...) nhưng không nhỏ hơn 28.
	local title = Theme.label("Title", 56)
	title.LayoutOrder = 1
	title.Size = UDim2.new(1, -42, 1, 0)
	title.Position = UDim2.fromOffset(21, 0)
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.TextScaled = true
	title.Parent = header
	local titleSize = Instance.new("UITextSizeConstraint")
	titleSize.MaxTextSize = 34
	titleSize.MinTextSize = 28
	titleSize.Parent = title

	local note = Theme.label("Note", 20)
	note.LayoutOrder = 2
	note.Size = UDim2.new(1, 0, 0, 20)
	note.AutomaticSize = Enum.AutomaticSize.Y
	note.TextXAlignment = Enum.TextXAlignment.Center
	note.TextColor3 = P.BtnDanger
	note.Parent = content

	local duration = Theme.label("Duration", 22, true)
	duration.LayoutOrder = 3
	duration.Size = UDim2.new(1, 0, 0, 20)
	duration.AutomaticSize = Enum.AutomaticSize.Y
	duration.TextXAlignment = Enum.TextXAlignment.Center
	duration.TextColor3 = P.TextDark
	duration.Parent = content

	local gap = Instance.new("Frame")
	gap.Name = "Gap"
	gap.LayoutOrder = 4
	gap.BackgroundTransparency = 1
	gap.Size = UDim2.new(1, 0, 0, 40)
	gap.Parent = content

	local killsLabel, killsValue = row(content, 5)
	local valueLabel, valueValue = row(content, 6)
	local xpLabel, xpValue = row(content, 7)
	xpValue.FontFace = Theme.fontRegular

	local gap2 = gap:Clone()
	gap2.LayoutOrder = 8
	gap2.Size = UDim2.new(1, 0, 0, 38)
	gap2.Parent = content

	local button = Instance.new("TextButton")
	button.Name = "NewRaid"
	button.LayoutOrder = 9
	button.AutoButtonColor = true
	button.BackgroundColor3 = P.BtnConfirm
	button.BorderSizePixel = 0
	button.FontFace = Theme.font
	button.TextSize = 23
	button.TextColor3 = P.TextLight
	button.Size = UDim2.fromOffset(224, 64)
	button.AutomaticSize = Enum.AutomaticSize.X
	button.Parent = content
	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(0, T.Radius.Button)
	local rim = Instance.new("UIStroke")
	rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	rim.Color = P.InkBorder
	rim.Thickness = T.Stroke.Ink
	rim.Parent = button
	buttonCorner.Parent = button
	local buttonPadding = Instance.new("UIPadding")
	buttonPadding.PaddingLeft = UDim.new(0, 26)
	buttonPadding.PaddingRight = UDim.new(0, 26)
	buttonPadding.Parent = button

	local pressed = false
	button.Activated:Connect(function()
		if pressed then
			return
		end
		pressed = true
		onButton()
	end)

	local summary: Types.RaidSummary? = nil

	local function render()
		local s = summary
		gui.Enabled = s ~= nil
		if s == nil then
			return
		end
		local dead = s.outcome == "dead"
		title.Text = Text.get(if dead then "raid.dead_title" else "raid.extracted_title")
		title.TextColor3 = P.TextLight
		note.Visible = dead
		note.Text = Text.get("raid.dead_note")
		local minutes, seconds = Raid.clock(s.duration)
		duration.Text = Text.get("raid.duration", {
			time = Text.get("raid.clock", {
				minutes = Text.number(minutes),
				seconds = string.format("%02d", seconds),
			}),
		})
		killsLabel.Text = Text.get("raid.kills")
		killsValue.Text = Text.number(s.kills)
		valueLabel.Text = Text.get("raid.value")
		valueValue.Text = Text.number(s.value)
		xpLabel.Text = Text.get("raid.xp")
		xpValue.Text = if s.xp then Text.number(s.xp :: number) else Text.get("raid.xp_reserved")
		xpValue.TextColor3 = if s.xp then P.TextDark else P.TextMutedDark
		button.Text = Text.get(labelKey)
	end

	rescale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end
	Text.onLanguageChanged(render)
	gui.Parent = parent

	return {
		show = function(newSummary: Types.RaidSummary?)
			summary = newSummary
			pressed = false
			render()
		end,
	}
end

return SummaryScreen
