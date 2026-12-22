--!strict
-- Thông tin món đang chọn trong màn túi đồ (GĐ1.1 đợt 2; bản vẽ GĐ1.6 bản 1a chú thích 7, bản 1b khung 8,
-- bản 1c "thẻ nhỏ", bản 2a chú thích 5).
--   * Máy tính: bảng giữa có ảnh lớn, tên, nhóm món, các dòng số, các nút và hàng gán phím 4 đến 7.
--   * Điện thoại (compact): thẻ nhỏ cạnh ô vừa chạm, ô nhỏ, tên, trọng lượng và các nút, mỗi nút cao 44.
-- Mọi việc làm được bằng bấm nút, không cần chuột phải hay rê chuột (D-027). Nút bị khóa ghi lý do bên dưới.
-- Các nút tạo một lần rồi ẩn hiện, để chữ dịch chỉ đo một lần và bảng không nháy khi túi đồ đổi.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local BagView = require(ReplicatedStorage.Shared.Util.BagView)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Bar = require(script.Parent.Kit.Bar)
local Button = require(script.Parent.Kit.Button)
local Cell = require(script.Parent.Kit.Cell)
local Label = require(script.Parent.Kit.Label)
local Tokens = require(script.Parent.Kit.Tokens)

export type Info = {
	view: Cell.View,
	nameKey: string,
	kindKey: string, -- item_kind.<nhóm>
	placeKey: string?, -- tên vật chứa khi món nằm trong vật đang lục ("· trên xác lính")
	rows: { BagView.Row },
	actions: { BagView.Action },
	wear: boolean, -- nút trang bị ghi "Mặc" (giáp, mũ, balo) thay vì "Trang bị" (súng, dao)
	tagged: boolean,
	quick: number?, -- món đang nằm ở ngăn dùng nhanh này (nút của ngăn đó xanh); dùng cùng `assignable`
	quickCount: number, -- số ngăn dùng nhanh đang có (ô cố định cộng ngăn của túi đeo ngực)
	assignable: boolean,
	rankColors: { Color3 }?,
	repair: BagView.RepairPreview?, -- đồ sửa giáp: xem trước lần sửa món đang mặc (bản vẽ 1b khung 5)
}

export type Callbacks = {
	action: (BagView.ActionName) -> (),
	assign: (slot: number) -> (),
}

export type BagInfo = {
	instance: Frame,
	set: (Info?) -> (),
}

local ROW_HEIGHT = 34
local BAR_WIDTH = 84

local ACTION_ORDER: { BagView.ActionName } = { "take", "wear", "equip", "unequip", "use", "split", "drop" }
local VARIANTS: { [string]: Tokens.ButtonVariant } = {
	take = "primary",
	wear = "secondary",
	equip = "secondary",
	unequip = "secondary",
	use = "primary",
	split = "secondary",
	drop = "danger",
}
local ROW_KEYS: { [string]: string } = {
	tier = "bag.row.tier",
	rank = "bag.row.rank",
	points = "bag.row.points",
	durability = "bag.row.durability",
	maxDurability = "bag.row.max_durability",
	magazine = "loot.stat_mag",
	count = "loot.stat_count",
	useTime = "bag.row.use_time",
	weight = "loot.stat_weight",
	value = "loot.stat_value",
}

local BagInfo = {}

local function weightText(value: number): string
	return Text.get("loot.kg", { value = Text.fixed(value, 1) })
end

-- Chữ bên phải của một dòng.
local function rowValue(row: BagView.Row): string
	if row.kind == "durability" or row.kind == "magazine" or row.kind == "count" or row.kind == "points" then
		return Text.get("bag.ratio", { value = Text.number(row.value), max = Text.number(row.max or row.value) })
	elseif row.kind == "maxDurability" then
		if row.max and row.max ~= row.value then
			return Text.get("bag.max_new", { value = Text.number(row.value), max = Text.number(row.max) })
		end
		return Text.number(row.value)
	elseif row.kind == "useTime" then
		return Text.get("bag.seconds", { value = Text.fixed(row.value, 1) })
	elseif row.kind == "weight" then
		return weightText(row.value)
	end
	return Text.number(row.value)
