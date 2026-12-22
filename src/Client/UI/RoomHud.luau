--!strict
-- Phần HUD của phòng riêng (bản vẽ GĐ2.6 bảng 3a, 3b, Tuán duyệt 22/12):
--   * Nhãn góc trên trái khi đứng trong một phòng: "Phòng của tôi", hay "Phòng của <tên> · chỉ xem" khi là khách
--     (bảng 3b khung 3: khách luôn thấy đang ở phòng của ai).
--   * Nút "Sắp xếp phòng" (phím B) chỉ hiện khi đứng trong phòng của mình (bảng 3a chú thích 5).
--   * Bảng nằm nghỉ khi đang nằm giường: "+N máu mỗi giây", thanh máu, nút Dậy (F) (bảng 3b khung 4).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Room)
local Bar = require(script.Parent.Kit.Bar)
local Button = require(script.Parent.Kit.Button)
local InputMode = require(script.Parent.InputMode)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)

export type Actions = {
	arrange: () -> (),
	standUp: () -> (),
}

export type Hud = {
	-- owner: chủ phòng đang đứng trong (0: không ở phòng nào); guest: đang là khách.
	setRoom: (owner: number, guest: boolean, arranging: boolean) -> (),
	-- fraction: máu hiện tại / máu tối đa; nil: không nằm giường.
	setResting: (fraction: number?) -> (),
}

local RoomHud = {}

function RoomHud.create(actions: Actions): Hud
	local gui = Instance.new("ScreenGui")
	gui.Name = "RoomHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	-- Tránh các nút của Roblox ở góc trên trái (chạy thử 22/12 lần 2: GetGuiInset chưa đủ, nhãn vẫn nằm dưới nút menu).
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 12
	Scale.attach(gui)

	local tag = Instance.new("Frame")
	tag.Name = "RoomLabel"
	tag.Position = UDim2.fromOffset(16, 16)
	tag.AutomaticSize = Enum.AutomaticSize.XY
	tag.BackgroundColor3 = Color3.fromHex(Tokens.color.frameTop)
	tag.Visible = false
	tag.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 18)
	corner.Parent = tag
	local outline = Instance.new("UIStroke")
	outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	outline.Color = Color3.fromHex(Tokens.color.outline)
	outline.Thickness = 3
	outline.Parent = tag
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 14)
	pad.PaddingRight = UDim.new(0, 14)
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 6)
	pad.Parent = tag
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.Padding = UDim.new(0, 10)
	row.VerticalAlignment = Enum.VerticalAlignment.Center
	row.SortOrder = Enum.SortOrder.LayoutOrder
	row.Parent = tag
	local title = Label.create({ name = "Title", style = "body", bold = true, parent = tag })
	title.instance.LayoutOrder = 1
	local sub = Label.create({
		name = "Sub",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		parent = tag,
	})
	sub.instance.LayoutOrder = 2

	local arrangeButton = Button.create({
		name = "Arrange",
		variant = "secondary",
		key = "arrange.title",
		keyHint = "B",
		parent = gui,
	})
	arrangeButton.instance.Visible = false

	-- Trên máy cảm ứng (bản vẽ GĐ1.6-9d) góc trên trái có nút balo và ô đói khát, cụm phải dưới có nút tương tác và
	-- lăn né (chạy thử 22/12: nhãn phòng nằm dưới nút balo, nút sắp xếp nằm dưới nút tương tác). Dời hai chỗ đó.
	local function layout()
		if InputMode.touchOnly() then
			tag.Position = UDim2.fromOffset(132, 16)
			arrangeButton.instance.AnchorPoint = Vector2.new(1, 0)
			arrangeButton.instance.Position = UDim2.new(1, -100, 0, 8)
		else
			tag.Position = UDim2.fromOffset(16, 16)
			arrangeButton.instance.AnchorPoint = Vector2.new(1, 1)
			arrangeButton.instance.Position = UDim2.new(1, -24, 1, -140)
		end
	end
	layout()
	InputMode.onChanged(layout)
	arrangeButton.activated:Connect(actions.arrange)

	local rest = Panel.create({
		name = "Rest",
		size = UDim2.fromOffset(380, 150),
		titleKey = "bed.title",
		noteKey = "bed.rate",
		noteArgs = { value = Config.bedHealthPerSecond },
		parent = gui,
	})
	rest.instance.AnchorPoint = Vector2.new(0.5, 0)
	rest.instance.Position = UDim2.new(0.5, 0, 0, 120)
	rest.instance.Visible = false
	rest.instance.Parent = gui
	local health = Bar.create({
		name = "Health",
		color = Color3.fromHex(Tokens.bar.health),
		layoutOrder = 2,
		parent = rest.body,
	})
	local standButton = Button.create({
		name = "StandUp",
		variant = "neutral",
		key = "bed.stand",
		keyHint = "F",
		layoutOrder = 3,
		parent = rest.body,
	})
	standButton.activated:Connect(actions.standUp)

	gui.Parent = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")

	return {
		setRoom = function(owner: number, guest: boolean, arranging: boolean)
			tag.Visible = owner ~= 0 and not arranging
			arrangeButton.instance.Visible = owner ~= 0 and not guest and not arranging
			if owner == 0 then
				return
			end
			if guest then
				local other = Players:GetPlayerByUserId(owner)
				title.setKey("room.label.guest", { name = if other then other.DisplayName else "" })
				sub.setKey("room.label.look_only")
			else
				title.setKey("room.label.own")
				sub.setKey(nil)
			end
		end,
		setResting = function(fraction: number?)
			rest.instance.Visible = fraction ~= nil
			if fraction then
				health.set(fraction)
			end
		end,
	}
end

return RoomHud
