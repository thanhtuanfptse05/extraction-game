--!strict

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage.Shared
local Crates = require(Shared.Core.DevCrates)
local DevTools = require(Shared.View.DevTools)
local Shop = require(Shared.Systems.Shop)
local Economy = require(Shared.Core.DevEconomy)
local GunTuning = require(Shared.Core.GunTuning)
local Schema = require(Shared.Config.DevSchema)
local Text = require(Shared.Util.Text)
local Weapons = require(Shared.Data.Weapons)
local Items = require(Shared.Data.Items)

local Bits = require(script.Parent.DevBits)
local DevMenu = require(script.Parent.DevMenu)
local Label = require(script.Parent.Kit.Label)

export type Values = { [string]: number | string | boolean }
export type View = {
	diff: Values,
	revision: number,
	item: string,
	itemRequest: number?,
	result: string?,
	clearToken: string?,
	clearCount: number?,
	clearResult: string?,
	profileSlots: { [number]: string }?,
}

local Panel = {}

local function column(parent: Instance): ScrollingFrame
	local frame = Instance.new("ScrollingFrame")
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromScale(1, 1)
	frame.CanvasSize = UDim2.new()
	frame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	frame.ScrollBarThickness = 5
	frame.Parent = parent
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	list.Parent = frame
	return frame
end

local function chip(parent: Instance, key: string, order: number, action: () -> ())
	Bits.chip({ name = key, key = key, parent = parent, order = order, height = 40, onPress = action })
end

local function line(parent: Instance, order: number): Label.Label
	local label = Label.create({ name = "Line", style = "small", parent = parent })
	label.instance.LayoutOrder = order
	label.instance.TextWrapped = true
	label.instance.AutomaticSize = Enum.AutomaticSize.Y
	label.instance.Size = UDim2.new(1, -8, 0, 24)
	return label
end

function Panel.clearRow(parent: Instance, view: View, quick: (string, string?) -> ())
	local row = Bits.row("ClearConfirmation", 0, 6, true, parent)
	local prompt = line(row, 1)
	prompt.instance.Size = UDim2.new(1, 0, 0, 28)
	local footer = line(parent, 98)
	chip(row, "dev.clear_confirm", 2, function()
		quick("clear", view.clearToken)
	end)
	chip(row, "dev.cancel", 3, function()
		view.clearToken = nil
		row.Visible = false
	end)
	return function()
		row.Visible = view.clearToken ~= nil
		prompt.setKey("dev.clear_prompt", { count = view.clearCount or 0 })
		footer.instance.Visible = view.clearResult ~= nil
		footer.setKey(if view.clearResult then `dev.quick.{view.clearResult}` else nil)
	end
end

