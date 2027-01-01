--!strict
-- Hai phần dùng chung bộ số thử GĐ4.0. Server quyết định mọi thao tác.

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Data = require(ReplicatedStorage.Shared.Data.DevLoot)
local DevCrates = require(ReplicatedStorage.Shared.Util.DevCrates)
local DevEconomy = require(ReplicatedStorage.Shared.Util.DevEconomy)
local Spawner = require(ReplicatedStorage.Shared.Models.Spawner)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local U = require(script.Parent.UIComponents)
local Button = require(script.Parent.Kit.Button)
local DevBits = require(script.Parent.DevBits)
local DevCollectibleIcons = require(script.Parent.DevCollectibleIcons)
local DevMenu = require(script.Parent.DevMenu)
local Label = require(script.Parent.Kit.Label)
local Tokens = require(script.Parent.Kit.Tokens)

local Panels = {}
local INK = Color3.fromHex(Tokens.color.cellText)
local PAPER = Color3.fromHex(Tokens.color.white)
local OUTLINE = Color3.fromHex(Tokens.color.outline)
local Loadouts = require(ReplicatedStorage.Shared.Config.DevLoadouts)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local DevTools = require(ReplicatedStorage.Shared.Util.DevTools)

local RESULT_KEYS: { [string]: string } = {
	test_only = "dev.quick.test_only",
	ok = "dev.result.ok",
	saved = "dev.result.saved",
	invalid = "dev.result.invalid",
	unavailable = "dev.result.unavailable",
}
local GROUP_KEYS: { [string]: string } = {
	all = "dev.group.all",
	loot = "dev.group.loot",
	material = "dev.group.material",
	cash = "dev.group.cash",
}
local CHANCE_KEYS: { [string]: string } = {
	phanST = "dev.collectible_chance",
	phanTien = "dev.cash_chance",
	phanTheoThe = "dev.tag_bonus",
}

export type View = {
	ready: boolean,
	canSave: boolean,
	slots: { number },
	selected: number,
	enabled: boolean,
	result: string?,
}
export type Send = (string, string?, number?) -> ()

local function rounded(parent: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = parent
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = OUTLINE
	stroke.Thickness = 2
	stroke.Parent = parent
end

local function scroll(parent: Instance, name: string, height: number): ScrollingFrame
	local area = Instance.new("ScrollingFrame")
	area.Name = name
	area.Size = if height > 0 then UDim2.new(1, 0, 0, height) else UDim2.fromScale(1, 1)
	area.BackgroundTransparency = 1
	area.BorderSizePixel = 0
	area.ScrollBarThickness = 5
	area.AutomaticCanvasSize = Enum.AutomaticSize.Y
	area.CanvasSize = UDim2.fromOffset(0, 0)
	area.Parent = parent
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 3)
	pad.PaddingBottom = UDim.new(0, 3)
	pad.PaddingLeft = UDim.new(0, 3)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = area
	return area
end

local function column(parent: Instance): ScrollingFrame
	local area = scroll(parent, "Controls", 0)
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 7)
	list.Parent = area
	return area
end

local function field(parent: Instance, name: string, height: number, order: number, placeholder: string): TextBox
	local box = Instance.new("TextBox")
	box.Name = name
	box.LayoutOrder = order
	box.Size = UDim2.new(1, -4, 0, height)
	box.BackgroundColor3 = PAPER
	box.TextColor3 = INK
	box.FontFace = Label.font("small")
	box.TextSize = Label.textSize("small")
	box.ClearTextOnFocus = false
	box.PlaceholderText = Text.get(placeholder)
	box.Text = ""
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.Parent = parent
	rounded(box)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 8)
	padding.PaddingRight = UDim.new(0, 8)
	padding.Parent = box
	return box
end

local function button(parent: Instance, name: string, key: string, order: number, action: () -> ())
	local made = Button.create({
		name = name,
		key = key,
		variant = if name == "Take" or name == "Import" then "secondary" else "neutral",
		small = true,
		layoutOrder = order,
		parent = parent,
	})
	made.activated:Connect(action)
	return made
end

local function message(parent: Instance, order: number): Label.Label
	local made = Label.create({ name = "Status", style = "small", wrap = true, parent = parent })
	made.instance.LayoutOrder = order
	made.instance.Size = UDim2.fromScale(1, 0)
	made.instance.AutomaticSize = Enum.AutomaticSize.Y
	return made
