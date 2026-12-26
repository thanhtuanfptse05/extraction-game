--!strict
-- Phần "Súng" của menu dev (GĐ4-SÚNG phần 3; bản vẽ docs/design/GD4/GD4-chinh-sung-1-pc.png, -2-dien-thoai.png).
-- Chỉ vẽ và báo thao tác; server sửa số rồi gửi trạng thái về (GunTuningController).
--   * Ô số là số đang đặt cho khẩu súng, chưa tính phụ kiện. Khi phụ kiện làm số đó đổi thì cột bên trái có thêm
--     dòng "lắp ...": số thật sau khi lắp.
--   * Ô cam là số khác gốc, nút cuối dòng trả riêng dòng đó về gốc.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GunTuning = require(ReplicatedStorage.Shared.Util.GunTuning)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Guns = require(ReplicatedStorage.Shared.Config.Guns)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Tuning = require(ReplicatedStorage.Shared.Config.GunTuning)
local TuningSets = require(ReplicatedStorage.Shared.Util.TuningSets)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)
local Button = require(script.Parent.Kit.Button)
local DevBits = require(script.Parent.DevBits)
local DevMenu = require(script.Parent.DevMenu)
local GunPreview = require(script.Parent.GunPreview)
local Label = require(script.Parent.Kit.Label)
local Tokens = require(script.Parent.Kit.Tokens)

export type View = {
	enabled: boolean,
	loaded: boolean,
	canSave: boolean,
	gun: string,
	tab: string,
	all: { [string]: TuningSets.Sets },
}
export type Actions = {
	selectGun: (id: string) -> (),
	setTab: (tab: string) -> (),
	send: (action: string, id: any?, value: number?) -> (),
	enable: (boolean) -> (),
}

local GunTuningPanel = {}

local DIM = Color3.fromHex(Tokens.color.frameTextDim)
local TUNED = Color3.fromHex("#C25A00")
local ACCENT = Color3.fromHex(Tokens.color.accent)
local OUTLINE = Color3.fromHex(Tokens.color.outline)

local EMPTY = TuningSets.new()

local function setsOf(view: View): TuningSets.Sets
	return view.all[view.gun] or EMPTY
end

local function gunName(id: string): string
	local def = Items.byId[id]
	return if def then def.nameKey else id
end

local function groupOf(id: string): string
	return Weapons.guns[id].group
end

local function gunsOf(group: string): { string }
	local list: { string } = {}
	for _, id in Weapons.order do
		if groupOf(id) == group then
			table.insert(list, id)
		end
	end
	return list
end