function Panel.tune(
	host: DevMenu.Host,
	view: View,
	apply: (Schema.Field, number, number) -> (),
	quick: (string, string?) -> (),
	legacy: { DevMenu.Section },
	pin: (Schema.Field) -> string
): DevMenu.Built
	local content = column(host.content)
	local tabs = Bits.row("Groups", 1, 6, true, content)
	local fields = Bits.row("Fields", 2, 6, true, content)
	local controls = Instance.new("Frame")
	controls.BackgroundTransparency = 1
	controls.LayoutOrder = 3
	controls.Size = UDim2.new(1, -8, 0, 0)
	controls.AutomaticSize = Enum.AutomaticSize.Y
	controls.Parent = content
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 6)
	list.Parent = controls

	local selected: Schema.Field? = nil
	local draft: number? = nil
	local revision = view.revision
	local itemRequest = view.itemRequest
	local refreshItem: (() -> ())? = nil
	local pending: number? = nil
	local gunIndex = 1
	local legacyBuilt: DevMenu.Built? = nil
	local title = line(controls, 1)
	local info = line(controls, 2)
	local mode = line(controls, 3)
	local current = line(controls, 4)
	local impact = line(controls, 7)
	local values = Bits.row("Values", 5, 6, true, controls)
	local refresh: () -> ()
	local stepper = Bits.stepper(1, 140, values, function(delta)
		local field = selected
		if field then
			draft = math.clamp(
				(draft or ((view.diff[field.key] :: any) :: number?) or field.base) + delta * field.step,
				field.min,
				field.max
			)
			refresh()
		end
	end, function(raw)
		local field = selected
		local parsed = Bits.parse(raw)
		if field and parsed and parsed == parsed then
			draft = math.clamp(math.round(parsed / field.step) * field.step, field.min, field.max)
			refresh()
		end
	end)
	local bar = Instance.new("TextButton")
	bar.Name = "Slider"
	bar.Size = UDim2.new(1, -8, 0, 40)
	bar.Text = ""
	bar.BackgroundColor3 = Color3.fromRGB(58, 70, 72)
	bar.LayoutOrder = 6
	bar.Parent = controls
	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = Color3.fromRGB(224, 174, 111)
	fill.BorderSizePixel = 0
	fill.Parent = bar
	local status = line(controls, 9)
	local buttons = Bits.row("Commit", 8, 6, true, controls)
	local windowMin, windowMax = 0, 1

	function refresh()
		if itemRequest ~= view.itemRequest and refreshItem then
			refreshItem()
			return
		end
		if pending and (view.result == "applied" or view.result == "stale" or view.result == "unavailable") then
			if view.result == "applied" then
				draft = nil
			end
			pending = nil
			revision = view.revision
		end
		if legacyBuilt then
			legacyBuilt.refresh()
		end
		local field = selected
		if not field then
			return
		end
		local running = view.diff[field.key]
		local effective = if type(running) == "number" then running else field.base
		local value = draft or effective
		stepper.set(Text.number(value), false)
		fill.Size =
			UDim2.fromScale(math.clamp((value - windowMin) / math.max(windowMax - windowMin, field.step), 0, 1), 1)
		title.setKey(field.label)
		info.setKey(field.description)
		mode.setKey(if field.mode == "Live" then "dev.live" else "dev.next_spawn")
		current.setKey(
			"dev.config_values",
			{ base = Text.number(field.base), current = Text.number(effective), draft = Text.number(value) }
		)
		local item = if field.group == "item" and field.action == "set" then Economy.byCode[field.target] else nil
		local rule = if item then Economy.tradeFor(field.target) else nil
		impact.instance.Visible = item ~= nil and rule ~= nil and rule.sellable == true
		if impact.instance.Visible then
			local override = view.diff["economy.nhan"]
			local multiplier = if type(override) == "number" then override else Economy.baseMultiplier
			impact.setKey("dev.price_preview", {
				before = Text.number(Shop.unitPrice(effective, multiplier)),
				after = Text.number(Shop.unitPrice(value, multiplier)),
			})
		elseif field.base ~= 0 then
			impact.instance.Visible = true
			impact.setKey(
				"dev.change_percent",
				{ n = Text.fixed((value - field.base) / math.abs(field.base) * 100, 1) }
			)
		elseif value ~= field.base then
			impact.instance.Visible = true
			impact.setKey("dev.change_absolute", { n = Text.number(value - field.base) })
		end
		status.setKey(if view.result then `dev.quick.{view.result}` else "dev.draft_only")
	end
	local function selectField(field: Schema.Field?)
		selected = field
		draft = nil
		pending = nil
		revision = view.revision
		controls.Visible = field ~= nil
		if field then
			local value = view.diff[field.key]
			local center = if type(value) == "number" then value else field.base
			windowMin = math.max(field.min, center - 10 * field.step)
			windowMax = math.min(field.max, center + 10 * field.step)
			refresh()
		end
	end
	local pointer: InputObject? = nil
	local function move(x: number)
		local field = selected
		if field and bar.AbsoluteSize.X > 0 then
			local ratio = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
			draft = math.clamp(
				math.round((windowMin + ratio * (windowMax - windowMin)) / field.step) * field.step,
				field.min,
				field.max
			)
			refresh()
		end
	end
	bar.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			pointer = input
			move(input.Position.X)
		end
	end)
	local moving = UserInputService.InputChanged:Connect(function(input: InputObject)
		if
			pointer
			and (
				input == pointer
				or (
					pointer.UserInputType == Enum.UserInputType.MouseButton1
					and input.UserInputType == Enum.UserInputType.MouseMovement
				)
			)
		then
			move(input.Position.X)
		end
	end)
	local ending = UserInputService.InputEnded:Connect(function(input)
		if input == pointer then
			pointer = nil
		end
	end)
	content.Destroying:Connect(function()
		moving:Disconnect()
		ending:Disconnect()
	end)
	chip(buttons, "dev.apply", 1, function()
		if selected and draft and not pending then
			pending = view.revision
			view.result = nil
			apply(selected, draft, revision)
		end
		refresh()
	end)
	chip(buttons, "dev.pin_slider", 5, function()
		if selected then
			status.setKey(`dev.quick.{pin(selected)}`)
		end
	end)
	chip(buttons, "dev.cancel", 2, function()
		selectField(selected)
	end)
	chip(buttons, "dev.quick.redraw", 3, function()
		quick("redraw")
	end)
	chip(buttons, "dev.quick.respawn_chest", 4, function()
		quick("respawn_chest")
	end)

	local simulation: ScrollingFrame? = nil
	local legacyFrame: Frame? = nil
	local function clearFields()
		if simulation then
			simulation:Destroy()
			simulation = nil
		end
		legacyBuilt = nil
		if legacyFrame then
			legacyFrame:Destroy()
			legacyFrame = nil
		end
		content.Size = UDim2.fromScale(1, 1)
		for _, child in fields:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
	end
	local function fieldButton(field: Schema.Field?, index: number)
		if field then
			chip(fields, field.label, index, function()
				selectField(field)
			end)
		end
	end
	local function itemFields()
		clearFields()
		itemRequest = view.itemRequest
		local item = Economy.byCode[view.item]
		if item then
			line(fields, 0).setKey(item.def.nameKey)
		end
		local value = Schema.item(view.item, "value")
		fieldButton(value, 1)
		fieldButton(Schema.item(view.item, "weight"), 2)
		selectField(value)
	end
	local function gunFields()
		clearFields()
		local id = Weapons.order[gunIndex]
		local sheet = GunTuning.sheet(id)
		local def = Items.byId[id]
		local gun = line(fields, 1)
		gun.setKey(if def then def.nameKey else "dev.guns")
		if sheet then
			for index, spec in sheet.fields do
				fieldButton(Schema.gun(id, spec.id), index + 1)
			end
		end
		selectField(nil)
	end
	chip(tabs, "dev.items", 1, itemFields)
	chip(tabs, "dev.economy", 2, function()
		clearFields()
		for index, key in Schema.economyKeys do
			fieldButton(Schema.economy(key), index)
		end
		selectField(Schema.economy("nhan"))
	end)
	chip(tabs, "dev.guns", 3, gunFields)
	chip(tabs, "dev.next_gun", 4, function()
		gunIndex = gunIndex % #Weapons.order + 1
		gunFields()
	end)
	chip(tabs, "dev.sim_tab", 8, function()
		local selectedField, selectedValue = selected, draft
		clearFields()
		selectField(nil)
		content.Size = UDim2.new(1, 0, 0, 96)
		local sim = column(host.content)
		sim.Position = UDim2.fromOffset(0, 96)
		sim.Size = UDim2.new(1, 0, 1, -96)
		simulation = sim
		local form = Bits.row("SimulationInputs", 1, 6, true, sim)
		local tier, seed = 1, 42
		local tierButton: Label.Label
		tierButton = Bits.cycler("Tier", 1, 120, form, function(delta)
			tier = math.clamp(tier + delta, 1, 7)
			tierButton.setKey("dev.sim_tier", { n = tier })
		end)
		tierButton.setKey("dev.sim_tier", { n = tier })
		local function input(key: string, order: number, value: string): TextBox
			local box = Instance.new("TextBox")
			box.Font = Enum.Font.BuilderSansBold
			box.Text = value
			box.PlaceholderText = Text.get(key)
			box.LayoutOrder = order
			box.Size = UDim2.fromOffset(110, 40)
			box.ClearTextOnFocus = false
			box.TextSize = 16
			box.Parent = form
			return box
		end
		local seedInput = input("dev.sim_seed", 2, tostring(seed))
		local category = input("dev.sim_category", 3, "")
		local area = input("dev.sim_area", 4, "")
		local useDraft = false
		chip(form, "dev.sim_toggle_draft", 5, function()
			useDraft = not useDraft
				and selectedField ~= nil
				and selectedField.mode == "Next Spawn"
				and selectedValue ~= nil
			seedInput.Text = tostring(seed)
		end)
		local summary = line(sim, 3)
		summary.setKey("dev.sim_help")
		local data = Instance.new("Frame")
		data.Size = UDim2.fromScale(1, 0)
		data.AutomaticSize = Enum.AutomaticSize.Y
		data.BackgroundTransparency = 1
		data.LayoutOrder = 4
		data.Parent = sim
		local resultLayout = Instance.new("UIListLayout")
		resultLayout.Parent = data
		chip(sim, "dev.sim_run", 2, function()
			seed = math.clamp(math.floor(tonumber(seedInput.Text) or 42), -2147483648, 2147483647)
			seedInput.Text = tostring(seed)
			local settings = table.clone(Crates.defaults)
			local function read(key: string, fallback: number): number
				if useDraft and selectedField and selectedField.key == key and selectedValue then
					return selectedValue
				end
				local running = view.diff[key]
				return if type(running) == "number" then running else fallback
			end
			settings.collectible = read("economy.phanST", settings.collectible)
			settings.cash = read("economy.phanTien", settings.cash)
			settings.tagBonus = read("economy.phanTheoThe", settings.tagBonus)
			local rng = Random.new(seed)
			local rows, empty = DevTools.simulate(tier, category.Text, area.Text, function(a, b)
				return rng:NextInteger(a, b)
			end, settings)
			summary.setKey(
				if useDraft then "dev.sim_result_draft" else "dev.sim_result",
				{ empty = empty, seed = seed }
			)
			for _, child in data:GetChildren() do
				if child:IsA("TextLabel") then
					child:Destroy()
				end
			end
			for index, row in rows do
				local def = Items.byId[row.id]
				line(data, index).setKey("dev.sim_row", {
					item = if def then Text.get(def.nameKey) else row.id,
					chests = row.chests,
					units = row.units,
				})
			end
		end)
	end)
	for index, section in legacy do
		chip(tabs, if section.key == "economy" then "dev.legacy_economy" else "dev.legacy_guns", 4 + index, function()
			clearFields()
			selectField(nil)
			local frame = Instance.new("Frame")
			frame.Name = "LegacyDevTools"
			frame.BackgroundTransparency = 1
			frame.Position = UDim2.fromOffset(0, 98)
			frame.Size = UDim2.new(1, 0, 1, -98)
			frame.Parent = host.content
			content.Size = UDim2.new(1, 0, 0, 98)
			legacyFrame = frame
			legacyBuilt =
				section.build({ content = frame, compact = host.compact, header = host.header, close = host.close })
		end)
	end
	refreshItem = itemFields
	itemFields()
	return { refresh = refresh }
