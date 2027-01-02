--!strict
-- Gục và cứu trên màn hình (bản vẽ GĐ3.1-4, Tuán duyệt 23/12; bản vẽ lại có nút bỏ cuộc).
--   * Người gục: màn xám, viền đỏ; bảng giữa mép trên "Bạn đã gục", "{name} còn {seconds} s để cứu bạn", vạch đỏ rút
--     dần (dừng khi đang được cứu), dòng "[X] Giữ để bỏ cuộc". Đang được cứu: bảng xanh "{name} đang cứu bạn", giây
--     còn lại, vạch xanh. Đang giữ bỏ cuộc: thanh đỏ "Đang bỏ cuộc" dưới bảng. Nhãn khóa giữa đáy.
--   * Người cứu: gợi ý "[F] Giữ để cứu {name}" dưới tâm ngắm (PC; điện thoại là chữ cạnh nút tương tác), bảng tiến độ
--     "Đang cứu {name}" với vạch xanh, dòng "Thả ra để dừng".
--   * Dấu gục của đồng đội: vòng đỏ có hình người nằm, giây còn lại; ngoài tầm nhìn thì bám mép màn kèm mũi tên và
--     khoảng cách (Shared/View/EdgeMark).
-- Mọi chữ qua khóa chuỗi; khung tự giãn theo chữ. Màn chỉ vẽ theo `View`; DownController tính số.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KeyHint = require(ReplicatedStorage.Shared.View.KeyHint)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local ChatSpace = require(script.Parent.ChatSpace)
local Bar = require(script.Parent.Kit.Bar)
local InputMode = require(script.Parent.InputMode)
local KeyChip = require(script.Parent.KeyChip)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)

export type Down = {
	mate: string?, -- tên đồng đội còn đứng (nil: không ai, chỉ hiện giây)
	left: number, -- giây còn cứu được
	total: number,
	saver: string?, -- người đang cứu
	saveLeft: number, -- giây còn lại của lần cứu
	saveTotal: number,
	giveUp: number?, -- giây đã giữ bỏ cuộc (nil: không giữ)
	giveUpTotal: number,
}

export type Saving = { name: string, left: number, total: number }

export type Marker = { id: number, x: number, y: number, edge: boolean, angle: number, seconds: number, meters: number }

export type View = {
	down: Down?,
	prompt: string?, -- tên đồng đội gục trong tầm cứu (gợi ý giữ F)
	saving: Saving?,
	markers: { Marker },
}

export type Hud = {
	render: (View) -> (),
	destroy: () -> (),
}

local RED = Color3.fromHex(Tokens.bar.health)
local GREEN = Color3.fromHex(Tokens.button.primary.bottom)
local DARK_RED = Color3.fromRGB(198, 40, 40)
local DARK_GREEN = Color3.fromRGB(46, 125, 50)
local MARK_SIZE = 34 -- px ở màn cao 900
local MARK_MARGIN = 48

local DownHud = {}

local function frameText(): Color3
	return Color3.fromHex(Tokens.color.frameText)
end

-- Bảng kem của bộ khung UI (như bảng tiến độ GĐ1.6-9e): viền, bo, đệm, xếp dọc.
local function card(name: string, width: number, parent: Instance): Frame
	local size = Tokens.size
	local panel = Instance.new("Frame")
	panel.Name = name
	panel.Size = UDim2.fromOffset(width, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.Parent = parent
	Panel.decorate(panel, size.cellCorner)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	stroke.Color = Color3.fromHex(Tokens.color.outline)
	stroke.Thickness = size.stroke
	stroke.Parent = panel
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 8)
	padding.PaddingBottom = UDim.new(0, 10)
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingRight = UDim.new(0, 12)
	padding.Parent = panel
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.Padding = UDim.new(0, 4)
	list.Parent = panel
	return panel
end

local function line(parent: Instance, name: string, style: any, order: number, center: boolean): Label.Label
	local label = Label.create({
		name = name,
		style = style,
		bold = true,
		color = frameText(),
		wrap = true,
		xAlign = if center then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left,
		parent = parent,
	})
	label.instance.LayoutOrder = order
	label.instance.Size = UDim2.fromScale(1, 0)
	label.instance.AutomaticSize = Enum.AutomaticSize.Y
	return label
end

