--!strict
-- 19 nút trên bản sao không có callback chơi. Chỉ Lưu mới đổi mẫu của khổ này.
local UIS = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage").Shared
local Text = require(Shared.Util.Text)
local M = require(Shared.Systems.MobileHud)
local C = require(Shared.Config.MobileHud)
local UIState = require(script.Parent.Parent.UIState)
local Surface = require(script.Parent.Surface)
local Picker = require(script.Parent.HoldPicker)
local Precision = require(script.Parent.Precision)
local Editor = {}
-- UIState giữ listener suốt phiên. Chỉ giữ một tham chiếu trong lúc chỉnh.
local closeEditor: (() -> ())? = nil
UIState.onChanged(function()
	if closeEditor and UIState.isOpen("summary") then
		closeEditor()
	end
end)
local gold = Color3.fromHex("FFCA68")
local navy = Color3.fromHex("132132")
local white = Color3.new(1, 1, 1)
local red = Color3.fromHex("FF806A")
local function tr(id: string): string
	local key = "mobilehud." .. string.lower(id)
	return Text.get(key)
end
local function block(
	parent: Instance,
	name: string,
	x: number,
	y: number,
	w: number,
	h: number,
	color: Color3?,
	radius: number?
): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BorderSizePixel = 0
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(w, h)
	f.BackgroundTransparency = if color then 0 else 1
	f.BackgroundColor3 = color or navy
	if radius then
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius)
		c.Parent = f
	end
	f.Parent = parent
	return f
end
-- Nét thanh công cụ thay cho ký tự không có trong Builder Sans.
local icons: { [string]: { { number } } } = {
	Undo = { { 8, 2, 2, 8 }, { 2, 8, 8, 14 }, { 3, 8, 15, 8 }, { 15, 8, 20, 13 }, { 20, 13, 20, 18 } },
	Redo = { { 14, 2, 20, 8 }, { 20, 8, 14, 14 }, { 19, 8, 7, 8 }, { 7, 8, 2, 13 }, { 2, 13, 2, 18 } },
	Bounds = {
		{ 2, 8, 2, 2 },
		{ 2, 2, 8, 2 },
		{ 14, 2, 20, 2 },
		{ 20, 2, 20, 8 },
		{ 2, 14, 2, 20 },
		{ 2, 20, 8, 20 },
		{ 14, 20, 20, 20 },
		{ 20, 20, 20, 14 },
		{ 8, 8, 14, 8 },
		{ 8, 14, 14, 14 },
		{ 8, 8, 8, 14 },
		{ 14, 8, 14, 14 },
	},
	Panel = { { 2, 6, 20, 6 }, { 2, 16, 20, 16 }, { 8, 3, 8, 9 }, { 14, 13, 14, 19 } },
	Move = {
		{ 1, 11, 21, 11 },
		{ 11, 1, 11, 21 },
		{ 2, 11, 5, 8 },
		{ 2, 11, 5, 14 },
		{ 20, 11, 17, 8 },
		{ 20, 11, 17, 14 },
		{ 11, 2, 8, 5 },
		{ 11, 2, 14, 5 },
		{ 11, 20, 8, 17 },
		{ 11, 20, 14, 17 },
	},
	Restore = {
		{ 2, 3, 2, 9 },
		{ 2, 9, 8, 9 },
		{ 3, 9, 9, 3 },
		{ 9, 3, 16, 4 },
		{ 16, 4, 20, 10 },
		{ 20, 10, 18, 16 },
		{
			18,
			16,
			12,
			20,
		},
		{
			12,
			20,
			5,
			17,
		},
	},
}
local symbols: { [string]: string } = {
	Undo = "undo",
	Redo = "redo",
	Bounds = "bounds",
	Panel = "tune",
	Move = "move",
	Restore = "reset",
	Cancel = "close",
	Hide = "close",
}
local function drawIcon(btn: TextButton, id: string)
	local key = symbols[id]
	local symbol = if key then Precision.mount(btn, key, 3) else nil
	if symbol then
		btn.Text = ""
		symbol.Size = UDim2.fromOffset(19, 19)
		local function sync()
			symbol.ImageColor3 = btn.TextColor3
			symbol.ImageTransparency = btn.TextTransparency
		end
		btn:GetPropertyChangedSignal("TextColor3"):Connect(sync)
		btn:GetPropertyChangedSignal("TextTransparency"):Connect(sync)
		sync()
		return
	end
	local lines = icons[id]
	if not lines then
		return
	end
	btn.Text = ""
	for _, p in lines do
		local dx, dy = p[3] - p[1], p[4] - p[2]
		local f = block(btn, "Line", 0, 0, math.sqrt(dx * dx + dy * dy) * 0.86 + 1, 2, white, 1)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.new(0.5, ((p[1] + p[3]) / 2 - 11) * 0.86, 0.5, ((p[2] + p[4]) / 2 - 11) * 0.86)
		f.Rotation = math.deg(math.atan2(dy, dx))
		local function sync()
			f.BackgroundColor3 = btn.TextColor3
			f.BackgroundTransparency = btn.TextTransparency
		end
		btn:GetPropertyChangedSignal("TextColor3"):Connect(sync)
		btn:GetPropertyChangedSignal("TextTransparency"):Connect(sync)
		sync()
	end
