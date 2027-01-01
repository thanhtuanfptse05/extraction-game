--!strict
-- Cây kỹ năng trên điện thoại (bản vẽ đã duyệt: docs/design/GD4/GD4.3-ky-nang-dien-thoai.png).
-- SkillTreeScreen giữ trạng thái và gọi vào đây khi màn thấp; tệp này chỉ vẽ trong khung 744 x 380, chữ từ 13 trở lên.
-- Bản vẽ có 3 nút mỗi nhánh, game có 6: nút giữ cỡ 40 và xếp vừa khung, tên nhánh nằm ở chỗ trống cạnh các nút.
local Input = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage").Shared
local ProgressionConfig = require(Shared.Config.Progression)
local Text = require(Shared.Util.Text)
local ScrollList = require(script.Parent.ScrollList)
local T = require(script.Parent.UITheme)
local U = require(script.Parent.UIComponents)
local P = T.Palette

local Compact = { width = 744, height = 380, header = 38 }

local BUTTON_Y, BUTTON_H = 20, 38 -- dưới khe của viền trên
local TOP, PANEL_H = 72, 292
local GRAPH_X, GRAPH_W = 16, 424
local CARD_X, CARD_W = 448, 280
local FOOT_Y = 234
local HALF_X, HALF_Y = 250, 170 -- một đơn vị tọa độ của Config/Progression dài bao nhiêu trên khung
local NODE, CORE = 40, 50
local BOOK_H = 40
local ZOOM_MIN, ZOOM_MAX, ZOOM_STEP = 1, 1.6, 0.2 -- cỡ 1 đã thấy hết sơ đồ; nhỏ hơn thì chữ dưới 13
local DRAG_SLOP = 8 -- ngón tay đi quá chừng này (px) là kéo, không phải chọn nút
local CANVAS = Color3.fromRGB(33, 39, 49)

-- Màu của một nút theo trạng thái (SkillTreeScreen tính, dùng chung với bản máy tính).
export type Look = {
	fill: Color3,
	symbol: Color3,
	badge: Color3,
	badgeText: Color3,
	line: Color3,
	border: Color3,
	weight: number,
}
export type Camera = { x: number, y: number, zoom: number }
export type Model = {
	level: number,
	maxLevel: number,
	xp: number,
	needXp: number,
	points: number,
	money: number,
	isBase: boolean,
	respecCost: number,
	books: { { id: string, xp: number, count: number } },
	node: ProgressionConfig.NodeDef, -- nút đang chọn
	rank: (string) -> number,
	look: (ProgressionConfig.NodeDef) -> Look,
	branchColor: (ProgressionConfig.BranchId) -> Color3,
	branchTint: (ProgressionConfig.BranchId) -> Color3,
	status: string,
	statusColor: Color3,
	canAllocate: boolean,
	canRespec: boolean,
	camera: Camera,
	booksScroll: ScrollList.Memory,
}
export type Actions = {
	select: (string) -> (),
	send: (string, string?) -> (),
	close: () -> (),
}

local CENTER, LEFT, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Left, Enum.TextXAlignment.Right

local function label(
	parent: Instance,
	x: number,
	y: number,
	w: number,
	h: number,
	value: string,
	size: number,
	color: Color3?,
	align: Enum.TextXAlignment?,
	font: Enum.Font?
): TextLabel
	local l = U.Label(parent, x, y, w, h, value, size, color, font)
	l.TextWrapped = true
	l.TextXAlignment = align or LEFT
	return l
end

local function branchName(branch: ProgressionConfig.BranchId): string
	return Text.get(`skills.branch_short.{branch}`)
end

local function rankText(model: Model, node: ProgressionConfig.NodeDef): string
	return Text.get("skills.node.rank", {
		rank = Text.number(model.rank(node.id)),
		max = Text.number(node.maxRank),
	})
end

local function header(canvas: Instance, model: Model, act: Actions, gap: number)
	local left = math.clamp(gap + 6, 16, 190)
	label(
		canvas,
		left + 2,
		BUTTON_Y,
		328 - left,
		BUTTON_H,
		Text.get("skills.title"),
		18,
		P.TextLight,
		LEFT,
		T.Typography.Title
	)
	local y, h = BUTTON_Y + 4, 30
	local level = U.HeaderPill(canvas, "Level", 336, y, 118, h)
	label(
		level,
		6,
		0,
		106,
		h,
		Text.get("skills.header.short", { level = Text.number(model.level), points = Text.number(model.points) }),
		14,
		P.BtnSecondary,
		CENTER
	)
	local xp = U.HeaderPill(canvas, "Xp", 460, y, 124, h)
	local xpText = if model.level >= model.maxLevel
		then Text.get("skills.header.xp_max")
		else Text.get("skills.header.xp", { xp = Text.number(model.xp), need = Text.number(model.needXp) })
	label(xp, 6, 0, 112, h, xpText, 14, Color3.fromRGB(111, 168, 255), CENTER)
	local wallet = U.HeaderPill(canvas, "Wallet", 590, y, 90, h)
	U.Money(wallet, 4, 0, 82, h, model.money, 14, P.BtnSecondary)
	U.Button(canvas, "Close", 686, BUTTON_Y, 42, BUTTON_H, "×", T.Button.Danger, act.close, 24)
