--!strict
-- Bản đồ toàn màn (bản vẽ GĐ1.6-9f PC, 9g điện thoại; Tuán duyệt 22/12). Bảng khung kem giữa màn, nền sau tối đi,
-- game không dừng. Bên trái là bản đồ vuông thấy cả map, bắc ở trên, không xoay (PC cạnh 640, điện thoại 276). Bên
-- phải: tiêu đề, tên place, nút đóng tròn đỏ (PC 40 kèm chữ phím M, điện thoại 44), chú thích chỉ những thứ có trên
-- bản đồ của place đó. Trên bản đồ: mũi tên trắng là mình, vòng tròn là vùng bản đồ nhỏ đang thấy.
-- Hình do place cấp (Util/MinimapShapes), như bản đồ nhỏ. Mở, đóng, tự đóng do MinimapController quyết.
-- Khác bản vẽ vì giới hạn UI của Roblox: khung trại lớn và vòng bản đồ nhỏ là nét liền (UIStroke không có nét đứt).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local Keys = require(ReplicatedStorage.Shared.Config.Keys)
local MinimapShapes = require(ReplicatedStorage.Shared.Util.MinimapShapes)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local InputMode = require(script.Parent.InputMode)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)
local RedButton = require(script.Parent.RedButton)

export type PlaceKind = "raid" | "base"

export type MapScreen = {
	-- subtitleKey: dòng phụ dưới tiêu đề (khóa chuỗi); nil thì theo place.
	open: (
		place: PlaceKind,
		shapes: { MinimapShapes.Shape },
		bounds: MinimapShapes.Bounds,
		subtitleKey: string?
	) -> (),
	close: () -> (),
	isOpen: () -> boolean,
	setPlayer: (x: number?, z: number?, lookX: number?, lookZ: number?) -> (),
	-- Đồng đội (x, z theo stud): chấm xanh lam (bản vẽ GĐ3.1-3 mục 3).
	setMates: (points: { { x: number, z: number } }) -> (),
	-- Người chơi bấm nút đóng hay bấm ra ngoài bảng.
	onCloseRequest: (callback: () -> ()) -> (),
}

-- Màu theo nguồn bản vẽ (ban-9-hud-hai-ben.html: raidMap, baseMap).
local RAID_FILL = Color3.fromHex("#BFE3A6")
local BASE_FILL = Color3.fromHex("#D9DDE6")
local OBSTACLE = Color3.fromHex("#6F7F6A")
local BUILDING = Color3.fromHex("#7A6A5C")
local WATER = Color3.fromHex("#6EAACD")
local COVER = Color3.fromHex("#9AA88F")
local LINE = Color3.fromHex("#4A5060")
local QUEST = Color3.fromHex("#FF9A3C")
local EXTRACT = Color3.fromHex("#57D07A")
local DARK = Color3.fromHex("#0B1A10")
local INK = Color3.fromHex("#2F2A26")
local ZONE_COLORS = { "#CFE0FF", "#FFE2B8", "#D6F0C8", "#F6D5D5", "#E6DAF6", "#FFF3B8", "#D2F1F0" }
local DIM = Color3.fromRGB(8, 12, 18)
local MATE = Color3.fromHex("#3B82F6")

type Look = { size: number, legend: number, pad: number, gap: number, close: number, title: string, text: string }

local PC: Look = { size = 640, legend = 230, pad = 14, gap = 10, close = 40, title = "title", text = "note" }
local PHONE: Look = { size = 276, legend = 150, pad = 10, gap = 6, close = 44, title = "heading", text = "tiny" }

local MapScreen = {}

local function corner(parent: Instance, radius: UDim)
	local round = Instance.new("UICorner")
	round.CornerRadius = radius
	round.Parent = parent
end

local function line(parent: Instance, color: Color3, thickness: number)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
end