end

local function toggle(host: DevMenu.Host, content: Instance, send: Send, view: View): (boolean) -> ()
	local row = DevBits.row("UseEdits", 0, 8, false, host.header or content)
	if host.header then
		row.Size = UDim2.fromOffset(0, 0)
		row.AutomaticSize = Enum.AutomaticSize.XY
	end
	local label = Label.create({
		name = "Title",
		style = "small",
		key = "tune.use_tuned",
		color = if host.header then PAPER else INK,
		parent = row,
	})
	label.instance.LayoutOrder = 1
	local _, set = DevBits.switch(2, row, function()
		send("enable", if view.enabled then "off" else "on")
	end)
	return set
end

local function numberRow(
	parent: Instance,
	order: number,
	key: string,
	value: () -> number,
	base: () -> number,
	limit: number,
	set: (number) -> (),
	minimum: number?,
	increment: number?
): (() -> (), Frame)
	local row = DevBits.row("Number", order, 8, true, parent)
	local label = Label.create({ name = "Label", style = "small", key = key, wrap = true, parent = row })
	label.instance.AutomaticSize = Enum.AutomaticSize.Y
	label.instance.Size = UDim2.fromOffset(if key == "dev.value" then 154 else 185, 0)
	if key == "dev.value" then
		local coin = U.Coin(row, 0, 0, 22)
		coin.LayoutOrder = 1
	end
	local function update(input: number)
		set(math.clamp(input, minimum or 0, limit))
	end
	local stepper = DevBits.stepper(2, 145, row, function(delta)
		update(value() + delta * (increment or 1))
	end, function(raw)
		local parsed = DevBits.parse(raw)
		if parsed then
			update(parsed)
		end
	end)
	button(row, "ResetValue", "tune.set_original", 3, function()
		set(base())
	end)
	return function()
		label.setKey(key)
		stepper.set(DevBits.format(value(), 2), value() ~= base())
	end, row
end

local function footer(parent: Instance, host: DevMenu.Host, send: Send, view: View): () -> ()
	local slots = DevBits.row("Presets", 89, 5, true, parent)
	local chips: { DevBits.Chip } = {}
	for index = 1, 5 do
		chips[index] = DevBits.chip({
			name = `Set{index}`,
			key = "tune.set",
			args = { index = index },
			order = index,
			height = 36,
			parent = slots,
			onPress = function()
				send("select", nil, index)
			end,
		})
	end
	local new = DevBits.chip({
		name = "New",
		key = "tune.new_set",
		order = 6,
		height = 36,
		parent = slots,
		onPress = function()
			send("new")
		end,
	})
	local row = DevBits.row("Footer", 90, 6, true, parent)
	local save = button(row, "Save", "dev.save", 1, function()
		send("save")
	end)
	button(row, "Reset", "tune.set_original", 2, function()
		send("reset")
	end)
	button(row, "Close", "tune.close", 3, host.close)
	local status = message(parent, 91)
	return function()
		save.instance.Visible = view.ready
		new.instance.Visible = view.ready and #view.slots < #chips
		for index, chip in chips do
			chip.instance.Visible = table.find(view.slots, index) ~= nil
			chip.setOn(view.selected == index)
		end
		status.setKey(
			if not view.ready then "dev.ready" elseif view.result then RESULT_KEYS[view.result] else "dev.studio"
		)
		status.instance.Visible = not view.ready or view.result ~= nil or not view.canSave
	end
end

local pinned: { [string]: boolean } = {}

