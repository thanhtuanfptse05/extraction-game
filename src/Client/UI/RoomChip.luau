--!strict
-- Nhãn góc trên trái của phòng riêng (bản vẽ GĐ2.6 bảng 3a nhãn "Sắp xếp phòng · Phòng của tôi", bảng 3b khung 3
-- "Phòng của Minh_2010 · chỉ xem"): kiểu `.toast` của bản vẽ: nền khung chuyển dọc, viền 3, bo 18, đệm 8 x 12, vạch
-- đỏ 4 x 16 ở đầu, chữ 14, chữ phụ 13 mờ. Khách có thêm hình mắt 22 trước chữ.
-- Cùng chỗ với nhãn khu căn cứ (UI/BaseHud, Config/Hud.toast.left).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local RoomIcon = require(script.Parent.RoomIcon)
local Tokens = require(script.Parent.Kit.Tokens)

export type Chip = {
	instance: Frame,
	-- titleKey/args: chữ chính; noteKey: chữ phụ mờ (nil: không có); eye: hình mắt (khách).
	set: (titleKey: string, args: { [string]: any }?, noteKey: string?, eye: boolean?) -> (),
}

local TOP = 16

return function(parent: Instance): Chip
	local size = Tokens.size
	local body = Instance.new("Frame")
	body.Name = "RoomChip"
	body.Position = UDim2.fromOffset(Hud.toast.left, TOP)
	body.Size = UDim2.fromOffset(0, 0)
	body.AutomaticSize = Enum.AutomaticSize.XY
	Panel.decorate(body, size.panelCorner)
	body.Parent = parent
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, size.stroke + 8)
	padding.PaddingBottom = UDim.new(0, size.stroke + 8)
	padding.PaddingLeft = UDim.new(0, size.stroke + 12)
	padding.PaddingRight = UDim.new(0, size.stroke + 12)
	padding.Parent = body
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	list.Parent = body

	local accent = Instance.new("Frame")
	accent.Name = "Accent"
	accent.LayoutOrder = 1
	accent.Size = UDim2.fromOffset(4, 16)
	accent.BackgroundColor3 = Color3.fromHex(Tokens.color.accent)
	accent.BorderSizePixel = 0
	accent.Parent = body
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 2)
	corner.Parent = accent

	local eye = RoomIcon("eye", 22, body)
	eye.LayoutOrder = 2
	eye.Visible = false

	local title = Label.create({
		name = "Title",
		style = "note",
		color = Color3.fromHex(Tokens.color.frameText),
		parent = body,
	})
	title.instance.LayoutOrder = 3
	local note = Label.create({
		name = "Note",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		parent = body,
	})
	note.instance.LayoutOrder = 4
	-- Bản vẽ: chữ phụ cách chữ chính 6 (cộng khe 8 của hàng thì gần như liền); để khe hàng lo.
	for _, label in { title, note } do
		local limit = Instance.new("UISizeConstraint")
		limit.MaxSize = Vector2.new(320, math.huge)
		limit.Parent = label.instance
		label.instance.TextWrapped = true
	end

	return {
		instance = body,
		set = function(titleKey: string, args: { [string]: any }?, noteKey: string?, showEye: boolean?)
			title.setKey(titleKey, args)
			note.setKey(noteKey)
			note.instance.Visible = noteKey ~= nil
			eye.Visible = showEye == true
		end,
	}
end