-- Chữ trên bản đồ: chữ đậm sẫm, viền trắng (như bản vẽ), trên nền trắng mờ để nét viền ô khu và vòng bản đồ nhỏ
-- không cắt ngang chữ (chạy thử điện thoại 22/12). `wrapWidth`: có thì chữ dài xuống dòng trong bề rộng đó.
local LABEL_BG = 0.25 -- độ trong của nền chữ
local function mapText(parent: Instance, size: number, wrapWidth: number?): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = "Name"
	label.BackgroundColor3 = Color3.new(1, 1, 1)
	label.BackgroundTransparency = LABEL_BG
	label.BorderSizePixel = 0
	label.FontFace = Label.font("small", true)
	label.TextSize = size
	label.TextColor3 = INK
	label.TextStrokeColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	if wrapWidth then
		label.TextWrapped = true
		label.Size = UDim2.fromOffset(wrapWidth, size + 4)
		label.AutomaticSize = Enum.AutomaticSize.Y
	else
		label.Size = UDim2.fromOffset(0, size + 4)
		label.AutomaticSize = Enum.AutomaticSize.X
	end
	label.ZIndex = 6
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, 4)
	round.Parent = label
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 3)
	padding.PaddingRight = UDim.new(0, 3)
	padding.Parent = label
	label.Parent = parent
	return label
end

-- Mũi tên người chơi (bản vẽ 9f: mũi tên trắng viền sẫm, đầu chỉ hướng nhìn). Vẽ bằng ký tự ▲ có viền chữ, vì
-- Roblox không có hình đa giác; ▲ hiện đúng trên mọi máy đã thử (khác ⌖, ↻). `size`: chiều cao mũi tên.
local function playerMark(parent: Instance, size: number): Frame
	local holder = Instance.new("Frame")
	holder.Name = "Player"
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Size = UDim2.fromOffset(size, size)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 8
	holder.Parent = parent
	-- Hai lớp ▲: lớp sẫm to làm viền dày, lớp trắng nhỏ hơn ở trên (viền chữ của Roblox chỉ dày 1 px, chạy thử 22/12
	-- thấy mũi tên mảnh).
	for index, layer in
		{ { name = "Outline", scale = 1, color = DARK }, { name = "Arrow", scale = 0.68, color = Color3.new(1, 1, 1) } }
	do
		local arrow = Instance.new("TextLabel")
		arrow.Name = layer.name
		arrow.BackgroundTransparency = 1
		arrow.AnchorPoint = Vector2.new(0.5, 0.5)
		arrow.Position = UDim2.fromScale(0.5, if index == 1 then 0.5 else 0.56)
		arrow.Size = UDim2.fromScale(layer.scale, layer.scale)
		arrow.Text = "▲" -- i18n-ignore: hình mũi tên, không phải chữ
		arrow.TextScaled = true
		arrow.FontFace = Label.font("small", true)
		arrow.TextColor3 = layer.color
		arrow.ZIndex = 8 + index
		arrow.Parent = holder
	end
	return holder
end

