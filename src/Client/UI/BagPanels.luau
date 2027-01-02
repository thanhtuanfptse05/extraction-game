--!strict
local Text = require(game:GetService("ReplicatedStorage").Shared.Util.Text)
local Shared = game:GetService("ReplicatedStorage").Shared
local BagView = require(Shared.View.BagView)
local Config = require(Shared.Config.Inventory)
local KeyLabel = require(script.Parent.KeyLabel)
local U = require(script.Parent.UIComponents)
local T = require(script.Parent.UITheme)
local P = T.Palette
local Panels = { Width = 1212, Height = 530, Gap = 14 }
local offset = UDim2.fromOffset

local function frame(parent: Instance, name: string, x: number, y: number, w: number, h: number)
	local f = U.Frame(parent, name, x, y, w, h, P.BodyBg)
	f.BackgroundTransparency = 1
	return f
end
local function window(parent: Instance, name: string, index: number, w: number, title: string)
	local f = frame(parent, name, 0, 0, w, Panels.Height)
	f.LayoutOrder = index
	local header, body = U.Window(f, w, Panels.Height, 27)
	local label = U.Label(header, 21, -2, w - 40, 32, Text.get(title), 23, P.TextLight)
	label.TextXAlignment = Enum.TextXAlignment.Left
	return f, header, body, label
end
local function scroll(parent: Instance, name: string, x: number, y: number, w: number, h: number, horizontal: boolean)
	local s = Instance.new("ScrollingFrame")
	s.Name = name
	s.Position = offset(x, y)
	s.Size = offset(w, h)
	s.BackgroundTransparency = 1
	s.BorderSizePixel = 0
	s.ScrollBarThickness = 4
	s.ScrollBarImageColor3 = P.TextMutedDark
	s.ScrollingDirection = if horizontal then Enum.ScrollingDirection.X else Enum.ScrollingDirection.Y
	s.CanvasSize = offset(0, 0)
	s.Parent = parent
	return s
end

local function legend(parent: Instance)
	local root = frame(parent, "Shortcuts", 4, 548, 1170, 32)
	local x = 0
	local function chip(text: string, w: number)
		U.Keycap(root, x, 1, w, 25, text)
		x += w + 8
	end
	local function note(key: string, w: number)
		local line = U.Frame(root, "Hint", x, 1, w, 26, P.ChassisBg, 6)
		line.BackgroundTransparency = 0.20
		U.Label(line, 5, 0, w - 10, 26, Text.get(key), 16, P.CardBg)
		x += w + 23
	end
	chip(Text.get("bag.key.drag"), 52)
	note("bag.hint.move", 100)
	chip(Text.get("bag.key.double_click"), 106)
	note("bag.hint.quick_move", 104)
	chip(Text.get("bag.key.ctrl"), 44)
	U.Label(root, x, 0, 16, 26, "+", 18, P.TextLight)
	x += 22
	chip(Text.get("bag.key.drag"), 52)
	note("bag.hint.split", 108)
	chip(KeyLabel(Enum.KeyCode.R), 25)
	note("bag.hint.rotate", 122)
	chip(Text.number(BagView.quickKey(1)), 25)
	U.Label(root, x, 0, 16, 26, "…", 17, P.TextLight)
	x += 22
	chip(Text.number(BagView.quickKey(Config.quickMax)), 25)
	note("bag.hint.use_pouch", 148)
	return root
end