-- Khẩu cách khẩu đang chọn `step` chỗ, vòng lại khi hết.
local function neighbour(id: string, step: number): string
	local index = table.find(Weapons.order, id) or 1
	return Weapons.order[(index - 1 + step) % #Weapons.order + 1]
end

type Row = { update: () -> () }

function GunTuningPanel.build(host: DevMenu.Host, actions: Actions, getView: () -> View): DevMenu.Built
	local compact = host.compact
	local content = host.content
	local chipHeight = if compact then 44 else 36
	local exporting = false
	local refresh: () -> ()

	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, if compact then 5 else 8)
	list.Parent = content

	local updates: { () -> () } = {} -- phần đứng yên của bảng
	local function onUpdate(callback: () -> ())
		table.insert(updates, callback)
	end

	local function switch(order: number, parent: Instance)
		local _, setSwitch = DevBits.switch(order, parent, function()
			actions.enable(not getView().enabled)
		end)
		onUpdate(function()
			setSwitch(getView().enabled)
		end)
	end

	local function stepSet(direction: number)
		local sets = setsOf(getView())
		actions.send("select", (sets.current + direction) % (#sets.saved + 1))
	end

	if compact then
		-- Hàng trên: đổi khẩu, đổi bản số, công tắc, đóng.
		local top = DevBits.row("Top", 1, 6, false, content)
		local gunLabel = DevBits.cycler("Gun", 1, 168, top, function(direction: number)
			actions.selectGun(neighbour(getView().gun, direction))
		end)
		local setLabel = DevBits.cycler("Set", 2, 140, top, stepSet)
		switch(3, top)
		local close = Button.create({
			name = "Close",
			variant = "neutral",
			key = "tune.close",
			small = true,
			layoutOrder = 4,
			parent = top,
		})
		close.activated:Connect(host.close)
		local preview = Instance.new("Frame")
		preview.Name = "SelectedGun"
		preview.BackgroundTransparency = 1
		preview.LayoutOrder = 2
		preview.Size = UDim2.new(1, 0, 0, 32)
		preview.Parent = content
		local previewGun: string? = nil
		onUpdate(function()
			local view = getView()
			local sets = setsOf(view)
			local gun = Guns.byItem[view.gun]
			if gun and gun ~= previewGun then
				preview:ClearAllChildren()
				GunPreview.mount(preview, gun, UDim2.fromOffset(120, 32), UDim2.new(0.5, -60, 0, 0))
				previewGun = gun
			end
			gunLabel.setKey(gunName(view.gun))
			setLabel.setKey(if sets.current == 0 then "tune.set_original" else "tune.set", { index = sets.current })
			setLabel.setColor(if TuningSets.dirty(sets) then TUNED else Color3.fromHex(Tokens.color.cellText))
		end)
	else
		local header = host.header
		if header then
			local row = DevBits.row("Use", 1, 10, false, header)
			row.Size = UDim2.fromScale(0, 0)
			row.AutomaticSize = Enum.AutomaticSize.XY
			Label.create({ name = "Text", style = "small", key = "tune.use_tuned", color = DIM, parent = row }).instance.LayoutOrder =
				1
			switch(2, row)
		end

		local groups = DevBits.row("Groups", 1, 5, true, content)
		for index, group in GunTuning.GROUPS do
			local chip = DevBits.chip({
				name = group,
				key = `tune.group.{group}`,
				order = index,
				height = chipHeight,
				parent = groups,
				onPress = function()
					if groupOf(getView().gun) ~= group then
						actions.selectGun(gunsOf(group)[1])
					end
				end,
			})
			onUpdate(function()
				chip.setOn(groupOf(getView().gun) == group)
			end)
		end

		-- Các khẩu của nhóm đang chọn và nút lấy súng.
		local cells = DevBits.row("Guns", 2, 6, true, content)
		local shownGroup = ""
		local cellUpdates: { () -> () } = {}
		local takeButton = Button.create({
			name = "Take",
			variant = "secondary",
			key = "tune.take",
			layoutOrder = 100,
			parent = cells,
		})
		takeButton.activated:Connect(function()
			actions.send("take")
		end)
		local function gunCell(id: string, order: number)
			local cell = Instance.new("TextButton")
			cell.Name = id
			cell.Text = ""
			cell.LayoutOrder = order
			cell.Size = UDim2.fromOffset(88, 62)
			cell.BackgroundColor3 = Color3.fromHex(Tokens.color.cell)
			cell.Parent = cells
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 12)
			corner.Parent = cell
			local stroke = Instance.new("UIStroke")
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Parent = cell
			local gun = Guns.byItem[id]
			if gun then
				GunPreview.mount(cell, gun, UDim2.new(1, -14, 0, 36), UDim2.fromOffset(7, 4))
			end
			local label = Label.create({
				name = "Name",
				style = "tiny",
				key = gunName(id),
				color = Color3.fromHex(Tokens.color.cellText),
				xAlign = Enum.TextXAlignment.Center,
				wrap = true,
				parent = cell,
			})
			label.instance.AutomaticSize = Enum.AutomaticSize.None
			label.instance.Position = UDim2.new(0, 3, 1, -20)
			label.instance.Size = UDim2.new(1, -6, 0, 18)
			local dot = Instance.new("Frame")
			dot.Name = "Tuned"
			dot.AnchorPoint = Vector2.new(1, 0)
			dot.Position = UDim2.new(1, -5, 0, 5)
			dot.Size = UDim2.fromOffset(9, 9)
			dot.BackgroundColor3 = DevBits.CHANGED
			dot.Parent = cell
			local round = Instance.new("UICorner")
			round.CornerRadius = UDim.new(1, 0)
			round.Parent = dot
			cell.Activated:Connect(function()
				actions.selectGun(id)
			end)
			table.insert(cellUpdates, function()
				local view = getView()
				local selected = view.gun == id
				stroke.Color = if selected then ACCENT else OUTLINE
				stroke.Thickness = if selected then 4 else 3
				local sets = view.all[id]
				dot.Visible = sets ~= nil and not TuningSets.isEmpty(sets.draft)
			end)
		end
		onUpdate(function()
			local group = groupOf(getView().gun)
			if group ~= shownGroup then
				shownGroup = group
				for _, child in cells:GetChildren() do
					if child:IsA("TextButton") and child ~= takeButton.instance then
						child:Destroy()
					end
				end
				table.clear(cellUpdates)
				for index, id in gunsOf(group) do
					gunCell(id, index)
				end
			end
			for _, callback in cellUpdates do
				callback()
			end
		end)

		-- Bản số.
		local setsRow = DevBits.row("Sets", 3, 6, true, content)
		Label.create({ name = "Title", style = "stat", key = "tune.sets", parent = setsRow }).instance.LayoutOrder = 1
		for index = 0, Tuning.maxSets do
			local chip = DevBits.chip({
				name = `Set{index}`,
				key = if index == 0 then "tune.set_original" else "tune.set",
				args = { index = index },
				order = index + 2,
				height = 44,
				parent = setsRow,
				onPress = function()
					actions.send("select", index)
				end,
			})
			onUpdate(function()
				local sets = setsOf(getView())
				chip.instance.Visible = index <= #sets.saved
				chip.setOn(index == sets.current)
			end)
		end
		local new = DevBits.chip({
			name = "New",
			key = "tune.new_set",
			order = 50,
			height = 44,
			parent = setsRow,
			onPress = function()
				actions.send("new")
			end,
		})
		onUpdate(function()
			new.instance.Visible = #setsOf(getView()).saved < Tuning.maxSets
		end)
	end

	-- Mục chỉ số: PC tự xuống dòng, điện thoại cuộn ngang.
	local tabParent: Instance
	if compact then
		local scroller = Instance.new("ScrollingFrame")
		scroller.Name = "Tabs"
		scroller.LayoutOrder = 4
		scroller.BackgroundTransparency = 1
		scroller.BorderSizePixel = 0
		scroller.Size = UDim2.new(1, 0, 0, 46)
		scroller.CanvasSize = UDim2.fromScale(0, 0)
		scroller.AutomaticCanvasSize = Enum.AutomaticSize.X
		scroller.ScrollingDirection = Enum.ScrollingDirection.X
		scroller.ScrollBarThickness = 0
		scroller.Parent = content
		local tabList = Instance.new("UIListLayout")
		tabList.FillDirection = Enum.FillDirection.Horizontal
		tabList.VerticalAlignment = Enum.VerticalAlignment.Center
		tabList.SortOrder = Enum.SortOrder.LayoutOrder
		tabList.Padding = UDim.new(0, 5)
		tabList.Parent = scroller
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 2)
		pad.PaddingRight = UDim.new(0, 2)
		pad.Parent = scroller
		tabParent = scroller
	else
		tabParent = DevBits.row("Tabs", 4, 5, true, content)
	end
	for index, tab in GunTuning.TABS do
		local chip = DevBits.chip({
			name = tab,
			key = `tune.tab.{tab}`,
			order = index,
			height = chipHeight,
			style = if compact then "tiny" else "small",
			parent = tabParent,
			onPress = function()
				exporting = false
				actions.setTab(tab)
			end,
		})
		onUpdate(function()
			chip.setOn(not exporting and getView().tab == tab)
		end)
	end

	local notice = Label.create({ name = "Notice", style = "tiny", color = TUNED, wrap = true, parent = content })
	notice.instance.LayoutOrder = 5
	notice.instance.Size = UDim2.fromScale(1, 0)
	notice.instance.AutomaticSize = Enum.AutomaticSize.Y
	onUpdate(function()
		local view = getView()
		notice.instance.Visible = not view.loaded or not view.canSave
		notice.setKey(if view.loaded then "tune.store_failed" else "tune.loading")
	end)

	-- Danh sách chỉ số.
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Rows"
	scroll.LayoutOrder = 6
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Size = UDim2.fromScale(1, 0)
	scroll.CanvasSize = UDim2.fromScale(0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.ScrollBarThickness = 6
	scroll.ScrollBarImageColor3 = OUTLINE
	scroll.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	scroll.Parent = content
	local scrollFill = Instance.new("UIFlexItem")
	scrollFill.FlexMode = Enum.UIFlexMode.Fill
	scrollFill.Parent = scroll
	local scrollList = Instance.new("UIListLayout")
	scrollList.SortOrder = Enum.SortOrder.LayoutOrder
	scrollList.Padding = UDim.new(0, 2)
	scrollList.Parent = scroll

	-- Đoạn chữ xuất số.
	local export = Instance.new("Frame")
	export.Name = "Export"
	export.LayoutOrder = 6
	export.BackgroundTransparency = 1
	export.Size = UDim2.fromScale(1, 0)
	export.Visible = false
	export.Parent = content
	local exportFill = Instance.new("UIFlexItem")
	exportFill.FlexMode = Enum.UIFlexMode.Fill
	exportFill.Parent = export
	local hint = Label.create({ name = "Hint", style = "small", color = DIM, wrap = true, parent = export })
	hint.instance.AutomaticSize = Enum.AutomaticSize.None
	hint.instance.Size = UDim2.new(1, 0, 0, 40)
	local exportBox = Instance.new("TextBox")
	exportBox.Name = "Text"
	exportBox.Position = UDim2.fromOffset(0, 44)
	exportBox.Size = UDim2.new(1, 0, 1, -44)
	exportBox.BackgroundColor3 = Color3.fromHex(Tokens.color.white)
	exportBox.BorderSizePixel = 0
	exportBox.MultiLine = true
	exportBox.TextEditable = false
	exportBox.ClearTextOnFocus = false
	exportBox.TextWrapped = true
	exportBox.ClipsDescendants = true
	exportBox.TextXAlignment = Enum.TextXAlignment.Left
	exportBox.TextYAlignment = Enum.TextYAlignment.Top
	exportBox.Font = Enum.Font.Code
	exportBox.TextSize = 14
	exportBox.TextColor3 = Color3.fromHex(Tokens.color.cellText)
	exportBox.Text = "" -- đoạn số cho người ghi vào repo, đặt lúc bấm Xuất số
	exportBox.Parent = export

	local rows: { Row } = {}
	local signature = ""

	local function fieldRow(def: GunTuning.Field, order: number)
		local frame = DevBits.row(def.id, order, if compact then 6 else 8, false, scroll)
		frame.AutomaticSize = Enum.AutomaticSize.None
		frame.Size = UDim2.new(1, 0, 0, 48)
		local name = Label.create({ name = "Name", style = "small", key = def.nameKey, wrap = true, parent = frame })
		name.instance.LayoutOrder = 1
		name.instance.AutomaticSize = Enum.AutomaticSize.None
		name.instance.Size = UDim2.fromOffset(0, 46)
		local grow = Instance.new("UIFlexItem")
		grow.FlexMode = Enum.UIFlexMode.Fill
		grow.Parent = name.instance
		if not item.look then
			local unsubscribe = Text.onLanguageChanged(function()
				name.setKey("dev.attachment_stats_only", { name = Text.get(item.nameKey) })
			end)
			frame.Destroying:Connect(unsubscribe)
		end

		local side = Instance.new("Frame")
		side.Name = "Side"
		side.LayoutOrder = 2
		side.BackgroundTransparency = 1
		side.Size = UDim2.fromOffset(if compact then 74 else 92, 46)
		side.Parent = frame
		local sideList = Instance.new("UIListLayout")
		sideList.HorizontalAlignment = Enum.HorizontalAlignment.Right
		sideList.VerticalAlignment = Enum.VerticalAlignment.Center
		sideList.SortOrder = Enum.SortOrder.LayoutOrder
		sideList.Parent = side
		local base = Label.create({ name = "Base", style = "tiny", color = DIM, parent = side })
		base.instance.LayoutOrder = 1
		local fitted = Label.create({ name = "Fitted", style = "tiny", bold = true, color = TUNED, parent = side })
		fitted.instance.LayoutOrder = 2

		local stepper = DevBits.stepper(3, if compact then 164 else 178, frame, function(steps: number)
			actions.send("nudge", def.id, steps)
		end, function(text: string)
			local typed = DevBits.parse(text)
			if typed then
				actions.send("set", def.id, typed / def.show)
			end
		end)
		local undoHolder = Instance.new("Frame")
		undoHolder.Name = "Undo"
		undoHolder.LayoutOrder = 4
		undoHolder.BackgroundTransparency = 1
		undoHolder.Size = UDim2.fromOffset(38, 44)
		undoHolder.Parent = frame
		local undo = Instance.new("TextButton")
		undo.Name = "Button"
		undo.Size = UDim2.fromScale(1, 1)
		undo.BackgroundTransparency = 1
		undo.Font = Enum.Font.SourceSans
		undo.TextSize = 20
		undo.Text = "🔄" -- i18n-ignore: ký tự icon tạm, trả dòng này về gốc
		undo.Parent = undoHolder
		undo.Activated:Connect(function()
			actions.send("reset", def.id)
		end)

		table.insert(rows, {
			update = function()
				local view = getView()
				local sheet = GunTuning.sheet(view.gun)
				if sheet == nil or sheet.byId[def.id] == nil then
					return
				end
				local draft = setsOf(view).draft
				local value = GunTuning.valueOf(sheet, draft, def.id)
				local changed = draft.edits[def.id] ~= nil
				stepper.set(DevBits.format(value * def.show, def.places), changed)
				undo.Visible = changed
				base.setKey("tune.base", { value = DevBits.format(sheet.baseValue[def.id] * def.show, def.places) })
				local after: number? = nil
				if def.item == nil and next(draft.parts) ~= nil then
					local gun = GunTuning.build(view.gun, draft)
					after = if gun then GunTuning.fitted(gun, def) else nil
				end
				local differs = after ~= nil and math.abs(after - value) * def.show > 0.5 * 10 ^ -def.places
				fitted.instance.Visible = differs
				if after and differs then
					fitted.setKey("tune.fitted", { value = DevBits.format(after * def.show, def.places) })
				end
			end,
		})
	end

	local function heading(key: string, order: number)
		local label = Label.create({ name = "Heading", style = "stat", key = key, color = DIM, parent = scroll })
		label.instance.LayoutOrder = order
	end

	local function itemRow(gunId: string, item: Types.AttachmentDef, order: number, fittedNow: boolean)
		local frame = DevBits.row(item.id, order, 8, false, scroll)
		frame.AutomaticSize = Enum.AutomaticSize.None
		frame.Size = UDim2.new(1, 0, 0, 48)
		local gun = Guns.byItem[gunId]
		if gun and item.look then
			local art = Instance.new("Frame")
			art.Name = "AttachmentArt"
			art.BackgroundTransparency = 1
			art.Size = UDim2.fromOffset(52, 44)
			art.Parent = frame
			GunPreview.mount(art, gun, UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), item.look)
		end
		local name = Label.create({
			name = "Name",
			style = "body",
			bold = fittedNow,
			key = if item.look then item.nameKey else "dev.attachment_stats_only",
			args = if item.look then nil else { name = Text.get(item.nameKey) },
			wrap = true,
			parent = frame,
		})
		name.instance.LayoutOrder = 1
		name.instance.AutomaticSize = Enum.AutomaticSize.None
		name.instance.Size = UDim2.fromOffset(0, 46)
		local grow = Instance.new("UIFlexItem")
		grow.FlexMode = Enum.UIFlexMode.Fill
		grow.Parent = name.instance
		DevBits.chip({
			name = "Fit",
			key = if fittedNow then "tune.remove" else "tune.fit",
			order = 2,
			height = 44,
			parent = frame,
			onPress = function()
				actions.send("item", item.id)
			end,
		}).setOn(fittedNow)
	end

	local function rebuildRows(view: View)
		for _, child in scroll:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		rows = {}
		local sheet = GunTuning.sheet(view.gun)
		if sheet == nil then
			return
		end
		local order = 0
		local function nextOrder(): number
			order += 1
			return order
		end
		if view.tab ~= "attachments" then
			for _, def in sheet.fields do
				if def.tab == view.tab then
					fieldRow(def, nextOrder())
				end
			end
			return
		end
		if #sheet.items == 0 then
			heading("tune.no_attachments", nextOrder())
			return
		end
		local parts = setsOf(view).draft.parts
		for _, slot in Types.ATTACHMENT_SLOTS do
			local first = true
			for _, item in sheet.items do
				if item.slot ~= slot then
					continue
				end
				if first then
					first = false
					heading(`tune.slot.{slot}`, nextOrder())
				end
				local fittedNow = parts[slot] == item.id
				itemRow(view.gun, item, nextOrder(), fittedNow)
				if fittedNow then
					for _, def in sheet.itemFields[item.id] do
						fieldRow(def, nextOrder())
					end
				end
			end
		end
	end

	-- Hàng nút cuối.
	local bottom = DevBits.row("Buttons", 7, if compact then 7 else 10, true, content)
	local gapUnder = Instance.new("UIPadding")
	gapUnder.PaddingBottom = UDim.new(0, Tokens.size.buttonLip)
	gapUnder.Parent = bottom
	local function button(name: string, variant: Tokens.ButtonVariant, key: string, order: number, press: () -> ())
		local made = Button.create({
			name = name,
			variant = variant,
			key = key,
			small = compact,
			layoutOrder = order,
			keyHint = if name == "Close" then "F4" else nil,
			parent = bottom,
		})
		made.activated:Connect(press)
		return made
	end
	local save = button("Save", "primary", "tune.save", 1, function()
		actions.send("save")
	end)
	button("Original", "neutral", "tune.load_original", 2, function()
		actions.send("select", 0)
	end)
	if compact then
		button("Take", "secondary", "tune.take", 3, function()
			actions.send("take")
		end)
	end
	local exportButton = button("Export", "neutral", "tune.export", 4, function()
		exporting = not exporting
		refresh()
	end)
	if not compact then
		button("Close", "neutral", "tune.close", 5, host.close)
	end
	onUpdate(function()
		local view = getView()
		local sets = setsOf(view)
		local full = sets.current == 0 and #sets.saved >= Tuning.maxSets
		save.setEnabled(view.loaded and TuningSets.dirty(sets) and not full)
		if not compact and sets.current > 0 then
			save.setKey("tune.save_set", { index = sets.current })
		else
			save.setKey("tune.save")
		end
		exportButton.setKey(if exporting then "tune.export_back" else "tune.export")
	end)

	function refresh()
		local view = getView()
		for _, callback in updates do
			callback()
		end
		scroll.Visible = not exporting
		export.Visible = exporting
		if exporting then
			local text = GunTuning.export(view.all)
			hint.setKey(if text == "" then "tune.export_none" else "tune.export_hint")
			exportBox.Visible = text ~= ""
			exportBox.Text = text -- i18n-ignore: đoạn số cho người ghi vào repo, không phải chữ cho người chơi
			return
		end
		local parts: { string } = {}
		if view.tab == "attachments" then
			for slot, item in setsOf(view).draft.parts do
				table.insert(parts, `{slot}={item}`)
			end
			table.sort(parts)
		end
		local current = `{view.gun}|{view.tab}|{table.concat(parts, ",")}`
		if current ~= signature then
			local sameList = string.match(current, "^[^|]*|[^|]*") == string.match(signature, "^[^|]*|[^|]*")
			signature = current
			rebuildRows(view)
			if not sameList then
				scroll.CanvasPosition = Vector2.zero
			end
		end
		for _, row in rows do
			row.update()
		end
	end

	return { refresh = refresh }
end

-- Nhãn nhỏ khi đã đóng menu: tên khẩu, bản số, và đang chỉnh hay không. Trả về khóa chuỗi, tham số, có đang chỉnh không.
function GunTuningPanel.tag(
	gunId: string,
	sets: TuningSets.Sets?,
	enabled: boolean
): (string, { [string]: any }, boolean)
	local current = sets or EMPTY
	local set = if current.current == 0
		then Text.get("tune.set_original")
		else Text.get("tune.set", { index = current.current })
	local args: { [string]: any } = { gun = Text.get(gunName(gunId)), set = set }
	if TuningSets.isEmpty(current.draft) then
		return "tune.tag", args, false
	end
	args.state = Text.get(
		if not enabled then "tune.tag_off" elseif TuningSets.dirty(current) then "tune.tag_unsaved" else "tune.tag_tuned"
	)
	return "tune.tag_state", args, enabled
end

return GunTuningPanel
