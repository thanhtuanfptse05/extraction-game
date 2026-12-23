--!strict
-- Bản đồ nhỏ góc trên phải (bản vẽ GĐ1.6-9a, 9b, 9d; D-010): khung tròn nền xanh nhạt, người chơi luôn ở giữa,
-- bắc ở trên, mũi chỉ hướng nhìn. Nhìn từ trên xuống, ít chi tiết: chỉ hình tĩnh mà place cấp qua setShapes
-- (Util/MinimapShapes: vật cản, điểm rút, khu nhiệm vụ ở trận; các khu ở căn cứ). Không hiện kẻ địch hay rương.
-- Trục: x của thế giới sang phải, z của thế giới xuống dưới. Khung tròn thấy Config/Hud.minimap.viewStuds stud.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local Keys = require(ReplicatedStorage.Shared.Config.Keys)
local MateView = require(ReplicatedStorage.Shared.Util.MateView)
local MinimapShapes = require(ReplicatedStorage.Shared.Util.MinimapShapes)
local RaidConfig = require(ReplicatedStorage.Shared.Config.Raid)
local InputMode = require(script.Parent.InputMode)
local KeyChip = require(script.Parent.KeyChip)
local Scale = require(script.Parent.Kit.Scale)
local Theme = require(script.Parent.Theme)

export type Minimap = {
	-- Vị trí người chơi (x, z theo stud) và hướng nhìn (x, z); nil = ẩn dấu người chơi.
	setPlayer: (x: number?, z: number?, lookX: number?, lookZ: number?) -> (),
	-- Đồng đội (x, z theo stud): chấm xanh lam, ra ngoài vòng thì bám mép vòng (bản vẽ GĐ3.1-3 mục 3).
	setMates: (points: { MatePoint }) -> (),
	-- Vẽ lại các hình tĩnh (stud).
	setShapes: (shapes: { MinimapShapes.Shape }) -> (),
	-- Bấm hay chạm vào bản đồ nhỏ (mở bản đồ toàn màn, bản vẽ GĐ1.6-9f, 9g).
	onClick: (callback: () -> ()) -> (),
	setVisible: (visible: boolean) -> (),
	-- Gỡ bản đồ nhỏ (UI/HudSwap dựng lại khi đổi kiểu máy).
	destroy: () -> (),
}

export type MatePoint = { x: number, z: number }

-- Màu theo bản vẽ 9a (nền xanh nhạt, vật cản xám đậm, viền khung xám than).
local FILL = Color3.fromRGB(194, 226, 161)
local RIM = Color3.fromRGB(58, 64, 76)
local OBSTACLE = Color3.fromRGB(104, 112, 104)
local COVER = Color3.fromRGB(138, 150, 132)
local ZONE = Color3.fromRGB(236, 244, 226)
local BUILDING = Color3.fromRGB(120, 106, 92)
local WATER = Color3.fromRGB(110, 170, 205)
local PLAYER = Color3.fromRGB(30, 34, 42)
local MATE = Color3.fromHex("#3B82F6") -- chấm đồng đội xanh lam (bản vẽ GĐ3.1-3)
local MATE_DOT = 10

local Minimap = {}