function MapScreen.create(parent: Instance): MapScreen
	local touch = InputMode.touchOnly()
	local look = if touch then PHONE else PC

	local gui = Instance.new("ScreenGui")
	gui.Name = "MapScreen"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 15 -- trên HUD và cụm nút cảm ứng (12)
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets -- bảng không lấn thanh menu Roblox (đặt sau IgnoreGuiInset)
	gui.Enabled = false
	Scale.attach(gui)

	-- Nền tối: chỉ để nhìn, không chặn chạm, nên cần di chuyển (cụm cảm ứng) vẫn dùng được.
	local dim = Instance.new("Frame")
	dim.Name = "Dim"
	dim.BackgroundColor3 = DIM
	dim.BackgroundTransparency = 0.45
	dim.BorderSizePixel = 0
	-- ScreenGui không cắt con: nền tràn ra ngoài vùng an toàn để phủ cả thanh menu và tai thỏ.
	dim.Position = UDim2.fromOffset(-1000, -1000)
	dim.Size = UDim2.new(1, 2000, 1, 2000)
	dim.Parent = gui

	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.Active = true -- chặn bấm xuyên bảng
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromOffset(0, 0)
	panel.AutomaticSize = Enum.AutomaticSize.XY
	panel.Parent = gui
	-- Màn thấp hơn bảng (Studio 548, PC cửa sổ nhỏ) thì co cả bảng cho vừa vùng an toàn, chừa mép 8.
	local fit = Instance.new("UIScale")
	fit.Name = "Fit"
	fit.Parent = panel
	local function refit()
		local scale = fit.Scale
		local raw = panel.AbsoluteSize / math.max(scale, 0.01)
		local room = gui.AbsoluteSize - Vector2.new(16, 16)
		if raw.X <= 0 or raw.Y <= 0 then
			return
		end
		local wanted = math.min(1, room.X / raw.X, room.Y / raw.Y)
		if math.abs(wanted - scale) > 0.005 then
			fit.Scale = wanted
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit)
	panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit)
	Panel.decorate(panel, Tokens.size.panelCorner)
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, look.pad)
	padding.PaddingBottom = UDim.new(0, look.pad)
	padding.PaddingLeft = UDim.new(0, look.pad)
	padding.PaddingRight = UDim.new(0, look.pad)
	padding.Parent = panel
	local panelList = Instance.new("UIListLayout")
	panelList.FillDirection = Enum.FillDirection.Horizontal
	panelList.SortOrder = Enum.SortOrder.LayoutOrder
	panelList.Padding = UDim.new(0, look.pad)
	panelList.Parent = panel

	local box = Instance.new("Frame")
	box.Name = "Map"
	box.LayoutOrder = 1
	box.Size = UDim2.fromOffset(look.size, look.size)
	box.BorderSizePixel = 0
	box.ClipsDescendants = true
	box.Parent = panel
	corner(box, UDim.new(0, 12))
	line(box, LINE, 3)
	local area = Instance.new("Frame")
	area.Name = "Area"
	area.BackgroundTransparency = 1
	area.Size = UDim2.fromScale(1, 1)
	area.Parent = box

	-- Cột phải: tiêu đề, tên place, nút đóng, chú thích.
	local side = Instance.new("Frame")
	side.Name = "Side"
	side.LayoutOrder = 2
	side.BackgroundTransparency = 1
	side.Size = UDim2.fromOffset(look.legend, look.size)
	side.Parent = panel
	local sideList = Instance.new("UIListLayout")
	sideList.SortOrder = Enum.SortOrder.LayoutOrder
	sideList.Padding = UDim.new(0, look.gap)
	sideList.Parent = side
	local head = Instance.new("Frame")
	head.Name = "Head"
	head.LayoutOrder = 1
	head.BackgroundTransparency = 1
	head.Size = UDim2.new(1, 0, 0, look.close)
	head.AutomaticSize = Enum.AutomaticSize.Y -- tên place dài xuống dòng thì đẩy chú thích xuống, không đè
	head.Parent = side
	local titles = Instance.new("Frame")
	titles.Name = "Titles"
	titles.BackgroundTransparency = 1
	titles.Size = UDim2.new(1, -(look.close + 8), 0, 0)
	titles.AutomaticSize = Enum.AutomaticSize.Y
	titles.Parent = head
	local titleList = Instance.new("UIListLayout")
	titleList.SortOrder = Enum.SortOrder.LayoutOrder
	titleList.Parent = titles
	local title = Label.create({
		name = "Title",
		style = look.title :: any,
		key = "map.title",
		color = INK,
		wrap = true,
		parent = titles,
	})
	title.instance.LayoutOrder = 1
	title.instance.AutomaticSize = Enum.AutomaticSize.Y
	title.instance.Size = UDim2.fromScale(1, 0)
	local sub = Label.create({
		name = "Place",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		wrap = true,
		parent = titles,
	})
	sub.instance.LayoutOrder = 2
	sub.instance.AutomaticSize = Enum.AutomaticSize.Y
	sub.instance.Size = UDim2.fromScale(1, 0)
	local closeButton = RedButton.create("Close", look.close, Keys.inputFor("map"), head)
	closeButton.instance.AnchorPoint = Vector2.new(1, 0)
	closeButton.instance.Position = UDim2.fromScale(1, 0)

	local legendRows: { Frame } = {}
	local mateDots: { Frame } = {}
	local function legendRow(order: number, key: string, icon: (Frame) -> ())
		local row = Instance.new("Frame")
		row.Name = key
		row.LayoutOrder = 10 + order
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1, 0, 0, 20)
		row.AutomaticSize = Enum.AutomaticSize.Y
		row.Parent = side
		local holder = Instance.new("Frame")
		holder.Name = "Icon"
		holder.BackgroundTransparency = 1
		holder.Size = UDim2.fromOffset(20, 20)
		holder.Parent = row
		icon(holder)
		local text = Label.create({
			name = "Text",
			style = look.text :: any,
			key = key,
			color = INK,
			wrap = true,
			parent = row,
		})
		text.instance.Position = UDim2.fromOffset(28, 0)
		text.instance.Size = UDim2.new(1, -28, 0, 0)
		text.instance.AutomaticSize = Enum.AutomaticSize.Y
		table.insert(legendRows, row)
	end
	local function swatch(
		holder: Frame,
		color: Color3?,
		stroke: Color3?,
		round: boolean?,
		w: number?,
		h: number?,
		transparency: number?
	)
		local face = Instance.new("Frame")
		face.AnchorPoint = Vector2.new(0.5, 0.5)
		face.Position = UDim2.fromScale(0.5, 0.5)
		face.Size = UDim2.fromOffset(w or 16, h or 14)
		face.BorderSizePixel = 0
		face.BackgroundColor3 = color or Color3.new(1, 1, 1)
		face.BackgroundTransparency = if color then transparency or 0 else 1
		face.Parent = holder
		if stroke then
			line(face, stroke, 2)
		end
		if round then
			corner(face, UDim.new(0.5, 0))
		end
	end

	local radius = Hud.minimap.viewStuds / 2
	local labels: { TextLabel } = {}
	local player: Frame? = nil
	local view: Frame? = nil
	local bounds: MinimapShapes.Bounds = { minX = 0, minZ = 0, size = 1 }
	local perPx = 1
	local isOpen = false
	local closeRequests: { () -> () } = {}

	local function requestClose()
		for _, callback in closeRequests do
			task.spawn(callback)
		end
	end
	closeButton.onClick(requestClose)
	-- Bấm hay chạm ra ngoài bảng thì đóng. Chạm vào nút khác của game (cần di chuyển...) thì không.
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not isOpen or processed then
			return
		end
		local kind = input.UserInputType
		if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
			return
		end
		local at = Vector2.new(input.Position.X, input.Position.Y)
		local min = panel.AbsolutePosition
		local max = min + panel.AbsoluteSize
		if at.X < min.X or at.Y < min.Y or at.X > max.X or at.Y > max.Y then
			requestClose()
		end
	end)

	local function toMap(x: number, z: number): UDim2
		return UDim2.fromOffset((x - bounds.minX) * perPx, (z - bounds.minZ) * perPx)
	end

	local function draw(place: PlaceKind, shapes: { MinimapShapes.Shape })
		area:ClearAllChildren()
		-- Chữ cỡ 13 trên bản 400 của bản vẽ, phóng theo cạnh bản đồ (PC 640: 21). Điện thoại không nhỏ hơn 13: bản
		-- 276 phóng ra chỉ còn 9 (chạy thử điện thoại 22/12: cỡ 11 vẫn khó đọc).
		local textSize = math.max(if touch then 13 else 11, math.floor(look.size * 13 / 400 + 0.5))
		table.clear(labels)
		for index, shape in shapes do
			local frame: GuiObject
			if shape.kind == "extract" then
				local button = Instance.new("TextButton")
				button.Text = ""
				button.AutoButtonColor = false
				frame = button
			else
				frame = Instance.new("Frame")
			end
			frame.Name = shape.kind
			frame.AnchorPoint = Vector2.new(0.5, 0.5)
			frame.Position = toMap(shape.x, shape.z)
			frame.Size = UDim2.fromOffset(math.max(2, shape.w * perPx), math.max(2, shape.d * perPx))
			frame.Rotation = -(shape.turn or 0)
			frame.BorderSizePixel = 0
			frame.Parent = area
			if shape.kind == "obstacle" then
				frame.BackgroundColor3 = OBSTACLE
			elseif shape.kind == "cover" then
				frame.BackgroundColor3 = COVER
			elseif shape.kind == "building" then
				frame.BackgroundColor3 = BUILDING
			elseif shape.kind == "water" then
				frame.BackgroundColor3 = WATER
			elseif shape.kind == "label" then
				frame.BackgroundTransparency = 1
			elseif shape.kind == "outline" then
				frame.BackgroundTransparency = 1
				line(frame, LINE, 3)
			elseif shape.kind == "quest" then
				frame.BackgroundColor3 = QUEST
				frame.BackgroundTransparency = 0.75
				line(frame, QUEST, 3)
			elseif shape.kind == "zone" then
				frame.BackgroundColor3 = Color3.fromHex(ZONE_COLORS[(index - 1) % #ZONE_COLORS + 1])
				line(frame, LINE, 2.5)
			elseif shape.kind == "extract" then
				-- Điểm rút: tròn 26 trên bản 400 của bản vẽ.
				local diameter = math.max(16, look.size * 26 / 400)
				frame.Size = UDim2.fromOffset(diameter, diameter)
				frame.BackgroundColor3 = EXTRACT
				frame.ZIndex = 4
				corner(frame, UDim.new(0.5, 0))
				line(frame, DARK, 3)
			end
			if shape.labelKey then
				local label = mapText(area, textSize)
				if shape.kind == "zone" then
					-- Tên khu nằm gọn trong ô khu: xuống dòng, chữ tự nhỏ lại tới 8 nếu ô hẹp ("Elevator" tràn 39 px khi
					-- chạy thử 22/12). Nằm trong ô nên không cần nền: viền ô không cắt qua chữ.
					label.AutomaticSize = Enum.AutomaticSize.None
					label.BackgroundTransparency = 1
					label.TextWrapped = true
					label.TextScaled = true
					label.Size = UDim2.fromOffset(
						math.max(8, shape.w * perPx - 8),
						math.max(10, math.min(shape.d * perPx - 8, textSize * 2 + 6))
					)
					local limit = Instance.new("UITextSizeConstraint")
					limit.MaxTextSize = textSize
					limit.MinTextSize = 8
					limit.Parent = label
				end
				table.insert(labels, label)
				label.Text = Text.get(shape.labelKey, shape.labelArgs)
				if shape.kind == "extract" then
					-- Tên bên phải điểm rút nửa trái map, bên trái điểm rút nửa phải.
					local leftHalf = if shape.labelSide
						then shape.labelSide == "right"
						else shape.x < bounds.minX + bounds.size / 2
					local gap = frame.Size.X.Offset / 2 + 6
					label.AnchorPoint = if leftHalf then Vector2.new(0, 0.5) else Vector2.new(1, 0.5)
					label.Position = frame.Position + UDim2.fromOffset(if leftHalf then gap else -gap, 0)
					-- Điện thoại trong trận: tên ẩn bớt, chạm điểm rút thì hiện tên điểm đó (bản vẽ 9g ô 3).
					if touch and place == "raid" then
						label.Visible = false
						(frame :: TextButton).Activated:Connect(function()
							label.Visible = not label.Visible
						end)
					end
				else
					-- Tên sát mép trái, phải của bản đồ thì neo vào mép trong để không bị cắt (chạy thử MAP08:
					-- "Pump Station" mất chữ ở mép phải).
					local fraction = (shape.x - bounds.minX) / math.max(bounds.size, 1)
					local anchorX = if fraction > 0.85 then 1 elseif fraction < 0.15 then 0 else 0.5
					label.AnchorPoint = Vector2.new(anchorX, 0.5)
					label.Position = frame.Position
					label.Visible = not (touch and place == "raid")
				end
			end
		end
		-- Vòng bản đồ nhỏ thấy và mũi tên người chơi.
		local ring = Instance.new("Frame")
		ring.Name = "MinimapView"
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Size = UDim2.fromOffset(radius * 2 * perPx, radius * 2 * perPx)
		ring.BackgroundColor3 = Color3.new(1, 1, 1)
		ring.BackgroundTransparency = 0.78
		ring.ZIndex = 5 -- dưới chữ (6), trên điểm rút (4)
		ring.Visible = false
		ring.Parent = area
		corner(ring, UDim.new(0.5, 0))
		line(ring, Color3.new(1, 1, 1), 2)
		view = ring
		local mark = playerMark(area, if touch then 36 else 44)
		mark.Visible = false
		player = mark
	end

	local function setLegend(place: PlaceKind)
		for _, row in legendRows do
			row:Destroy()
		end
		table.clear(legendRows)
		legendRow(1, "map.legend_you", function(holder)
			local mark = playerMark(holder, 22)
			mark.Position = UDim2.fromScale(0.5, 0.5)
		end)
		if place == "raid" then
			legendRow(2, "map.legend_extract", function(holder)
				swatch(holder, EXTRACT, DARK, true, 16, 16)
			end)
			legendRow(3, "map.legend_quest", function(holder)
				swatch(holder, QUEST, QUEST, false, 16, 14, 0.75)
			end)
			legendRow(4, "map.legend_camp", function(holder)
				swatch(holder, nil, LINE)
			end)
			legendRow(5, "map.legend_obstacle", function(holder)
				swatch(holder, OBSTACLE, nil, false, 16, 10)
			end)
		else
			legendRow(2, "map.legend_zone", function(holder)
				swatch(holder, Color3.fromHex(ZONE_COLORS[1]), LINE)
			end)
		end
		if place == "raid" then
			legendRow(6, "map.legend_mate", function(holder)
				swatch(holder, MATE, DARK, true, 14, 14)
			end)
		end
		legendRow(9, "map.legend_view", function(holder)
			swatch(holder, Color3.new(1, 1, 1), LINE, true, 16, 16)
		end)
	end

	gui.Parent = parent

	return {
		open = function(
			place: PlaceKind,
			shapes: { MinimapShapes.Shape },
			newBounds: MinimapShapes.Bounds,
			subtitleKey: string?
		)
			bounds = newBounds
			perPx = look.size / math.max(newBounds.size, 1)
			box.BackgroundColor3 = if place == "raid" then RAID_FILL else BASE_FILL
			sub.setKey(subtitleKey or (if place == "raid" then "map.place_raid" else "map.place_base"))
			setLegend(place)
			draw(place, shapes)
			isOpen = true
			gui.Enabled = true
		end,
		close = function()
			isOpen = false
			gui.Enabled = false
		end,
		isOpen = function(): boolean
			return isOpen
		end,
		setPlayer = function(x: number?, z: number?, lookX: number?, lookZ: number?)
			local mark, ring = player, view
			if mark == nil or ring == nil then
				return
			end
			if x == nil or z == nil then
				mark.Visible = false
				ring.Visible = false
				return
			end
			mark.Visible = true
			ring.Visible = true
			mark.Position = toMap(x, z)
			ring.Position = mark.Position
			if lookX and lookZ and (lookX ~= 0 or lookZ ~= 0) then
				mark.Rotation = math.deg(math.atan2(lookX, -lookZ))
			end
			-- Đứng trên một tên khu thì tên đó mờ đi, mũi tên không che chữ.
			local center = mark.AbsolutePosition + mark.AbsoluteSize / 2
			local reach = mark.AbsoluteSize / 2
			for _, label in labels do
				local min = label.AbsolutePosition - reach
				local max = label.AbsolutePosition + label.AbsoluteSize + reach
				local under = center.X > min.X and center.Y > min.Y and center.X < max.X and center.Y < max.Y
				label.TextTransparency = if under then 0.65 else 0
				label.TextStrokeTransparency = if under then 0.8 else 0
				label.BackgroundTransparency = if label.TextScaled then 1 elseif under then 0.85 else LABEL_BG
			end
		end,
		setMates = function(points: { { x: number, z: number } })
			-- Vẽ lại bản đồ (draw) xóa cả các chấm cũ: tạo lại chấm nào đã mất.
			for index = 1, math.max(#points, #mateDots) do
				local point = points[index]
				local dot: Frame? = mateDots[index]
				if point then
					if dot == nil or dot.Parent ~= area then
						if dot then
							dot:Destroy()
						end
						local created = Instance.new("Frame")
						created.Name = "Mate" .. index
						created.AnchorPoint = Vector2.new(0.5, 0.5)
						created.Size = UDim2.fromOffset(if touch then 12 else 16, if touch then 12 else 16)
						created.BackgroundColor3 = MATE
						created.ZIndex = 7
						created.Parent = area
						corner(created, UDim.new(0.5, 0))
						line(created, DARK, 2)
						mateDots[index] = created
						dot = created
					end
					local shown = dot :: Frame
					shown.Position = toMap(point.x, point.z)
					shown.Visible = true
				elseif dot then
					dot.Visible = false
				end
			end
		end,
		onCloseRequest = function(callback: () -> ())
			table.insert(closeRequests, callback)
		end,
	}
end

return MapScreen
