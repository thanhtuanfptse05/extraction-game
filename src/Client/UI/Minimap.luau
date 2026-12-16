--!strict
-- Mini map góc trên phải (màn 1 của docs/design/ui-chang-a.png; D-010).
-- Nhìn từ trên xuống, ít chi tiết: chỉ vật cản tĩnh (không đổi giữa các trận), điểm rút (tròn xanh lá),
-- chỗ khu nhiệm vụ (vuông cam), vị trí và hướng của người chơi (tam giác trắng).
-- Không hiện kẻ địch, rương hay trại nhỏ (trại nhỏ đổi chỗ mỗi trận).
-- Trục: x của map sang phải, z của map xuống dưới.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RaidConfig = require(ReplicatedStorage.Shared.Config.Raid)
local TestMap = require(ReplicatedStorage.Shared.Config.TestMap)
local Theme = require(script.Parent.Theme)

export type Minimap = {
	-- Vị trí người chơi (x, z theo stud) và hướng nhìn (x, z); nil = ẩn dấu người chơi.
	setPlayer: (x: number?, z: number?, lookX: number?, lookZ: number?) -> (),
}

local OBSTACLE = Color3.fromRGB(150, 160, 170)
local COVER = Color3.fromRGB(105, 115, 125)

local Minimap = {}

function Minimap.create(parent: Instance): Minimap
	local gui = Instance.new("ScreenGui")
	gui.Name = "Minimap"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- không có chữ
	gui.DisplayOrder = 10
	local scale = Instance.new("UIScale")
	scale.Parent = gui
	local function rescale()
		local camera = workspace.CurrentCamera
		local height = if camera then camera.ViewportSize.Y else 900
		scale.Scale = math.clamp(height / 900, 0.8, 1.5)
	end
	rescale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end

	local size = RaidConfig.minimapSize
	local panel = Theme.panelFrame("Panel")
	panel.AnchorPoint = Vector2.new(1, 0)
	panel.Position = UDim2.new(1, -16, 0, 16)
	panel.Size = UDim2.fromOffset(size, size)
	panel.ClipsDescendants = true
	panel.Parent = gui

	local inner = size - RaidConfig.minimapPadding * 2
	local area = Instance.new("Frame")
	area.Name = "Area"
	area.BackgroundTransparency = 1
	area.Position = UDim2.fromOffset(RaidConfig.minimapPadding, RaidConfig.minimapPadding)
	area.Size = UDim2.fromOffset(inner, inner)
	area.Parent = panel

	local perStud = inner / TestMap.size
	local half = TestMap.size / 2
	local function toMap(x: number, z: number): UDim2
		return UDim2.fromOffset((x + half) * perStud, (z + half) * perStud)
	end

	local function rect(name: string, x: number, z: number, w: number, d: number, turn: number?, color: Color3): Frame
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = toMap(x, z)
		frame.Size = UDim2.fromOffset(math.max(2, w * perStud), math.max(2, d * perStud))
		-- Vật xoay quanh trục đứng một góc `turn` độ thì trên map xoay ngược chiều kim đồng hồ.
		frame.Rotation = -(turn or 0)
		frame.BackgroundColor3 = color
		frame.BorderSizePixel = 0
		frame.Parent = area
		return frame
	end

	for i, b in TestMap.obstacles do
		rect(`Obstacle{i}`, b.x, b.z, b.w, b.d, b.turn, OBSTACLE)
	end
	for i, b in TestMap.cover do
		rect(`Cover{i}`, b.x, b.z, b.w, b.d, b.turn, COVER)
	end
	-- Trại lớn cố định: vẽ thành khung vuông.
	local camp =
		rect("BigCamp", TestMap.bigCamp.x, TestMap.bigCamp.z, TestMap.bigCampSize, TestMap.bigCampSize, nil, COVER)
	camp.BackgroundTransparency = 1
	local campStroke = Instance.new("UIStroke")
	campStroke.Color = COVER
	campStroke.Thickness = 2
	campStroke.Parent = camp

	-- Khu nhiệm vụ: vuông viền cam.
	local quest = rect(
		"QuestZone",
		TestMap.questZone.x,
		TestMap.questZone.z,
		TestMap.questZoneSize,
		TestMap.questZoneSize,
		nil,
		Theme.orange
	)
	quest.BackgroundTransparency = 1
	local questStroke = Instance.new("UIStroke")
	questStroke.Color = Theme.orange
	questStroke.Thickness = 2
	questStroke.Parent = quest

	-- Điểm rút: tròn xanh lá, to hơn bán kính thật một chút để dễ thấy.
	for i, p in TestMap.extractionPoints do
		local diameter = math.max(12, TestMap.extractionRadius * 2 * perStud)
		local dot = rect(`Extract{i}`, p.x, p.z, 0, 0, nil, Theme.green)
		dot.Size = UDim2.fromOffset(diameter, diameter)
		dot.ZIndex = 3
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = dot
		local ring = Instance.new("UIStroke")
		ring.Color = Color3.new(1, 1, 1)
		ring.Transparency = 0.5
		ring.Thickness = 1
		ring.Parent = dot
	end

	-- Người chơi: tam giác chỉ hướng nhìn.
	local arrow = Instance.new("TextLabel")
	arrow.Name = "Player"
	arrow.AnchorPoint = Vector2.new(0.5, 0.5)
	arrow.Size = UDim2.fromOffset(14, 14)
	arrow.BackgroundTransparency = 1
	arrow.Text = "▲" -- i18n-ignore: ký hiệu hình, không phải chữ
	arrow.TextColor3 = Color3.new(1, 1, 1)
	arrow.TextSize = 14
	arrow.Font = Enum.Font.GothamBold
	arrow.ZIndex = 5
	arrow.Visible = false
	arrow.Parent = area
	local arrowStroke = Instance.new("UIStroke")
	arrowStroke.Color = Theme.panel
	arrowStroke.Thickness = 1
	arrowStroke.Parent = arrow

	gui.Parent = parent

	return {
		setPlayer = function(x: number?, z: number?, lookX: number?, lookZ: number?)
			if x == nil or z == nil then
				arrow.Visible = false
				return
			end
			arrow.Visible = true
			arrow.Position = toMap(math.clamp(x, -half, half), math.clamp(z, -half, half))
			if lookX and lookZ and (lookX ~= 0 or lookZ ~= 0) then
				-- Tam giác mặc định chỉ lên trên (-z); quay theo chiều kim đồng hồ.
				arrow.Rotation = math.deg(math.atan2(lookX, -lookZ))
			end
		end,
	}
end

return Minimap
