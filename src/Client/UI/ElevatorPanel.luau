--!strict
-- Bảng thang máy (bản vẽ GĐ2.6 bảng 3b, Tuán duyệt 22/12; D-012, D-013, D-089).
--   * Phần "Phòng": phòng của tôi (Vào F, hay "Đang ở đây" khi đang trong phòng mình), phòng bạn bè ("Bạn bè · chỉ
--     xem", Vào xem), phòng người đã mời mình ("Đã mời bạn", Vào xem). Đang ở trong một phòng thì thêm dòng
--     "Sảnh thang máy" với nút Ra sảnh.
--   * Phần "Người trong căn cứ · mời vào phòng của tôi": bạn bè ("tự thấy phòng bạn", không nút), người đã mời
--     (Thôi mời), người khác (Mời).
--   * Đóng bằng nút Đóng hay Esc. Chữ qua khóa chuỗi; tên người chơi là tên Roblox, không dịch.
-- Bảng không gửi gì lên server: mọi nút gọi hàm của RoomController.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Button = require(script.Parent.Kit.Button)
local ScrollList = require(script.Parent.ScrollList)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local RoomIcon = require(script.Parent.RoomIcon)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)

export type Actions = {
	go: (owner: number?) -> (), -- vào phòng `owner`; nil: ra sảnh
	invite: (userId: number) -> (),
	uninvite: (userId: number) -> (),
	close: () -> (),
}

export type Panel = {
	show: (rooms: { Types.RoomEntry }, people: { Types.RoomPerson }, here: number) -> (),
	hide: () -> (),
	isOpen: () -> boolean,
}

-- Số của bản vẽ 3b (docs/design/GD2/nguon/ban-3-phong.html liftPanel, gd2.js rowLine): bảng rộng 440, cao theo
-- nội dung; dòng cao ít nhất 56, đệm 6 x 8, bo 12, hình 30, khe 10; khe giữa các dòng 6.
local WIDTH = 440
local ROW_HEIGHT = 56
local ROW_GAP = 6
local ICON = 30
local MARGIN = 12 -- chừa trên dưới khi màn thấp hơn bảng

local ElevatorPanel = {}