function Panels.create(row: Frame, overlay: Frame)
	local equip, _, left, leftTitle = window(row, "Equipment", 1, 374, "loot.equipment")
	local center, head, middle, midTitle = window(row, "Bag", 2, 436, "bag.rig")
	local bin, _, right, rightTitle = window(row, "Trash", 3, 374, "bag.trash.title")
	midTitle.Size = offset(216, 32)
	local quickNote = U.Label(head, 244, 0, 170, 29, "", 17, P.TextLight, T.Typography.Body)
	quickNote.TextXAlignment = Enum.TextXAlignment.Right
	local slots: { [string]: { number } } = {
		head = { 79, 46, 90 },
		armor = { 189, 46, 90 },
		gun1 = { 16, 178, 225 },
		melee = { 255, 178, 90 },
		gun2 = { 16, 304, 225 },
	}
	local slotKeys: { [string]: string } =
		{ head = "loot.slot.head", armor = "loot.slot.armor", gun1 = "loot.slot.gun1", gun2 = "loot.slot.gun2" }
	local labels: { [string]: TextLabel } = {}
	for name, pos in slots do
		if name ~= "melee" then
			local l = U.Label(left, pos[1], pos[2] - 27, pos[3], 24, "", 16)
			l.TextXAlignment = Enum.TextXAlignment.Left
			labels[name] = l
		end
	end
	local level = U.Label(left, 16, 404, 178, 24, "", 16)
	level.TextXAlignment = Enum.TextXAlignment.Left
	local weight = U.Label(left, 195, 404, 148, 24, "", 16)
	weight.TextXAlignment = Enum.TextXAlignment.Right
	local bar = U.ProgressBar(left, "Weight", 16, 434, 327, 17, 0)
	local rig = U.Tray(middle, 15, 18, 390, 116)
	local quick = scroll(rig, "Quick", 112, 4, 274, 108, true)
	local packTitle = U.Label(middle, 15, 141, 211, 36, "", 21)
	packTitle.TextXAlignment = Enum.TextXAlignment.Left
	local packNote = U.Label(middle, 232, 144, 172, 32, "", 17, P.TextDark, T.Typography.Body)
	packNote.TextXAlignment = Enum.TextXAlignment.Right
	local tray = U.Tray(middle, 15, 179, 390, 273)
	local pack = scroll(tray, "Backpack", 3, 3, 384, 267, false)
	local safe = frame(pack, "Safe", 8, 270, 360, 100)
	local safeLabel = U.Label(safe, 0, 4, 355, 26, "", 16)
	safeLabel.TextXAlignment = Enum.TextXAlignment.Left
	local well = U.Tray(right, 15, 18, 328, 434)
	local title = U.Label(well, 10, 214, 308, 34, "", 19, P.TextDark, T.Typography.Title)
	local note = U.Label(well, 15, 251, 298, 70, "", 16, P.TextDark, T.Typography.Body)
	note.TextWrapped = true
	note.TextYAlignment = Enum.TextYAlignment.Top
	local hints = legend(overlay)
	local function update(
		isBase: boolean,
		quickCount: number,
		usedQuick: number,
		capacity: number,
		used: number,
		tier: string,
		currentWeight: number,
		maxWeight: number,
		fraction: number,
		weightColor: Color3
	)
		leftTitle.Text = Text.get("loot.equipment")
		midTitle.Text = Text.get("bag.rig")
		rightTitle.Text = Text.get(if isBase then "bag.trash.title" else "container.drop_chest")
		title.Text = Text.get(if isBase then "bag.trash.zone_title" else "bag.drop_zone_title")
		note.Text = Text.get(if isBase then "bag.trash.zone_note" else "bag.drop_zone_note")
		for name, l in labels do
			l.Text = Text.get(slotKeys[name])
		end
		level.Text = Text.get("hud.weight_line", { tier = Text.get(tier) })
		weight.Text = Text.get(
			"hud.weight_value",
			{ current = Text.fixed(currentWeight, 1), capacity = Text.fixed(maxWeight, 1) }
		)
		bar:Destroy()
		bar = U.ProgressBar(left, "Weight", 16, 434, 327, 17, fraction, weightColor)
		quickNote.Text =
			Text.get("bag.pouches_used", { used = Text.number(usedQuick), total = Text.number(quickCount) })
		quick.CanvasSize = offset(math.max(0, quickCount * 67 + 2), 0)
		packTitle.Text = Text.get("loot.backpack")
		packNote.Text = Text.get("loot.cells_used", { used = Text.number(used), total = Text.number(capacity) })
		safeLabel.Text = Text.get("bag.safe") .. "  ·  " .. Text.get("bag.safe_note")
		local bottom = math.max(268, math.ceil(capacity / 4) * 65 + 8)
		safe.Position = offset(9, bottom)
		pack.CanvasSize = offset(0, bottom + 106)
	end
	return {
		equip = equip,
		center = center,
		bin = bin,
		left = left,
		slots = slots,
		rig = rig,
		quick = quick,
		pack = pack,
		safe = safe,
		well = well,
		hints = hints,
		update = update,
	}
end
return Panels