-- Bảng tiến độ có tiêu đề trái, giây phải, vạch màu, dòng "Thả ra để dừng" (người cứu, người bỏ cuộc).
type Progress =
	{ frame: Frame, set: (titleKey: string, args: { [string]: any }?, left: number, fraction: number) -> () }
local function progress(name: string, width: number, color: Color3, style: any, parent: Instance): Progress
	local frame = card(name, width, parent)
	local top = Instance.new("Frame")
	top.Name = "Top"
	top.BackgroundTransparency = 1
	top.Size = UDim2.fromScale(1, 0)
	top.AutomaticSize = Enum.AutomaticSize.Y
	top.LayoutOrder = 1
	top.Parent = frame
	local title =
		Label.create({ name = "Title", style = style, bold = true, color = frameText(), wrap = true, parent = top })
	title.instance.Size = UDim2.new(1, -60, 0, 0)
	title.instance.AutomaticSize = Enum.AutomaticSize.Y
	local time = Label.create({
		name = "Time",
		style = style,
		bold = true,
		color = frameText(),
		xAlign = Enum.TextXAlignment.Right,
		parent = top,
	})
	time.instance.AnchorPoint = Vector2.new(1, 0)
	time.instance.Position = UDim2.fromScale(1, 0)
	local bar = Bar.create({ name = "Bar", color = color, height = 12, layoutOrder = 2, parent = frame })
	local release = Label.create({
		name = "Release",
		style = "tiny",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		key = "down.release",
		wrap = true,
		parent = frame,
	})
	release.instance.LayoutOrder = 3
	release.instance.Size = UDim2.fromScale(1, 0)
	release.instance.AutomaticSize = Enum.AutomaticSize.Y
	return {
		frame = frame,
		set = function(titleKey: string, args: { [string]: any }?, left: number, fraction: number)
			title.setKey(titleKey, args)
			time.setKey("action.seconds_left", { seconds = Text.number(math.floor(math.max(0, left) * 10 + 0.5) / 10) })
			bar.set(math.clamp(fraction, 0, 1))
		end,
	}
end

-- Dấu gục: vòng đỏ viền trắng, hình người nằm (thân và đầu trắng), mũi tên khi bám mép, chữ giây và mét bên dưới.
type Mark = { frame: Frame, arrow: Frame, label: Label.Label }
local function mark(parent: Instance, id: number): Mark
	local frame = Instance.new("Frame")
	frame.Name = `DownMark{id}`
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Size = UDim2.fromOffset(MARK_SIZE, MARK_SIZE)
	frame.BackgroundColor3 = RED
	frame.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.new(1, 1, 1)
	stroke.Thickness = 3
	stroke.Parent = frame
	local body = Instance.new("Frame")
	body.Name = "Body"
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromScale(0.42, 0.58)
	body.Size = UDim2.fromScale(0.5, 0.16)
	body.BackgroundColor3 = Color3.new(1, 1, 1)
	body.Parent = frame
	local bodyCorner = Instance.new("UICorner")
	bodyCorner.CornerRadius = UDim.new(0.5, 0)
	bodyCorner.Parent = body
	local head = Instance.new("Frame")
	head.Name = "Head"
	head.AnchorPoint = Vector2.new(0.5, 0.5)
	head.Position = UDim2.fromScale(0.74, 0.5)
	head.Size = UDim2.fromScale(0.22, 0.22)
	head.BackgroundColor3 = Color3.new(1, 1, 1)
	head.Parent = frame
	local headCorner = Instance.new("UICorner")
	headCorner.CornerRadius = UDim.new(0.5, 0)
	headCorner.Parent = head
	-- Mũi tên: hình vuông xoay 45 độ nằm ngoài vòng, quay theo hướng tới đồng đội.
	local pivot = Instance.new("Frame")
	pivot.Name = "ArrowPivot"
	pivot.AnchorPoint = Vector2.new(0.5, 0.5)
	pivot.Position = UDim2.fromScale(0.5, 0.5)
	pivot.Size = UDim2.fromScale(1, 1)
	pivot.BackgroundTransparency = 1
	pivot.Parent = frame
	local arrow = Instance.new("Frame")
	arrow.Name = "Arrow"
	arrow.AnchorPoint = Vector2.new(0.5, 0.5)
	arrow.Position = UDim2.new(1, 8, 0.5, 0)
	arrow.Size = UDim2.fromOffset(10, 10)
	arrow.Rotation = 45
	arrow.BackgroundColor3 = RED
	arrow.BorderSizePixel = 0
	arrow.Parent = pivot
	local label = Label.create({
		name = "Info",
		style = "tiny",
		bold = true,
		outline = true,
		color = Color3.new(1, 1, 1),
		xAlign = Enum.TextXAlignment.Center,
		parent = frame,
	})
	label.instance.AnchorPoint = Vector2.new(0.5, 0)
	label.instance.Position = UDim2.new(0.5, 0, 1, 6)
	return { frame = frame, arrow = pivot, label = label }
