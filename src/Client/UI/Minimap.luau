--!strict
-- Bản đồ nhỏ góc trên phải (bản vẽ GĐ1.6-9a, 9b, 9d; D-010): khung tròn nền xanh nhạt, người chơi luôn ở giữa,
-- bắc ở trên, mũi tên chỉ hướng nhìn. Hình tĩnh do place cấp qua setShapes (Shared/View/MinimapShapes: ảnh tổng thể nhìn
-- từ trên xuống hoặc vật cản, điểm rút ở trận; các khu ở căn cứ). Chấm đỏ: địch đang thấy trên màn hình (D-025,
-- bản vẽ docs/design/GD3-ban-do). Không hiện rương.
-- Trục: x của thế giới sang phải, z của thế giới xuống dưới. Khung tròn thấy Config/Hud.minimap.viewStuds stud.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local KeyHint = require(ReplicatedStorage.Shared.View.KeyHint)
local MateView = require(ReplicatedStorage.Shared.View.MateView)
local MinimapShapes = require(ReplicatedStorage.Shared.View.MinimapShapes)
local RaidConfig = require(ReplicatedStorage.Shared.Config.Raid)
local InputMode = require(script.Parent.InputMode)
local KeyChip = require(script.Parent.KeyChip)
local MapMarks = require(script.Parent.MapMarks)

local Theme = require(script.Parent.Theme)

export type Minimap = {
	-- Vị trí người chơi (x, z theo stud) và hướng nhìn (x, z); nil = ẩn dấu người chơi.
	setPlayer: (x: number?, z: number?, lookX: number?, lookZ: number?) -> (),
	-- Đồng đội (x, z theo stud): chấm xanh lam, ra ngoài vòng thì bám mép vòng (bản vẽ GĐ3.1-3 mục 3).
	setMates: (points: { Point }) -> (),
	-- Địch đang thấy trên màn hình: chấm đỏ, ra ngoài vòng thì không vẽ.
	setFoes: (points: { Point }) -> (),
	-- Vẽ lại các hình tĩnh (stud).
	setShapes: (shapes: { MinimapShapes.Shape }) -> (),
	-- Bấm hay chạm vào bản đồ nhỏ (mở bản đồ toàn màn, bản vẽ GĐ1.6-9f, 9g).
	onClick: (callback: () -> ()) -> (),
	setVisible: (visible: boolean) -> (),
	-- Gỡ bản đồ nhỏ (UI/HudSwap dựng lại khi đổi kiểu máy).
	destroy: () -> (),
}

export type Point = { x: number, z: number }