local function card(
	entry: Data.Entry,
	parent: Instance,
	choose: () -> ()
): ((boolean, boolean, string) -> (), TextButton)
	local cell = Instance.new("TextButton")
	cell.Name = entry.def.id
	cell.Text = ""
	cell.BackgroundColor3 = PAPER
	cell.Parent = parent
	rounded(cell)
	local outline = cell:FindFirstChildOfClass("UIStroke") :: UIStroke
	local rank = entry.def.rank or 1
	local bar = Instance.new("Frame")
	bar.BorderSizePixel = 0
	bar.Position = UDim2.new(0, 4, 1, -8)
	bar.Size = UDim2.new(1, -8, 0, 4)
	bar.BackgroundColor3 = Color3.fromHex(Tokens.tier[rank] or Tokens.tierRainbow[1])
	bar.Parent = cell
	if rank == 7 then
		local colors = {}
		for i, hex in Tokens.tierRainbow do
			colors[i] = ColorSequenceKeypoint.new((i - 1) / (#Tokens.tierRainbow - 1), Color3.fromHex(hex))
		end
		local rainbow = Instance.new("UIGradient")
		rainbow.Color = ColorSequence.new(colors)
		bar.BackgroundColor3 = PAPER
		rainbow.Parent = bar
	end
	local icon = Spawner.icon(entry.def.id)
	local picture = Instance.new("ImageLabel")
	local hasPicture = DevCollectibleIcons.apply(picture, entry.code)
	if not hasPicture and icon then
		picture.Image = icon
		hasPicture = true
	end
	if hasPicture then
		picture.BackgroundTransparency = 1
		picture.Size = UDim2.new(1, -8, 1, -18)
		picture.Position = UDim2.fromOffset(4, 2)
		picture.ScaleType = Enum.ScaleType.Fit
		picture.Parent = cell
	else
		picture:Destroy()
	end
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.TextColor3 = INK
	label.FontFace = Label.font("tiny")
	label.TextSize = Label.textSize("tiny")
	label.TextWrapped = true
	label.Size = if hasPicture then UDim2.new(1, -6, 0, 13) else UDim2.new(1, -6, 1, -12)
	label.Position = if hasPicture then UDim2.new(0, 3, 1, -20) else UDim2.fromOffset(3, 2)
	label.Parent = cell
	cell.Activated:Connect(choose)
	return function(selected: boolean, edited: boolean, name: string)
		label.Text = if hasPicture then entry.code else name
		outline.Color = if selected then Color3.fromHex(Tokens.color.accent) else OUTLINE
		outline.Thickness = if selected then 4 else 2
		cell.BackgroundColor3 = if edited then DevBits.CHANGED else PAPER
	end,
		cell
end

function Panels.items(
	host: DevMenu.Host,
	send: Send,
	view: View,
	tune: ((string) -> ())?,
	clear: (() -> ())?,
	confirm: ((Instance) -> () -> ())?,
	loadout: ((string) -> ())?
): DevMenu.Built
	local content = column(host.content)
	local refreshToggle = toggle(host, content, send, view)
	local query = field(content, "Search", 42, 1, "dev.search")
	local group, selected, quantity = "all", Data.list[1], 1
	local groupRow = DevBits.row("Groups", 2, 5, true, content)
	local gridHeight = if host.compact then 74 else 220
	local grid = scroll(content, "Items", gridHeight)
	grid.LayoutOrder = 3
	grid.BackgroundColor3 = require(script.Parent.UITheme).Palette.TrayWellBg
	grid.BackgroundTransparency = 0
	local well = Instance.new("UICorner")
	well.CornerRadius = UDim.new(0, 8)
	well.Parent = grid
	grid.AutomaticCanvasSize = Enum.AutomaticSize.None
	local name = message(content, 4)
	local noMatches = message(content, 4)
	noMatches.setKey("dev.no_items")
	local info = message(content, 5)
	local actions = DevBits.row("Actions", 6, 6, true, content)
	local setQuantity: (number) -> ()
	local amount = DevBits.stepper(1, 132, actions, function(delta)
		setQuantity(quantity + delta)
	end, function(raw)
		local parsed = DevBits.parse(raw)
		if parsed then
			setQuantity(parsed)
		end
	end)
	setQuantity = function(value)
		quantity = math.clamp(math.floor(value), 1, 30)
		amount.set(Text.number(quantity), false)
	end
	setQuantity(1)
	button(actions, "Take", "dev.take", 2, function()
		send("take", selected.code, quantity)
	end)
	button(actions, "Drop", "dev.drop", 3, function()
		send("drop", selected.code, quantity)
	end)
	if tune then
		button(actions, "Tune", "dev.edit_selected", 4, function()
			tune(selected.code)
		end)
	end
	if clear then
		button(actions, "Clear", "dev.clear_bag", 5, clear)
	end
	local refreshConfirm = if confirm then confirm(content) else nil
	local pins = pinned
	local refilter: () -> ()
	button(actions, "Pin", "dev.pin_item", 6, function()
		pins[selected.code] = not pins[selected.code]
		refilter()
	end)
	if loadout then
		local combo = DevBits.row("Loadouts", 20, 6, true, content)
		local preview = message(content, 21)
		preview.instance.Visible = false
		local currentKey: string? = nil
		local takeCombo = button(combo, "Receive", "dev.receive_combo", 3, function()
			if currentKey then
				loadout(currentKey)
			end
		end)
		takeCombo.instance.Visible = false
		for index, key in { "basic", "full" } do
			local preset = Loadouts[key]
			button(combo, key, preset.label, index, function()
				currentKey = key
				local contents = {}
				for _, item in preset.items do
					local def = Items.byId[item.id]
					table.insert(contents, `{item.count} × {if def then Text.get(def.nameKey) else item.id}`)
				end
				preview.setValue(table.concat(contents, " · "))
				preview.instance.Visible = true
				takeCombo.instance.Visible = true
			end)
		end
	end
	local details = DevBits.row("ItemDetailTabs", 7, 6, true, content)
	local activeDetail = 1
	local applyDetail: () -> ()
	local detailChips: { DevBits.Chip } = {}
	for index, key in { "dev.price_tab", "dev.stats_tab", "dev.recipe_tab" } do
		detailChips[index] = DevBits.chip({
			name = `Detail{index}`,
			key = key,
			order = index,
			height = 36,
			parent = details,
			onPress = function()
				activeDetail = index
				applyDetail()
			end,
		})
	end
	local refreshValue, valueRow = numberRow(
		content,
		8,
		"dev.value",
		function()
			local edit = DevEconomy.get().rieng[selected.code]
			return if edit and edit.v ~= nil then edit.v else selected.def.value
		end,
		function()
			return selected.def.value
		end,
		DevEconomy.maxValue,
		function(value)
			send("set", selected.code, value)
		end
	)
	local function weight(): number
		local edit = DevEconomy.get().rieng[selected.code]
		return if edit and edit.kg ~= nil then edit.kg else selected.def.weight
	end
	local refreshWeight, weightRow = numberRow(
		content,
		9,
		"dev.weight",
		weight,
		function()
			return selected.def.weight
		end,
		DevEconomy.maxWeight,
		function(value)
			send("set_weight", selected.code, value)
		end,
		0,
		0.1
	)
	local recipe = message(content, 10)
	local salvage = message(content, 11)
	local parts = Instance.new("Frame")
	parts.Name = "Materials"
	parts.BackgroundTransparency = 1
	parts.LayoutOrder = 12
	parts.Size = UDim2.fromScale(1, 0)
	parts.AutomaticSize = Enum.AutomaticSize.Y
	parts.Parent = content
	local partsLayout = Instance.new("UIListLayout")
	partsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	partsLayout.Padding = UDim.new(0, 5)
	partsLayout.Parent = parts
	local partUpdates: { () -> () } = {}
	local lastCode = ""
	local hasSelection = true
	local function partsText(ingredients: { Data.Part }): string
		local names = {}
		for _, part in ingredients do
			local material = DevEconomy.byCode[part.code]
			local nameText = if material then Text.get(material.def.nameKey) else part.code
			table.insert(names, `{Text.number(part.count)} × {nameText}`)
		end
		return table.concat(names, ", ")
	end
	local function editParts(rule: Data.Rule?)
		if lastCode == selected.code then
			return
		end
		lastCode = selected.code
		for _, child in parts:GetChildren() do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end
		table.clear(partUpdates)
		if not rule then
			return
		end
		for _, operation in { "che", "thao" } do
			local ingredients = if operation == "che" then rule.recipe else rule.salvage
			if ingredients then
				for index, material in ingredients :: { Data.Part } do
					local materialEntry = DevEconomy.byCode[material.code]
					if materialEntry then
						local code = selected.code
						local update = numberRow(
							parts,
							#partUpdates + 1,
							materialEntry.def.nameKey,
							function()
								local edit = DevEconomy.get().rieng[code]
								local amounts = if not edit
									then nil
									elseif operation == "che" then edit.che
									else edit.thao
								return if amounts then (amounts :: { number })[index] else material.count
							end,
							function()
								return material.count
							end,
							100,
							function(value)
								send("set_part", `{code}:{operation}:{index}`, math.round(value))
							end
						)
						table.insert(partUpdates, update)
					end
				end
			end
		end
	end
	applyDetail = function()
		details.Visible = hasSelection
		valueRow.Visible = hasSelection and activeDetail == 1
		weightRow.Visible = hasSelection and activeDetail == 2
		recipe.instance.Visible = hasSelection and activeDetail == 3
		salvage.instance.Visible = recipe.instance.Visible
		parts.Visible = recipe.instance.Visible
		for index, chip in detailChips do
			chip.setOn(index == activeDetail)
		end
	end
	local refreshFooter = footer(content, host, send, view)
	local cards: { [string]: (boolean, boolean, string) -> () } = {}
	local groups: { [string]: DevBits.Chip } = {}
	local activeCards: { [string]: TextButton } = {}
	local entries: { Data.Entry } = {}
	local function refresh()
		if refreshConfirm then
			refreshConfirm()
		end
		query.PlaceholderText = Text.get("dev.search")
		name.setKey(selected.def.nameKey)
		info.setKey("dev.item_info", {
			code = selected.code,
			rank = selected.def.rank,
			weight = Text.fixed(weight(), 2),
		})
		for key, chip in groups do
			chip.setOn(key == group)
		end
		for code, updated in cards do
			local entry = DevEconomy.byCode[code]
			updated(entry == selected, DevEconomy.get().rieng[code] ~= nil, Text.get(entry.def.nameKey))
		end
		refreshValue()
		refreshWeight()
		local trade = DevEconomy.tradeFor(selected.code)
		editParts(trade)
		for _, update in partUpdates do
			update()
		end
		local makes = if trade then trade.recipe else nil
		local yields = if trade then trade.salvage else nil
		recipe.setKey(
			if makes then "dev.recipe" else "dev.no_recipe",
			if makes then { parts = partsText(makes) } else nil
		)
		salvage.setKey(
			if yields then "dev.salvage" else "dev.no_salvage",
			if yields then { parts = partsText(yields) } else nil
		)
		applyDetail()
		refreshFooter()
		refreshToggle(view.enabled)
	end
	local function renderCards()
		local scale = math.max(0.1, grid.AbsoluteSize.Y / gridHeight)
		local columns = math.max(1, math.floor((grid.AbsoluteWindowSize.X / scale - 10) / 80))
		local step = math.max(80, math.floor((grid.AbsoluteWindowSize.X / scale - 12) / columns))
		local nRows = math.ceil(#entries / columns)
		grid.CanvasSize = UDim2.fromOffset(0, nRows * 72 + 8)
		local firstRow = math.max(0, math.floor(grid.CanvasPosition.Y / (72 * scale)) - 1)
		local lastRow = math.min(nRows - 1, firstRow + math.ceil(gridHeight / 72) + 2)
		local visible: { [string]: boolean } = {}
		for index = firstRow * columns + 1, math.min(#entries, (lastRow + 1) * columns) do
			local entry = entries[index]
			visible[entry.code] = true
			if not cards[entry.code] then
				local update, cell = card(entry, grid, function()
					selected = entry
					refresh()
				end)
				cards[entry.code] = update
				activeCards[entry.code] = cell
			end
			local cell = activeCards[entry.code]
			cell.Size = UDim2.fromOffset(step - 10, 63)
			cell.Position =
				UDim2.fromOffset(5 + (index - 1) % columns * step, 4 + math.floor((index - 1) / columns) * 72)
			cards[entry.code](entry == selected, DevEconomy.get().rieng[entry.code] ~= nil, Text.get(entry.def.nameKey))
		end
		for code, cell in activeCards do
			if not visible[code] then
				cell:Destroy()
				activeCards[code] = nil
				cards[code] = nil
			end
		end
	end
	local searchAliases =
		{ material = "vat lieu nguyen lieu", loot = "do suu tam chien loi pham loot", cash = "tien tien te cash" }
	local function filter()
		local wanted = DevTools.searchText(query.Text)
		table.clear(entries)
		for _, entry in Data.list do
			local nameText = DevTools.searchText(Text.get(entry.def.nameKey))
			local alias = searchAliases[entry.def.kind] or ""
			if
				(group == "all" or entry.def.kind == group or (group == "pinned" and pins[entry.code]))
				and (
					string.find(nameText, wanted, 1, true)
					or string.find(DevTools.searchText(entry.code), wanted, 1, true)
					or string.find(entry.def.id, wanted, 1, true)
					or string.find(alias, wanted, 1, true)
				)
			then
				table.insert(entries, entry)
			end
		end
		local first = entries[1]
		if first and not table.find(entries, selected) then
			selected = first
		end
		hasSelection = first ~= nil
		name.instance.Visible = hasSelection
		noMatches.instance.Visible = not hasSelection
		info.instance.Visible = hasSelection
		actions.Visible = hasSelection
		grid.CanvasPosition = Vector2.zero
		renderCards()
		refresh()
	end
	refilter = filter
	grid:GetPropertyChangedSignal("CanvasPosition"):Connect(renderCards)
	grid:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(renderCards)
	for index, key in { "all", "loot", "material", "cash", "pinned" } do
		groups[key] = DevBits.chip({
			name = key,
			key = if key == "pinned" then "dev.pinned_items" else GROUP_KEYS[key],
			order = index,
			height = 36,
			parent = groupRow,
			onPress = function()
				group = key
				filter()
			end,
		})
	end
	query:GetPropertyChangedSignal("Text"):Connect(filter)
	local unsubscribe = Text.onLanguageChanged(filter)
	content.Destroying:Connect(unsubscribe)
	filter()
	return { refresh = refresh }
end

function Panels.economy(host: DevMenu.Host, send: Send, view: View): DevMenu.Built
	local content = column(host.content)
	local refreshToggle = toggle(host, content, send, view)
	local fields = { "phanST", "phanTien", "phanTheoThe" }
	local defaults: { [string]: number } = {
		phanST = DevCrates.defaults.collectible,
		phanTien = DevCrates.defaults.cash,
		phanTheoThe = DevCrates.defaults.tagBonus,
	}
	local refreshRows: { () -> () } = {}
	for index, key in fields do
		refreshRows[index] = numberRow(
			content,
			index,
			CHANCE_KEYS[key],
			function()
				local draft = DevEconomy.get()
				if key == "phanST" then
					return draft.phanST or defaults[key]
				elseif key == "phanTien" then
					return draft.phanTien or defaults[key]
				end
				return draft.phanTheoThe or defaults[key]
			end,
			function()
				return defaults[key]
			end,
			100,
			function(value)
				send("set", key, value)
			end
		)
	end
	local refreshNpc = numberRow(
		content,
		4,
		"dev.npc_multiplier",
		function()
			return DevEconomy.get().nhan or DevEconomy.baseMultiplier
		end,
		function()
			return DevEconomy.baseMultiplier
		end,
		5,
		function(value)
			send("set", "nhan", value)
		end,
		0.1,
		0.1
	)
	local summary = message(content, 5)
	local leaks = message(content, 6)
	local leakItems = message(content, 7)
	local exchange = field(content, "Exchange", 92, 8, "dev.json")
	exchange.MultiLine = true
	exchange.TextWrapped = true
	exchange.TextYAlignment = Enum.TextYAlignment.Top
	local row = DevBits.row("ExchangeActions", 9, 6, true, content)
	button(row, "Export", "tune.export", 1, function()
		exchange.Text = HttpService:JSONEncode(DevEconomy.get())
		exchange:CaptureFocus()
		exchange.CursorPosition = #exchange.Text + 1
		exchange.SelectionStart = 1
	end)
	button(row, "Import", "dev.import", 2, function()
		send("apply", exchange.Text)
	end)
	local refreshFooter = footer(content, host, send, view)
	return {
		refresh = function()
			for _, refresh in refreshRows do
				refresh()
			end
			refreshNpc()
			local count = 0
			for _ in DevEconomy.get().rieng do
				count += 1
			end
			summary.setKey("dev.current", { count = count })
			local leakCount, codes = DevEconomy.priceLeaks(DevEconomy.get())
			leaks.setKey("dev.leaks", { count = leakCount })
			leaks.setColor(if leakCount > 0 then Color3.fromHex("#B83232") else INK)
			local names: { string } = {}
			for _, code in codes do
				local entry = DevEconomy.byCode[code]
				table.insert(names, if entry then `{Text.get(entry.def.nameKey)} ({code})` else code)
			end
			leakItems.instance.Visible = leakCount > 0
			leakItems.setValue(table.concat(names, ", "))
			refreshFooter()
			refreshToggle(view.enabled)
		end,
	}
end

return Panels
