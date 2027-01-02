--!strict
-- GĐ4.4 desktop layout with a shared materials table for craft, build and upgrade.
local RS = game:GetService("ReplicatedStorage").Shared
local Text = require(RS.Util.Text)
local Items = require(RS.Data.Items)
local Objects = require(RS.Data.RoomObjects)
local Config = require(RS.Config.Crafting)
local U = require(script.Parent.UIComponents)
local T = require(script.Parent.UITheme)
local P = T.Palette
local Label = require(script.Parent.Kit.Label)
local Cell = require(script.Parent.Kit.Cell)
local Bag = require(script.Parent.BagScreen)
local RepairPane = require(script.Parent.RepairPane)
local ScreenDim = require(script.Parent.ScreenDim)
local Compact = require(script.Parent.CraftCompact)
local TopbarGap = require(script.Parent.TopbarGap)
local Input = game:GetService("UserInputService")
local Screen = {}
local BASE_HEIGHT = 770
local TAB_ROW = 54 -- hàng thẻ Chế tạo, Sửa của Bàn trang bị

local function tr(key: string, args: { [string]: any }?): string
	return Text.get(`craft.{key}`, args)
end
local function place(gui: GuiObject, parent: Instance, x: number, y: number, w: number, h: number)
	gui.Size = UDim2.fromOffset(w, h)
	gui.Position = UDim2.fromOffset(x, y)
	gui.Parent = parent
end
local function text(
	parent: Instance,
	value: string,
	x: number,
	y: number,
	w: number,
	h: number,
	size: number,
	head: boolean?,
	color: Color3?
)
	local label = Instance.new("TextLabel")
	label.Name = "Caption"
	label.BackgroundTransparency = 1
	label.AutoLocalize = false
	label.Text = value
	label.TextWrapped = true
	label.TextScaled = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.FontFace = Label.font(if head then "title" else "stat", true)
	label.TextColor3 = color or P.TextDark
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = size
	limit.Parent = label
	place(label, parent, x, y, w, h)
	return label
end
local function button(
	parent: Instance,
	value: string,
	x: number,
	y: number,
	w: number,
	h: number,
	fn: () -> (),
	kind: string?
)
	local style = if kind == "green"
		then T.Button.Confirm
		elseif kind == "danger" then T.Button.Danger
		elseif kind == "disabled" then T.Button.Disabled
		else T.Button.Neutral
	local b = U.Button(
		parent,
		"Action",
		x,
		y,
		w,
		h,
		value,
		style,
		if kind == "disabled" then function() end else fn,
		if value == "×" then 32 else 21
	)
	if kind == "disabled" then
		b.Interactable = false
	end
	return b
end
local function box(parent: Instance, x: number, y: number, w: number, h: number)
	return U.Tray(parent, x, y, w, h)
end
local function scroll(parent: Instance, x: number, y: number, w: number, h: number)
	local f = Instance.new("ScrollingFrame")
	f.BorderSizePixel = 0
	f.BackgroundTransparency = 1
	f.ScrollBarThickness = 6
	f.ScrollingDirection = Enum.ScrollingDirection.Y
	place(f, parent, x, y, w, h)
	return f
end
local function item(parent: Instance, id: string, x: number, y: number, size: number, chipScale: number?)
	local cell = Cell.create({ name = "ItemPicture", width = size, chipScale = chipScale, parent = parent })
	cell.instance.Position = UDim2.fromOffset(x, y)
	local view = Bag.viewOf({ id = id, uid = "", count = 1 })
	-- A recipe has no live magazine or durability. Quantities have their own labels.
	if view then
		view.countText = nil
		view.count = nil
	end
	cell.set(view)
	return cell
end
local function name(id: string): string
	return Text.get(Items.byId[id].nameKey)
