--!strict
-- Phần HUD của phòng riêng (bản vẽ GĐ2.6 bảng 3a, 3b, Tuán duyệt 22/12):
--   * Nhãn góc trên trái khi đứng trong một phòng: "Phòng của tôi", hay "Phòng của <tên> · chỉ xem" khi là khách
--     (bảng 3b khung 3: khách luôn thấy đang ở phòng của ai).
--   * Nút "Sắp xếp phòng" (phím B) chỉ hiện khi đứng trong phòng của mình (bảng 3a chú thích 5).
-- CX-021 · ClinicScreen hiển thị thông tin nằm nghỉ.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local InputActions = require(ReplicatedStorage.Shared.View.InputActions)

local Button = require(script.Parent.Kit.Button)
local InputMode = require(script.Parent.InputMode)

local RoomChip = require(script.Parent.RoomChip)
local RoomState = require(script.Parent.RoomState)
local Scale = require(script.Parent.Kit.Scale)

local UIState = require(script.Parent.UIState)

export type Actions = {
	arrange: () -> (),
	titleKey: string, -- tên của chế độ mà nút mở (Xây dựng, hay Sắp xếp phòng khi chưa có Xây dựng)
}

export type Hud = {
	-- owner: chủ phòng đang đứng trong (0: không ở phòng nào); guest: đang là khách.
	-- busy: đang xây dựng hay đang nằm giường, nút mở chế độ Xây dựng ẩn đi.
	setRoom: (owner: number, guest: boolean, arranging: boolean, busy: boolean) -> (),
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
		key = actions.titleKey,
		keyHint = "B",
		parent = gui,
	})
	arrangeButton.instance.Visible = false

	-- Trên máy cảm ứng (bản vẽ GĐ1.6-9d) góc trên trái có nút balo và ô đói khát, cụm phải dưới có nút tương tác và
	-- lăn né (chạy thử 22/12: nhãn phòng nằm dưới nút balo, nút sắp xếp nằm dưới nút tương tác). Dời hai chỗ đó.
	-- Cầm súng thử của menu Dev thì nhường chỗ cho cụm đạn (máy tính) và nút xem súng (điện thoại).
	local function layout()
		local gun = InputActions.isAvailable("fire_mode")
		if InputMode.touchOnly() then
			tag.Position = UDim2.fromOffset(132, 16)
			arrangeButton.instance.AnchorPoint = Vector2.new(1, 0)
			arrangeButton.instance.Position = UDim2.new(1, if gun then -156 else -100, 0, 8)
		else
			tag.Position = UDim2.fromOffset(Hud.toast.left, 16)
			arrangeButton.instance.AnchorPoint = Vector2.new(1, 1)
			arrangeButton.instance.Position = UDim2.new(1, -24, 1, if gun then -224 else -140)
		end
	end
	layout()
	InputMode.onChanged(layout)
	InputActions.onAvailableChanged(function(name: string)
		if name == "fire_mode" then
			layout()
		end
	end)
	arrangeButton.activated:Connect(actions.arrange)

	-- Nút chỉ hiện khi không có màn nào khác đang mở (chạy thử cuối GĐ2: mở rương, giá, hòm thì nút lòi nửa ra mép phải
	-- màn túi đồ).
	local canArrange = false
	local inRoom = false
	local function showArrange()
		tag.Visible = inRoom and not UIState.anyOpen()
		arrangeButton.instance.Visible = canArrange and not UIState.anyOpen()
	end
	UIState.onChanged(showArrange)

	gui.Parent = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")

	return {
		setRoom = function(owner: number, guest: boolean, arranging: boolean, busy: boolean)
			inRoom = owner ~= 0 and not arranging
			RoomState.own = owner ~= 0 and not guest
			canArrange = owner ~= 0 and not guest and not arranging and not busy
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
	}
end

return RoomHud
