--!strict
-- Phần HUD của phòng riêng (bản vẽ GĐ2.6 bảng 3a, 3b, Tuán duyệt 22/12):
--   * Nhãn góc trên trái khi đứng trong một phòng: "Phòng của tôi", hay "Phòng của <tên> · chỉ xem" khi là khách
--     (bảng 3b khung 3: khách luôn thấy đang ở phòng của ai).
--   * Nút "Sắp xếp phòng" (phím B) chỉ hiện khi đứng trong phòng của mình (bảng 3a chú thích 5).
--   * Bảng nằm nghỉ khi đang nằm giường: "+N máu mỗi giây", thanh máu, nút Dậy (F) (bảng 3b khung 4).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Room)
local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local Bar = require(script.Parent.Kit.Bar)
local Button = require(script.Parent.Kit.Button)
local InputMode = require(script.Parent.InputMode)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local RoomChip = require(script.Parent.RoomChip)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)
local UIState = require(script.Parent.UIState)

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

	-- Nhãn góc trên trái (bản vẽ 3b khung 3): kiểu `.toast`, khách có hình mắt và chữ phụ "chỉ xem".
	local chip = RoomChip(gui)
	local tag = chip.instance
	tag.Visible = false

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
			tag.Position = UDim2.fromOffset(Hud.toast.left, 16)
			arrangeButton.instance.AnchorPoint = Vector2.new(1, 1)
			arrangeButton.instance.Position = UDim2.new(1, -24, 1, -140)
		end
	end
	layout()
	InputMode.onChanged(layout)
	arrangeButton.activated:Connect(actions.arrange)

	-- Nút chỉ hiện khi không có màn nào khác đang mở (chạy thử cuối GĐ2: mở rương, giá, hòm thì nút lòi nửa ra mép phải
	-- màn túi đồ).
	local canArrange = false
	local function showArrange()
		arrangeButton.instance.Visible = canArrange and not UIState.anyOpen()
	end
	UIState.onChanged(showArrange)

	-- Bảng nằm nghỉ (bản vẽ 3b khung 4, kiểu `.prog`): rộng 330, đệm 10 x 12, bo 14, gờ 4; hàng chữ 14 đậm "Nằm nghỉ"
	-- trái, "+2 máu mỗi giây" phải; thanh máu mảnh 12; nút nhỏ Dậy (F).
	local rest = Instance.new("Frame")
	rest.Name = "Rest"
	rest.AnchorPoint = Vector2.new(0.5, 0)
	rest.Position = UDim2.new(0.5, 0, 0, 120)
	rest.Size = UDim2.fromOffset(330, 0)
	rest.AutomaticSize = Enum.AutomaticSize.Y
	rest.BackgroundTransparency = 1 -- khung ngoài chỉ giữ gờ và mặt bảng (chạy thử cuối GĐ2: thấy nền chữ nhật tối)
	rest.BorderSizePixel = 0
	rest.Visible = false
	rest.Parent = gui
	Panel.lip(rest, 14, Tokens.size.buttonLip)
	local restFace = Instance.new("Frame")
	restFace.Name = "Face"
	restFace.Size = UDim2.fromScale(1, 0)
	restFace.AutomaticSize = Enum.AutomaticSize.Y
	Panel.decorate(restFace, 14)
	restFace.Parent = rest
	local restPad = Instance.new("UIPadding")
	restPad.PaddingTop = UDim.new(0, Tokens.size.stroke + 10)
	restPad.PaddingBottom = UDim.new(0, Tokens.size.stroke + 10)
	restPad.PaddingLeft = UDim.new(0, Tokens.size.stroke + 12)
	restPad.PaddingRight = UDim.new(0, Tokens.size.stroke + 12)
	restPad.Parent = restFace
	local restList = Instance.new("UIListLayout")
	restList.SortOrder = Enum.SortOrder.LayoutOrder
	restList.Padding = UDim.new(0, 7)
	restList.Parent = restFace
	local restRow = Instance.new("Frame")
	restRow.Name = "Row"
	restRow.LayoutOrder = 1
	restRow.BackgroundTransparency = 1
	restRow.Size = UDim2.fromScale(1, 0)
	restRow.AutomaticSize = Enum.AutomaticSize.Y
	restRow.Parent = restFace
	Label.create({
		name = "Title",
		style = "note",
		bold = true,
		key = "bed.title",
		color = Color3.fromHex(Tokens.color.frameText),
		parent = restRow,
	})
	local restRate = Label.create({
		name = "Rate",
		style = "note",
		bold = true,
		key = "bed.rate",
		args = { value = Config.bedHealthPerSecond },
		color = Color3.fromHex(Tokens.color.frameText),
		xAlign = Enum.TextXAlignment.Right,
		parent = restRow,
	})
	restRate.instance.AnchorPoint = Vector2.new(1, 0)
	restRate.instance.Position = UDim2.fromScale(1, 0)
	local health = Bar.create({
		name = "Health",
		color = Color3.fromHex(Tokens.bar.health),
		height = 12,
		layoutOrder = 2,
		parent = restFace,
	})
	local restActs = Instance.new("Frame")
	restActs.Name = "Acts"
	restActs.LayoutOrder = 3
	restActs.BackgroundTransparency = 1
	restActs.Size = UDim2.new(1, 0, 0, 38 + Tokens.size.buttonLip + 1)
	restActs.Parent = restFace
	local standButton = Button.create({
		name = "StandUp",
		variant = "neutral",
		key = "bed.stand",
		keyHint = "F",
		small = true,
		parent = restActs,
	})
	standButton.instance.Position = UDim2.fromOffset(0, 1)
	standButton.activated:Connect(actions.standUp)

	gui.Parent = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")

	return {
		setRoom = function(owner: number, guest: boolean, arranging: boolean)
			tag.Visible = owner ~= 0 and not arranging
			canArrange = owner ~= 0 and not guest and not arranging
			showArrange()
			if owner == 0 then
				return
			end
			if guest then
				local other = Players:GetPlayerByUserId(owner)
				chip.set(
					"room.label.guest",
					{ name = if other then other.DisplayName else "" },
					"room.label.look_only",
					true
				)
			else
				chip.set("room.label.own")
			end
		end,
		setResting = function(fraction: number?)
			rest.Visible = fraction ~= nil
			if fraction then
				health.set(fraction)
			end
		end,
	}
end

return RoomHud