end

local GOOD = Color3.fromHex(Tokens.button.primary.bottom)
local BAD = Color3.fromHex(Tokens.button.danger.bottom)
local TEXT = Color3.fromHex(Tokens.color.frameText)

-- Chữ một phân số độ bền "20 / 60".
local function ratioText(value: number, max: number): string
	return Text.get("bag.ratio", { value = Text.number(math.floor(value)), max = Text.number(math.floor(max)) })
end

-- Hai dòng xem trước sửa giáp: (tên dòng, chữ bên phải, màu chữ, chữ có RichText).
type RepairLine = { key: string, args: { [string]: any }?, value: string, color: Color3, rich: boolean }

local function repairLines(preview: BagView.RepairPreview): { RepairLine }
	local target = if preview.target == "helmet" then "helmet" else "armor"
	local label = if preview.tier
		then { key = `bag.repair.{target}_tier`, args = { tier = Text.number(preview.tier) } }
		else { key = `bag.repair.{target}`, args = nil }
	local lines: { RepairLine } = {}
	local reason = preview.reason
	if reason == nil and preview.durability and preview.maxDurability and preview.after and preview.afterMax then
		-- "20 / 60 → 57 / 57": phần sau mũi tên màu xanh. Chỉ số ở đây, nên RichText an toàn.
		local after = `<font color="#{GOOD:ToHex()}">{ratioText(preview.after, preview.afterMax)}</font>`
		table.insert(lines, {
			key = label.key,
			args = label.args,
			value = Text.get("bag.repair.preview", {
				now = ratioText(preview.durability, preview.maxDurability),
				after = after,
			}),
			color = TEXT,
			rich = true,
		})
		-- Mất bao nhiêu độ bền tối đa, tính trên số đã làm tròn như hai phân số ở dòng trên cho khớp nhau.
		local loss = math.floor(preview.maxDurability) - math.floor(preview.afterMax)
		if loss > 0 then
			table.insert(lines, {
				key = "bag.row.max_durability",
				value = Text.get("bag.repair.loss", { value = Text.number(loss) }),
				color = BAD,
				rich = false,
			})
		end
	else
		local valueKey = if reason == "no_piece"
			then "bag.repair.not_worn"
			elseif reason == "full" then "bag.repair.full"
			else "bag.repair.cannot"
		table.insert(lines, {
			key = label.key,
			args = label.args,
			value = Text.get(valueKey),
			color = if reason == "full" then TEXT else BAD,
			rich = false,
		})
	end
	return lines
end

local function list(parent: Instance, gap: number, horizontal: boolean?): UIListLayout
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, gap)
	layout.Parent = parent
	return layout
end