function ElevatorPanel.create(actions: Actions): Panel
	local gui = Instance.new("ScreenGui")
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Name = "ElevatorPanel"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	-- Tránh các nút của Roblox ở góc trên (chạy thử 22/12 lần 3: tiêu đề bảng bị nút menu che).
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 20
	gui.Enabled = false
	local kitScale = Scale.attach(gui)

	local panel = Panel.create({
		name = "Panel",
		size = UDim2.fromOffset(WIDTH, 300),
		titleKey = "elevator.title",
		parent = gui,
	})
	panel.instance.AnchorPoint = Vector2.new(0, 0.5)
	panel.instance.Position = UDim2.new(0, 48, 0.5, 0)
	panel.instance.Parent = gui
	panel.content.Visible = false -- bảng này tự xếp danh sách; khung rỗng vẫn chiếm một khe 20

	local area = Instance.new("Frame")
	area.Name = "ListArea"
	area.LayoutOrder = 2
	area.BackgroundTransparency = 1
	area.Parent = panel.body
	local list = Instance.new("ScrollingFrame")
	list.Name = "List"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	-- Tiêu đề 30, hai khe 20 của bảng có tiêu đề, nút Đóng và gờ của nó.
	local LIST_OFFSET = 30 + 20 * 2 + Tokens.size.buttonHeight + Tokens.size.buttonLip
	area.Size = UDim2.new(1, 0, 1, -LIST_OFFSET)
	list.Size = UDim2.fromScale(1, 1)
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.Parent = area
	ScrollList.mark(area, list, 6)
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, ROW_GAP)
	layout.Parent = list
	local listPad = Instance.new("UIPadding")
	listPad.PaddingRight = UDim.new(0, 8) -- chỗ thanh cuộn khi màn thấp
	listPad.Parent = list

	local close = Button.create({
		name = "Close",
		variant = "neutral",
		key = "common.close",
		keyHint = "Esc",
		layoutOrder = 3,
		parent = panel.body,
	})
	close.activated:Connect(actions.close)

	local order = 0
	local function nextOrder(): number
		order += 1
		return order
	end

	-- Tiêu đề phần: chữ 12 đậm, in hoa (chữ in hoa nằm sẵn trong bảng chuỗi), mờ; phần thứ hai cách trên 14.
	local function section(key: string, first: boolean?)
		local holder = Instance.new("Frame")
		holder.Name = "Section"
		holder.LayoutOrder = nextOrder()
		holder.BackgroundTransparency = 1
		holder.Size = UDim2.fromScale(1, 0)
		holder.AutomaticSize = Enum.AutomaticSize.Y
		holder.Parent = list
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, if first then 0 else 14 - ROW_GAP)
		pad.PaddingBottom = UDim.new(0, 8 - ROW_GAP)
		pad.Parent = holder
		local label = Label.create({
			name = "Text",
			style = "tiny",
			bold = true,
			key = key,
			color = Color3.fromHex(Tokens.color.frameTextDim),
			wrap = true,
			parent = holder,
		})
		label.instance.Size = UDim2.fromScale(1, 0)
		label.instance.AutomaticSize = Enum.AutomaticSize.Y
	end

	-- Một dòng: tên (chữ đã có sẵn hoặc khóa), chữ phụ (khóa), nút hoặc chữ bên phải.
	-- Một dòng: hình, tên (chữ đã có sẵn hoặc khóa), chữ phụ (khóa), nút nhỏ hoặc chữ bên phải. Dòng "Phòng của tôi"
	-- nổi hơn (nền trắng 75%, viền đậm); các dòng khác nền trắng 38%, viền mờ 28%.
	local function row(
		icon: RoomIcon.Name,
		name: { key: string?, value: string? },
		subKey: string?,
		right: { key: string, variant: Tokens.ButtonVariant, keyHint: string?, onClick: () -> () }?,
		noteKey: string?,
		highlighted: boolean?
	)
		local frame = Instance.new("Frame")
		frame.Name = "Row"
		frame.LayoutOrder = nextOrder()
		frame.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
		frame.BackgroundColor3 = Color3.fromHex(Tokens.color.cell)
		frame.BackgroundTransparency = if highlighted then 0.25 else 0.62
		frame.Parent = list
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 12)
		corner.Parent = frame
		local stroke = Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
		stroke.Color = Color3.fromHex(Tokens.color.outline)
		stroke.Thickness = 2
		stroke.Transparency = if highlighted then 0 else 0.72
		stroke.Parent = frame
		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 8)
		padding.PaddingRight = UDim.new(0, 8)
		padding.Parent = frame

		local glyph = RoomIcon(icon, ICON, frame)
		glyph.AnchorPoint = Vector2.new(0, 0.5)
		glyph.Position = UDim2.fromScale(0, 0.5)

		local texts = Instance.new("Frame")
		texts.Name = "Texts"
		texts.BackgroundTransparency = 1
		texts.Position = UDim2.fromOffset(ICON + 10, 0)
		texts.Size = UDim2.new(0.62, -(ICON + 10), 1, 0)
		texts.Parent = frame
		local column = Instance.new("UIListLayout")
		column.VerticalAlignment = Enum.VerticalAlignment.Center
		column.SortOrder = Enum.SortOrder.LayoutOrder
		column.Parent = texts
		local title = Label.create({
			name = "Name",
			style = "count",
			key = name.key,
			color = Color3.fromHex(Tokens.color.frameText),
			truncate = true,
			parent = texts,
		})
		if name.value then
			title.setValue(name.value)
		end
		title.instance.LayoutOrder = 1
		title.instance.Size = UDim2.fromScale(1, 0)
		title.instance.AutomaticSize = Enum.AutomaticSize.Y
		if subKey then
			local sub = Label.create({
				name = "Sub",
				style = "tiny",
				key = subKey,
				color = Color3.fromHex(Tokens.color.frameTextDim),
				truncate = true,
				parent = texts,
			})
			sub.instance.LayoutOrder = 2
			sub.instance.Size = UDim2.fromScale(1, 0)
			sub.instance.AutomaticSize = Enum.AutomaticSize.Y
		end

		if right then
			local button = Button.create({
				name = "Action",
				variant = right.variant,
				key = right.key,
				keyHint = right.keyHint,
				small = true,
				parent = frame,
			})
			button.instance.AnchorPoint = Vector2.new(1, 0.5)
			button.instance.Position = UDim2.fromScale(1, 0.5)
			button.activated:Connect(right.onClick)
		elseif noteKey then
			local note = Label.create({
				name = "Note",
				style = "small",
				key = noteKey,
				color = Color3.fromHex(Tokens.color.frameTextDim),
				xAlign = Enum.TextXAlignment.Right,
				parent = frame,
			})
			note.instance.AnchorPoint = Vector2.new(1, 0.5)
			note.instance.Position = UDim2.fromScale(1, 0.5)
			note.instance.Size = UDim2.fromScale(0.36, 0)
			note.instance.AutomaticSize = Enum.AutomaticSize.Y
		end
	end

	local function clear()
		for _, child in list:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		order = 0
	end

	-- Cao theo nội dung như bản vẽ; màn thấp hơn bảng thì bảng thấp lại và danh sách cuộn, nút Đóng luôn trong màn.
	local function fit()
		local scale = math.max(kitScale.Scale, 0.01)
		local natural = (Tokens.size.stroke + Tokens.size.panelPadding) * 2
			+ LIST_OFFSET
			+ layout.AbsoluteContentSize.Y / scale
		local room = gui.AbsoluteSize.Y / scale - MARGIN * 2
		local height = if room > 0 then math.min(natural, room) else natural
		panel.instance.Size = UDim2.fromOffset(WIDTH, height)
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	kitScale:GetPropertyChangedSignal("Scale"):Connect(fit)

	local open = false
	local self: Panel

	local function show(rooms: { Types.RoomEntry }, people: { Types.RoomPerson }, here: number)
		clear()
		local me = (Players.LocalPlayer :: Player).UserId
		section("elevator.rooms", true)
		for _, entry in rooms do
			if entry.access == "own" then
				if here == me then
					row("user", { key = "elevator.my_room" }, nil, nil, "elevator.here", true)
				else
					row("user", { key = "elevator.my_room" }, nil, {
						key = "elevator.enter",
						variant = "primary",
						keyHint = "F",
						onClick = function()
							actions.go(entry.owner)
						end,
					}, nil, true)
				end
			elseif here == entry.owner then
				row(
					"eye",
					{ value = entry.name },
					if entry.access == "friend" then "elevator.friend_look" else "elevator.invited_you",
					nil,
					"elevator.here"
				)
			else
				row(
					"eye",
					{ value = entry.name },
					if entry.access == "friend" then "elevator.friend_look" else "elevator.invited_you",
					{
						key = "elevator.visit",
						variant = "secondary",
						onClick = function()
							actions.go(entry.owner)
						end,
					}
				)
			end
		end
		if here ~= 0 then
			row("lift", { key = "elevator.lobby" }, nil, {
				key = "elevator.to_lobby",
				variant = "neutral",
				onClick = function()
					actions.go(nil)
				end,
			})
		end
		section("elevator.people")
		if #people == 0 then
			section("elevator.nobody")
		end
		for _, person in people do
			if person.status == "friend" then
				row("user", { value = person.name }, "elevator.friend_sees")
			elseif person.status == "invited" then
				row("user", { value = person.name }, "elevator.invited", {
					key = "elevator.uninvite",
					variant = "neutral",
					onClick = function()
						actions.uninvite(person.userId)
					end,
				})
			else
				row("user", { value = person.name }, nil, {
					key = "elevator.invite",
					variant = "secondary",
					onClick = function()
						actions.invite(person.userId)
					end,
				})
			end
		end
		open = true
		gui.Enabled = true
		task.defer(fit)
	end

	local function hide()
		open = false
		gui.Enabled = false
	end

	gui.Parent = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")

	self = {
		show = show,
		hide = hide,
		isOpen = function(): boolean
			return open
		end,
	}
	return self
end

return ElevatorPanel
