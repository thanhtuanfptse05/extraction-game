--!strict
-- Bản đồ toàn màn (bản vẽ docs/design/GD3-ban-do, Tuán duyệt 23/12, thay 9f và 9g). Bảng khung kem giữa màn, nền
-- sau tối đi, game không dừng. Bên trái là bản đồ vuông thấy cả map, bắc ở trên, không xoay. Bên phải: tiêu đề, tên
-- place, nút đóng tròn đỏ (PC kèm chữ phím M), chú thích chỉ những thứ có trên bản đồ đang xem.
-- Map có ảnh tổng thể (RaidLayout.picture) thì nền là ảnh và phóng to được (Util/MapZoom): nút + và −, lăn chuột,
-- chụm hai ngón, kéo để xem chỗ khác. Chữ, dấu là hình của game nằm trên ảnh nên giữ nguyên cỡ khi phóng to và theo
-- ngôn ngữ người chơi. Điện thoại thấy cả map thì ẩn tên khu, phóng to mới hiện.
-- Hình do place cấp (Util/MinimapShapes), như bản đồ nhỏ. Mở, đóng, tự đóng do MinimapController quyết.
-- Khác bản vẽ vì giới hạn UI của Roblox: khung trại lớn và vòng bản đồ nhỏ là nét liền (UIStroke không có nét đứt).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local Keys = require(ReplicatedStorage.Shared.Config.Keys)
local LabelDeclutter = require(ReplicatedStorage.Shared.Util.LabelDeclutter)
local MapZoom = require(ReplicatedStorage.Shared.Util.MapZoom)
local MinimapShapes = require(ReplicatedStorage.Shared.Util.MinimapShapes)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local InputMode = require(script.Parent.InputMode)
local Label = require(script.Parent.Kit.Label)
local T = require(script.Parent.UITheme)
local P = T.Palette
local U = require(script.Parent.UIComponents)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)
local MapMarks = require(script.Parent.MapMarks)
local RedButton = require(script.Parent.RedButton)

export type PlaceKind = "raid" | "base"

export type MapScreen = {
	-- subtitleKey: dòng phụ dưới tiêu đề (khóa chuỗi); nil thì theo place.
	open: (
		place: PlaceKind,
		shapes: { MinimapShapes.Shape },
		bounds: MinimapShapes.Bounds,
		subtitleKey: string?,
		detail: { MinimapShapes.Shape }? -- ô ảnh nét cho mức phóng to (MinimapShapes.detail)
	) -> (),
	close: () -> (),
	isOpen: () -> boolean,
	setPlayer: (x: number?, z: number?, lookX: number?, lookZ: number?) -> (),
	-- Đồng đội (x, z theo stud): chấm xanh lam (bản vẽ GĐ3.1-3 mục 3).
	setMates: (points: { { x: number, z: number } }) -> (),
	-- Người chơi bấm nút đóng hay bấm ra ngoài bảng.
	onCloseRequest: (callback: () -> ()) -> (),
	-- Bỏ màn này để dựng lại khi máy đổi giữa bàn phím và cảm ứng.
	destroy: () -> (),
}

-- Màu theo nguồn bản vẽ (ban-9-hud-hai-ben.html: raidMap, baseMap).
local RAID_FILL = Color3.fromHex("#BFE3A6")
local BASE_FILL = Color3.fromHex("#D9DDE6")
local OBSTACLE = Color3.fromHex("#6F7F6A")
local BUILDING = Color3.fromHex("#7A6A5C")
local WATER = Color3.fromHex("#6EAACD")
local COVER = Color3.fromHex("#9AA88F")
local LINE = P.InkBorder
local QUEST = Color3.fromHex("#FF9A3C")
local EXTRACT_NAME = Color3.fromHex("#0F6B2C")
local INK = P.TextDark
local ZONE_COLORS = { "#CFE0FF", "#FFE2B8", "#D6F0C8", "#F6D5D5", "#E6DAF6", "#FFF3B8", "#D2F1F0" }
local DIM = P.ChassisDark

