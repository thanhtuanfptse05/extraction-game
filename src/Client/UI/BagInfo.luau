--!strict
-- Thẻ món của màn túi đồ: mở cạnh ô vừa chọn (bản vẽ GĐ1.6 bản 1a chú thích 4, bản 1b khung 5 và 8, bản 2a
-- chú thích 5, bản 6 ô 2; khung ba cột Tuán duyệt 20/12, thay bảng giữa cũ).
--   * Máy tính: ô món, tên, nhóm món, các dòng số, lý do nút bị khóa, các nút.
--   * Điện thoại (compact): ô món, tên, trọng lượng và các nút dùng được, mỗi nút cao 44 (bản 1c).
-- Không còn hàng "Cho vào ô": muốn dùng nhanh thì kéo món vào ngăn của túi ngực (Tuán chốt 20/12).
-- Mọi việc làm được bằng bấm nút, không cần chuột phải hay rê chuột (D-027). Nút bị khóa ghi lý do bên trên.
-- Các nút tạo một lần rồi ẩn hiện, để chữ dịch chỉ đo một lần và bảng không nháy khi túi đồ đổi.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local BagView = require(ReplicatedStorage.Shared.View.BagView)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Bar = require(script.Parent.Kit.Bar)
local U = require(script.Parent.UIComponents)
local Theme = require(script.Parent.UITheme)
local Eye = require(script.Parent.InspectEye)
local Cell = require(script.Parent.Kit.Cell)
local Label = require(script.Parent.Kit.Label)
local Tokens = require(script.Parent.Kit.Tokens)

export type Info = {
	uid: string,
	damage: number?,
	rpm: number?,
	view: Cell.View,
	nameKey: string,
	kindKey: string, -- item_kind.<nhóm>
	kindArgs: { [string]: any }?, -- tham số của kindKey (túi đeo ngực: số ngăn thêm)
	placeKey: string?, -- tên vật chứa khi món nằm trong vật đang lục ("· trên xác lính")
	rows: { BagView.Row },
	actions: { BagView.Action },
	wear: boolean, -- nút trang bị ghi "Mặc" (giáp, mũ, balo) thay vì "Trang bị" (súng, dao)
	tagged: boolean,
	rankColors: { Color3 }?,
	repair: BagView.RepairPreview?, -- đồ sửa giáp: xem trước lần sửa món đang mặc (bản vẽ 1b khung 5)
}

export type Callbacks = {
	action: (BagView.ActionName) -> (),
}

export type BagInfo = {
	instance: Frame,
	set: (Info?) -> (),
}

local ROW_HEIGHT = 30 -- dòng của thẻ món (bản vẽ: chữ 14, đệm 6)
local REASON_TEXT = "#B8322A" -- chữ lý do trên nền đỏ nhạt (bản vẽ: .why)
local BAR_WIDTH = 84

-- "trash": nút Xóa ở căn cứ thay cho Vứt (bản vẽ GĐ2.6 bảng 1a chú thích 6).
local ACTION_ORDER: { BagView.ActionName } =
	{ "inspect", "take", "wear", "equip", "rotate", "attachments", "unequip", "use", "split", "drop", "trash" }