end
local function rows(parent: Instance, cost: any, owned: any, batches: number, w: number, h: number, heading: string?)
	text(parent, heading or tr("ingredients"), 16, 5, w - 32, 39, 29, true)
	for i, key in { "bag", "chest", "needed" } do
		text(parent, tr(key), w - 230 + (i - 1) * 75, 47, 72, 33, 20).TextXAlignment = Enum.TextXAlignment.Center
	end
	local body = scroll(parent, 12, 81, w - 24, h - 81)
	local keys = {}
	for id in cost do
		table.insert(keys, id)
	end
	table.sort(keys, function(a, b)
		return name(a) < name(b)
	end)
	body.CanvasSize = UDim2.fromOffset(0, #keys * 53)
	for i, id in keys do
		local y = (i - 1) * 53
		local values = owned[id]
		local required = cost[id] * batches
		item(body, id, 4, y + 2, 45)
		text(body, name(id), 60, y, w - 303, 50, 22)
		local amounts = { values.bag, values.chest, required }
		for j, n in amounts do
			local color = if j == 3
				then Color3.fromHex(if values.bag + values.chest >= required then "27643B" else "A33123")
				else nil
			text(body, Text.number(n), w - 242 + (j - 1) * 75, y, 70, 50, 22, false, color).TextXAlignment =
				Enum.TextXAlignment.Center
		end
	end
end
local function maxBatches(recipe: any, view: any): number
	local maximum = Config.batchLimit
	for id, n in recipe.cost do
		local counts = view.owned[id]
		maximum = math.min(maximum, math.floor((counts.bag + counts.chest) / n))
	end
	return maximum
end

local KIT: RepairPane.Kit = { text = text, button = button, box = box, scroll = scroll, item = item }

function Screen.create(send: (string, string?, number?) -> (), close: () -> (), repair: (string, string | number) -> ())
	local gui = Instance.new("ScreenGui")
	gui.Name = "CraftingScreen"
	gui.AutoLocalize = false
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 81
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Enabled = false
	gui.Parent = game:GetService("Players").LocalPlayer.PlayerGui
	local shade = Instance.new("TextButton")
	shade.Text = ""
	shade.Modal = true
	shade.AutoButtonColor = false
	shade.BackgroundColor3 = P.ChassisBg
	shade.BackgroundTransparency = 0.76
	shade.Size = UDim2.fromScale(1, 1)
	shade.Parent = gui
	ScreenDim.cover(shade)
	local root = Instance.new("Frame")
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.Size = UDim2.fromOffset(1190, 770)
	root.BackgroundTransparency = 1
	-- Bàn có thẻ Sửa (Bàn trang bị) cao thêm một hàng thẻ, để hai khay của thẻ Chế tạo giữ nguyên cỡ.
	local tall = false
	local drawnCompact = false -- đang vẽ bản điện thoại (CraftCompact, khung nhỏ hơn và chữ đúng cỡ)
	local function windowWidth(): number
		return if drawnCompact then Compact.width else 1190
	end
	local function windowHeight(): number
		return if drawnCompact then Compact.height else BASE_HEIGHT + (if tall then TAB_ROW else 0)
	end
	local shell = Instance.new("Frame")
	shell.Name = "Shell"
	shell.BackgroundTransparency = 1
	place(shell, root, 0, 0, 1190, BASE_HEIGHT)
	U.Window(shell, 1190, BASE_HEIGHT, 56)
	root.Parent = shade
	local scale = Instance.new("UIScale")
	scale.Parent = root
	local function compact(): boolean
		return shade.AbsoluteSize.Y < 560 or shade.AbsoluteSize.X < 700
	end
	local drawnGap = 0
	local shaping = false -- đang đổi khung trong `render`; lượt đó tự vẽ tiếp, không vẽ lại thêm lần nữa
	local redraw: () -> () = function() end
	local function resize()
		-- Điện thoại dùng cả phần cạnh nút của Roblox, như màn cửa hàng.
		local touch = Input.PreferredInput == Enum.PreferredInput.Touch
		local inset = if touch or shade.AbsoluteSize.X < 900
			then Enum.ScreenInsets.DeviceSafeInsets
			else Enum.ScreenInsets.CoreUISafeInsets
		if gui.ScreenInsets ~= inset then
			gui.ScreenInsets = inset
		end
		if drawnCompact ~= compact() then
			redraw()
		end
		local margin = if drawnCompact then 8 else 40
		scale.Scale =
			math.min(shade.AbsoluteSize.X / (windowWidth() + margin), shade.AbsoluteSize.Y / (windowHeight() + margin))
		if
			drawnCompact
			and not shaping
			and math.abs(TopbarGap.left(shade, Compact.width, scale.Scale) - drawnGap) > 1
		then
			redraw()
		end
	end
	shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	Input:GetPropertyChangedSignal("PreferredInput"):Connect(resize)
	game:GetService("GuiService"):GetPropertyChangedSignal("TopbarInset"):Connect(resize)
	local canvas = Instance.new("Frame")
	canvas.BackgroundTransparency = 1
	place(canvas, root, 0, 0, 1190, BASE_HEIGHT)
	local function setShape(small: boolean, withTabs: boolean)
		if small == drawnCompact and withTabs == tall then
			return
		end
		drawnCompact = small
		tall = withTabs
		local width, height = windowWidth(), windowHeight()
		root.Size = UDim2.fromOffset(width, height)
		shell:ClearAllChildren()
		shell.Size = root.Size
		canvas.Size = root.Size
		U.Window(shell, width, height, if small then Compact.header else 56)
		resize()
	end
	local tab = "craft"
	local repairPick: string? = nil
	local recipeScroll, costScroll = { y = 0 }, { y = 0 } -- chỗ đang cuộn trên điện thoại
	local selected: string? = nil
	local filter = 1
	local batches = 1
	local current: any = nil
	local render: (any) -> ()
	-- Người chơi bấm việc khác thì lời báo của lần trước (chế xong, thiếu chỗ) hết ý nghĩa.
	local function repaint(view: any)
		view.message = nil
		render(view)
	end
	render = function(view: any)
		local oldScroll = canvas:FindFirstChild("Recipes", true)
		local position = if oldScroll and oldScroll:IsA("ScrollingFrame")
			then oldScroll.CanvasPosition
			else Vector2.zero
		canvas:ClearAllChildren()
		local crafting = view.mode == "craft"
		local hasRepair = crafting and view.repair ~= nil
		local small = compact()
		shaping = true
		setShape(small, hasRepair)
		shaping = false
		if small then
			drawnGap = TopbarGap.left(shade, Compact.width, scale.Scale)
			Compact.render(KIT, canvas, view, {
				tab = tab,
				selected = selected,
				filter = filter,
				batches = batches,
				repairPick = repairPick,
				scroll = recipeScroll,
				costScroll = costScroll,
			}, {
				change = function(state)
					tab, filter, batches = state.tab, state.filter, state.batches
					selected, repairPick = state.selected, state.repairPick
					recipeScroll, costScroll = state.scroll, state.costScroll
					repaint(view)
				end,
				send = send,
				close = close,
				repair = repair,
				maxBatches = maxBatches,
			}, drawnGap)
			return
		end
		local title = Text.get(Objects.byId[view.kind].nameKey)
		text(
			canvas,
			if crafting then title else tr("construction") .. "  ·  " .. title,
			28,
			16,
			if hasRepair then 790 else 1035,
			62,
			34,
			true,
			P.TextLight
		)
		button(canvas, "×", 1111, 26, 52, 48, close, "danger")
		-- Phần dưới tiêu đề. Có hàng thẻ thì cả phần này lùi xuống một hàng.
		local content = Instance.new("Frame")
		content.Name = "Content"
		content.BackgroundTransparency = 1
		place(content, canvas, 0, if hasRepair then TAB_ROW else 0, 1190, BASE_HEIGHT)
		if hasRepair then
			for i, id in { "craft", "repair" } do
				button(canvas, tr("tab_" .. id), 28 + (i - 1) * 178, 91, 168, 46, function()
					tab = id
					repaint(view)
				end, if tab == id then "green" else nil)
			end
			if tab == "repair" then
				RepairPane.render(KIT, canvas, content, view.repair, false, repairPick, function(key: string)
					repairPick = key
					repaint(view)
				end, function(row)
					repair(row.from, row.key)
				end)
				return
			end
		end
		local notice = if view.message then tr(view.message) else ""
		if crafting then
			local list = box(content, 28, 93, 525, 568)
			local detail = box(content, 573, 93, 589, 568)
			text(list, tr("recipes") .. "  ·  " .. tr("level", { n = view.level }), 17, 6, 489, 46, 32, true)
			local scroller = scroll(list, 12, 109, 500, 443)
			scroller.Name = "Recipes"
			for i, key in { "all", "available", "locked" } do
				button(list, tr(key), 15 + (i - 1) * 164, 57, 155, 42, function()
					filter = i
					selected = nil
					batches = 1
					repaint(view)
				end, if i == filter then "green" else nil)
			end
			local recipe: any = nil
			local shown = 0
			for _, entry in view.recipes do
				local locked = entry.level > view.level or entry.blueprintLocked
				local matches = filter == 1
					or (filter == 2 and not locked and maxBatches(entry, view) > 0)
					or (filter == 3 and locked)
				if matches then
					if selected == nil then
						selected = entry.code
					end
					if selected == entry.code then
						recipe = entry
					end
					local x, y = (shown % 3) * 164 + 2, math.floor(shown / 3) * 131 + 4
					local card = box(scroller, x, y, 154, 122)
					local icon = item(card, entry.id, 46, 5, 63)
					icon.setLocked(locked)
					if selected == entry.code then
						icon.forceHover(true)
					end
					local caption = text(card, name(entry.id), 6, 70, 142, if locked then 27 else 43, 20)
					caption.TextXAlignment = Enum.TextXAlignment.Center
					if locked then
						text(
							card,
							if entry.level > view.level
								then tr("requires", { n = entry.level })
								else Text.get("blueprint.short"),
							5,
							96,
							144,
							23,
							17
						).TextXAlignment =
							Enum.TextXAlignment.Center
					end
					local click = Instance.new("TextButton")
					click.Text = ""
					click.BackgroundTransparency = 1
					click.ZIndex = 8
					place(click, card, 0, 0, 154, 122)
					click.Activated:Connect(function()
						selected = entry.code
						batches = 1
						repaint(view)
					end)
					shown += 1
				end
			end
			scroller.CanvasSize = UDim2.fromOffset(0, math.ceil(shown / 3) * 131)
			scroller.CanvasPosition = position
			if recipe then
				local maximum = if not recipe.blueprintLocked and recipe.level <= view.level
					then maxBatches(recipe, view)
					else 0
				batches = math.clamp(batches, 1, math.max(1, maximum))
				item(detail, recipe.id, 18, 13, 76)
				text(detail, name(recipe.id), 110, 11, 456, 59, 34)
				if recipe.level > view.level or recipe.blueprintLocked then
					text(
						detail,
						if recipe.level > view.level
							then tr("requires", { n = recipe.level })
							else Text.get("blueprint.locked"),
						110,
						68,
						454,
						29,
						22,
						false,
						Color3.fromHex("A33123")
					)
				end
				local materials = Instance.new("Frame")
				materials.BackgroundTransparency = 1
				place(materials, detail, 0, 101, 589, 260)
				rows(materials, recipe.cost, view.owned, batches, 589, 260)
				text(detail, tr("batches"), 17, 369, 110, 47, 24)
				button(detail, "−", 129, 370, 45, 45, function()
					batches -= 1
					repaint(view)
				end, if batches > 1 then nil else "disabled")
				text(detail, Text.number(batches), 185, 370, 43, 45, 25).TextXAlignment = Enum.TextXAlignment.Center
				button(detail, "+", 237, 370, 45, 45, function()
					batches += 1
					repaint(view)
				end, if batches < maximum then nil else "disabled")
				button(detail, tr("maximum"), 296, 370, 112, 45, function()
					batches = maximum
					repaint(view)
				end, if maximum > 0 then nil else "disabled")
				text(detail, tr("output"), 17, 428, 138, 45, 23)
				local output = {}
				for id, n in recipe.output do
					table.insert(output, Text.number(n * batches) .. " × " .. name(id))
				end
				table.sort(output)
				local productList = scroll(detail, 159, 436, 413, 68)
				productList.CanvasSize = UDim2.fromOffset(0, #output * 28)
				for i, line in output do
					text(productList, line, 0, (i - 1) * 28, 402, 28, 22)
				end
				text(detail, tr("delivery"), 17, 511, 555, 44, 20)
				local can = maximum > 0
				local action = if view.kind == "bench_salvage" then "salvage" else "make"
				button(
					content,
					if batches == 1 then tr(action .. "_one") else tr(action, { n = Text.number(batches) }),
					890,
					689,
					272,
					54,
					function()
						send("submit", recipe.code, batches)
					end,
					if can then "green" else "disabled"
				)
				if notice == "" and maximum == 0 and recipe.level <= view.level then
					notice = if recipe.blueprintLocked then Text.get("blueprint.locked") else tr("materials")
				end
			else
				text(detail, tr("choose"), 21, 210, 545, 62, 27)
			end
		else
			local left = box(content, 28, 93, 437, 568)
			local right = box(content, 486, 93, 676, 568)
			local levelText = tr("level", { n = view.level })
			text(
				left,
				if view.level < 3 then levelText .. " → " .. tr("level", { n = view.level + 1 }) else levelText,
				17,
				12,
				402,
				55,
				34,
				true
			)
			text(left, tr(if view.level < 3 then "unlock" else "max_level"), 17, 72, 401, 64, 24)
			text(left, tr("conditions"), 17, 152, 401, 46, 30, true)
			if view.level < 3 then
				text(left, "✓  " .. levelText, 17, 205, 401, 45, 24)
				text(
					left,
					(if view.roomReady then "✓  " else "×  ")
						.. tr(if view.roomReady then "room_ready" else "room_locked"),
					17,
					260,
					401,
					55,
					24
				)
			end
			if view.level == 2 then
				text(left, tr("mission"), 17, 330, 401, 42, 26)
				text(left, tr("mission_progress", { n = view.progress }), 17, 375, 401, 34, 24)
				text(
					left,
					tr(if view.kind == "bench_basic" then "mission_pending" else "mission_note"),
					17,
					411,
					401,
					66,
					21
				)
				if not view.accepted and view.kind ~= "bench_basic" then
					button(left, tr("accept"), 17, 490, 295, 49, function()
						send("mission", nil, nil)
					end, "green")
				end
			end
			rows(right, view.cost, view.owned, 1, 676, 520, tr("upgrade_materials"))
			button(
				content,
				tr(if view.level >= 3 then "max_level" else "upgrade_to", { n = view.level + 1 }),
				890,
				689,
				272,
				54,
				function()
					send("submit", nil, view.level)
				end,
				if view.enabled then "green" else "disabled"
			)
			if notice == "" and view.reason then
				notice = tr(view.reason)
			end
		end
		text(content, notice, 28, 680, 825, 67, 24)
	end
	redraw = function()
		if gui.Enabled and current then
			render(current)
		end
	end
	return {
		show = function(view: any)
			if not current or current.mode ~= view.mode or current.target ~= view.target then
				selected = nil
				filter = 1
				batches = 1
				tab = "craft"
				repairPick = nil
				recipeScroll, costScroll = { y = 0 }, { y = 0 }
			end
			current = view
			gui.Enabled = true
			render(view)
			resize()
		end,
		hide = function()
			current = nil
			gui.Enabled = false
			canvas:ClearAllChildren()
		end,
	}
end
return Screen