end
local function button(
	parent: Instance,
	id: string,
	value: string,
	x: number,
	y: number,
	w: number,
	h: number,
	fill: Color3?
): TextButton
	local f = Surface.hit(parent :: GuiObject)
	f.Name = id
	f.AnchorPoint = Vector2.zero
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(w, h)
	f.Text = value
	f.TextScaled = true
	f.TextWrapped = true
	f.Font = Enum.Font.BuilderSansBold
	f.BackgroundColor3 = fill or navy
	f.BackgroundTransparency = if fill then 0.04 else 1
	f.AutoButtonColor = true
	f.TextColor3 = if fill == gold then navy else white
	f.ZIndex = 2
	local font = Instance.new("UITextSizeConstraint")
	font.MaxTextSize = if #value < 4 then 21 else 13
	font.Parent = f
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 4)
	pad.PaddingRight = pad.PaddingLeft
	pad.Parent = f
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = f
	drawIcon(f, id)
	return f
end
local function outline(f: GuiObject, color: Color3): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = 1.5
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = f
	return s
end
function Editor.open(save: ({ M.Profile }) -> (), profiles: { M.Profile })
	if UIState.anyOpen() then
		return
	end
	local b, state, factor = Surface.layout()
	local gui = Instance.new("ScreenGui")
	gui.Name = "HudEditor"
	gui.ResetOnSpawn = false
	gui.AutoLocalize = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.DisplayOrder = 70
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local scale = Instance.new("UIScale")
	scale.Scale = factor
	scale.Parent = gui
	gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	UIState.set("hudEditor", true)
	local links: { RBXScriptConnection } = {}
	local active = true
	local function close()
		if not active then
			return
		end
		active = false
		closeEditor = nil
		for _, link in links do
			link:Disconnect()
		end
		gui:Destroy()
		UIState.set("hudEditor", false)
	end
	closeEditor = close
	local selected = "fire"
	local preview, hidden, bounds, spinning = false, false, false, false
	local undo: { M.Layout } = {}
	local redo: { M.Layout } = {}
	local drag: any = nil
	local draft: M.Button? = nil
	local errorKey: string? = nil
	local pads: { [string]: any } = {}
	local grid = block(gui, "Grid", 0, 0, b.w, b.h)
	grid.Visible = false
	for x = 0, b.w, 16 do
		block(grid, "V", x, 0, 1, b.h, white).BackgroundTransparency = 0.87
	end
	for y = 0, b.h, 16 do
		block(grid, "H", 0, y, b.w, 1, white).BackgroundTransparency = 0.87
	end
	for key, r in b.reserved do
		local f = block(grid, key, r.x - r.w / 2, r.y - r.h / 2, r.w, r.h, red, 6)
		f.BackgroundTransparency = 0.83
	end
	for _, id in C.ids do
		local p = block(gui, id, 0, 0, 1, 1, nil, 8)
		p.AnchorPoint = Vector2.new(0.5, 0.5)
		local line = outline(p, gold)
		local picture = Surface.preview(id, p)
		local fallback = nil
		if picture then
			picture.Position = UDim2.fromScale(0.5, 0.5)
			if id == "quick" then
				local image = picture:FindFirstChild("Item", true)
				if
					image
					and image:IsA("ImageLabel")
					and not image.Visible
					and not picture:FindFirstChild("Precision_fallback", true)
				then
					require(script.Parent.Glyph)(picture, "quick")
				end
			end
		else
			fallback = button(p, "Placeholder", tr(id), 0, 0, 1, 1, navy)
			fallback.Size = UDim2.fromScale(1, 1)
		end
		local hit = Surface.hit(p)
		pads[id] = { frame = p, line = line, picture = picture, hit = hit, fallback = fallback }
	end
	local top = block(gui, "Actions", b.w - 376, -38, 372, 36)
	top.ZIndex = 40
	local back = button(top, "Cancel", "×", 0, 0, 34, 34, navy)
	local previous = button(top, "Undo", "", 38, 0, 34, 34, navy)
	local nextBtn = button(top, "Redo", "", 76, 0, 34, 34, navy)
	local reset = button(top, "Default", tr("reset"), 114, 0, 75, 34, navy)
	local show = button(top, "Bounds", "", 193, 0, 34, 34, navy)
	local adjust = button(top, "Panel", "", 231, 0, 34, 34, navy)
	local test = button(top, "Try", tr("try"), 269, 0, 48, 34, navy)
	local done = button(top, "Save", tr("save"), 321, 0, 51, 34, gold)
	local panel = block(gui, "Adjust", math.floor((b.w - 246) / 2), 36, 246, 126, navy, 13)
	panel.BackgroundTransparency = 0.05
	panel.ZIndex = 30
	outline(panel, Color3.fromHex("425364"))
	local handle = button(panel, "Move", "", 2, 1, 36, 38)
	local choose = button(panel, "Select", "", 39, 1, 127, 38)
	choose.TextColor3 = gold
	local restore = button(panel, "Restore", "", 167, 1, 37, 38)
	local hide = button(panel, "Hide", "×", 205, 1, 38, 38)
	block(panel, "Line", 12, 39, 222, 1, Color3.fromHex("354555"))
	local sliders = {}
	for i, prop in { "size", "fade" } do
		local y = 41 + (i - 1) * 40
		button(panel, prop, tr(prop), 4, y, 73, 40)
		local amount = button(panel, "Value", "", 186, y, 58, 40)
		amount.TextColor3 = gold
		local rail = block(panel, prop .. "Track", 83, y + 18, 100, 5, Color3.fromHex("526479"), 3)
		local fill = block(rail, "Amount", 0, 0, 0, 5, gold, 3)
		local knob = block(rail, "Knob", 0, 0, 16, 16, white, 8)
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		local hit = button(panel, prop .. "Slider", "", 74, y, 116, 40)
		sliders[prop] = { amount = amount, rail = rail, knob = knob, fill = fill, hit = hit }
	end
	local menu = block(gui, "Buttons", math.floor((b.w - 330) / 2), math.floor((b.h - 236) / 2), 330, 236, navy, 12)
	menu.ZIndex = 45
	menu.Visible = false
	local notice = button(gui, "Notice", "", b.w / 2 - 105, b.h - 36, 210, 31, navy)
	notice.ZIndex = 55
	notice.TextColor3 = red
	notice.Visible = false
	local confirm = block(gui, "Confirm", b.w / 2 - 115, b.h / 2 - 41, 230, 82, navy, 12)
	confirm.ZIndex = 60
	confirm.Visible = false
	button(confirm, "Title", tr("confirm"), 5, 0, 220, 36)
	local no = button(confirm, "Cancel", tr("cancel"), 8, 37, 103, 38)
	local yes = button(confirm, "Reset", tr("reset"), 117, 37, 105, 38, gold)
	local function refresh()
		local moving = drag and drag.kind == "move"
		if not drag and not hidden then
			local selectedBox = M.box(b, selected, state[selected])
			local pos = panel.Position
			if
				math.abs(pos.X.Offset + 123 - selectedBox.x) < 128 + selectedBox.w / 2
				and math.abs(pos.Y.Offset + 63 - selectedBox.y) < 68 + selectedBox.h / 2
			then
				panel.Position = UDim2.fromOffset(
					if selectedBox.x > b.w / 2 then 12 else b.w - 258,
					math.clamp(math.floor((b.h - 126) / 2), 0, b.h - 126)
				)
			end
		end
		grid.Visible = (moving or bounds) and not preview
		panel.Visible = not (preview or hidden or moving or menu.Visible or confirm.Visible)
		top.Visible = not moving
		for _, v in top:GetChildren() do
			if v:IsA("GuiButton") then
				v.Visible = not preview or v == test
			end
		end
		previous.TextTransparency = if #undo > 0 then 0 else 0.62
		nextBtn.TextTransparency = if #redo > 0 then 0 else 0.62
		test.Text = tr(if preview then "edit" else "try")
		show.TextColor3 = if bounds then gold else white
		choose.Text = tr(selected)
		notice.Visible = errorKey ~= nil
		if errorKey then
			notice.Text = tr(errorKey)
		end
		for id, p in pads do
			local a = if id == selected and draft then draft else state[id]
			local r = M.box(b, id, a)
			p.frame.Visible = not spinning or table.find({ "stick", "sprintLock", "gun1", "gun2", "knife" }, id) ~= nil
			p.frame.Position = UDim2.fromOffset(a.x, a.y)
			p.frame.Size = UDim2.fromOffset(r.w, r.h)
			p.frame.ZIndex = if id == selected then 5 else 2
			p.line.Enabled = not preview and (bounds or id == selected)
			p.line.Color = if id ~= selected then white elseif errorKey then red else gold
			p.line.Transparency = if id == selected then 0 else 0.65
			if p.picture then
				local v = b.base[id]
				p.picture.Size = UDim2.fromScale(1, 1)
				p.picture.GroupTransparency = a.fade / 100
				local face = p.picture:FindFirstChildWhichIsA("GuiObject")
				if face then
					if id == "map" then
						local zoom = face:FindFirstChildWhichIsA("UIScale", true)
						if zoom then
							zoom.Scale = (v[5] * a.size / 100 - 3) / require(Shared.Config.Hud).phoneMinimap.size
						end
					end
					face.Size = UDim2.fromOffset(v[5] * a.size / 100, (v[6] or v[5]) * a.size / 100)
				end
			elseif p.fallback then
				p.fallback.TextTransparency = a.fade / 100
			end
		end
		for prop, slider in sliders do
			local a: any = draft or state[selected]
			local f = if prop == "size" then (a.size - C.minSize) / (C.maxSize - C.minSize) else a.fade / C.maxFade
			slider.amount.Text = Text.number(a[prop]) .. "%"
			slider.knob.Position = UDim2.fromScale(f, 0.5)
			slider.fill.Size = UDim2.fromScale(f, 1)
		end
	end
	local function commit(layout: M.Layout)
		table.insert(undo, state)
		if #undo > C.history then
			table.remove(undo, 1)
		end
		table.clear(redo)
		state = layout
	end
	local function apply(a: M.Button)
		errorKey = M.blocked(b, state, selected, a)
		if errorKey then
			return
		end
		local current = state[selected]
		if a.x == current.x and a.y == current.y and a.size == current.size and a.fade == current.fade then
			return
		end
		local copy = table.clone(state)
		copy[selected] = a
		commit(copy)
	end
	local function update(input: InputObject)
		if not drag then
			return
		end
		local delta = (input.Position - drag.start) / factor
		local a: any = table.clone(state[selected])
		if drag.kind == "panel" then
			panel.Position = UDim2.fromOffset(
				math.clamp(drag.pos.X.Offset + delta.X, 0, b.w - 246),
				math.clamp(drag.pos.Y.Offset + delta.Y, 0, b.h - 126)
			)
			return
		elseif drag.kind == "move" then
			if delta.Magnitude < 3 then
				return
			end
			a.x = math.round(a.x + delta.X)
			a.y = math.round(a.y + delta.Y)
			if bounds then
				a.x = math.round(a.x / C.grid) * C.grid
				a.y = math.round(a.y / C.grid) * C.grid
			end
			errorKey = M.blocked(b, state, selected, a)
		else
			local rail = sliders[drag.kind].rail
			local f = math.clamp((input.Position.X - rail.AbsolutePosition.X) / math.max(1, rail.AbsoluteSize.X), 0, 1)
			if drag.kind == "size" then
				a.size = math.round(C.minSize + f * (C.maxSize - C.minSize))
				local wanted = a.size
				while a.size > C.minSize and M.blocked(b, state, selected, a) do
					a.size -= 1
				end
				errorKey = if a.size < wanted then "limit" else nil
			else
				a.fade = math.round(f * C.maxFade)
			end
		end
		draft = a
		refresh()
	end
	local function startDrag(input: InputObject, kind: string, id: string?)
		if drag or preview or menu.Visible or confirm.Visible then
			return
		end
		if
			input.UserInputType ~= Enum.UserInputType.Touch
			and input.UserInputType ~= Enum.UserInputType.MouseButton1
		then
			return
		end
		if id then
			selected = id
			hidden = false
		end
		errorKey = nil
		drag = { input = input, kind = kind, start = input.Position, pos = panel.Position }
		if kind == "size" or kind == "fade" then
			update(input)
		end
		refresh()
	end
	for id, p in pads do
		Surface.began(p.hit, function(input)
			startDrag(input, "move", id)
		end)
		p.hit.Activated:Connect(function()
			if preview and id ~= "quick" and id ~= "reload" then
				p.line.Enabled = true
				p.line.Color = gold
				p.line.Transparency = 0
				task.delay(0.18, function()
					if active then
						refresh()
					end
				end)
			end
		end)
	end
	for i, id in C.ids do
		local item = button(
			menu,
			id,
			tr(id),
			5 + (i - 1) % 4 * 81,
			4 + math.floor((i - 1) / 4) * 46,
			77,
			36,
			Color3.fromHex("26374A")
		)
		local cap = item:FindFirstChildOfClass("UITextSizeConstraint")
		if cap then
			cap.MaxTextSize = 13 -- "Aim", "Map" không to hơn các mục khác
		end
		item.Activated:Connect(function()
			selected = id
			menu.Visible = false
			hidden = false
			errorKey = nil
			refresh()
		end)
	end
	Surface.began(handle, function(input)
		startDrag(input, "panel")
	end)
	for prop, s in sliders do
		Surface.began(s.hit, function(input)
			startDrag(input, prop)
		end)
	end
	table.insert(
		links,
		UIS.InputChanged:Connect(function(input)
			if
				drag
				and (
					input == drag.input
					or (
						drag.input.UserInputType == Enum.UserInputType.MouseButton1
						and input.UserInputType == Enum.UserInputType.MouseMovement
					)
				)
			then
				update(input)
			end
		end)
	)
	table.insert(
		links,
		UIS.InputEnded:Connect(function(input)
			if not drag or input ~= drag.input then
				return
			end
			if input.UserInputState ~= Enum.UserInputState.Cancel then
				update(input)
				if draft then
					apply(draft)
				end
			end
			draft = nil
			drag = nil
			refresh()
		end)
	)
	local cancelWheel = Picker.bind(
		gui,
		{ quick = pads.quick.hit, reload = pads.reload.hit },
		function()
			return state
		end,
		function() end,
		function(on)
			spinning = on
			if active then
				refresh()
			end
		end,
		true,
		function()
			return preview
		end
	)
	local function click(btn: TextButton, fn: () -> ())
		btn.Activated:Connect(function()
			if drag or (confirm.Visible and btn ~= yes and btn ~= no) then
				return
			end
			errorKey = nil
			menu.Visible = false
			confirm.Visible = false
			fn()
			if active then
				refresh()
			end
		end)
	end
	click(back, close)
	click(previous, function()
		if #undo > 0 then
			table.insert(redo, state)
			state = table.remove(undo) :: M.Layout
		end
	end)
	click(nextBtn, function()
		if #redo > 0 then
			table.insert(undo, state)
			state = table.remove(redo) :: M.Layout
		end
	end)
	click(show, function()
		bounds = not bounds
	end)
	click(adjust, function()
		hidden = not hidden
	end)
	click(hide, function()
		hidden = true
	end)
	click(choose, function()
		menu.Visible = true
	end)
	click(restore, function()
		apply(b.defaults[selected])
	end)
	click(reset, function()
		confirm.Visible = true
	end)
	click(no, function() end)
	click(yes, function()
		commit(b.defaults)
	end)
	click(test, function()
		cancelWheel()
		preview = not preview
	end)
	click(done, function()
		save(M.save(b, profiles, state))
		close()
	end)
	table.insert(links, game:GetService("GuiService").MenuOpened:Connect(close))
	table.insert(
		links,
		gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			local size = gui.AbsoluteSize
			if math.abs(size.X - b.w * factor) > 2 or math.abs(size.Y - b.h * factor) > 2 then
				close()
			end
		end)
	)
	table.insert(
		links,
		UIS.WindowFocusReleased:Connect(function()
			draft = nil
			drag = nil
			refresh()
		end)
	)
	refresh()
end
return Editor