end

function DownHud.create(parent: Instance): Hud
	local touch = InputMode.touchOnly()

	-- Màn xám viền đỏ và dấu gục: không co theo UIScale (vị trí dấu tính bằng px của màn).
	local screen = Instance.new("ScreenGui")
	screen.Name = "DownScreen"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.AutoLocalize = false -- chữ đã dịch qua Text.get
	screen.DisplayOrder = 2
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local tint = Instance.new("Frame")
	tint.Name = "Tint"
	tint.Size = UDim2.fromScale(1, 1)
	tint.BackgroundColor3 = Color3.fromRGB(40, 40, 44)
	tint.BackgroundTransparency = 0.6
	tint.BorderSizePixel = 0
	tint.Visible = false
	tint.Parent = screen
	-- Viền đỏ: bốn dải dày cố định ở bốn mép, đỏ đậm ở mép nhạt dần vào trong. Chạy thử 23/12: dải tính theo phần
	-- trăm màn thì màn rộng gần như đỏ hết (bản vẽ: màn xám, chỉ viền đỏ).
	local thickness = if touch then 48 else 90
	for index, side in
		{
			{
				rotation = 0,
				anchor = Vector2.new(0, 0),
				position = UDim2.fromScale(0, 0),
				size = UDim2.new(0, thickness, 1, 0),
			},
			{
				rotation = 90,
				anchor = Vector2.new(0, 0),
				position = UDim2.fromScale(0, 0),
				size = UDim2.new(1, 0, 0, thickness),
			},
			{
				rotation = 180,
				anchor = Vector2.new(1, 0),
				position = UDim2.fromScale(1, 0),
				size = UDim2.new(0, thickness, 1, 0),
			},
			{
				rotation = 270,
				anchor = Vector2.new(0, 1),
				position = UDim2.fromScale(0, 1),
				size = UDim2.new(1, 0, 0, thickness),
			},
		}
	do
		local edge = Instance.new("Frame")
		edge.Name = `Edge{index}`
		edge.BackgroundColor3 = DARK_RED
		edge.BorderSizePixel = 0
		edge.AnchorPoint = side.anchor
		edge.Position = side.position
		edge.Size = side.size
		edge.Parent = tint
		local gradient = Instance.new("UIGradient")
		gradient.Rotation = side.rotation
		gradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(1, 1),
		})
		gradient.Parent = edge
	end
	local marks = Instance.new("Frame")
	marks.Name = "Marks"
	marks.BackgroundTransparency = 1
	marks.Size = UDim2.fromScale(1, 1)
	marks.Parent = screen

	-- Bảng và gợi ý: co theo màn như các bảng HUD khác.
	local gui = Instance.new("ScreenGui")
	gui.Name = "DownHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 13
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local downScale = Scale.attach(gui)

	-- Cột giữa mép trên: bảng của người gục, thanh bỏ cuộc.
	local column = Instance.new("Frame")
	column.Name = "DownColumn"
	column.AnchorPoint = Vector2.new(0.5, 0)
	local function placeColumn()
		local top = math.ceil(50 / math.max(0.1, downScale.Scale))
		ChatSpace.below(gui, column, top)
	end
	placeColumn()
	downScale:GetPropertyChangedSignal("Scale"):Connect(placeColumn)
	ChatSpace.onChanged(placeColumn)
	column.Size = UDim2.fromOffset(0, 0)
	column.AutomaticSize = Enum.AutomaticSize.XY
	column.BackgroundTransparency = 1
	column.Visible = false
	column.Parent = gui
	local columnList = Instance.new("UIListLayout")
	columnList.SortOrder = Enum.SortOrder.LayoutOrder
	columnList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	columnList.Padding = UDim.new(0, 8)
	columnList.Parent = column

	local width = if touch then 260 else 340
	local panel = card("DownPanel", width, column)
	panel.LayoutOrder = 1
	local title = line(panel, "Title", "heading", 1, true)
	local wait = line(panel, "Wait", "small", 2, true)
	local downBar = Bar.create({ name = "Bar", color = RED, height = 12, layoutOrder = 3, parent = panel })
	-- Dòng bỏ cuộc: chữ phím (PC) và "Giữ để bỏ cuộc".
	local hint = Instance.new("Frame")
	hint.Name = "GiveUpHint"
	hint.BackgroundTransparency = 1
	hint.Size = UDim2.fromOffset(0, 0)
	hint.AutomaticSize = Enum.AutomaticSize.XY
	hint.LayoutOrder = 4
	hint.Parent = panel
	local hintList = Instance.new("UIListLayout")
	hintList.FillDirection = Enum.FillDirection.Horizontal
	hintList.VerticalAlignment = Enum.VerticalAlignment.Center
	hintList.SortOrder = Enum.SortOrder.LayoutOrder
	hintList.Padding = UDim.new(0, 6)
	hintList.Parent = hint
	if not touch then
		local key = KeyChip(KeyHint.inputFor("cancel") or "X", hint)
		key.LayoutOrder = 1
	end
	local hintText = Label.create({
		name = "Text",
		style = "tiny",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		key = "down.give_up",
		parent = hint,
	})
	hintText.instance.LayoutOrder = 2

	local giving = progress("GiveUp", width, RED, if touch then "tiny" else "small", column)
	giving.frame.LayoutOrder = 2

	-- Nhãn khóa giữa đáy.
	local lock = Instance.new("Frame")
	lock.Name = "Locked"
	lock.AnchorPoint = Vector2.new(0.5, 1)
	lock.Position = UDim2.new(0.5, 0, 1, -112)
	lock.Size = UDim2.fromOffset(0, 26)
	lock.AutomaticSize = Enum.AutomaticSize.X
	lock.BackgroundColor3 = Color3.fromHex(Tokens.color.outline)
	lock.BackgroundTransparency = 0.15
	lock.Visible = false
	-- Điện thoại: đáy màn là thanh vũ khí (chạy thử 23/12: nhãn đè lên), nên nhãn nằm trong cột trên, dưới bảng gục.
	if touch then
		lock.LayoutOrder = 3
		lock.Parent = column
	else
		lock.Parent = gui
	end
	local lockCorner = Instance.new("UICorner")
	lockCorner.CornerRadius = UDim.new(0.5, 0)
	lockCorner.Parent = lock
	local lockPadding = Instance.new("UIPadding")
	lockPadding.PaddingLeft = UDim.new(0, 14)
	lockPadding.PaddingRight = UDim.new(0, 14)
	lockPadding.Parent = lock
	local lockText = Label.create({
		name = "Text",
		style = "tiny",
		bold = true,
		color = Color3.new(1, 1, 1),
		key = "down.locked",
		yAlign = Enum.TextYAlignment.Center,
		parent = lock,
	})
	lockText.instance.Size = UDim2.fromScale(0, 1)
	lockText.instance.AutomaticSize = Enum.AutomaticSize.X

	-- Người cứu: gợi ý giữ F (chỉ PC) và bảng tiến độ dưới tâm ngắm (chỗ của bảng tiến độ GĐ1.6-9e).
	local prompt = Instance.new("Frame")
	prompt.Name = "RevivePrompt"
	prompt.AnchorPoint = Vector2.new(0.5, 0)
	prompt.Position = UDim2.new(0.5, 0, 0.5, 26)
	prompt.Size = UDim2.fromOffset(0, 28)
	prompt.AutomaticSize = Enum.AutomaticSize.X
	prompt.Visible = false
	prompt.Parent = gui
	Panel.decorate(prompt, 14)
	local promptStroke = Instance.new("UIStroke")
	promptStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	promptStroke.Color = Color3.fromHex(Tokens.color.outline)
	promptStroke.Thickness = 2
	promptStroke.Parent = prompt
	local promptPadding = Instance.new("UIPadding")
	promptPadding.PaddingLeft = UDim.new(0, 4)
	promptPadding.PaddingRight = UDim.new(0, 10)
	promptPadding.Parent = prompt
	local promptList = Instance.new("UIListLayout")
	promptList.FillDirection = Enum.FillDirection.Horizontal
	promptList.VerticalAlignment = Enum.VerticalAlignment.Center
	promptList.SortOrder = Enum.SortOrder.LayoutOrder
	promptList.Padding = UDim.new(0, 6)
	promptList.Parent = prompt
	local promptKey = KeyChip(KeyHint.inputFor("interact") or "F", prompt)
	promptKey.LayoutOrder = 1
	local promptText =
		Label.create({ name = "Text", style = "tiny", bold = true, color = frameText(), parent = prompt })
	promptText.instance.LayoutOrder = 2

	local saving = progress("Saving", if touch then 216 else 300, GREEN, if touch then "tiny" else "small", gui)
	saving.frame.Position = if touch
		then UDim2.new(0.5, 300 - 844 / 2, 0.5, 214 - 390 / 2)
		else UDim2.new(0.5, -150, 0.5, 60)
	saving.frame.Visible = false

	local markFrames: { [number]: Mark } = {}

	local function render(view: View)
		local down = view.down
		tint.Visible = down ~= nil
		column.Visible = down ~= nil
		lock.Visible = down ~= nil
		if down then
			if down.saver then
				title.setKey("down.being_saved", { name = down.saver })
				title.setColor(DARK_GREEN)
				wait.setValue(Text.get("action.seconds_left", {
					seconds = Text.number(math.floor(math.max(0, down.saveLeft) * 10 + 0.5) / 10),
				}))
				downBar.setColor(GREEN)
				downBar.set(1 - math.clamp(down.saveLeft / down.saveTotal, 0, 1))
			else
				title.setKey("down.you")
				title.setColor(DARK_RED)
				local seconds = Text.number(math.max(0, math.ceil(down.left - 1e-6)))
				if down.mate then
					wait.setKey("down.wait", { name = down.mate, seconds = seconds })
				else
					wait.setKey("down.marker_near", { seconds = seconds })
				end
				downBar.setColor(RED)
				downBar.set(math.clamp(down.left / down.total, 0, 1))
			end
			hint.Visible = down.saver == nil and down.giveUp == nil
			giving.frame.Visible = down.giveUp ~= nil
			if down.giveUp then
				giving.set("down.giving_up", nil, down.giveUpTotal - down.giveUp, down.giveUp / down.giveUpTotal)
			end
		end

		prompt.Visible = view.prompt ~= nil and view.saving == nil and down == nil and not touch
		if view.prompt then
			promptText.setKey("down.hold", { name = view.prompt })
		end
		local save = view.saving
		saving.frame.Visible = save ~= nil
		if save then
			saving.set("down.saving", { name = save.name }, save.left, 1 - save.left / save.total)
		end

		-- Dấu gục
		local camera = workspace.CurrentCamera
		local height = if camera then camera.ViewportSize.Y else 900
		local size = math.floor(MARK_SIZE * math.clamp(height / 900, 0.8, 1.5))
		local seen: { [number]: boolean } = {}
		for _, marker in view.markers do
			seen[marker.id] = true
			local m = markFrames[marker.id]
			if m == nil then
				m = mark(marks, marker.id)
				markFrames[marker.id] = m
			end
			m.frame.Size = UDim2.fromOffset(size, size)
			m.frame.Position = UDim2.fromOffset(marker.x, marker.y)
			m.arrow.Visible = marker.edge
			m.arrow.Rotation = math.deg(marker.angle)
			local seconds = Text.number(math.max(0, math.ceil(marker.seconds - 1e-6)))
			if marker.edge then
				m.label.setKey(
					"down.marker_far",
					{ seconds = seconds, meters = Text.number(math.floor(marker.meters)) }
				)
			else
				m.label.setKey("down.marker_near", { seconds = seconds })
			end
		end
		for id, m in markFrames do
			if not seen[id] then
				m.frame:Destroy()
				markFrames[id] = nil
			end
		end
		marks.Visible = #view.markers > 0
		screen.Enabled = down ~= nil or #view.markers > 0
	end

	screen.Parent = parent
	gui.Parent = parent
	render({ markers = {} })

	return {
		render = render,
		destroy = function()
			screen:Destroy()
			gui:Destroy()
		end,
	}
end

DownHud.MARK_MARGIN = MARK_MARGIN

return DownHud