local ROW_KEYS: { [string]: string } = {
	tier = "bag.row.tier",
	rank = "bag.row.rank",
	pouches = "bag.row.pouches",
	cells = "bag.row.cells",
	capacity = "bag.row.capacity",
	stamina = "bag.row.stamina",
	hearing = "bag.row.hearing",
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
	elseif row.kind == "cells" then
		return Text.get("bag.plus", { value = Text.number(row.value) })
	elseif row.kind == "capacity" then
		return Text.get("bag.plus", { value = Text.get("loot.kg", { value = Text.number(row.value) }) })
	elseif row.kind == "stamina" or row.kind == "hearing" then
		local key = if row.value < 0 then "bag.percent_less" else "bag.percent_more"
		return Text.get(key, { value = Text.number(math.abs(row.value)) })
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
		color = Color3.fromHex(Tokens.color.frameText),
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
	local root = Instance.new("Frame")
	root.Name = "Info"
	root.BackgroundTransparency = 1
	root.Position = UDim2.fromOffset(6, 6)
	root.Size = UDim2.fromOffset(width, 0)
	root.AutomaticSize = Enum.AutomaticSize.Y
	root.Parent = parent
	list(root, 8)

	-- Đầu thẻ: ô món bên trái, tên và nhóm món bên phải.
	local top = holder("Top", 1, root)
	local height = if compact then 76 else 94
	top.AutomaticSize = Enum.AutomaticSize.None
	top.Size = UDim2.fromOffset(width, height)
	local tray = U.Tray(top, 0, 0, width, height)
	local preview: Frame? = nil
	local previewId: string? = nil
	local x = if compact then 106 else 126
	local titles = U.Frame(tray, "Titles", x, 6, width - x - 6, height - 12, Color3.new())
	titles.BackgroundTransparency = 1
	local titleLayout = list(titles, 2)
	titleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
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

	-- Các dòng số (máy tính); thẻ điện thoại chỉ có một dòng trọng lượng dưới tên.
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

	-- Lý do nút bị khóa: hộp nền đỏ nhạt có dấu cấm (bản vẽ 1b khung 5, bản 6 ô 2).
	local reasonBox = Instance.new("Frame")
	reasonBox.Name = "Reason"
	reasonBox.LayoutOrder = 4
	reasonBox.BackgroundColor3 = Color3.fromHex(Tokens.color.accent)
	reasonBox.BackgroundTransparency = 0.88
	reasonBox.BorderSizePixel = 0
	reasonBox.Size = UDim2.fromScale(1, 0)
	reasonBox.AutomaticSize = Enum.AutomaticSize.Y
	reasonBox.Parent = root
	local reasonCorner = Instance.new("UICorner")
	reasonCorner.CornerRadius = UDim.new(0, 10)
	reasonCorner.Parent = reasonBox
	local reasonPad = Instance.new("UIPadding")
	reasonPad.PaddingLeft = UDim.new(0, 10)
	reasonPad.PaddingRight = UDim.new(0, 10)
	reasonPad.PaddingTop = UDim.new(0, 8)
	reasonPad.PaddingBottom = UDim.new(0, 8)
	reasonPad.Parent = reasonBox
	local reasonRow = list(reasonBox, 8, true)
	reasonRow.VerticalAlignment = Enum.VerticalAlignment.Top
	local ban = Instance.new("Frame")
	ban.Name = "Ban"
	ban.LayoutOrder = 1
	ban.Size = UDim2.fromOffset(16, 16)
	ban.BackgroundTransparency = 1
	ban.Parent = reasonBox
	local banCorner = Instance.new("UICorner")
	banCorner.CornerRadius = UDim.new(0.5, 0)
	banCorner.Parent = ban
	local banStroke = Instance.new("UIStroke")
	banStroke.Color = Color3.fromHex(REASON_TEXT)
	banStroke.Thickness = 2
	banStroke.Parent = ban
	local slash = Instance.new("Frame")
	slash.Name = "Slash"
	slash.AnchorPoint = Vector2.new(0.5, 0.5)
	slash.Position = UDim2.fromScale(0.5, 0.5)
	slash.Size = UDim2.new(1, 0, 0, 2)
	slash.Rotation = -45
	slash.BackgroundColor3 = Color3.fromHex(REASON_TEXT)
	slash.BorderSizePixel = 0
	slash.Parent = ban
	local reason = Label.create({
		name = "Text",
		style = "small",
		bold = true,
		color = Color3.fromHex(REASON_TEXT),
		wrap = true,
		parent = reasonBox,
	})
	reason.instance.LayoutOrder = 2
	reason.instance.AutomaticSize = Enum.AutomaticSize.Y
	reason.instance.Size = UDim2.new(1, -24, 0, 0)

	local buttonsFrame = holder("Buttons", 5, root)
	buttonsFrame.AutomaticSize = Enum.AutomaticSize.None
	local previous = ""
	local function actionsFor(info: Info, visible: { [string]: BagView.Action })
		local names = {}
		local key = Text.language() .. tostring(info.wear)
		for _, name in ACTION_ORDER do
			local action = visible[name]
			if action and (action.enabled or not compact) then
				table.insert(names, name)
				key ..= name .. tostring(action.enabled)
			end
		end
		if previous == key then
			return
		end
		previous = key
		buttonsFrame:ClearAllChildren()
		local half = math.floor((width - 8) / 2)
		local odd = #names % 2 == 1
		buttonsFrame.Size = UDim2.fromOffset(width, math.max(0, math.ceil(#names / 2) * 52 - 8))
		for i, name in names do
			local idx = i - 1 + (if odd and i > 1 then 1 else 0)
			local w = if odd and i == 1 then width else half
			local enabled = visible[name].enabled
			local danger = name == "drop" or name == "trash"
			local style = if danger
				then Theme.Button.Danger
				elseif i == 1 and enabled then Theme.Button.Secondary
				else Theme.Button.Neutral
			local action = if name == "equip" and info.wear then "wear" else name
			local caption = Text.get(`bag.action.{action}`)
			if name == "take" and not compact then
				caption ..= " [" .. UserInputService:GetStringForKeyCode(Enum.KeyCode.F) .. "]"
			end
			local button = U.Button(
				buttonsFrame,
				name,
				idx % 2 * (half + 8),
				math.floor(idx / 2) * 52,
				w,
				44,
				caption,
				style,
				function()
					if enabled then
						callbacks.action(name)
					end
				end,
				if compact then 16 else 17
			)
			local face = button:FindFirstChild("FaceButton") :: ImageButton
			local label = face:FindFirstChild("Caption") :: TextLabel
			if name == "inspect" then
				Eye(face, style.text, UDim.new(0, 21))
				label.Position = UDim2.fromOffset(34, 0)
				label.Size = UDim2.new(1, -40, 1, 0)
			end
			if not enabled then
				button.Interactable = false
				label.TextTransparency = 0.5
			end
		end
	end
	local function set(info: Info?)
		root.Visible = info ~= nil
		if info == nil then
			return
		end
		if previewId ~= info.nameKey then
			if preview then
				preview:Destroy()
			end
			previewId = info.nameKey
			preview = U.ItemSlot(tray, 6, 6, height - 12, info.view, 0, false, true, if compact then 94 else 110)
		end

		local kind = Text.get(info.kindKey, info.kindArgs)
		if info.placeKey then
			subtitle.setKey("bag.kind_on", { kind = kind, place = Text.get(info.placeKey) })
		else
			subtitle.setValue(kind)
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
		if info.damage and info.rpm then
			for i, key in { "shop.stat_damage", "shop.stat_rpm" } do
				shown += 1
				local view = rowAt(shown)
				view.frame.Visible = true
				view.frame.LayoutOrder = shown
				view.label.setKey(key)
				view.chip.frame.Visible = false
				view.bar.instance.Visible = false
				view.value.instance.Visible = true
				view.value.instance.RichText = false
				view.value.setColor(TEXT)
				view.value.setValue(Text.number(if i == 1 then info.damage else info.rpm))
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
		local brief = if weightRow then weightText(weightRow.value) else ""
		for _, row in info.rows do
			if row.kind == "magazine" or row.kind == "count" then
				brief = rowValue(row) .. " · " .. brief
			end
		end
		weightLine.setValue(brief)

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
		reasonBox.Visible = reasonKey ~= nil
		if reasonKey then
			reason.setKey(reasonKey, reasonArgs)
		end
		actionsFor(info, visible)
	end

	set(nil)
	return { instance = root, set = set }
end

return BagInfo
