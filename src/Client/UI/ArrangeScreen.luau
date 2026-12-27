--!strict
-- Chế độ sắp xếp phòng riêng (bản vẽ GĐ2.6 bảng 3a, Tuán duyệt 22/12; D-018).
--   * Lưới phòng nhìn từ trên xuống, hàng sát cửa thang máy ở dưới; cửa và hòm nhận đồ cố định ở tường dưới.
--   * Bấm một món để chọn, kéo để dời, R xoay 90 độ, B hay nút Xong để thoát. Chỗ định đặt viền xanh là đặt được,
--     viền đỏ là không (đè món khác, ra ngoài lưới, chặn lối ra cửa); thả ở chỗ đỏ thì món về chỗ cũ. Chỗ cũ của món
--     đang dời hiện mờ tới khi đặt xong.
--   * Kiểm trước trên máy bằng Util/RoomGrid (cùng luật với server); server vẫn kiểm lại (RoomMoveObject).
--   * Bảng bên phải: món đang chọn (tên, số ô chiếm, số ô đồ của rương), nút Xoay R và Xong B, cỡ lưới.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Travel = require(ReplicatedStorage.Shared.Util.Travel)
local Places = require(ReplicatedStorage.Shared.Config.Places)
local craftingEnabled = Travel.isDev(Places, game.PlaceId, game:GetService("RunService"):IsStudio())
local Config = require(ReplicatedStorage.Shared.Config.Room)
local Profile = require(ReplicatedStorage.Shared.Util.Profile)
local RoomGrid = require(ReplicatedStorage.Shared.Util.RoomGrid)
local RoomObjects = require(ReplicatedStorage.Shared.Data.RoomObjects)
local Button = require(script.Parent.Kit.Button)
local Dashed = require(script.Parent.Dashed)
local KeyLabel = require(script.Parent.KeyLabel)
local RoomChip = require(script.Parent.RoomChip)
local RoomIcon = require(script.Parent.RoomIcon)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Scale = require(script.Parent.Kit.Scale)
local Toast = require(script.Parent.Toast)
local Tokens = require(script.Parent.Kit.Tokens)

export type Room = { level: number, width: number, depth: number, objects: { Profile.RoomObject } }

export type Actions = {
	move: (uid: string, x: number, y: number, turn: number) -> (),
	done: () -> (),
	upgrade: (string) -> (),
	build: () -> (),
}

export type Screen = {
	show: (room: Room) -> (),
	update: (room: Room) -> (),
	hide: () -> (),
	isOpen: () -> boolean,
	rotate: () -> (),
}

-- Số của bản vẽ 3a (docs/design/GD2/nguon/gd2.js roomGrid, ban-3-phong.html): lưới vẽ ô 64 rồi phóng 1,32 lần, đặt
-- ở (330, 150) của màn 1600 x 900; mọi số dưới đây đã nhân 1,32.
local K = 1.32
local CELL = math.floor(64 * K + 0.5) -- 84
local PAD = math.floor(26 * K + 0.5) -- lề trong của khung lưới
local BOARD_STROKE = math.floor(6 * K + 0.5)
local BOARD_POS = Vector2.new(330, 150)
local DOOR_BAND = math.floor(46 * K + 0.5) -- dải dưới khung cho cửa thang máy và hòm nhận đồ
-- Màu ô của từng loại đồ (OBJ trong gd2.js).
local TILE: { [string]: string } = {
	chest = "#D9B98A",
	bench = "#C8CFD9",
	bed = "#E7B9B9",
	rack = "#BCD3A6",
}
local ICON_OF: { [string]: RoomIcon.Name } = { chest = "chest", bench = "bench", bed = "bed", rack = "rack" }
local OK_COLOR = Color3.fromHex("#3FC23F")
local BAD_COLOR = Color3.fromHex("#EF4040")
local OUTLINE = Color3.fromHex(Tokens.color.outline)
local GRID_LINE: Dashed.Style = { color = Color3.fromHex("#8E95A1"), thickness = 2, dash = 7, gap = 7 }