local function holder(name: string, order: number, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.LayoutOrder = order
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.Parent = parent
	return frame
end

type Chip = { frame: Frame, set: (number, { Color3 }?) -> () }

type RowView = {
	frame: Frame,
	label: Label.Label,
	value: Label.Label,
	bar: Bar.Bar,
	chip: Chip,
}

-- Ô số cấp đứng riêng (dòng "Cấp", "Bậc"): nền màu cấp, viền, số trắng có viền chữ.
local function makeChip(parent: Instance): Chip
	local frame = Instance.new("Frame")
	frame.Name = "Chip"
	frame.Size = UDim2.fromOffset(24, 24)
	frame.BorderSizePixel = 0
	frame.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	stroke.Color = Color3.fromHex(Tokens.color.outline)
	stroke.Thickness = 2
	stroke.Parent = frame
	local number = Label.create({
		name = "Number",
		style = "small",
		bold = true,
		color = Color3.fromHex(Tokens.color.white),
		outline = true,
		drop = false,
		xAlign = Enum.TextXAlignment.Center,
		parent = frame,
	})
	number.instance.AutomaticSize = Enum.AutomaticSize.None
	number.instance.Size = UDim2.fromScale(1, 1)
	return {
		frame = frame,
		set = function(value: number, colors: { Color3 }?)
			number.setValue(Text.number(value))
			Cell.paint(frame, colors or { Color3.new(1, 1, 1) })
		end,
	}
end

function BagInfo.create(parent: Instance, width: number, compact: boolean, callbacks: Callbacks): BagInfo
	local size = Tokens.size
	local root = Instance.new("Frame")
	root.Name = "Info"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromOffset(width, 0)
	root.AutomaticSize = Enum.AutomaticSize.Y
	root.Parent = parent
	list(root, 10)

	-- Ảnh món: ô lớn ở bảng giữa, ô thường ở thẻ nhỏ (tên đặt cạnh).
	local top = holder("Top", 1, root)
	list(top, 10, compact)
	local preview = Cell.create({
		name = "Preview",
		width = if compact then size.cell else width,
		height = if compact then size.cell else 150,
		layoutOrder = 1,
		parent = top,
	})
	preview.instance.Interactable = false
	local bigName = Label.create({
		name = "PreviewName",
		style = "body",
		color = Color3.fromHex(Tokens.color.cellText),
		xAlign = Enum.TextXAlignment.Center,
		wrap = true,
		parent = preview.instance,
	})
	bigName.instance.AutomaticSize = Enum.AutomaticSize.None
	bigName.instance.AnchorPoint = Vector2.new(0.5, 0.5)
	bigName.instance.Position = UDim2.fromScale(0.5, 0.5)
	bigName.instance.Size = UDim2.new(1, -40, 1, -40)
	bigName.instance.ZIndex = 3
	bigName.instance.Visible = not compact

	local titles = Instance.new("Frame")
	titles.Name = "Titles"
	titles.LayoutOrder = 2
	titles.BackgroundTransparency = 1
	titles.Size = if compact then UDim2.fromOffset(width - size.cell - 10, 0) else UDim2.fromScale(1, 0)
	titles.AutomaticSize = Enum.AutomaticSize.Y
	titles.Parent = top
	list(titles, 2)
	local title = Label.create({
		name = "Title",
		style = if compact then "heading" else "title",
		color = Color3.fromHex(Tokens.color.white),
		outline = true,
		wrap = true,
		parent = titles,
	})
	title.instance.AutomaticSize = Enum.AutomaticSize.Y
	title.instance.Size = UDim2.fromScale(1, 0)
	title.instance.LayoutOrder = 1
	local subtitle = Label.create({
		name = "Subtitle",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		wrap = true,
		parent = titles,
	})
	subtitle.instance.AutomaticSize = Enum.AutomaticSize.Y
	subtitle.instance.Size = UDim2.fromScale(1, 0)
	subtitle.instance.LayoutOrder = 2

	-- Các dòng số (bảng giữa); thẻ nhỏ chỉ có một dòng trọng lượng dưới tên.
	local rowsFrame = holder("Rows", 2, root)
	list(rowsFrame, 0)
	rowsFrame.Visible = not compact
	local rowViews: { RowView } = {}
	local function rowAt(index: number): RowView
		local existing = rowViews[index]
		if existing then
			return existing
		end
		local frame = Instance.new("Frame")
		frame.Name = `Row{index}`
		frame.LayoutOrder = index
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
		frame.Parent = rowsFrame
		local line = Instance.new("Frame")
		line.Name = "Line"
		line.Size = UDim2.new(1, 0, 0, 1)
		line.BackgroundColor3 = Color3.fromHex(Tokens.color.frameLine)
		line.BackgroundTransparency = Tokens.color.frameLineTransparency
		line.BorderSizePixel = 0
		line.Parent = frame
		local label = Label.create({
			name = "Label",
			style = "body",
			color = Color3.fromHex(Tokens.color.frameTextDim),
			parent = frame,
		})
		label.instance.AnchorPoint = Vector2.new(0, 0.5)
		label.instance.Position = UDim2.fromScale(0, 0.5)
		-- Bên phải: thanh độ bền, số, ô số cấp, xếp sát phải.
		local right = Instance.new("Frame")
		right.Name = "Right"
		right.AnchorPoint = Vector2.new(1, 0.5)
		right.Position = UDim2.fromScale(1, 0.5)
		right.BackgroundTransparency = 1
		right.AutomaticSize = Enum.AutomaticSize.XY
		right.Size = UDim2.fromOffset(0, 0)
		right.Parent = frame
		local rightRow = list(right, 8, true)
		rightRow.VerticalAlignment = Enum.VerticalAlignment.Center
		local bar = Bar.create({
			name = "Bar",
			color = Color3.fromHex(Tokens.button.primary.bottom),
			width = BAR_WIDTH,
			height = 14,
			layoutOrder = 1,
			parent = right,
		})
		bar.instance.Visible = false
		local value = Label.create({
			name = "Value",
			style = "body",
			bold = true,
			color = Color3.fromHex(Tokens.color.frameText),
			xAlign = Enum.TextXAlignment.Right,
			parent = right,
		})
		value.instance.LayoutOrder = 2
		local chip = makeChip(right)
		chip.frame.LayoutOrder = 3
		chip.frame.Visible = false
		local made: RowView = { frame = frame, label = label, value = value, bar = bar, chip = chip }
		rowViews[index] = made
		return made
	end

	local weightLine = Label.create({
		name = "WeightLine",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		parent = titles,
	})
	weightLine.instance.LayoutOrder = 3
	weightLine.instance.Visible = compact

	local lockNote = Label.create({
		name = "LockNote",
		key = "bag.locked_note",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		wrap = true,
		parent = root,
	})
	lockNote.instance.LayoutOrder = 3
	lockNote.instance.AutomaticSize = Enum.AutomaticSize.Y
	lockNote.instance.Size = UDim2.fromScale(1, 0)

	local reason = Label.create({
		name = "Reason",
		style = "small",
		bold = true,
		color = Color3.fromHex(Tokens.color.accent),
		wrap = true,
		parent = root,
	})
	reason.instance.LayoutOrder = 4
	reason.instance.AutomaticSize = Enum.AutomaticSize.Y
	reason.instance.Size = UDim2.fromScale(1, 0)

	-- Nút: xuống dòng khi chữ dịch dài (bản vẽ 1c, chữ tiếng Đức).
	local buttonsFrame = holder("Buttons", 5, root)
	local buttonRow = list(buttonsFrame, 8, true)
	buttonRow.Wraps = true
	local buttons: { [string]: Button.Button } = {}
	for index, name in ACTION_ORDER do
		local made = Button.create({
			name = name,
			variant = VARIANTS[name],
			key = `bag.action.{name}`,
			keyHint = if name == "take" then UserInputService:GetStringForKeyCode(Enum.KeyCode.F) else nil,
			layoutOrder = index,
			parent = buttonsFrame,
		})
		made.instance.Visible = false
		made.activated:Connect(function()
			callbacks.action(name)
		end)
		buttons[name] = made
	end

	-- Cho vào ngăn dùng nhanh 4, 5, 6... (bản vẽ 1b khung 8; từ hợp đồng v5 ngăn chứa đồ thật nên nút chuyển
	-- món vào ngăn, không còn gán phím): nút xanh là ngăn món đang nằm. Túi đeo ngực thêm nút, hàng tự xuống dòng.
	local assignFrame = holder("Assign", 6, root)
	local assignList = list(assignFrame, 8, true)
	assignList.VerticalAlignment = Enum.VerticalAlignment.Center
	assignList.Wraps = true
	assignFrame.Visible = false
	local assignLabel = Label.create({
		name = "AssignLabel",
		key = "bag.assign",
		style = "body",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		parent = assignFrame,
	})
	assignLabel.instance.LayoutOrder = 0
	local assignButtons: { Button.Button } = {}
	for slot = 1, Config.quickMax do
		local made = Button.create({
			name = `Key{slot}`,
			variant = "neutral",
			key = "bag.quick_key",
			args = { key = BagView.quickKey(slot) },
			minWidth = size.touchMin,
			layoutOrder = slot,
			parent = assignFrame,
		})
		made.activated:Connect(function()
			callbacks.assign(slot)
		end)
		assignButtons[slot] = made
	end
	assignFrame.Visible = false

	local function set(info: Info?)
		root.Visible = info ~= nil
		if info == nil then
			return
		end
		preview.set(if compact then info.view else nil)
		if not compact then
			-- Ô lớn: chỉ giữ ô số cấp và vạch bậc, tên món chữ to ở giữa (tới khi có icon).
			local big = table.clone(info.view)
			big.nameKey = nil
			big.count = nil
			big.countText = nil
			preview.set(big)
			bigName.setKey(if info.view.image then nil else info.nameKey)
		end
		title.setKey(info.nameKey)
		if info.placeKey then
			subtitle.setKey("bag.kind_on", { kind = Text.get(info.kindKey), place = Text.get(info.placeKey) })
		else
			subtitle.setKey(info.kindKey)
		end

		local weightRow: BagView.Row? = nil
		local shown = 0
		if info.repair then
			for _, line in repairLines(info.repair) do
				shown += 1
				local view = rowAt(shown)
				view.frame.Visible = true
				view.frame.LayoutOrder = shown
				view.label.setKey(line.key, line.args)
				view.chip.frame.Visible = false
				view.bar.instance.Visible = false
				view.value.instance.Visible = true
				view.value.instance.RichText = line.rich
				view.value.setValue(line.value)
				view.value.setColor(line.color)
			end
		end
		for _, row in info.rows do
			if row.kind == "weight" then
				weightRow = row
			end
			shown += 1
			local view = rowAt(shown)
			view.frame.Visible = true
			view.frame.LayoutOrder = shown
			view.label.setKey(ROW_KEYS[row.kind])
			local isChip = row.kind == "tier" or row.kind == "rank"
			view.chip.frame.Visible = isChip
			view.value.instance.Visible = not isChip
			view.bar.instance.Visible = row.kind == "durability"
			view.value.instance.RichText = false
			view.value.setColor(TEXT)
			if isChip then
				view.chip.set(row.value, info.rankColors)
			else
				view.value.setValue(rowValue(row))
			end
			if row.kind == "durability" then
				local fraction = if row.max and row.max > 0 then row.value / row.max else 0
				view.bar.set(fraction)
				view.bar.setColor(
					Color3.fromHex(if fraction < 0.25 then Tokens.color.accent else Tokens.button.primary.bottom)
				)
			end
		end
		for index = shown + 1, #rowViews do
			rowViews[index].frame.Visible = false
		end
		weightLine.setValue(if weightRow then weightText(weightRow.value) else "")

		lockNote.instance.Visible = info.tagged
		local reasonKey: string? = nil
		local reasonArgs: { [string]: any }? = nil
		local visible: { [string]: BagView.Action } = {}
		for _, action in info.actions do
			visible[action.name] = action
			if not action.enabled and action.reasonKey and reasonKey == nil then
				reasonKey = action.reasonKey
				reasonArgs = action.reasonArgs
			end
		end
		reason.instance.Visible = reasonKey ~= nil
		if reasonKey then
			reason.setKey(reasonKey, reasonArgs)
		end
		for name, button in buttons do
			local action = visible[name]
			-- Thẻ nhỏ trên điện thoại chỉ có nút dùng được (bản vẽ 1c).
			button.instance.Visible = action ~= nil and (not compact or action.enabled)
			if action then
				button.setEnabled(action.enabled)
			end
		end
		buttons.equip.setKey(if info.wear then "bag.action.wear" else "bag.action.equip")
		assignFrame.Visible = info.assignable and not compact
		for slot, button in assignButtons do
			button.instance.Visible = slot <= info.quickCount
			button.setVariant(if info.quick == slot then "primary" else "neutral")
		end
	end

	set(nil)
	return { instance = root, set = set }
end

return BagInfo
