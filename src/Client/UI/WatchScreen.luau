--!strict
-- Xem góc nhìn đồng đội (bản vẽ GĐ3.1-5, Tuán duyệt 23/12).
--   * Bảng chọn giữa màn sau khi chết hay rút mà đồng đội còn trong trận: "Bạn đã chết" (đỏ) hay "Bạn đã rút" (xanh),
--     "{name} vẫn đang trong trận.", nút "Xem {name}" (phụ, xanh lam) và "Về căn cứ" (chính, xanh lá).
--   * Đang xem: thanh giữa mép trên "Đang xem {name}" kèm thanh máu người đó; giữa đáy dòng "Tổng kết của bạn hiện
--     khi bạn về căn cứ." và nút "Về căn cứ".
-- Mọi chữ qua khóa chuỗi; nút rộng theo chữ đã dịch.

local ChatSpace = require(script.Parent.ChatSpace)
local Bar = require(script.Parent.Kit.Bar)
local Button = require(script.Parent.Kit.Button)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Scale = require(script.Parent.Kit.Scale)
local Theme = require(script.Parent.Theme)
local Tokens = require(script.Parent.Kit.Tokens)

export type Screen = {
	showChoice: (outcome: "dead" | "extracted", name: string) -> (),
	showWatching: (name: string) -> (),
	setHealth: (fraction: number) -> (),
	hide: () -> (),
	onWatch: (() -> ()) -> (),
	onLeave: (() -> ()) -> (),
	destroy: () -> (),
}

local DARK_RED = Color3.fromRGB(198, 40, 40)
local DARK_GREEN = Color3.fromRGB(46, 125, 50)

local WatchScreen = {}

local function card(name: string, parent: Instance): Frame
	local size = Tokens.size
	local panel = Instance.new("Frame")
	panel.Name = name
	panel.Size = UDim2.fromOffset(0, 0)
	panel.AutomaticSize = Enum.AutomaticSize.XY
	panel.Parent = parent
	Panel.decorate(panel, size.cellCorner)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	stroke.Color = Color3.fromHex(Tokens.color.outline)
	stroke.Thickness = size.stroke
	stroke.Parent = panel
	return panel
end

local function padded(frame: Frame, top: number, side: number)
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, top)
	padding.PaddingBottom = UDim.new(0, top + 2)
	padding.PaddingLeft = UDim.new(0, side)
	padding.PaddingRight = UDim.new(0, side)
	padding.Parent = frame
end

local function list(frame: Instance, horizontal: boolean, gap: number)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, gap)
	layout.Parent = frame
end