end

local function graph(canvas: Instance, model: Model, act: Actions)
	local view = U.Frame(canvas, "Graph", GRAPH_X, TOP, GRAPH_W, PANEL_H, CANVAS, 8, P.InkBorder, 2)
	view.ClipsDescendants = true
	view.Active = true

	local layer = U.Frame(view, "Layer", 0, 0, GRAPH_W, PANEL_H, CANVAS)
	layer.BackgroundTransparency = 1
	layer.AnchorPoint = Vector2.new(0.5, 0.5)
	local zoom = Instance.new("UIScale")
	zoom.Parent = layer
	local camera = model.camera
	local function apply()
		camera.zoom = math.clamp(camera.zoom, ZOOM_MIN, ZOOM_MAX)
		-- Kéo được tới khi mép sơ đồ vào giữa khung một đoạn ngắn, không kéo mất hẳn.
		local limitX = GRAPH_W * (camera.zoom - 1) / 2 + 60
		local limitY = PANEL_H * (camera.zoom - 1) / 2 + 60
		camera.x = math.clamp(camera.x, -math.max(40, limitX), math.max(40, limitX))
		camera.y = math.clamp(camera.y, -math.max(40, limitY), math.max(40, limitY))
		layer.Position = UDim2.new(0.5, camera.x, 0.5, camera.y)
		zoom.Scale = camera.zoom
	end
	apply()

	local function at(node: ProgressionConfig.NodeDef): Vector2
		return Vector2.new(GRAPH_W / 2 + node.x * HALF_X, PANEL_H / 2 + node.y * HALF_Y)
	end
	local middle = Vector2.new(GRAPH_W / 2, PANEL_H / 2)
	for _, node in ProgressionConfig.nodes do
		local parent = if node.requires then ProgressionConfig.nodeById[node.requires] else nil
		local from = if parent then at(parent) else middle
		local to = at(node)
		local way, half = to - from, (from + to) / 2
		local line = U.Frame(layer, "Line", half.X, half.Y, way.Magnitude, 4, model.look(node).line)
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Rotation = math.deg(math.atan2(way.Y, way.X))
	end

	local core = U.Frame(
		layer,
		"Core",
		middle.X - CORE / 2,
		middle.Y - CORE / 2,
		CORE,
		CORE,
		P.ChassisBg,
		CORE,
		P.BtnSecondary,
		3
	)
	core.ZIndex = 2
	label(core, 2, 0, CORE - 4, CORE, Text.get("skills.canvas.core"), 13, P.BtnSecondary, CENTER)

	-- Một ngón kéo sơ đồ, từ chỗ trống hay từ trên một nút. Chỉ nghe chuyển động khi đang kéo, và thôi nghe khi bảng được vẽ lại.
	local links: { RBXScriptConnection } = {}
	local function stop()
		for _, link in links do
			link:Disconnect()
		end
		table.clear(links)
	end
	local moved = false
	local function grab(input: InputObject)
		local touch = input.UserInputType == Enum.UserInputType.Touch
		if not touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		stop()
		moved = false
		local start, x, y = input.Position, camera.x, camera.y
		local factor = view.AbsoluteSize.X / GRAPH_W
		table.insert(
			links,
			Input.InputChanged:Connect(function(change: InputObject)
				if change == input or (not touch and change.UserInputType == Enum.UserInputType.MouseMovement) then
					local way = change.Position - start
					moved = moved or math.abs(way.X) > DRAG_SLOP or math.abs(way.Y) > DRAG_SLOP
					if not moved then
						return
					end
					camera.x = x + way.X / factor
					camera.y = y + way.Y / factor
					apply()
				end
			end)
		)
		table.insert(
			links,
			Input.InputEnded:Connect(function(change: InputObject)
				if change == input or (not touch and change.UserInputType == Enum.UserInputType.MouseButton1) then
					stop()
				end
			end)
		)
	end
	view.InputBegan:Connect(grab)
	view.Destroying:Once(stop)

	for _, node in ProgressionConfig.nodes do
		local look = model.look(node)
		local pos = at(node)
		local box = U.Frame(
			layer,
			`Node_{node.id}`,
			pos.X - NODE / 2,
			pos.Y - NODE / 2,
			NODE,
			NODE,
			look.fill,
			8,
			look.border,
			look.weight
		)
		box.ZIndex = 3
		if node.symbol == "$" then
			U.Coin(box, NODE / 2 - 10, 5, 20)
		else
			label(box, 0, 0, NODE, 30, node.symbol, 18, look.symbol, CENTER)
		end
		local badge = U.Frame(box, "Rank", 2, NODE - 11, NODE - 4, 17, look.badge, 4, P.InkBorder, 1.5)
		label(badge, 0, 0, NODE - 4, 17, rankText(model, node), 13, look.badgeText, CENTER)
		-- Chạm vào nút thì chọn; vùng chạm rộng hơn nút 3 điểm mỗi phía, không chồng lên nút bên cạnh.
		local click = Instance.new("TextButton")
		click.Name = "Pick"
		click.Text = ""
		click.BackgroundTransparency = 1
		click.Position = UDim2.fromOffset(-3, -3)
		click.Size = UDim2.fromOffset(NODE + 6, NODE + 6)
		click.ZIndex = 5
		click.Parent = box
		click.InputBegan:Connect(grab)
		click.Activated:Connect(function()
			if not moved then
				act.select(node.id)
			end
		end)
	end

	-- Tên nhánh đứng yên khi kéo sơ đồ.
	local function tag(branch: ProgressionConfig.BranchId, x: number, y: number, w: number)
		local plate = U.Frame(view, `Branch_{branch}`, x, y, w, 22, model.branchColor(branch), 5, P.InkBorder, 1.5)
		plate.ZIndex = 4
		label(
			plate,
			4,
			0,
			w - 8,
			22,
			branchName(branch),
			13,
			if branch == "scavenging" then P.TextDark else P.TextLight,
			CENTER
		)
	end
	tag("combat", 6, 3, 86)
	tag("survival", GRAPH_W - 92, 3, 86)
	tag("scavenging", 6, 210, 108)

	for i, step in { ZOOM_STEP, -ZOOM_STEP } do
		local b = U.Button(
			view,
			if step > 0 then "ZoomIn" else "ZoomOut",
			GRAPH_W - 46,
			200 + (i - 1) * 45,
			40,
			40,
			if step > 0 then "+" else "−",
			T.Button.Dark,
			function()
				camera.zoom += step
				apply()
			end,
			22
		)
		b.ZIndex = 4
	end