type Look = {
	size: number,
	legend: number,
	pad: number,
	gap: number,
	button: number, -- nút đóng và hai nút phóng to
	title: string,
	text: string,
	names: number, -- cỡ chữ tên trên ảnh tổng thể
	zoneNames: number, -- cỡ chữ tên trên bản đồ không có ảnh (căn cứ, map thử)
	player: number,
	extract: number,
	mate: number,
}

local PC: Look = {
	size = 780,
	legend = 220,
	pad = 14,
	gap = 10,
	button = 40,
	title = "title",
	text = "body",
	names = 14,
	zoneNames = 23,
	player = 36,
	extract = 24,
	mate = 12,
}
local PHONE: Look = {
	size = 296,
	legend = 160,
	pad = 8,
	gap = 7,
	button = 44,
	title = "heading",
	text = "tiny",
	names = 13, -- cỡ 11 khó đọc trên điện thoại (chạy thử 22/12)
	zoneNames = 13,
	player = 28,
	extract = 18,
	mate = 10,
}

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

-- Chữ trên bản đồ: chữ đậm sẫm, viền trắng (như bản vẽ). Bản đồ không có ảnh thì thêm nền trắng mờ để nét viền ô
-- khu và vòng bản đồ nhỏ không cắt ngang chữ (chạy thử điện thoại 22/12).
local LABEL_BG = 0.25 -- độ trong của nền chữ
local MARGIN = 5 -- px chừa giữa bảng và mép vùng an toàn
local PINCH = 1.15 -- chụm hai ngón quá tỉ lệ này thì đổi mức phóng
local function fitZoneName(label: TextLabel, maximum: number)
	local multiple = string.find(label.Text, " ") ~= nil
	label.TextScaled = multiple
	label.TextWrapped = multiple
	if not multiple then
		local count = math.max(1, utf8.len(label.Text) or #label.Text)
		label.TextSize = math.clamp(math.floor((label.Size.X.Offset - 6) / count / 0.57), 8, maximum)
	end
end

local function mapText(parent: Instance, size: number, onPicture: boolean): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = "Name"
	label.BackgroundColor3 = Color3.new(1, 1, 1)
	label.BackgroundTransparency = if onPicture then 0.14 else LABEL_BG
	label.BorderSizePixel = 0
	label.FontFace = Label.font("small", true)
	label.TextSize = size
	label.TextColor3 = INK
	label.Size = UDim2.fromOffset(0, size + 4)
	label.AutomaticSize = Enum.AutomaticSize.X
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

-- Nút vuông trắng dấu cộng hay trừ, dấu vẽ bằng thanh.
local function zoomButton(name: string, size: number, plus: boolean, parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = ""
	button.AutoButtonColor = false
	button.Size = UDim2.fromOffset(size, size)
	button.BackgroundColor3 = Color3.new(1, 1, 1)
	button.BorderSizePixel = 0
	corner(button, UDim.new(0, T.Radius.Button))
	line(button, P.InkBorder, T.Stroke.Ink)
	local bars: { Vector2 } = if plus
		then { Vector2.new(0.4, 0.11), Vector2.new(0.11, 0.4) }
		else { Vector2.new(0.4, 0.11) }
	for _, bar in bars do
		local part = Instance.new("Frame")
		part.Name = "Bar"
		part.AnchorPoint = Vector2.new(0.5, 0.5)
		part.Position = UDim2.fromScale(0.5, 0.5)
		part.Size = UDim2.fromScale(bar.X, bar.Y)
		part.BackgroundColor3 = INK
		part.BorderSizePixel = 0
		part.Parent = button
	end
	button.Parent = parent
	return button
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
	gui.ScreenInsets = if touch then Enum.ScreenInsets.DeviceSafeInsets else Enum.ScreenInsets.CoreUISafeInsets -- bảng không lấn thanh menu Roblox (đặt sau IgnoreGuiInset)
	gui.Enabled = false
	Scale.attach(gui)

	-- Nền tối: chỉ để nhìn, không chặn chạm, nên cần di chuyển (cụm cảm ứng) vẫn dùng được.
	local dim = Instance.new("Frame")
	dim.Name = "Dim"
	dim.BackgroundColor3 = DIM
	dim.BackgroundTransparency = 0.72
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
	-- Cỡ cố định, không dùng AutomaticSize: cỡ tự động tính cả lớp Area đã phóng to dù khung bản đồ có cắt, nên phóng
	-- to thì bảng phình ra rồi `refit` thu nhỏ cả bảng (chạy thử 23/12: ô bản đồ 463 còn 300 px).
	local windowWidth = look.size + look.legend + look.pad * 3 + 16
	local headerH = look.button + 4
	local windowHeight = look.size + look.pad * 2 + headerH + 34
	panel.Size = UDim2.fromOffset(windowWidth, windowHeight)
	panel.BackgroundTransparency = 1
	local header, body = U.Window(panel, windowWidth, windowHeight, headerH)
	panel.Parent = gui
	-- Màn thấp hơn bảng (Studio 548, PC cửa sổ nhỏ) thì co cả bảng cho vừa vùng an toàn, chừa mép MARGIN.
	local fit = Instance.new("UIScale")
	fit.Name = "Fit"
	fit.Parent = panel
	local function refit()
		local scale = fit.Scale
		-- AbsoluteSize gồm cả tỉ lệ chung của ScreenGui (Kit/Scale), nên chia cho riêng tỉ lệ của bảng.
		local raw = panel.AbsoluteSize / math.max(scale, 0.01)
		local room = gui.AbsoluteSize - Vector2.new(MARGIN * 2, MARGIN * 2)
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

	local layout = Instance.new("Frame")
	layout.Name = "MapContent"
	layout.BackgroundTransparency = 1
	layout.Size = UDim2.fromScale(1, 1)
	layout.Parent = body
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, look.pad)
	padding.PaddingBottom = UDim.new(0, look.pad)
	padding.PaddingLeft = UDim.new(0, look.pad)
	padding.PaddingRight = UDim.new(0, look.pad)
	padding.Parent = layout
	local panelList = Instance.new("UIListLayout")
	panelList.FillDirection = Enum.FillDirection.Horizontal
	panelList.SortOrder = Enum.SortOrder.LayoutOrder
	panelList.Padding = UDim.new(0, look.pad)
	panelList.Parent = layout

	local box = Instance.new("Frame")
	box.Name = "Map"
	box.LayoutOrder = 1
	box.Size = UDim2.fromOffset(look.size, look.size)
	box.BorderSizePixel = 0
	box.ClipsDescendants = true
	box.Active = true -- kéo, chụm trên bản đồ không xoay camera
	box.Parent = layout
	corner(box, UDim.new(0, T.Radius.Tray))
	line(box, LINE, T.Stroke.Ink)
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
	side.Parent = layout
	local inset = if touch then 6 else 13
	local keyTray = U.Tray(side, 0, 0, look.legend, look.size)
	local column = Instance.new("Frame")
	column.Name = "Column"
	column.BackgroundTransparency = 1
	column.Position = UDim2.fromOffset(inset, inset)
	column.Size = UDim2.new(1, -2 * inset, 1, -2 * inset)
	column.Parent = keyTray
	local columnList = Instance.new("UIListLayout")
	columnList.SortOrder = Enum.SortOrder.LayoutOrder
	columnList.Padding = UDim.new(0, look.gap)
	columnList.Parent = column
	local title = Label.create({
		name = "Title",
		style = look.title :: any,
		key = "map.title",
		color = P.TextLight,
		bold = true,
		parent = header,
	})
	title.instance.Size = UDim2.new(1, -110, 1, 0)
	title.instance.AutomaticSize = Enum.AutomaticSize.None
	title.instance.AnchorPoint = Vector2.new(0, 0.5)
	title.instance.Position = UDim2.new(0, 22, 0.5, 0)
	local sub =
		Label.create({ name = "Place", style = "body", color = P.TextDark, bold = true, wrap = true, parent = column })
	sub.instance.LayoutOrder = 1
	sub.instance.AutomaticSize = Enum.AutomaticSize.Y
	sub.instance.Size = UDim2.fromScale(1, 0)
	local closeButton = RedButton.create("Close", look.button, Keys.inputFor("map"), header)
	closeButton.instance.AnchorPoint = Vector2.new(1, 0.5)
	closeButton.instance.Position = UDim2.new(1, -20, 0.5, 0)

	-- Hai nút phóng to ở chân cột, chỉ có khi bản đồ có ảnh.
	local zoomRow = Instance.new("Frame")
	zoomRow.Name = "Zoom"
	zoomRow.AnchorPoint = Vector2.new(0, 1)
	zoomRow.Position = UDim2.new(0, inset, 1, -inset)
	zoomRow.Size = UDim2.new(1, -2 * inset, 0, look.button)
	zoomRow.BackgroundTransparency = 1
	zoomRow.Visible = false
	zoomRow.Parent = side
	local zoomOut = zoomButton("Out", look.button, false, zoomRow)
	local zoomIn = zoomButton("In", look.button, true, zoomRow)
	zoomIn.Position = UDim2.fromOffset(look.button + 10, 0)
	if not touch then
		local hint = Label.create({
			name = "Hint",
			style = "small",
			key = "map.zoom_hint",
			color = Color3.fromHex(Tokens.color.frameTextDim),
			wrap = true,
			parent = zoomRow,
		})
		hint.instance.AnchorPoint = Vector2.new(0, 0.5)
		hint.instance.Position = UDim2.new(0, look.button * 2 + 20, 0.5, 0)
		hint.instance.Size = UDim2.new(1, -(look.button * 2 + 20), 0, 0)
		hint.instance.AutomaticSize = Enum.AutomaticSize.Y
	end

	local legendRows: { Frame } = {}
	local mateDots: { Frame } = {}
	local function legendRow(order: number, key: string, icon: (Frame) -> ())
		local row = Instance.new("Frame")
		row.Name = key
		row.LayoutOrder = 10 + order
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1, 0, 0, if touch then 20 else 28)
		row.AutomaticSize = Enum.AutomaticSize.Y
		row.Parent = column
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
	local hasPicture = false
	local zoom = MapZoom.whole()
	local playerAt: Vector2? = nil -- phần của cạnh map
	local following = true -- nút + và − phóng quanh người chơi, tới khi họ tự kéo hay phóng chỗ khác
	-- Các ô ảnh nét: chỉ có mặt khi phóng to và đang nằm trong khung, để không giữ cả bộ trong bộ nhớ.
	local detail: { MinimapShapes.Shape } = {}
	local detailTiles: { [number]: ImageLabel } = {}
	-- Hình xoay không bị khung cắt (ClipsDescendants bỏ qua hình có Rotation), nên dấu ra ngoài khung thì ẩn.
	type Placed = { gui: Frame, at: Vector2 }
	local extractMarks: { Placed } = {}
	local placeNames: { TextLabel } = {}
	-- Tên điểm rút kèm dấu của nó: tên nằm trên dấu, đè tên khu thì xuống dưới (chạy thử 23/12).
	local extractNames: { { label: TextLabel, mark: Frame } } = {}
	local arrangeIn = 0 -- số khung còn chờ để cỡ chữ tính xong rồi mới xếp tên điểm rút
	-- Khóa chuỗi của từng tên, để viết lại khi người chơi đổi ngôn ngữ.
	local texts: { { label: TextLabel, key: string, args: { [string]: any }? } } = {}
	local connections: { RBXScriptConnection } = {}
	local isOpen = false
	local closeRequests: { () -> () } = {}

	local function requestClose()
		for _, callback in closeRequests do
			task.spawn(callback)
		end
	end
	closeButton.onClick(requestClose)
	-- Bấm hay chạm ra ngoài bảng thì đóng. Chạm vào nút khác của game (cần di chuyển...) thì không.
	local function pressedOutside(input: InputObject, processed: boolean)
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
	end
	table.insert(connections, UserInputService.InputBegan:Connect(pressedOutside))

	local function fraction(x: number, z: number): Vector2
		return Vector2.new((x - bounds.minX) / bounds.size, (z - bounds.minZ) / bounds.size)
	end
	local function toMap(x: number, z: number): UDim2
		local at = fraction(x, z)
		return UDim2.fromScale(at.X, at.Y)
	end
	local function inView(at: Vector2): boolean
		return MapZoom.contains(zoom, at.X, at.Y, 0.02)
	end

	-- Ảnh nét (lớp 0) nằm trên ảnh tổng thể (lớp -1): nạp chưa xong thì vẫn thấy ảnh tổng thể bên dưới.
	local function pictureTile(shape: MinimapShapes.Shape, layer: number): ImageLabel
		local picture = Instance.new("ImageLabel")
		picture.Name = "Picture"
		picture.BackgroundTransparency = 1
		picture.Image = shape.image or ""
		picture.AnchorPoint = Vector2.new(0.5, 0.5)
		picture.Position = toMap(shape.x, shape.z)
		-- Rộng hơn 1 px để hai ô cạnh nhau không hở vạch.
		picture.Size = UDim2.new(shape.w / bounds.size, 1, shape.d / bounds.size, 1)
		picture.ZIndex = layer
		picture.Parent = area
		return picture
	end
	local function updateDetail()
		for index, shape in detail do
			local at = fraction(shape.x, shape.z)
			local wanted = isOpen
				and zoom.zoom >= MapZoom.DETAIL
				and MapZoom.overlaps(zoom, at.X, at.Y, shape.w / bounds.size)
			local tile: ImageLabel? = detailTiles[index]
			if wanted and tile == nil then
				detailTiles[index] = pictureTile(shape, 0)
			elseif not wanted and tile then
				tile:Destroy()
				detailTiles[index] = nil
			end
		end
	end

	-- Tên điểm rút nằm trên dấu; đè lên một tên khu đang hiện mà bên dưới trống thì chuyển xuống dưới dấu.
	local function arrangeExtractNames()
		local others: { LabelDeclutter.Rect } = {}
		for _, label in placeNames do
			if label.Visible then
				local at, size = label.AbsolutePosition, label.AbsoluteSize
				table.insert(others, { x = at.X, y = at.Y, w = size.X, h = size.Y })
			end
		end
		for _, entry in extractNames do
			local label, mark = entry.label, entry.mark
			local size, half = label.AbsoluteSize, mark.AbsoluteSize.Y / 2
			local middle = mark.AbsolutePosition.Y + half
			local gap = half + 3
			local x = label.AbsolutePosition.X
			local above = { x = x, y = middle - gap - size.Y, w = size.X, h = size.Y }
			local below = { x = x, y = middle + gap, w = size.X, h = size.Y }
			local down = not LabelDeclutter.free(above, others) and LabelDeclutter.free(below, others)
			local offset = look.extract / 2 + 3
			label.AnchorPoint = Vector2.new(label.AnchorPoint.X, if down then 0 else 1)
			label.Position = mark.Position + UDim2.fromOffset(0, if down then offset else -offset)
		end
	end

	local function setZoomView(new: MapZoom.View)
		if new.zoom ~= zoom.zoom then
			arrangeIn = 2
		end
		zoom = new
		local x, y = MapZoom.offset(new)
		area.Position = UDim2.fromScale(x, y)
		area.Size = UDim2.fromScale(new.zoom, new.zoom)
		updateDetail()
		for _, mark in extractMarks do
			mark.gui.Visible = inView(mark.at)
		end
		if player then
			player.Visible = playerAt ~= nil and inView(playerAt)
		end
		for _, label in placeNames do
			label.Visible = not touch or new.zoom > 1
		end
		zoomOut.BackgroundTransparency = if new.zoom > MapZoom.LEVELS[1] then 0 else 0.6
		zoomIn.BackgroundTransparency = if new.zoom < MapZoom.LEVELS[#MapZoom.LEVELS] then 0 else 0.6
	end
	-- `at`: chỗ con trỏ trong khung (0 đến 1); không có (bấm nút) thì theo người chơi, họ đã tự kéo thì giữ giữa khung.
	local function stepZoom(direction: number, at: Vector2?)
		local level = MapZoom.step(zoom.zoom, direction)
		if not hasPicture or level == zoom.zoom then
			return
		end
		if at then
			following = level == MapZoom.LEVELS[1]
			setZoomView(MapZoom.zoomAt(zoom, level, at.X, at.Y))
		else
			following = following or zoom.zoom == MapZoom.LEVELS[1]
			local focus = if following then playerAt else nil
			setZoomView(MapZoom.zoomTo(zoom, level, focus and focus.X, focus and focus.Y))
		end
	end
	local function inBox(position: Vector3): Vector2
		return (Vector2.new(position.X, position.Y) - box.AbsolutePosition) / box.AbsoluteSize
	end
	zoomIn.Activated:Connect(function()
		stepZoom(1)
	end)
	zoomOut.Activated:Connect(function()
		stepZoom(-1)
	end)

	local dragInput: InputObject? = nil
	local dragFrom = Vector2.zero
	box.InputBegan:Connect(function(input: InputObject)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
			dragInput = input
			dragFrom = inBox(input.Position)
		end
	end)
	box.InputChanged:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			stepZoom(input.Position.Z, inBox(input.Position))
		end
	end)
	local function dragged(input: InputObject)
		local held = dragInput
		if held == nil or not isOpen or not hasPicture then
			return
		end
		-- Chuột: sự kiện di chuyển là một InputObject khác với lần nhấn.
		local moved = input == held
			or (
				held.UserInputType == Enum.UserInputType.MouseButton1
				and input.UserInputType == Enum.UserInputType.MouseMovement
			)
		if moved then
			local at = inBox(input.Position)
			following = false
			setZoomView(MapZoom.drag(zoom, at.X - dragFrom.X, at.Y - dragFrom.Y))
			dragFrom = at
		end
	end
	table.insert(connections, UserInputService.InputChanged:Connect(dragged))
	table.insert(
		connections,
		UserInputService.InputEnded:Connect(function(input: InputObject)
			if input == dragInput then
				dragInput = nil
			end
		end)
	)
	-- `scale` cộng dồn từ lúc đặt hai ngón: mỗi lần đổi mức thì tính lại từ chỗ đó, một lần chụm không nhảy hết các mức.
	local pinchFrom = 1
	box.TouchPinch:Connect(function(positions: { Vector2 }, total: number, _: number, state: Enum.UserInputState)
		if state == Enum.UserInputState.Begin then
			pinchFrom = 1
		end
		local scale = total / pinchFrom
		if #positions < 2 or (scale < PINCH and scale > 1 / PINCH) then
			return
		end
		pinchFrom = total
		dragInput = nil -- hai ngón là chụm, không phải kéo
		local middle = (positions[1] + positions[2]) / 2
		stepZoom(if scale > 1 then 1 else -1, inBox(Vector3.new(middle.X, middle.Y, 0)))
	end)

	-- Tên sát mép trái, phải của bản đồ thì neo vào mép trong để không bị cắt (chạy thử MAP08: "Pump Station" mất chữ
	-- ở mép phải).
	local function nameAnchor(x: number): number
		local at = (x - bounds.minX) / bounds.size
		return if at > 0.93 then 1 elseif at < 0.07 then 0 else 0.5
	end

	local function draw(place: PlaceKind, shapes: { MinimapShapes.Shape })
		area:ClearAllChildren()
		table.clear(detailTiles)
		local textSize = if hasPicture then look.names else look.zoneNames
		table.clear(labels)
		table.clear(extractMarks)
		table.clear(placeNames)
		table.clear(extractNames)
		table.clear(texts)
		for index, shape in shapes do
			if shape.kind == "picture" then
				pictureTile(shape, -1)
				continue
			elseif shape.kind == "extract" then
				local mark = MapMarks.extract(area, look.extract, 4)
				mark.Position = toMap(shape.x, shape.z)
				table.insert(extractMarks, { gui = mark, at = fraction(shape.x, shape.z) })
				if shape.labelKey then
					local name = mapText(area, textSize, hasPicture)
					name.Text = Text.get(shape.labelKey, shape.labelArgs)
					table.insert(texts, { label = name, key = shape.labelKey, args = shape.labelArgs })
					table.insert(extractNames, { label = name, mark = mark })
					name.TextColor3 = EXTRACT_NAME
					name.AnchorPoint = Vector2.new(nameAnchor(shape.x), 1)
					name.Position = mark.Position - UDim2.fromOffset(0, look.extract / 2 + 3)
					table.insert(labels, name)
				end
				continue
			end
			local frame = Instance.new("Frame")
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
				corner(frame, UDim.new(0, T.Radius.Slot))
				line(frame, LINE, 2)
			end
			if shape.labelKey then
				local label = mapText(area, textSize, hasPicture)
				if shape.kind == "zone" then
					-- Tên khu nằm gọn trong ô khu: xuống dòng, chữ tự nhỏ lại tới 8 nếu ô hẹp ("Elevator" tràn 39 px khi
					-- chạy thử 22/12). Nằm trong ô nên không cần nền: viền ô không cắt qua chữ.
					label.AutomaticSize = Enum.AutomaticSize.None
					label.BackgroundTransparency = 1
					label.TextScaled = true

					label.Size = UDim2.fromOffset(
						math.max(if touch then 68 else 72, shape.w * perPx - 3),
						math.max(16, math.min(shape.d * perPx - 8, textSize * 2 + 6))
					)
					local limit = Instance.new("UITextSizeConstraint")
					limit.MaxTextSize = textSize
					limit.MinTextSize = 8
					limit.Parent = label
				end
				table.insert(labels, label)
				label.Text = Text.get(shape.labelKey, shape.labelArgs)
				if shape.kind == "zone" then
					label:SetAttribute("ZoneName", true)
					label:SetAttribute("Plate", label.Size.X.Offset > frame.Size.X.Offset)
					fitZoneName(label, textSize)
				end
				table.insert(texts, { label = label, key = shape.labelKey, args = shape.labelArgs })
				label.AnchorPoint = Vector2.new(nameAnchor(shape.x), 0.5)
				label.Position = frame.Position
				if place == "raid" then
					table.insert(placeNames, label)
				end
			end
		end
		-- Vòng bản đồ nhỏ thấy và mũi tên người chơi.
		local ring = Instance.new("Frame")
		ring.Name = "MinimapView"
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Size = UDim2.fromScale(radius * 2 / bounds.size, radius * 2 / bounds.size)
		ring.BackgroundColor3 = Color3.new(1, 1, 1)
		ring.BackgroundTransparency = 0.84
		ring.ZIndex = 5 -- dưới chữ (6), trên điểm rút (4)
		ring.Visible = false
		ring.Parent = area
		corner(ring, UDim.new(0.5, 0))
		line(ring, Color3.new(1, 1, 1), 2)
		view = ring
		local mark = MapMarks.player(area, look.player, 8)
		mark.Visible = false
		player = mark
	end

	local function setLegend(place: PlaceKind, kinds: { [string]: boolean })
		for _, row in legendRows do
			row:Destroy()
		end
		table.clear(legendRows)
		legendRow(1, "map.legend_you", function(holder)
			MapMarks.player(holder, 22, 2, true)
		end)
		if place == "raid" then
			legendRow(2, "map.legend_mate", function(holder)
				MapMarks.dot("Mate", holder, 14, MapMarks.MATE, 2)
			end)
		end
		if kinds.extract then
			legendRow(3, "map.legend_extract", function(holder)
				MapMarks.extract(holder, 18, 2)
			end)
		end
		if kinds.quest then
			legendRow(4, "map.legend_quest", function(holder)
				swatch(holder, QUEST, QUEST, false, 16, 14, 0.75)
			end)
		end
		if kinds.outline then
			legendRow(5, "map.legend_camp", function(holder)
				swatch(holder, nil, LINE)
			end)
		end
		if kinds.obstacle then
			legendRow(6, "map.legend_obstacle", function(holder)
				swatch(holder, OBSTACLE, nil, false, 16, 10)
			end)
		end
		if kinds.zone then
			legendRow(7, "map.legend_zone", function(holder)
				swatch(holder, Color3.fromHex(ZONE_COLORS[1]), LINE)
			end)
		end
		legendRow(8, "map.legend_view", function(holder)
			swatch(holder, Color3.new(1, 1, 1), LINE, true, 16, 16)
		end)
	end

	-- Đổi ngôn ngữ giữa trận: viết lại tên trên bản đồ (chú thích và tiêu đề là Kit/Label, tự đổi).
	local stopLanguage = Text.onLanguageChanged(function()
		for _, entry in texts do
			entry.label.Text = Text.get(entry.key, entry.args)
			if entry.label:GetAttribute("ZoneName") then
				fitZoneName(entry.label, if hasPicture then look.names else look.zoneNames)
			end
		end
		arrangeIn = 2
	end)

	gui.Parent = parent

	return {
		open = function(
			place: PlaceKind,
			shapes: { MinimapShapes.Shape },
			newBounds: MinimapShapes.Bounds,
			subtitleKey: string?,
			newDetail: { MinimapShapes.Shape }?
		)
			bounds = newBounds
			detail = newDetail or {}
			perPx = look.size / math.max(newBounds.size, 1)
			box.BackgroundColor3 = if place == "raid" then RAID_FILL else BASE_FILL
			sub.setKey(subtitleKey or (if place == "raid" then "map.place_raid" else "map.place_base"))
			local kinds = MinimapShapes.kinds(shapes)
			hasPicture = kinds.picture == true
			zoomRow.Visible = hasPicture
			if not isOpen then
				playerAt = nil
				following = true
			end
			setLegend(place, kinds)
			draw(place, shapes)
			local nextView = if isOpen then zoom else MapZoom.whole()
			isOpen = true
			setZoomView(nextView)
			arrangeIn = 2
			gui.Enabled = true
		end,
		close = function()
			isOpen = false
			updateDetail()
			gui.Enabled = false
		end,
		isOpen = function(): boolean
			return isOpen
		end,
		setPlayer = function(x: number?, z: number?, lookX: number?, lookZ: number?)
			-- Gọi mỗi khung khi bản đồ mở.
			if arrangeIn > 0 then
				arrangeIn -= 1
				if arrangeIn == 0 then
					arrangeExtractNames()
				end
			end
			local mark, ring = player, view
			if mark == nil or ring == nil then
				return
			end
			if x == nil or z == nil then
				playerAt = nil
				mark.Visible = false
				ring.Visible = false
				return
			end
			local at = fraction(x, z)
			playerAt = at
			mark.Visible = inView(at)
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
				label.BackgroundTransparency = if label:GetAttribute("Plate")
					then (if under then 0.85 else 0.08)
					elseif label:GetAttribute("ZoneName") then 1
					elseif under then 0.85
					elseif hasPicture then 0.14
					else LABEL_BG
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
						local created = MapMarks.dot("Mate" .. index, area, look.mate, MapMarks.MATE, 7)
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
		destroy = function()
			isOpen = false
			stopLanguage()
			for _, connection in connections do
				connection:Disconnect()
			end
			gui:Destroy()
		end,
	}
end

return MapScreen