end

function Panel.saves(host: DevMenu.Host, view: View, disable: () -> (), command: (string, string?) -> ()): DevMenu.Built
	local content = column(host.content)
	local title = line(content, 1)
	title.setKey("dev.export_diff")
	chip(content, "dev.disable_all", 2, disable)
	local actions = Bits.row("History", 3, 5, true, content)
	chip(actions, "dev.undo", 1, function()
		command("undo")
	end)
	chip(actions, "dev.redo", 2, function()
		command("redo")
	end)
	local slots = view.profileSlots or {}
	view.profileSlots = slots
	local profile = 1
	local status = line(content, 10)
	local differences = line(content, 4)
	local function jsonSnapshot(replace: boolean?): string
		local values = {}
		for key, value in view.diff do
			local field = Schema.resolve(key)
			if field and type(value) == "number" then
				values[key] = { base = field.base, value = value }
			end
		end
		return HttpService:JSONEncode({ schema = 1, values = values, replace = replace == true })
	end
	local loadSlot: (string) -> ()
	local slotChip: Label.Label
	slotChip = Bits.cycler("PresetSlot", 3, 118, actions, function(delta)
		profile = ((profile + delta - 1) % 3) + 1
		slotChip.setKey("dev.preset_slot", { n = profile })
	end)
	slotChip.setKey("dev.preset_slot", { n = profile })
	chip(actions, "dev.save_session", 4, function()
		slots[profile] = jsonSnapshot(true)
		status.setKey("dev.session_saved", { n = profile })
	end)
	chip(actions, "dev.load_session", 5, function()
		if slots[profile] then
			loadSlot(slots[profile])
		end
	end)

	local output = Instance.new("TextBox")
	output.Name = "DiffLuau"
	output.ClearTextOnFocus = false
	output.TextEditable = false
	output.MultiLine = true
	output.TextWrapped = true
	output.TextXAlignment = Enum.TextXAlignment.Left
	output.TextYAlignment = Enum.TextYAlignment.Top
	output.TextColor3 = Color3.fromRGB(240, 240, 232)
	output.BackgroundColor3 = Color3.fromRGB(21, 27, 30)
	output.Font = Enum.Font.BuilderSansBold
	output.TextSize = 16
	output.Size = UDim2.new(1, -8, 0, 150)
	output.LayoutOrder = 5
	output.Parent = content
	local exchange = output:Clone()
	exchange.Name = "DevJson"
	exchange.Text = ""
	exchange.LayoutOrder = 7
	exchange.TextEditable = true
	exchange.PlaceholderText = Text.get("dev.json_placeholder")
	exchange.Parent = content
	local jsonActions = Bits.row("JsonActions", 6, 5, true, content)
	local review = line(content, 8)
	local reviewed: { raw: string, revision: number }? = nil
	local function preview(raw: string): boolean
		reviewed = nil
		if #raw > 16384 then
			review.setKey("dev.quick.invalid_preset")
			return false
		end
		local ok, payload = pcall(HttpService.JSONDecode, HttpService, raw)
		if not ok or type(payload) ~= "table" or payload.schema ~= 1 or type(payload.values) ~= "table" then
			review.setKey("dev.quick.invalid_preset")
			return false
		end
		local changes = {}
		for key, row in payload.values do
			local field = if type(key) == "string" then Schema.resolve(key) else nil
			if
				not field
				or type(row) ~= "table"
				or row.base ~= field.base
				or type(row.value) ~= "number"
				or row.value ~= row.value
				or row.value < field.min
				or row.value > field.max
			then
				review.setKey("dev.quick.invalid_preset")
				return false
			end
			local current = view.diff[key]
			table.insert(
				changes,
				Text.get(
					"dev.diff_row",
					{ key = key, base = tostring(current or field.base), value = tostring(row.value) }
				)
			)
		end
		if payload.replace == true then
			for key, current in view.diff do
				local field = Schema.resolve(key)
				if field and payload.values[key] == nil then
					table.insert(
						changes,
						Text.get("dev.diff_row", { key = key, base = tostring(current), value = tostring(field.base) })
					)
				end
			end
		end
		if #changes > 100 then
			review.setKey("dev.quick.invalid_preset")
			return false
		end
		table.sort(changes)
		review.setValue(Text.get("dev.import_review") .. "\n" .. table.concat(changes, "\n"))
		reviewed = { raw = raw, revision = view.revision }
		return true
	end
	chip(jsonActions, "dev.export_json", 1, function()
		exchange.Text = jsonSnapshot()
	end)
	loadSlot = function(raw)
		exchange.Text = raw
		preview(raw)
	end
	chip(jsonActions, "dev.preview_json", 2, function()
		preview(exchange.Text)
	end)
	chip(jsonActions, "dev.import_json", 3, function()
		if reviewed and reviewed.raw == exchange.Text and reviewed.revision == view.revision then
			command("import", reviewed.raw)
			reviewed = nil
		else
			preview(exchange.Text)
		end
	end)
	local function refresh()
		local lines = {}
		local changes = {}
		for key, value in view.diff do
			local literal = if type(value) == "string" then string.format("%q", value) else tostring(value)
			table.insert(lines, string.format("    [%q] = %s,", key, literal))
			local field = Schema.resolve(key)
			table.insert(
				changes,
				Text.get("dev.diff_row", {
					key = key,
					base = if field then tostring(field.base) else "—",
					value = tostring(value),
				})
			)
		end
		table.sort(lines)
		table.sort(changes)
		differences.setValue(table.concat(changes, "\n"))
		if view.result then
			status.setKey(`dev.quick.{view.result}`)
		end
		output.Text = if #lines == 0 then "return {}" else "return {\n" .. table.concat(lines, "\n") .. "\n}"
	end
	refresh()
	return { refresh = refresh }
end

function Panel.quick(host: DevMenu.Host, view: View, send: (string, string?) -> (), light: () -> ()): DevMenu.Built
	local content = column(host.content)
	local status = line(content, 1)
	for index, action in { "heal", "god", "ammo", "move", "extract", "chest", "respawn_chest", "redraw" } do
		chip(content, `dev.quick.{action}`, index + 1, function()
			send(action)
		end)
	end
	chip(content, "dev.quick.light", 10, light)
	chip(content, "dev.quick.telemetry", 11, function()
		send("telemetry")
	end)
	local function refresh()
		status.setKey(if view.result then `dev.quick.{view.result}` else "dev.quick_help")
	end
	refresh()
	return { refresh = refresh }
end

return Panel
