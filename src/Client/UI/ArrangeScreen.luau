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

local Config = require(ReplicatedStorage.Shared.Config.Room)
local Profile = require(ReplicatedStorage.Shared.Util.Profile)
local RoomGrid = require(ReplicatedStorage.Shared.Util.RoomGrid)
local RoomObjects = require(ReplicatedStorage.Shared.Data.RoomObjects)
local Button = require(script.Parent.Kit.Button)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Scale = require(script.Parent.Kit.Scale)
local Toast = require(script.Parent.Toast)
local Tokens = require(script.Parent.Kit.Tokens)

export type Room = { level: number, width: number, depth: number, objects: { Profile.RoomObject } }

export type Actions = {
	move: (uid: string, x: number, y: number, turn: number) -> (),
	done: () -> (),
}

export type Screen = {
	show: (room: Room) -> (),
	update: (room: Room) -> (),
	hide: () -> (),
	isOpen: () -> boolean,
	rotate: () -> (),
}

local CELL = 72 -- điểm ảnh mỗi ô lưới ở cỡ bản vẽ
-- Màu ô của từng loại đồ theo bản vẽ 3a.
local TILE: { [string]: string } = {
	chest = "#D9C7A7",
	bench = "#D5DCE8",
	bed = "#E8B9B9",
	rack = "#BFDDA0",
}
local OK_COLOR = Color3.fromHex("#3FC23F")
local BAD_COLOR = Color3.fromHex("#EF4040")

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
	gui.Enabled = false
	Scale.attach(gui)

	-- Nhãn góc trên trái: "Sắp xếp phòng · Phòng của tôi".
	local tag = Instance.new("Frame")
	tag.Name = "Zone"
	tag.Position = UDim2.fromOffset(16, 16)
	tag.AutomaticSize = Enum.AutomaticSize.XY
	tag.BackgroundColor3 = Color3.fromHex(Tokens.color.frameTop)
	tag.Parent = gui
	rounded(tag, 18)
	stroke(tag, Color3.fromHex(Tokens.color.outline), 3)
	local tagPad = Instance.new("UIPadding")
	tagPad.PaddingLeft = UDim.new(0, 14)
	tagPad.PaddingRight = UDim.new(0, 14)
	tagPad.PaddingTop = UDim.new(0, 6)
	tagPad.PaddingBottom = UDim.new(0, 6)
	tagPad.Parent = tag
	local tagRow = Instance.new("UIListLayout")
	tagRow.FillDirection = Enum.FillDirection.Horizontal
	tagRow.Padding = UDim.new(0, 10)
	tagRow.VerticalAlignment = Enum.VerticalAlignment.Center
	tagRow.SortOrder = Enum.SortOrder.LayoutOrder
	tagRow.Parent = tag
	local tagTitle = Label.create({ name = "Title", style = "body", bold = true, key = "arrange.title", parent = tag })
	tagTitle.instance.LayoutOrder = 1
	local tagSub = Label.create({
		name = "Sub",
		style = "small",
		key = "room.label.own",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		parent = tag,
	})
	tagSub.instance.LayoutOrder = 2

	-- Lưới.
	local board = Instance.new("Frame")
	board.Name = "Board"
	board.AnchorPoint = Vector2.new(0.5, 0.5)
	board.Position = UDim2.fromScale(0.4, 0.48)
	board.BackgroundColor3 = Color3.fromHex("#A9AFBA")
	board.Parent = gui
	rounded(board, 14)
	stroke(board, Color3.fromHex(Tokens.color.outline), 4)
	local grid = Instance.new("Frame")
	grid.Name = "Grid"
	grid.Position = UDim2.fromOffset(16, 16)
	grid.BackgroundColor3 = Color3.fromHex("#CDD2DB")
	grid.Parent = board
	local doorMark = Instance.new("Frame")
	doorMark.Name = "Door"
	doorMark.BackgroundColor3 = Color3.fromHex(Tokens.color.frameTop)
	doorMark.Parent = board
	stroke(doorMark, Color3.fromHex(Tokens.color.outline), 2)
	local mailMark = Instance.new("Frame")
	mailMark.Name = "Mailbox"
	mailMark.BackgroundColor3 = Color3.fromHex("#5C8FE0")
	mailMark.Parent = board
	rounded(mailMark, 4)
	stroke(mailMark, Color3.fromHex(Tokens.color.outline), 2)

	-- Gợi ý phím dưới lưới.
	local hints = Instance.new("Frame")
	hints.Name = "Hints"
	hints.AnchorPoint = Vector2.new(0.5, 0)
	hints.Position = UDim2.new(0.4, 0, 1, -64)
	hints.AutomaticSize = Enum.AutomaticSize.XY
	hints.BackgroundTransparency = 1
	hints.Parent = gui
	local hintRow = Instance.new("UIListLayout")
	hintRow.FillDirection = Enum.FillDirection.Horizontal
	hintRow.Padding = UDim.new(0, 18)
	hintRow.SortOrder = Enum.SortOrder.LayoutOrder
	hintRow.Parent = hints
	for index, key in { "arrange.hint_select", "arrange.hint_drag", "arrange.hint_rotate", "arrange.hint_done" } do
		local hint = Label.create({
			name = "Hint",
			style = "small",
			bold = true,
			key = key,
			outline = true,
			color = Color3.fromHex(Tokens.color.white),
			parent = hints,
		})
		hint.instance.LayoutOrder = index
	end

	-- Bảng món đang chọn.
	local side =
		Panel.create({ name = "Side", size = UDim2.fromOffset(330, 250), titleKey = "arrange.title", parent = gui })
	side.instance.AnchorPoint = Vector2.new(1, 0)
	side.instance.Position = UDim2.new(1, -32, 0, 120)
	side.instance.Parent = gui
	local selName = Label.create({
		name = "Name",
		style = "body",
		bold = true,
		color = Color3.fromHex(Tokens.color.frameText),
		parent = side.body,
	})
	selName.instance.LayoutOrder = 2
	local selInfo = Label.create({
		name = "Info",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		wrap = true,
		parent = side.body,
	})
	selInfo.instance.LayoutOrder = 3
	selInfo.instance.Size = UDim2.fromScale(1, 0)
	selInfo.instance.AutomaticSize = Enum.AutomaticSize.Y
	local buttons = Instance.new("Frame")
	buttons.Name = "Buttons"
	buttons.LayoutOrder = 4
	buttons.BackgroundTransparency = 1
	buttons.Size = UDim2.new(1, 0, 0, Tokens.size.buttonHeight + 6)
	buttons.Parent = side.body
	local buttonRow = Instance.new("UIListLayout")
	buttonRow.FillDirection = Enum.FillDirection.Horizontal
	buttonRow.Padding = UDim.new(0, 10)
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
	local gridNote = Label.create({
		name = "GridNote",
		style = "tiny",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		wrap = true,
		parent = side.body,
	})
	gridNote.instance.LayoutOrder = 5
	gridNote.instance.Size = UDim2.fromScale(1, 0)
	gridNote.instance.AutomaticSize = Enum.AutomaticSize.Y

	local room: Room? = nil
	local selected: string? = nil
	local tiles: { [string]: TextButton } = {}
	local ghost = Instance.new("Frame")
	ghost.Name = "Target"
	ghost.BackgroundTransparency = 0.6
	ghost.Visible = false
	ghost.ZIndex = 5
	ghost.Parent = grid
	rounded(ghost, 8)
	local ghostStroke = stroke(ghost, OK_COLOR, 4)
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

	-- Ô (x, y) sang vị trí trên màn (góc trên trái) cho một món rộng w, sâu d ô.
	local function placeFrame(frame: GuiObject, x: number, y: number, w: number, d: number)
		local current = room :: Room
		frame.Position = UDim2.fromOffset((x - 1) * CELL + 3, (current.depth - (y + d - 1)) * CELL + 3)
		frame.Size = UDim2.fromOffset(w * CELL - 6, d * CELL - 6)
	end

	local function refreshSide()
		local current = room
		local object = if selected then objectOf(selected) else nil
		local def = if object then RoomObjects.byId[object.kind] else nil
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
					rounded(made, 10)
					stroke(made, Color3.fromHex(Tokens.color.outline), 3)
					local name = Label.create({
						name = "Name",
						style = "tiny",
						bold = true,
						key = def.nameKey,
						color = Color3.fromHex(Tokens.color.frameText),
						xAlign = Enum.TextXAlignment.Center,
						wrap = true,
						parent = made,
					})
					name.instance.Size = UDim2.fromScale(1, 1)
					name.instance.ZIndex = 4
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
				placeFrame(live, object.x, object.y, w, d)
				live.BackgroundColor3 = Color3.fromHex(TILE[def.kind] or "#D5DCE8")
				live.BackgroundTransparency = if dragging and dragging.uid == object.uid then 0.6 else 0
				local outline = live:FindFirstChildOfClass("UIStroke")
				if outline then
					outline.Color = if selected == object.uid
						then Color3.fromHex(Tokens.color.accent)
						else Color3.fromHex(Tokens.color.outline)
				end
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
		grid.Size = UDim2.fromOffset(current.width * CELL, current.depth * CELL)
		board.Size = UDim2.fromOffset(current.width * CELL + 32, current.depth * CELL + 32)
		for _, child in grid:GetChildren() do
			if child.Name == "Cell" then
				child:Destroy()
			end
		end
		for y = 1, current.depth do
			for x = 1, current.width do
				local cell = Instance.new("Frame")
				cell.Name = "Cell"
				cell.BackgroundTransparency = 1
				cell.ZIndex = 1
				placeFrame(cell, x, y, 1, 1)
				cell.Parent = grid
				stroke(cell, Color3.fromHex("#8E95A3"), 1, 0.4)
			end
		end
		local door = Config.doorCells[1]
		doorMark.Size = UDim2.fromOffset(CELL * 0.9, 10)
		doorMark.Position = UDim2.fromOffset(16 + (door.x - 1) * CELL + CELL * 0.05, current.depth * CELL + 20)
		mailMark.Size = UDim2.fromOffset(28, 22)
		mailMark.Position = UDim2.fromOffset(16 + door.x * CELL + CELL * 0.5 - 14, current.depth * CELL + 18)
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
		local w, d = RoomGrid.footprint(RoomObjects.byId[object.kind], turn)
		placeFrame(ghost, x, y, w, d)
		local ok = fits(uid, x, y, turn)
		ghost.BackgroundColor3 = if ok then OK_COLOR else BAD_COLOR
		ghostStroke.Color = if ok then OK_COLOR else BAD_COLOR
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