-- Màu theo bản vẽ 9a (nền xanh nhạt, vật cản xám đậm, viền khung xám than).
local FILL = Color3.fromRGB(194, 226, 161)
local RIM = Color3.fromRGB(58, 64, 76)
local OBSTACLE = Color3.fromRGB(104, 112, 104)
local COVER = Color3.fromRGB(138, 150, 132)
local ZONE = Color3.fromRGB(236, 244, 226)
local BUILDING = Color3.fromRGB(120, 106, 92)
local WATER = Color3.fromRGB(110, 170, 205)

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
		-- Surface đặt bản đồ cùng lớp các nút.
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

	local dotSize = if touch then 8 else 10
	local radius = size / 2
	local perStud = size / Hud.minimap.viewStuds

	local extracts: { { mark: Frame, x: number, z: number } } = {}
	local extractSize = if touch then 14 else 18
	local function placeExtracts(x: number?, z: number?)
		for _, entry in extracts do
			if x == nil or z == nil then
				entry.mark.Visible = false
				continue
			end
			local dx, dz = (entry.x - x) * perStud, (entry.z - z) * perStud
			-- Preserve the view range while keeping the whole symbol clear of the circular crop.
			local limit = radius - extractSize / 2 - 3
			local ox, oz = MateView.clamp(dx, dz, limit)
			entry.mark.Visible = dx * dx + dz * dz <= radius * radius
			entry.mark.Position = UDim2.new(0.5, ox, 0.5, oz)
		end
	end

	local function draw(shape: MinimapShapes.Shape)
		if shape.kind == "picture" then
			local picture = Instance.new("ImageLabel")
			picture.Name = "Picture"
			picture.BackgroundTransparency = 1
			picture.Image = shape.image or ""
			picture.AnchorPoint = Vector2.new(0.5, 0.5)
			picture.Position = UDim2.fromOffset(shape.x * perStud, shape.z * perStud)
			-- Rộng hơn 1 px để hai ô cạnh nhau không hở vạch.
			picture.Size = UDim2.fromOffset(shape.w * perStud + 1, shape.d * perStud + 1)
			picture.ZIndex = 0
			picture.Parent = area
			return
		elseif shape.kind == "extract" then
			local mark = MapMarks.extract(panel, extractSize, 2)
			table.insert(extracts, { mark = mark, x = shape.x, z = shape.z })
			return
		end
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
		end
	end

	-- Người chơi: mũi tên chỉ hướng nhìn, luôn ở giữa khung.
	local arrow = MapMarks.player(panel, if touch then 22 else 28, 6)
	arrow.Visible = false

	-- Chấm địch và đồng đội: nằm trên khung (ngoài lớp cắt) để chấm bám mép vẫn thấy trọn.
	local playerX: number? = nil
	local playerZ: number? = nil
	local dotLimit = radius - dotSize / 2 - 1
	-- `cling`: ra ngoài vòng thì bám mép; không thì ẩn.
	local function dotLayer(name: string, color: Color3, zIndex: number, cling: boolean): ({ Point }) -> ()
		local dots: { Frame } = {}
		return function(points: { Point })
			local px, pz = playerX, playerZ
			local count = if px and pz then #points else 0
			for index = 1, math.max(count, #dots) do
				local dot: Frame? = dots[index]
				if index > count or px == nil or pz == nil then
					if dot then
						dot.Visible = false
					end
					continue
				end
				local shown = dot or MapMarks.dot(name .. index, panel, dotSize, color, zIndex)
				dots[index] = shown
				local point = points[index]
				local dx, dy, outside = MateView.clamp((point.x - px) * perStud, (point.z - pz) * perStud, dotLimit)
				shown.Position = UDim2.new(0.5, dx, 0.5, dy)
				shown.Visible = cling or not outside
			end
		end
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
	local chip = KeyChip(KeyHint.inputFor("map") :: string, panel)
	chip.AnchorPoint = Vector2.new(0.5, 0.5)
	chip.Position = UDim2.fromScale(0.5, 1)
	chip.ZIndex = 9

	gui.Parent = parent
	if touch then
		local Surface = require(script.Parent.Touch.Surface)
		local viewport = Instance.new("Frame")
		viewport.BackgroundTransparency = 1
		viewport.Name = "Map"
		panel.Parent = viewport
		panel.AnchorPoint = Vector2.new(0.5, 0.5)
		panel.Position = UDim2.fromScale(0.5, 0.5)
		local scale = Instance.new("UIScale")
		scale.Parent = panel
		local group = Surface.bind("map", viewport, function(w)
			scale.Scale = (w - 3) / size
		end)
		gui.Destroying:Connect(function()
			group:Destroy()
		end)
	end

	return {
		setPlayer = function(x: number?, z: number?, lookX: number?, lookZ: number?)
			playerX, playerZ = x, z
			placeExtracts(x, z)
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
		setMates = dotLayer("Mate", MapMarks.MATE, 5, true),
		setFoes = dotLayer("Foe", MapMarks.FOE, 4, false),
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
			for _, entry in extracts do
				entry.mark:Destroy()
			end
			table.clear(extracts)
			area:ClearAllChildren()
			for _, shape in shapes do
				draw(shape)
			end
			placeExtracts(playerX, playerZ)
		end,
	}
end

return Minimap