end

local function books(card: Instance, model: Model, act: Actions)
	local w, h = CARD_W - 24, 94
	local tray = U.Tray(card, 12, 134, w, h)
	label(tray, 8, 4, w - 16, 18, Text.get("skills.books.title"), 13, P.TextMutedDark)
	if #model.books == 0 then
		label(tray, 8, 26, w - 16, h - 32, Text.get("skills.books.empty"), 14, P.TextMutedDark, CENTER)
		return
	end
	local list = ScrollList.create(tray, 6, 23, w - 8, h - 26, 10, #model.books * BOOK_H, model.booksScroll)
	for i, book in model.books do
		local y = (i - 1) * BOOK_H
		label(
			list,
			3,
			y,
			160,
			BOOK_H - 4,
			Text.get("skills.books.entry", {
				name = Text.get(`item.{book.id}.name`),
				xp = Text.number(book.xp),
				count = Text.number(book.count),
			}),
			13
		)
		U.Button(
			list,
			"UseBook",
			168,
			y + 1,
			60,
			36,
			Text.get("skills.books.use"),
			if model.isBase then T.Button.Confirm else T.Button.Disabled,
			function()
				act.send("use_book", book.id)
			end,
			14
		)
	end
end

local function inspector(canvas: Instance, model: Model, act: Actions)
	local node = model.node
	local card = U.Card(canvas, CARD_X, TOP, CARD_W, PANEL_H - 6)
	local w = CARD_W - 24
	local color = model.branchColor(node.branch)
	local pill = U.Frame(card, "Branch", 12, 9, 164, 22, model.branchTint(node.branch), 5, color, 1.5)
	label(
		pill,
		5,
		0,
		154,
		22,
		Text.get("skills.node.tier_badge", { branch = branchName(node.branch), tier = Text.number(node.tier) }),
		13,
		P.TextDark,
		CENTER
	)
	label(card, 184, 9, CARD_W - 196, 22, rankText(model, node), 15, nil, RIGHT)
	label(card, 12, 35, w, 24, Text.get(node.nameKey), 18, nil, LEFT, T.Typography.Title)
	local desc = label(card, 12, 61, w, 50, Text.get(node.descKey), 13, P.TextMutedDark, LEFT, T.Typography.Body)
	desc.TextYAlignment = Enum.TextYAlignment.Top
	label(card, 12, 113, w, 18, model.status, 13, model.statusColor)
	books(card, model, act)
	-- Nút mờ vẫn bấm được: server trả lý do, giống bản máy tính.
	U.Button(
		card,
		"Allocate",
		12,
		FOOT_Y,
		134,
		44,
		Text.get("skills.allocate_short"),
		if model.canAllocate then T.Button.Secondary else T.Button.Disabled,
		function()
			act.send("allocate", node.id)
		end,
		15
	)
	U.Button(
		card,
		"Respec",
		152,
		FOOT_Y,
		116,
		44,
		Text.get("skills.respec_short", { cost = Text.number(model.respecCost) }),
		if model.canRespec then T.Button.Danger else T.Button.Disabled,
		function()
			act.send("respec", nil)
		end,
		14
	)
end

-- `gap`: phần bên trái hàng tiêu đề bị nút của Roblox che (TopbarGap.left).
function Compact.render(canvas: Instance, model: Model, act: Actions, gap: number)
	header(canvas, model, act, gap)
	graph(canvas, model, act)
	inspector(canvas, model, act)
end

return Compact
