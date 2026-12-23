--!strict
-- Thẻ tổ đội ở căn cứ (phiếu GĐ3.2; bản vẽ GĐ3.1-2 khung 4 "Sau khi nhận lời", mục 4): hiện suốt lúc có tổ đội, mỗi
-- đồng đội một thẻ (ảnh đại diện, tên, vương miện nếu là trưởng). Đứng ngay dưới nhãn khu vực của căn cứ; báo ngắn
-- dời xuống dưới thẻ (BaseHudController). Trong trận là thẻ đồng đội của luồng gục, cứu (bản vẽ 3).
--   * Số theo .mc của bản vẽ (gd3.html): cao 40, đệm 0 10 0 6, bo 12, viền 3, bóng 3, chữ 14 đậm, ảnh 30.
--   * PC: góc trên trái như nhãn khu. Máy cảm ứng: giữa, dưới nhãn khu (như nhãn khu và báo ngắn).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local InputMode = require(script.Parent.InputMode)
local Scale = require(script.Parent.Kit.Scale)
local SquadBits = require(script.Parent.SquadBits)

export type Mate = { userId: number, name: string, leader: boolean }

export type SquadChip = {
	set: (mates: { Mate }) -> (),
	-- Đặt đỉnh thẻ (px ở UIScale 1, tính từ mép trên vùng an toàn như nhãn khu).
	setTop: (y: number) -> (),
	-- Mép dưới của thẻ (px ở UIScale 1); nil khi thẻ ẩn.
	bottom: () -> number?,
	onResized: (() -> ()) -> (),
}

local SquadChip = {}

function SquadChip.create(): SquadChip
	local gui = Instance.new("ScreenGui")
	gui.Name = "SquadChip"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets -- như nhãn khu (UI/BaseHud)
	gui.AutoLocalize = false -- chỉ có tên người, không dịch
	gui.DisplayOrder = 10
	-- Sibling: con vẽ trên khung cha. Global (mặc định của Instance.new) đưa nền trắng của thẻ (ZIndex 2) lên trên ảnh,
	-- tên, vương miện (ZIndex 1): chạy thử hai người 23/12 thẻ chỉ còn ô trắng trống.
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local uiScale = Scale.attach(gui)

	local row = Instance.new("Frame")
	row.Name = "Mates"
	row.BackgroundTransparency = 1
	row.Size = UDim2.fromOffset(0, 0)
	row.AutomaticSize = Enum.AutomaticSize.XY
	row.Visible = false
	row.Parent = gui
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	list.Parent = row

	local top = 16
	local function place()
		if InputMode.touchOnly() then
			row.AnchorPoint = Vector2.new(0.5, 0)
			row.Position = UDim2.new(0.5, 0, 0, top)
		else
			row.AnchorPoint = Vector2.new(0, 0)
			row.Position = UDim2.fromOffset(Hud.toast.left, top)
		end
	end
	place()
	InputMode.onChanged(place)

	local function card(mate: Mate, order: number)
		-- Thẻ và bóng 3 px màu viền dưới (bóng là anh em của thẻ để không đè lên thẻ).
		local holder = Instance.new("Frame")
		holder.Name = "Mate"
		holder.LayoutOrder = order
		holder.BackgroundTransparency = 1
		holder.Size = UDim2.fromOffset(0, 43)
		holder.AutomaticSize = Enum.AutomaticSize.X
		holder.Parent = row
		local face = SquadBits.box({
			name = "Face",
			parent = holder,
			color = SquadBits.WHITE,
			stroke = SquadBits.OUTLINE,
			strokeWidth = 3,
			radius = 12,
			list = "h",
			gap = 8,
			width = UDim.new(0, 0),
			height = 40,
		})
		face.AutomaticSize = Enum.AutomaticSize.X
		face.ZIndex = 2
		local pad = face:FindFirstChildOfClass("UIPadding") :: UIPadding
		pad.PaddingLeft = UDim.new(0, 6 + 3)
		pad.PaddingRight = UDim.new(0, 10 + 3)
		local shadow = Instance.new("Frame")
		shadow.Name = "Shadow"
		shadow.BorderSizePixel = 0
		shadow.BackgroundColor3 = SquadBits.OUTLINE
		shadow.Position = UDim2.fromOffset(0, 3)
		shadow.Size = UDim2.new(1, 0, 0, 40)
		shadow.ZIndex = 1
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0, 12)
		round.Parent = shadow
		shadow.Parent = holder
		SquadBits.avatar(face, mate.userId, mate.name, 30, 1)
		local name =
			SquadBits.text({ name = "Name", text = mate.name, px = 14, weight = 800, order = 2, parent = face })
		local limit = Instance.new("UISizeConstraint")
		limit.MaxSize = Vector2.new(180, math.huge)
		limit.Parent = name
		name.TextTruncate = Enum.TextTruncate.AtEnd
		if mate.leader then
			SquadBits.crown(face, 16, 3)
		end
	end

	gui.Parent = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")

	return {
		set = function(mates: { Mate })
			for _, child in row:GetChildren() do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end
			for index, mate in mates do
				card(mate, index)
			end
			row.Visible = #mates > 0
		end,
		setTop = function(y: number)
			top = y
			place()
		end,
		bottom = function(): number?
			if not row.Visible then
				return nil
			end
			local scale = math.max(uiScale.Scale, 0.01)
			local y = row.AbsolutePosition.Y - gui.AbsolutePosition.Y + row.AbsoluteSize.Y
			return y / scale
		end,
		onResized = function(callback: () -> ())
			row:GetPropertyChangedSignal("AbsoluteSize"):Connect(callback)
			row:GetPropertyChangedSignal("AbsolutePosition"):Connect(callback)
			row:GetPropertyChangedSignal("Visible"):Connect(callback)
		end,
	}
end

return SquadChip