local ArrangeScreen = {}

local function stroke(parent: GuiObject, color: Color3, thickness: number, transparency: number?): UIStroke
	local made = Instance.new("UIStroke")
	made.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	made.Color = color
	made.Thickness = thickness
	made.Transparency = transparency or 0
	made.Parent = parent
	return made
end

local function rounded(parent: GuiObject, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

function ArrangeScreen.create(actions: Actions): Screen
	local gui = Instance.new("ScreenGui")
	gui.Name = "ArrangeScreen"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	-- Tránh các nút của Roblox ở góc trên (chạy thử 22/12 lần 3: tiêu đề bảng bị nút menu che).
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 18
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Enabled = false
	Scale.attach(gui)

	-- Nhãn góc trên trái: "Sắp xếp phòng · Phòng của tôi" (kiểu `.toast`).
	local tag = RoomChip(gui)
	tag.set("arrange.title", nil, "room.label.own")

	-- Lưới: khung xám viền 6 bo 10, nền lưới, đường lưới nét đứt; cửa thang máy và hòm nhận đồ ở dải dưới khung.
	local board = Instance.new("Frame")
	board.Name = "Board"
	board.Position = UDim2.fromOffset(BOARD_POS.X, BOARD_POS.Y)
	board.BackgroundTransparency = 1
	board.Parent = gui
	local frameBox = Instance.new("Frame")
	frameBox.Name = "Frame"
	frameBox.BackgroundColor3 = Color3.fromHex("#AEB4BD")
	frameBox.ZIndex = 0 -- dưới lưới, cửa và hòm nhận đồ
	frameBox.Parent = board
	rounded(frameBox, math.floor(10 * K + 0.5))
	stroke(frameBox, OUTLINE, BOARD_STROKE)
	local grid = Instance.new("Frame")
	grid.Name = "Grid"
	grid.Position = UDim2.fromOffset(PAD, PAD)
	grid.BackgroundColor3 = Color3.fromHex("#C9CED6")
	grid.BorderSizePixel = 0
	grid.ZIndex = 1
	grid.Parent = board
	local lines = Instance.new("Frame")
	lines.Name = "Lines"
	lines.BackgroundTransparency = 1
	lines.Size = UDim2.fromScale(1, 1)
	lines.ZIndex = 2
	lines.Parent = grid
	local doorMark = Instance.new("Frame")
	doorMark.Name = "Door"
	doorMark.BackgroundColor3 = Color3.fromHex("#F6E3A6")
	doorMark.ZIndex = 2
	doorMark.Parent = board
	stroke(doorMark, OUTLINE, 3)
	local doorIcon = RoomIcon("lift", math.floor(26 * K + 0.5), board)
	local mailMark = Instance.new("Frame")
	mailMark.Name = "Mailbox"
	mailMark.Size = UDim2.fromOffset(math.floor(30 * K + 0.5), math.floor(24 * K + 0.5))
	mailMark.BackgroundColor3 = Color3.fromHex("#5F8FD6")
	mailMark.ZIndex = 2
	mailMark.Parent = board
	rounded(mailMark, 4)
	stroke(mailMark, OUTLINE, 3)
	local mailIcon = RoomIcon("mail", math.floor(24 * K + 0.5), board)

	-- Gợi ý phím dưới lưới (bản vẽ: ô phím nhỏ + chữ 13 viền, cách 22; mép trái thẳng lưới, cách đáy 30).
	local hints = Instance.new("Frame")
	hints.Name = "Hints"
	hints.AnchorPoint = Vector2.new(0, 1)
	hints.Position = UDim2.new(0, BOARD_POS.X, 1, -30)
	hints.AutomaticSize = Enum.AutomaticSize.XY
	hints.BackgroundTransparency = 1
	hints.Parent = gui
	local hintRow = Instance.new("UIListLayout")
	hintRow.FillDirection = Enum.FillDirection.Horizontal
	hintRow.VerticalAlignment = Enum.VerticalAlignment.Center
	hintRow.Padding = UDim.new(0, 22)
	hintRow.SortOrder = Enum.SortOrder.LayoutOrder
	hintRow.Parent = hints
	local function keyChip(parent: Instance, text: { key: string?, value: string? })
		local chip = Instance.new("Frame")
		chip.Name = "Key"
		chip.LayoutOrder = 1
		chip.Size = UDim2.fromOffset(22, 22)
		chip.AutomaticSize = Enum.AutomaticSize.X
		chip.BackgroundColor3 = Color3.new(1, 1, 1)
		chip.Parent = parent
		rounded(chip, 5)
		stroke(chip, OUTLINE, 2)
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 4)
		pad.PaddingRight = UDim.new(0, 4)
		pad.Parent = chip
		local label = Label.create({
			name = "Text",
			style = "tiny",
			bold = true,
			key = text.key,
			color = Color3.fromHex("#111111"),
			xAlign = Enum.TextXAlignment.Center,
			parent = chip,
		})
		if text.value then
			label.setValue(text.value)
		end
		label.instance.Size = UDim2.fromScale(0, 1)
		label.instance.AutomaticSize = Enum.AutomaticSize.X
	end
	local HINTS: { { chip: { key: string?, value: string? }, text: string } } = {
		{ chip = { key = "arrange.key_click" }, text = "arrange.hint_select" },
		{ chip = { key = "arrange.key_drag" }, text = "arrange.hint_drag" },
		{ chip = { value = KeyLabel(Enum.KeyCode.R) }, text = "arrange.hint_rotate" },
		{ chip = { value = KeyLabel(Enum.KeyCode.B) }, text = "arrange.hint_done" },
	}
	for index, entry in HINTS do
		local pair = Instance.new("Frame")
		pair.Name = "Hint"
		pair.LayoutOrder = index
		pair.AutomaticSize = Enum.AutomaticSize.XY
		pair.BackgroundTransparency = 1
		pair.Parent = hints
		local pairRow = Instance.new("UIListLayout")
		pairRow.FillDirection = Enum.FillDirection.Horizontal
		pairRow.VerticalAlignment = Enum.VerticalAlignment.Center
		pairRow.Padding = UDim.new(0, 8)
		pairRow.SortOrder = Enum.SortOrder.LayoutOrder
		pairRow.Parent = pair
		keyChip(pair, entry.chip)
		local hint = Label.create({
			name = "Text",
			style = "small",
			key = entry.text,
			outline = true,
			color = Color3.fromHex(Tokens.color.white),
			parent = pair,
		})
		hint.instance.LayoutOrder = 2
	end

	-- Bảng món đang chọn (bản vẽ editSide): rộng 300, cách phải 40, trên 150; hình 46 + tên 17 đậm + số ô; Xoay R,
	-- Xong B; ghi chú lưới.
	local side =
		Panel.create({ name = "Side", size = UDim2.fromOffset(300, 0), titleKey = "arrange.title", parent = gui })
	side.instance.AnchorPoint = Vector2.new(1, 0)
	side.instance.Position = UDim2.new(1, -40, 0, BOARD_POS.Y)
	side.instance.AutomaticSize = Enum.AutomaticSize.Y
	side.body.Size = UDim2.fromScale(1, 0)
	side.body.AutomaticSize = Enum.AutomaticSize.Y
	side.instance.Parent = gui
	local selRow = Instance.new("Frame")
	selRow.Name = "Selected"
	selRow.LayoutOrder = 2
	selRow.BackgroundTransparency = 1
	selRow.Size = UDim2.new(1, 0, 0, 46)
	selRow.Parent = side.body
	local selIcons: { [string]: ImageLabel } = {}
	for kind, name in ICON_OF do
		local made = RoomIcon(name :: RoomIcon.Name, 46, selRow)
		made.AnchorPoint = Vector2.new(0, 0.5)
		made.Position = UDim2.fromScale(0, 0.5)
		made.Visible = false
		selIcons[kind] = made
	end
	local selTexts = Instance.new("Frame")
	selTexts.Name = "Texts"
	selTexts.BackgroundTransparency = 1
	selTexts.Size = UDim2.fromScale(1, 1)
	selTexts.Parent = selRow
	local selList = Instance.new("UIListLayout")
	selList.VerticalAlignment = Enum.VerticalAlignment.Center
	selList.SortOrder = Enum.SortOrder.LayoutOrder
	selList.Parent = selTexts
	local selName = Label.create({
		name = "Name",
		style = "count",
		color = Color3.fromHex(Tokens.color.frameText),
		parent = selTexts,
	})
	selName.instance.LayoutOrder = 1
	local selInfo = Label.create({
		name = "Info",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		wrap = true,
		parent = selTexts,
	})
	selInfo.instance.LayoutOrder = 2
	selInfo.instance.Size = UDim2.fromScale(1, 0)
	selInfo.instance.AutomaticSize = Enum.AutomaticSize.Y
	local buttons = Instance.new("Frame")
	buttons.Name = "Buttons"
	buttons.LayoutOrder = 4
	buttons.BackgroundTransparency = 1
	buttons.Size = UDim2.new(1, 0, 0, Tokens.size.buttonHeight + Tokens.size.buttonLip + 2)
	buttons.Parent = side.body
	local buttonRow = Instance.new("UIListLayout")
	buttonRow.FillDirection = Enum.FillDirection.Horizontal
	buttonRow.Padding = UDim.new(0, 8)
	buttonRow.Parent = buttons
	local rotateButton = Button.create({
		name = "Rotate",
		variant = "secondary",
		key = "arrange.rotate",
		keyHint = "R",
		parent = buttons,
	})
	local doneButton =
		Button.create({ name = "Done", variant = "primary", key = "arrange.done", keyHint = "B", parent = buttons })
	local craftRow = Instance.new("Frame")
	craftRow.LayoutOrder = 5
	craftRow.BackgroundTransparency = 1
	craftRow.Size = UDim2.new(1, 0, 0, 50)
	craftRow.Parent = side.body
	craftRow.Visible = craftingEnabled
	local craftLayout = Instance.new("UIListLayout")
	craftLayout.FillDirection = Enum.FillDirection.Horizontal
	craftLayout.Padding = UDim.new(0, 8)
	craftLayout.Parent = craftRow
	local upgradeButton = Button.create({
		name = "Upgrade",
		variant = "secondary",
		key = "craft.upgrade",
		small = true,
		parent = craftRow,
	})
	local buildButton =
		Button.create({ name = "Build", variant = "primary", key = "craft.build", small = true, parent = craftRow })
	buildButton.activated:Connect(actions.build)
	local gridNote = Label.create({
		name = "GridNote",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		wrap = true,
		parent = side.body,
	})
	gridNote.instance.LayoutOrder = 6
	gridNote.instance.Size = UDim2.fromScale(1, 0)
	gridNote.instance.AutomaticSize = Enum.AutomaticSize.Y

	local room: Room? = nil
	local selected: string? = nil
	upgradeButton.activated:Connect(function()
		if selected then
			actions.upgrade(selected)
		end
	end)
	local tiles: { [string]: TextButton } = {}
	-- Chỗ định đặt: nền xanh hay đỏ 28%, viền nét đứt 4 (9 / 6), hình món ở giữa.
	local ghost = Instance.new("Frame")
	ghost.Name = "Target"
	ghost.BackgroundTransparency = 0.72
	ghost.Visible = false
	ghost.ZIndex = 5
	ghost.Parent = grid
	rounded(ghost, math.floor(8 * K + 0.5))
	local ghostIcons: { [string]: ImageLabel } = {}
	for kind, name in ICON_OF do
		local made = RoomIcon(name :: RoomIcon.Name, math.floor(34 * K + 0.5), ghost)
		made.AnchorPoint = Vector2.new(0.5, 0.5)
		made.Position = UDim2.fromScale(0.5, 0.5)
		made.ImageTransparency = 0.1
		made.ZIndex = 7
		made.Visible = false
		ghostIcons[kind] = made
	end
	local dragging: { uid: string, grabX: number, grabY: number, x: number, y: number }? = nil

	local function asProfileRoom(current: Room): Profile.Room
		return { level = current.level, objects = current.objects }
	end

	local function objectOf(uid: string): Profile.RoomObject?
		local current = room
		if current == nil then
			return nil
		end
		return RoomGrid.find(asProfileRoom(current), uid)
	end

	-- Ô (x, y) sang vị trí trên màn (góc trên trái) cho một món rộng w, sâu d ô, thụt vào `inset` mỗi bên.
	local function placeFrame(frame: GuiObject, x: number, y: number, w: number, d: number, inset: number?): Vector2
		local current = room :: Room
		local i = inset or 0
		frame.Position = UDim2.fromOffset((x - 1) * CELL + i, (current.depth - (y + d - 1)) * CELL + i)
		local size = Vector2.new(w * CELL - i * 2, d * CELL - i * 2)
		frame.Size = UDim2.fromOffset(size.X, size.Y)
		return size
	end
	local TILE_INSET = math.floor(5 * K + 0.5)
	local GHOST_INSET = math.floor(3 * K + 0.5)

	local function refreshSide()
		local current = room
		local object = if selected then objectOf(selected) else nil
		local def = if object then RoomObjects.byId[object.kind] else nil
		for kind, icon in selIcons do
			icon.Visible = def ~= nil and def.kind == kind
		end
		selTexts.Position = UDim2.fromOffset(if def then 56 else 0, 0)
		selTexts.Size = UDim2.new(1, if def then -56 else 0, 1, 0)
		if object and def then
			local w, d = RoomGrid.footprint(def, object.turn)
			selName.setKey(def.nameKey)
			if def.cells then
				selInfo.setKey("arrange.info_chest", { w = w, d = d, cells = def.cells })
			else
				selInfo.setKey("arrange.info", { w = w, d = d })
			end
		else
			selName.setKey("arrange.pick")
			selInfo.setKey(nil)
		end
		rotateButton.setEnabled(object ~= nil)
		upgradeButton.setEnabled(def ~= nil and def.kind == "bench")
		if current then
			gridNote.setKey("arrange.grid_note", { w = current.width, d = current.depth, level = current.level })
		end
	end

	local function paint()
		local current = room
		if current == nil then
			return
		end
		local seen: { [string]: boolean } = {}
		for _, object in current.objects do
			local def = RoomObjects.byId[object.kind]
			if def then
				seen[object.uid] = true
				local tile: TextButton? = tiles[object.uid]
				if tile == nil then
					local made = Instance.new("TextButton")
					made.Name = `Tile_{object.uid}`
					made.Text = ""
					made.AutoButtonColor = false
					made.ZIndex = 3
					made.Parent = grid
					rounded(made, math.floor(8 * K + 0.5))
					stroke(made, OUTLINE, math.floor(3 * K + 0.5))
					local icon = RoomIcon(ICON_OF[def.kind] or "chest", math.floor(34 * K + 0.5), made)
					icon.AnchorPoint = Vector2.new(0.5, 0.5)
					icon.Position = UDim2.fromScale(0.5, 0.5)
					icon.ZIndex = 4
					local uid = object.uid
					made.InputBegan:Connect(function(input: InputObject)
						local kind = input.UserInputType
						if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
							return
						end
						local picked = objectOf(uid)
						if picked == nil then
							return
						end
						selected = uid
						local cellPx = grid.AbsoluteSize.X / current.width
						local corner = made.AbsolutePosition
						dragging = {
							uid = uid,
							grabX = math.floor((input.Position.X - corner.X) / cellPx),
							grabY = math.floor((input.Position.Y - corner.Y) / cellPx),
							x = picked.x,
							y = picked.y,
						}
						refreshSide()
						paint()
					end)
					tiles[object.uid] = made
					tile = made
				end
				local live = tile :: TextButton
				local w, d = RoomGrid.footprint(def, object.turn)
				local size = placeFrame(live, object.x, object.y, w, d, TILE_INSET)
				live.BackgroundColor3 = Color3.fromHex(TILE[def.kind] or "#C8CFD9")
				-- Chỗ cũ của món đang dời: nền 35%, viền nét đứt, hình mờ 40% (bản vẽ st "from").
				local moving = dragging ~= nil and dragging.uid == object.uid
				live.BackgroundTransparency = if moving then 0.65 else 0
				local icon = live:FindFirstChildWhichIsA("ImageLabel")
				if icon then
					icon.ImageTransparency = if moving then 0.6 else 0
				end
				local outline = live:FindFirstChildOfClass("UIStroke")
				if outline then
					outline.Enabled = not moving
					outline.Color = if selected == object.uid then Color3.fromHex(Tokens.color.accent) else OUTLINE
					outline.Thickness = math.floor((if selected == object.uid then 5 else 3) * K + 0.5)
				end
				Dashed.rect(
					live,
					size.X,
					size.Y,
					if moving then { color = OUTLINE, thickness = math.floor(3 * K + 0.5), dash = 8, gap = 8 } else nil
				)
			end
		end
		for uid, tile in tiles do
			if not seen[uid] then
				tile:Destroy()
				tiles[uid] = nil
			end
		end
	end

	local function layout()
		local current = room :: Room
		local gw, gd = current.width * CELL, current.depth * CELL
		grid.Size = UDim2.fromOffset(gw, gd)
		local boardW, boardH = gw + PAD * 2, gd + PAD * 2
		board.Size = UDim2.fromOffset(boardW, boardH + DOOR_BAND)
		frameBox.Size = UDim2.fromOffset(boardW, boardH)
		lines:ClearAllChildren()
		for i = 0, current.width do
			Dashed.line(lines, i * CELL, 0, gd, true, GRID_LINE)
		end
		for j = 0, current.depth do
			Dashed.line(lines, 0, j * CELL, gw, false, GRID_LINE)
		end
		-- Cửa thang máy: thanh vàng rộng 1,5 ô ở mép dưới khung, hình thang máy dưới nó; hòm nhận đồ bên phải.
		local door = Config.doorCells[1]
		local doorX = PAD + (door.x - 1) * CELL
		doorMark.Size = UDim2.fromOffset(math.floor(CELL * 1.5), math.floor(12 * K + 0.5))
		doorMark.Position = UDim2.fromOffset(doorX, boardH - math.floor(6 * K + 0.5))
		doorIcon.Position =
			UDim2.fromOffset(doorX + CELL * 0.75 - doorIcon.Size.X.Offset / 2, boardH + math.floor(8 * K + 0.5))
		mailMark.Position = UDim2.fromOffset(doorX + math.floor(CELL * 1.9), boardH - math.floor(16 * K + 0.5))
		mailIcon.Position = UDim2.fromOffset(doorX + math.floor(CELL * 1.9) + 4, boardH + math.floor(10 * K + 0.5))
	end

	-- Ô dưới con trỏ khi kéo (trừ chỗ đã nắm trong món).
	local function targetAt(position: Vector3): (number, number)
		local current = room :: Room
		local drag = dragging :: { uid: string, grabX: number, grabY: number, x: number, y: number }
		local cellPx = grid.AbsoluteSize.X / current.width
		local local_ = Vector2.new(position.X, position.Y) - grid.AbsolutePosition
		local column = math.floor(local_.X / cellPx) - drag.grabX + 1
		local rowFromTop = math.floor(local_.Y / cellPx) - drag.grabY
		local object = objectOf(drag.uid) :: Profile.RoomObject
		local _, d = RoomGrid.footprint(RoomObjects.byId[object.kind], object.turn)
		return column, current.depth - rowFromTop - d + 1
	end

	local function fits(uid: string, x: number, y: number, turn: number): (boolean, string?)
		local current = room :: Room
		local object = objectOf(uid) :: Profile.RoomObject
		return RoomGrid.fits(
			asProfileRoom(current),
			RoomObjects.byId,
			RoomGrid.size(current.level),
			object.kind,
			x,
			y,
			turn,
			uid
		)
	end

	local function showGhost(uid: string, x: number, y: number, turn: number)
		local object = objectOf(uid) :: Profile.RoomObject
		local def = RoomObjects.byId[object.kind]
		local w, d = RoomGrid.footprint(def, turn)
		local size = placeFrame(ghost, x, y, w, d, GHOST_INSET)
		local ok = fits(uid, x, y, turn)
		local color = if ok then OK_COLOR else BAD_COLOR
		ghost.BackgroundColor3 = color
		Dashed.rect(ghost, size.X, size.Y, { color = color, thickness = math.floor(4 * K + 0.5), dash = 12, gap = 8 })
		for kind, icon in ghostIcons do
			icon.Visible = def.kind == kind
		end
		ghost.Visible = true
	end

	-- Đặt thử ở máy rồi gửi lên server; không hợp lệ thì báo, món giữ chỗ cũ.
	local function commit(uid: string, x: number, y: number, turn: number)
		local object = objectOf(uid)
		if object == nil then
			return
		end
		local ok, reason = fits(uid, x, y, turn)
		if not ok then
			Toast.show(`room.blocked.{reason or "unknown"}`)
			return
		end
		object.x, object.y, object.turn = x, y, turn
		actions.move(uid, x, y, turn)
	end

	local function rotate()
		local object = if selected then objectOf(selected) else nil
		if object == nil or dragging then
			return
		end
		commit(object.uid, object.x, object.y, (object.turn + 1) % 4)
		refreshSide()
		paint()
	end

	rotateButton.activated:Connect(rotate)
	doneButton.activated:Connect(actions.done)

	UserInputService.InputChanged:Connect(function(input: InputObject)
		local drag = dragging
		if drag == nil or room == nil then
			return
		end
		local kind = input.UserInputType
		if kind ~= Enum.UserInputType.MouseMovement and kind ~= Enum.UserInputType.Touch then
			return
		end
		local object = objectOf(drag.uid)
		if object == nil then
			return
		end
		drag.x, drag.y = targetAt(input.Position)
		showGhost(drag.uid, drag.x, drag.y, object.turn)
	end)

	UserInputService.InputEnded:Connect(function(input: InputObject)
		local drag = dragging
		local kind = input.UserInputType
		if drag == nil or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then
			return
		end
		dragging = nil
		ghost.Visible = false
		local object = objectOf(drag.uid)
		if object and (drag.x ~= object.x or drag.y ~= object.y) then
			commit(drag.uid, drag.x, drag.y, object.turn)
		end
		refreshSide()
		paint()
	end)

	local open = false

	local function update(next: Room)
		room = next
		if selected and objectOf(selected) == nil then
			selected = nil
		end
		if open then
			layout()
			refreshSide()
			paint()
		end
	end

	gui.Parent = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")

	return {
		show = function(next: Room)
			open = true
			gui.Enabled = true
			update(next)
		end,
		update = update,
		hide = function()
			open = false
			dragging = nil
			ghost.Visible = false
			gui.Enabled = false
		end,
		isOpen = function(): boolean
			return open
		end,
		rotate = rotate,
	}
end

return ArrangeScreen
