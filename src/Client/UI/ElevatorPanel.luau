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
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local FitScreen = require(script.Parent.FitScreen)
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

local WIDTH = 440 -- rộng hơn bản vẽ (360) để chừa chỗ cho chữ dịch dài
local HEIGHT = 600
local ROW_HEIGHT = 56

local ElevatorPanel = {}

function ElevatorPanel.create(actions: Actions): Panel
	local gui = Instance.new("ScreenGui")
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
		size = UDim2.fromOffset(WIDTH, HEIGHT),
		titleKey = "elevator.title",
		parent = gui,
	})
	panel.instance.AnchorPoint = Vector2.new(0, 0.5)
	panel.instance.Position = UDim2.new(0, 48, 0.5, 0)
	panel.instance.Parent = gui
	-- Màn thấp (điện thoại) thì bảng thấp lại, danh sách cuộn; nút Đóng luôn trong màn.
	FitScreen.height(panel.instance, gui, kitScale, HEIGHT, 12)

	local list = Instance.new("ScrollingFrame")
	list.Name = "List"
	list.LayoutOrder = 2
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Size = UDim2.new(1, 0, 1, -(Tokens.size.buttonHeight + 64))
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 6
	list.Parent = panel.body
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 8)
	layout.Parent = list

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

	local function section(key: string)
		local label = Label.create({
			name = "Section",
			style = "small",
			key = key,
			color = Color3.fromHex(Tokens.color.frameTextDim),
			wrap = true,
			parent = list,
		})
		label.instance.LayoutOrder = nextOrder()
		label.instance.Size = UDim2.new(1, -8, 0, 0)
		label.instance.AutomaticSize = Enum.AutomaticSize.Y
	end

	-- Một dòng: tên (chữ đã có sẵn hoặc khóa), chữ phụ (khóa), nút hoặc chữ bên phải.
	local function row(
		name: { key: string?, value: string? },
		subKey: string?,
		right: { key: string, variant: Tokens.ButtonVariant, keyHint: string?, onClick: () -> () }?,
		noteKey: string?
	)
		local frame = Instance.new("Frame")
		frame.Name = "Row"
		frame.LayoutOrder = nextOrder()
		frame.Size = UDim2.new(1, -8, 0, ROW_HEIGHT)
		frame.BackgroundColor3 = Color3.fromHex(Tokens.color.cell)
		frame.BackgroundTransparency = 0.35
		frame.Parent = list
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 12)
		corner.Parent = frame
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromHex(Tokens.color.outline)
		stroke.Thickness = 2
		stroke.Transparency = 0.6
		stroke.Parent = frame
		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 12)
		padding.PaddingRight = UDim.new(0, 8)
		padding.Parent = frame

		local texts = Instance.new("Frame")
		texts.Name = "Texts"
		texts.BackgroundTransparency = 1
		texts.Size = UDim2.fromScale(0.62, 1)
		texts.Parent = frame
		local column = Instance.new("UIListLayout")
		column.VerticalAlignment = Enum.VerticalAlignment.Center
		column.SortOrder = Enum.SortOrder.LayoutOrder
		column.Parent = texts
		local title = Label.create({
			name = "Name",
			style = "body",
			bold = true,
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
			if not child:IsA("UIListLayout") then
				child:Destroy()
			end
		end
		order = 0
	end

	local open = false
	local self: Panel

	local function show(rooms: { Types.RoomEntry }, people: { Types.RoomPerson }, here: number)
		clear()
		local me = (Players.LocalPlayer :: Player).UserId
		section("elevator.rooms")
		for _, entry in rooms do
			if entry.access == "own" then
				if here == me then
					row({ key = "elevator.my_room" }, nil, nil, "elevator.here")
				else
					row({ key = "elevator.my_room" }, nil, {
						key = "elevator.enter",
						variant = "primary",
						keyHint = "F",
						onClick = function()
							actions.go(entry.owner)
						end,
					})
				end
			elseif here == entry.owner then
				row(
					{ value = entry.name },
					if entry.access == "friend" then "elevator.friend_look" else "elevator.invited_you",
					nil,
					"elevator.here"
				)
			else
				row(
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
			row({ key = "elevator.lobby" }, nil, {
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
				row({ value = person.name }, "elevator.friend_sees")
			elseif person.status == "invited" then
				row({ value = person.name }, "elevator.invited", {
					key = "elevator.uninvite",
					variant = "neutral",
					onClick = function()
						actions.uninvite(person.userId)
					end,
				})
			else
				row({ value = person.name }, nil, {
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