function Minimap.create(parent: Instance): Minimap
	local gui = Instance.new("ScreenGui")
	gui.Name = "Minimap"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- không có chữ
	gui.DisplayOrder = 10
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- Máy chỉ có cảm ứng (GĐ2.8, bản vẽ GĐ1.6-9b ô 12): nhỏ hơn, trong vùng an toàn, nút đèn của GĐ2.9 nằm bên trái.
	local touch = InputMode.touchOnly()
	if touch then
		gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets -- đặt sau IgnoreGuiInset
		Scale.attach(gui)
	else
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
	end

	local size = if touch then Hud.phoneMinimap.size else RaidConfig.minimapSize
	local rimWidth = if touch then 3 else 4
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(1, 0)
	panel.Position = if touch
		then UDim2.new(1, -Hud.phoneMinimap.right, 0, Hud.phoneMinimap.top)
		else UDim2.new(1, -16, 0, 16)
	panel.Size = UDim2.fromOffset(size, size)
	panel.BackgroundColor3 = FILL
	panel.BorderSizePixel = 0
	panel.Parent = gui
	local panelCorner = Instance.new("UICorner")
	panelCorner.CornerRadius = UDim.new(0.5, 0)
	panelCorner.Parent = panel
	local rim = Instance.new("UIStroke")
	rim.Color = RIM
	rim.Thickness = rimWidth
	rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	rim.Parent = panel

	-- CanvasGroup cắt hình theo khung tròn (ClipsDescendants chỉ cắt hình chữ nhật).
	local clip = Instance.new("CanvasGroup")
	clip.Name = "Clip"
	clip.BackgroundTransparency = 1
	clip.Size = UDim2.fromScale(1, 1)
	clip.Parent = panel
	local clipCorner = Instance.new("UICorner")
	clipCorner.CornerRadius = UDim.new(0.5, 0)
	clipCorner.Parent = clip

	-- Gốc thế giới (0, 0); dời cả khung này để người chơi luôn ở giữa.
	local area = Instance.new("Frame")
	area.Name = "Area"
	area.BackgroundTransparency = 1
	area.Size = UDim2.fromOffset(0, 0)
	area.Parent = clip

	local radius = size / 2
	local perStud = size / Hud.minimap.viewStuds

	local function draw(shape: MinimapShapes.Shape)
		local frame = Instance.new("Frame")
		frame.Name = shape.kind
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromOffset(shape.x * perStud, shape.z * perStud)
		frame.Size = UDim2.fromOffset(math.max(2, shape.w * perStud), math.max(2, shape.d * perStud))
		-- Vật xoay quanh trục đứng một góc `turn` độ thì trên map xoay ngược chiều kim đồng hồ.
		frame.Rotation = -(shape.turn or 0)
		frame.BorderSizePixel = 0
		frame.Parent = area
		local function line(color: Color3, thickness: number)
			local stroke = Instance.new("UIStroke")
			stroke.Color = color
			stroke.Thickness = thickness
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Parent = frame
		end
		if shape.kind == "obstacle" then
			frame.BackgroundColor3 = OBSTACLE
		elseif shape.kind == "cover" then
			frame.BackgroundColor3 = COVER
		elseif shape.kind == "building" then
			frame.BackgroundColor3 = BUILDING
		elseif shape.kind == "water" then
			frame.BackgroundColor3 = WATER
		elseif shape.kind == "label" then
			-- Tên khu chỉ hiện trên bản đồ toàn màn.
			frame.Visible = false
		elseif shape.kind == "outline" then
			frame.BackgroundTransparency = 1
			line(OBSTACLE, 2)
		elseif shape.kind == "quest" then
			frame.BackgroundTransparency = 1
			line(Theme.orange, 2)
		elseif shape.kind == "zone" then
			frame.BackgroundColor3 = ZONE
			frame.BackgroundTransparency = 0.35
			line(OBSTACLE, 1)
		elseif shape.kind == "extract" then
			-- Điểm rút: tròn xanh lá, to hơn bán kính thật một chút để dễ thấy.
			local diameter = math.max(10, shape.w * perStud)
			frame.Size = UDim2.fromOffset(diameter, diameter)
			frame.BackgroundColor3 = Theme.green
			frame.ZIndex = 2
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0.5, 0)
			corner.Parent = frame
			line(RIM, 1.5)
		end
	end

	-- Người chơi: chấm tròn và mũi dài chỉ hướng nhìn, luôn ở giữa khung.
	local arrow = Instance.new("Frame")
	arrow.Name = "Player"
	arrow.AnchorPoint = Vector2.new(0.5, 0.5)
	arrow.Position = UDim2.fromScale(0.5, 0.5)
	arrow.Size = UDim2.fromOffset(22, 22)
	arrow.BackgroundTransparency = 1
	arrow.ZIndex = 5
	arrow.Visible = false
	arrow.Parent = panel
	local dot = Instance.new("Frame")
	dot.Name = "Dot"
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.fromOffset(8, 8)
	dot.BackgroundColor3 = PLAYER
	dot.BorderSizePixel = 0
	dot.ZIndex = 6
	dot.Parent = arrow
	local dotCorner = Instance.new("UICorner")
	dotCorner.CornerRadius = UDim.new(0.5, 0)
	dotCorner.Parent = dot
	local dotStroke = Instance.new("UIStroke")
	dotStroke.Color = Color3.new(1, 1, 1)
	dotStroke.Thickness = 1
	dotStroke.Parent = dot
	local nose = Instance.new("Frame")
	nose.Name = "Nose"
	nose.AnchorPoint = Vector2.new(0.5, 1)
	nose.Position = UDim2.fromScale(0.5, 0.5)
	nose.Size = UDim2.fromOffset(3, 11)
	nose.BackgroundColor3 = PLAYER
	nose.BorderSizePixel = 0
	nose.ZIndex = 6
	nose.Parent = arrow

	-- Chấm đồng đội: nằm trên khung (ngoài lớp cắt) để chấm bám mép vẫn thấy trọn.
	local mateDots: { Frame } = {}
	local playerX: number? = nil
	local playerZ: number? = nil
	local function mateDot(index: number): Frame
		local existing = mateDots[index]
		if existing then
			return existing
		end
		local mate = Instance.new("Frame")
		mate.Name = "Mate" .. index
		mate.AnchorPoint = Vector2.new(0.5, 0.5)
		mate.Size = UDim2.fromOffset(MATE_DOT, MATE_DOT)
		mate.BackgroundColor3 = MATE
		mate.BorderSizePixel = 0
		mate.ZIndex = 5
		mate.Parent = panel
		local mateCorner = Instance.new("UICorner")
		mateCorner.CornerRadius = UDim.new(0.5, 0)
		mateCorner.Parent = mate
		local mateStroke = Instance.new("UIStroke")
		mateStroke.Color = RIM
		mateStroke.Thickness = 1.5
		mateStroke.Parent = mate
		mateDots[index] = mate
		return mate
	end

	-- Cả khung là nút: bấm hay chạm thì mở bản đồ toàn màn. Chữ phím M dưới khung (PC).
	local hit = Instance.new("TextButton")
	hit.Name = "Open"
	hit.Text = ""
	hit.BackgroundTransparency = 1
	hit.Size = UDim2.fromScale(1, 1)
	hit.ZIndex = 8
	hit.Parent = panel
	local hitRound = Instance.new("UICorner")
	hitRound.CornerRadius = UDim.new(0.5, 0)
	hitRound.Parent = hit
	local chip = KeyChip(Keys.inputFor("map") :: string, panel)
	chip.AnchorPoint = Vector2.new(0.5, 0.5)
	chip.Position = UDim2.fromScale(0.5, 1)
	chip.ZIndex = 9

	gui.Parent = parent

	return {
		setPlayer = function(x: number?, z: number?, lookX: number?, lookZ: number?)
			playerX, playerZ = x, z
			if x == nil or z == nil then
				arrow.Visible = false
				return
			end
			arrow.Visible = true
			local ox, oy = MinimapShapes.origin(x, z, perStud, radius)
			area.Position = UDim2.fromOffset(ox, oy)
			if lookX and lookZ and (lookX ~= 0 or lookZ ~= 0) then
				-- Mũi mặc định chỉ lên trên (-z); quay theo chiều kim đồng hồ.
				arrow.Rotation = math.deg(math.atan2(lookX, -lookZ))
			end
		end,
		setMates = function(points: { MatePoint })
			local px, pz = playerX, playerZ
			local count = if px and pz then #points else 0
			for index = 1, math.max(count, #mateDots) do
				local point = if index <= count then points[index] else nil
				if point and px and pz then
					local dx, dy =
						MateView.clamp((point.x - px) * perStud, (point.z - pz) * perStud, radius - MATE_DOT / 2 - 1)
					local mate = mateDot(index)
					mate.Position = UDim2.new(0.5, dx, 0.5, dy)
					mate.Visible = true
				elseif mateDots[index] then
					mateDots[index].Visible = false
				end
			end
		end,
		onClick = function(callback: () -> ())
			hit.Activated:Connect(callback)
		end,
		setVisible = function(visible: boolean)
			panel.Visible = visible
		end,
		destroy = function()
			gui:Destroy()
		end,
		setShapes = function(shapes: { MinimapShapes.Shape })
			area:ClearAllChildren()
			for _, shape in shapes do
				draw(shape)
			end
		end,
	}
end

return Minimap