function WatchScreen.create(parent: Instance): Screen
	local gui = Instance.new("ScreenGui")
	gui.Name = "WatchScreen"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 45
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Enabled = false
	Scale.attach(gui)

	-- Bảng chọn, trên nền tối mờ.
	local shade = Instance.new("Frame")
	shade.Name = "Shade"
	shade.Size = UDim2.fromScale(1, 1)
	shade.BackgroundColor3 = Color3.new(0, 0, 0)
	shade.BackgroundTransparency = 0.55
	shade.BorderSizePixel = 0
	shade.Active = true
	shade.Visible = false
	shade.Parent = gui
	Theme.freeMouse(shade)
	local choice = card("Choice", shade)
	choice.AnchorPoint = Vector2.new(0.5, 0.5)
	choice.Position = UDim2.fromScale(0.5, 0.45)
	padded(choice, 14, 18)
	list(choice, false, 8)
	local title =
		Label.create({ name = "Title", style = "display", xAlign = Enum.TextXAlignment.Center, parent = choice })
	title.instance.LayoutOrder = 1
	title.instance.AutomaticSize = Enum.AutomaticSize.XY
	local still = Label.create({
		name = "Still",
		style = "body",
		color = Color3.fromHex(Tokens.color.frameText),
		xAlign = Enum.TextXAlignment.Center,
		parent = choice,
	})
	still.instance.LayoutOrder = 2
	still.instance.AutomaticSize = Enum.AutomaticSize.XY
	local row = Instance.new("Frame")
	row.Name = "Buttons"
	row.BackgroundTransparency = 1
	row.Size = UDim2.fromOffset(0, 0)
	row.AutomaticSize = Enum.AutomaticSize.XY
	row.LayoutOrder = 3
	row.Parent = choice
	list(row, true, 12)
	local watchButton = Button.create({
		name = "Watch",
		variant = "secondary",
		key = "watch.watch",
		minWidth = 180,
		layoutOrder = 1,
		parent = row,
	})
	local leaveButton = Button.create({
		name = "Leave",
		variant = "primary",
		key = "watch.leave",
		minWidth = 180,
		layoutOrder = 2,
		parent = row,
	})

	-- Đang xem: thanh trên, nút dưới.
	local top = card("Watching", gui)
	top.AnchorPoint = Vector2.new(0.5, 0)
	local function placeTop()
		ChatSpace.below(gui, top, 16)
	end
	placeTop()
	ChatSpace.onChanged(placeTop)
	top.Visible = false
	padded(top, 6, 14)
	list(top, true, 10)
	local watching = Label.create({
		name = "Name",
		style = "small",
		bold = true,
		color = Color3.fromHex(Tokens.color.frameText),
		parent = top,
	})
	watching.instance.LayoutOrder = 1
	local health = Bar.create({
		name = "Health",
		color = Color3.fromHex(Tokens.bar.health),
		width = 70,
		height = 12,
		layoutOrder = 2,
		parent = top,
	})
	local bottom = Instance.new("Frame")
	bottom.Name = "Bottom"
	bottom.AnchorPoint = Vector2.new(0.5, 1)
	bottom.Position = UDim2.new(0.5, 0, 1, -24)
	bottom.Size = UDim2.fromOffset(0, 0)
	bottom.AutomaticSize = Enum.AutomaticSize.XY
	bottom.BackgroundTransparency = 1
	bottom.Visible = false
	bottom.Parent = gui
	Theme.freeMouse(bottom)
	list(bottom, false, 8)
	local note = Label.create({
		name = "Note",
		style = "small",
		key = "watch.note",
		outline = true,
		color = Color3.new(1, 1, 1),
		xAlign = Enum.TextXAlignment.Center,
		parent = bottom,
	})
	note.instance.LayoutOrder = 1
	note.instance.BackgroundColor3 = Color3.fromHex(Tokens.color.outline)
	note.instance.BackgroundTransparency = 0.12
	local inset = Instance.new("UIPadding")
	inset.PaddingTop = UDim.new(0, 5)
	inset.PaddingBottom = UDim.new(0, 5)
	inset.PaddingLeft = UDim.new(0, 10)
	inset.PaddingRight = UDim.new(0, 10)
	inset.Parent = note.instance
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, 8)
	round.Parent = note.instance
	note.instance.AutomaticSize = Enum.AutomaticSize.XY
	local bottomLeave =
		Button.create({ name = "Leave", variant = "primary", key = "watch.leave", layoutOrder = 2, parent = bottom })

	local watchCallbacks: { () -> () } = {}
	local leaveCallbacks: { () -> () } = {}
	watchButton.activated:Connect(function()
		for _, callback in watchCallbacks do
			callback()
		end
	end)
	local function leave()
		for _, callback in leaveCallbacks do
			callback()
		end
	end
	leaveButton.activated:Connect(leave)
	bottomLeave.activated:Connect(leave)

	gui.Parent = parent

	return {
		showChoice = function(outcome: "dead" | "extracted", name: string)
			title.setKey(if outcome == "dead" then "watch.dead_title" else "watch.out_title")
			title.setColor(if outcome == "dead" then DARK_RED else DARK_GREEN)
			still.setKey("watch.still_in", { name = name })
			watchButton.setKey("watch.watch", { name = name })
			shade.Visible = true
			top.Visible = false
			bottom.Visible = false
			gui.Enabled = true
		end,
		showWatching = function(name: string)
			watching.setKey("watch.watching", { name = name })
			shade.Visible = false
			top.Visible = true
			bottom.Visible = true
			gui.Enabled = true
		end,
		setHealth = function(fraction: number)
			health.set(math.clamp(fraction, 0, 1))
		end,
		hide = function()
			gui.Enabled = false
			shade.Visible = false
			top.Visible = false
			bottom.Visible = false
		end,
		onWatch = function(callback: () -> ())
			table.insert(watchCallbacks, callback)
		end,
		onLeave = function(callback: () -> ())
			table.insert(leaveCallbacks, callback)
		end,
		destroy = function()
			gui:Destroy()
		end,
	}
end

return WatchScreen
