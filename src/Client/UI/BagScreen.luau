--!strict

-- Màn không đổi túi đồ: mọi thao tác báo Controller (callbacks), server làm và gửi túi đồ mới về.

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Blueprints = require(ReplicatedStorage.Shared.Systems.Blueprints)
local BagView = require(ReplicatedStorage.Shared.View.BagView)
local AttachmentItems = require(ReplicatedStorage.Shared.Data.ItemGroups.AttachmentItems)
local Combat = require(ReplicatedStorage.Shared.Config.Combat)
local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local Grid = require(ReplicatedStorage.Shared.Core.Grid)
local Guns = require(ReplicatedStorage.Shared.Config.Guns)
local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local Spawner = require(ReplicatedStorage.Shared.Models.Spawner)
local Icons = require(ReplicatedStorage.Shared.Models.Icons)
local LiveGuns = require(ReplicatedStorage.Shared.Core.LiveGuns)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local BagDrag = require(script.Parent.BagDrag)
local InputMode = require(script.Parent.InputMode)
local Panels = require(script.Parent.BagPanels)
local BagCell = require(script.Parent.BagCell)
local U = require(script.Parent.UIComponents)
local Theme = require(script.Parent.UITheme)
local BagInfo = require(script.Parent.BagInfo)
local BagAttachments = require(script.Parent.BagAttachments)
local DevCollectibleIcons = require(script.Parent.DevCollectibleIcons)
local GunPreview = require(script.Parent.GunPreview)

local Button = require(script.Parent.Kit.Button)
local Cell = require(script.Parent.Kit.Cell)
local Label = require(script.Parent.Kit.Label)
local Inspect = require(ReplicatedStorage.Shared.Systems.Inspect)
local RackPanel = require(script.Parent.RackPanel)
local RoomIcon = require(script.Parent.RoomIcon)
local SlotGrid = require(script.Parent.SlotGrid)
local RoomConfig = require(ReplicatedStorage.Shared.Config.Room)
local Scale = require(script.Parent.Kit.Scale)
local Style = require(script.Parent.Kit.Style)
local SplitDialog = require(script.Parent.SplitDialog)
local Toast = require(script.Parent.Toast)
local Tokens = require(script.Parent.Kit.Tokens)
local TrashDialog = require(script.Parent.TrashDialog)

export type Area = BagView.Area
export type Ref = { area: Area, key: any }

export type ContainerView = {
	titleKey: string,
	-- Món trong vật chứa: mảng liền, hoặc với lưới ô cố định (`cells`) là bảng thưa khóa số ô 1..cells.
	items: { Types.Stack },
	target: Instance?,
	opening: boolean?, -- đang chờ mở (đổi sang vật chứa chưa lục)
	-- Hợp đồng GĐ2.0, vật chứa của nguồn bên ngoài: "chest" (rương kho), "mailbox" (hòm nhận đồ).
	kind: string?,
	cells: number?, -- lưới ô cố định: số ô
	takeOnly: boolean?, -- chỉ lấy ra
	rack: Types.RackView?, -- giá treo bộ đồ đang mở (chỗ "rack", key là tên ô)
}

-- Một thứ lục được ở gần (hàng thẻ trên cột 3, bản vẽ 2a chú thích 1).
export type Tab = { target: Instance, titleKey: string }

export type Model = {
	inventory: Types.Inventory,
	cells: number,
	quick: number, -- số ngăn dùng nhanh đang có (ô cố định cộng ngăn của túi đeo ngực)
	capacity: number,
	weight: number,
	container: ContainerView?,
	tabs: { Tab },
	selection: Ref?,
	atBase: boolean?, -- place căn cứ: thùng rác thay chỗ vứt, nút Xóa thay Vứt (D-089)
}

export type Callbacks = {
	held: () -> (string?, string?),
	inspect: (string, boolean) -> (),
	select: (Ref?) -> (),
	action: (name: BagView.ActionName, ref: Ref) -> (),
	-- rot: hướng đang cầm của món 2 ô (D-178), nil là giữ hướng cũ
	move: (from: Ref, to: Area, toKey: any, rot: boolean?) -> (),
	split: (from: Ref, count: number, to: Area?, toKey: any) -> (),
	quickMove: (Ref) -> (),
	drop: (Ref) -> (),
	trash: (Ref) -> (), -- xóa hẳn (căn cứ), gọi sau khi người chơi đồng ý ở hộp hỏi lại
	takeAll: () -> (),
	openTab: (Instance) -> (),
	close: () -> (),
	wearRack: (() -> ())?, -- "Mặc bộ này" của giá treo đang mở (bản vẽ GĐ2.6 bảng 2a)
}

export type Screen = {
	gui: ScreenGui,
	setOpen: (boolean) -> (),
	render: (Model) -> (),
	openSplit: (Ref) -> (),
}

-- Chỗ thả của kéo thả: một ô (vị trí trong túi hay vật chứa, kể cả ngăn dùng nhanh), hoặc cả một vùng.
-- kind: "cell" | "zone"; zone: "drop" | "container" | "bag" | "trash". Chuỗi trơn vì luau-lsp nới hợp
-- các chuỗi cố định trong bảng thành string.
type Target = {
	kind: string,
	area: Area?,
	key: any,
	zone: string?,
	active: boolean,
	-- Ô của lưới (balo, vật chứa): lưới nào và số ô đang vẽ (mảng liền thì khác `key`).
	geo: SlotGrid.Geo?,
	at: number?,
}

type Slot = { cell: Cell.Cell, target: Target }

local CELL = Tokens.size.cell -- 62
local CELL_GAP = Tokens.size.cellGap -- 6

local function gridWidth(columns: number): number
	return columns * CELL + (columns - 1) * CELL_GAP
end

local CONTAINER_COLUMNS = Grid.BOX
local PANEL_MAX = Panels.Height

local CARD_WIDTH = 340
local ARROW = 14 -- mũi nhọn của thẻ món
local ARROW_AT = 106 -- tâm mũi nhọn cách đỉnh thẻ (bản vẽ: 34 + nửa mũi 11)

-- Hình của thẻ theo loại vật chứa (thuộc tính ContainerKind do RoomService đặt; bản vẽ GĐ2.6-1a chú thích 1, 1b ô 4).
local TAB_ICONS: { [string]: RoomIcon.Name } = { chest = "chest", mailbox = "mail", rack = "rack" }
local TAB_ICON = 22
local ZONE_FILL = "#BFE8A8" -- nền xanh nhạt của chỗ thả đang sáng (bản vẽ GĐ2.6-1b ô 2)
local ZONE_FILL_TRANSPARENCY = 0.35
local COMPACT_BELOW = 1100 -- bề rộng (sau UIScale) dưới mức này thì dùng bố cục điện thoại
local DOUBLE_CLICK = 0.35

-- Trang bị của xác ở cột 3: hàng ô gọn 62 (bản vẽ 2a chú thích 2), hai súng ở hàng dưới.
local BODY_TOP = { "head", "armor", "rig", "backpack", "melee" }
local BODY_GUNS = { "gun1", "gun2" }
local WEAR_KINDS = { armor = true, helmet = true, headgear = true, backpack = true, rig = true }

local BagScreen = {}

local function sameRef(a: Ref?, b: Ref?): boolean
	return a ~= nil and b ~= nil and a.area == b.area and a.key == b.key
end

local function tierColors(rank: number?): { Color3 }?
	if rank == nil then
		return nil
	end
	local colors: { Color3 } = {}
	for _, hex in Style.tierColors(math.clamp(math.floor(rank), 1, Tokens.tierCount)) do
		table.insert(colors, Color3.fromHex(hex))
	end
	return colors
end

local RoomGlyphs = require(script.Parent.RoomGlyphs)
local attachmentIcons: { [string]: (GuiObject) -> () } = {}

local function attachmentIcon(id: string): ((GuiObject) -> ())?
	local cached = attachmentIcons[id]
	if cached then
		return cached
	end
	local visual = AttachmentItems.visual(id)
	local model = if visual then Guns.byItem[visual.gun] else nil
	if visual and model then
		local look = visual.look
		local function mount(parent: GuiObject)
			GunPreview.mount(parent, model, UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), look)
		end
		attachmentIcons[id] = mount
		return mount
	end
	return nil
end

local function magazineOf(def: Types.ItemDef, stack: Types.Stack): number?
	local gun = if def.weapon then LiveGuns.forStack(def.weapon, stack) else nil
	return if gun then gun.magazine else nil
end

-- Ô đồ của một chồng (BagView.cell + màu bậc).
function BagScreen.viewOf(stack: Types.Stack?): Cell.View?
	if stack == nil then
		return nil
	end
	local def = Items.byId[stack.id]
	if def == nil then
		return nil
	end
	local art = DevCollectibleIcons.forItem(def.id)
	local info = BagView.cell(def, stack, magazineOf(def, stack))
	local ratio = info.ratio
	return {
		nameKey = info.nameKey,
		-- Ảnh món khi luồng model đã tải icon lên Roblox (Contracts/Assets iconId); chưa có thì ô hiện tên ngắn.
		image = Icons.itemImage(def.id) or Spawner.icon(def.model or def.id),
		atlasArt = art,
		itemId = def.id,
		modelIcon = if art then nil elseif def.kind == "attachment" then attachmentIcon(def.id) else RoomGlyphs[def.id],
		ammoArt = def.kind == "ammo",
		count = info.count,
		countText = if ratio
			then Text.get("bag.ratio_short", { value = Text.number(ratio.value), max = Text.number(ratio.max) })
			else nil,
		tierColors = tierColors(info.rank),
		chip = info.chip,
		chipColors = tierColors(info.chip),
		tagged = info.locked,
		wear = info.wear,
		plus = info.plus,
		big = Grid.big(def),
	}
end

-- Ô trong lưới: thêm hướng của món 2 ô (ô trang bị, thẻ món, cửa hàng luôn vẽ nằm ngang).
local function gridView(stack: Types.Stack?): Cell.View?
	local view = BagScreen.viewOf(stack)
	if view and stack and view.big then
		view.turn = stack.rot
	end
	return view
end

-- Hình mờ của ô trang bị trống: ảnh của món đầu tiên trong danh mục hợp ô đó và đã có icon.
local ghosts: { [string]: string }? = nil
local function ghostOf(slot: string): string?
	local found = ghosts
	if found == nil then
		local made: { [string]: string } = {}
		for _, def in Items.list do
			local image = Spawner.icon(def.model or def.id)
			if image then
				for _, fits in Inventory.slotsFor(def.kind) do
					if made[fits] == nil then
						made[fits] = image
					end
				end
			end
		end
		-- Bản vẽ chọn riêng hình mờ cho vài ô (GĐ2.6-5a: ô túi ngực trống lấy túi ngực vừa).
		for ghostSlot, id in Icons.ghosts do
			local image = Spawner.icon(id)
			if image then
				made[ghostSlot] = image
			end
		end
		ghosts = made
		found = made
	end
	return (found :: { [string]: string })[slot]
end

local function frame(name: string, order: number, parent: Instance): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.LayoutOrder = order
	f.BackgroundTransparency = 1
	f.Size = UDim2.fromScale(1, 0)
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.Parent = parent
	return f
end

local function listLayout(parent: Instance, gap: number, horizontal: boolean?): UIListLayout
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, gap)
	layout.Parent = parent
	return layout
end

-- Dòng tiêu đề của một phần: tiêu đề trắng có viền chữ bên trái, chữ phụ bên phải (xuống dòng khi chữ dài).
local function header(parent: Instance, order: number, titleKey: string?): (Label.Label, Label.Label)
	local row = frame(`Header{order}`, order, parent)
	local layout = listLayout(row, 6, true)
	layout.HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Wraps = true
	local title = Label.create({
		name = "Title",
		style = "heading",
		key = titleKey,
		color = Color3.fromHex(Tokens.color.frameText),
		parent = row,
	})
	title.instance.LayoutOrder = 1
	local note = Label.create({
		name = "Note",
		style = "note",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		xAlign = Enum.TextXAlignment.Right,
		parent = row,
	})
	note.instance.LayoutOrder = 2
	return title, note
end

-- Bảng có nội dung cuộn dọc; thanh cuộn nằm trong lề phải của bảng nên không che ô.
local function scrollingPanel(name: string, width: number, parent: Instance)
	local shell = Instance.new("Frame")
	shell.Name = name
	shell.Size = UDim2.fromOffset(width, PANEL_MAX)
	shell.BackgroundTransparency = 1
	shell.Parent = parent
	local bar, body = U.Window(shell, width, PANEL_MAX, 27)
	local heading = U.Label(bar, 18, 0, 208, 29, "", 22, Theme.Palette.TextLight)
	heading.TextXAlignment = Enum.TextXAlignment.Left
	local count = U.Label(bar, 230, 0, width - 248, 29, "", 17, Theme.Palette.TextLight)
	count.TextXAlignment = Enum.TextXAlignment.Right
	local scroller = Instance.new("ScrollingFrame")
	scroller.Name = "Scroll"
	scroller.BackgroundTransparency = 1
	scroller.BorderSizePixel = 0
	scroller.Position = UDim2.fromOffset(3, 3)
	scroller.Size = UDim2.new(1, -5, 1, -11)
	scroller.CanvasSize = UDim2.new()
	scroller.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroller.ScrollingDirection = Enum.ScrollingDirection.Y
	scroller.ScrollBarThickness = 6
	scroller.ScrollBarImageColor3 = Color3.fromHex(Tokens.color.outline)
	scroller.VerticalScrollBarInset = Enum.ScrollBarInset.None
	scroller.Parent = body
	local inner = Instance.new("UIPadding")
	-- Extend the clipping rectangle without moving the first row of cards.
	inner.PaddingLeft = UDim.new(0, 5)
	inner.PaddingTop = UDim.new(0, 5)
	inner.PaddingRight = UDim.new(0, Tokens.size.panelPadding - 2)
	inner.PaddingBottom = UDim.new(0, 8)
	inner.Parent = scroller
	listLayout(scroller, Tokens.size.panelHeaderGap)
	return shell, scroller, heading, count
end

-- Hình thùng rác (bản vẽ GĐ2.6 bảng 1): nắp, quai, thân có ba vạch. `scale` 1 là cỡ khung lớn (48 × 56).
local function trashIcon(parent: Instance, order: number, scale: number): Frame
	local color = Theme.Palette.TextMutedDark
	local holder = Instance.new("Frame")
	holder.Name = "TrashIcon"
	holder.LayoutOrder = order
	holder.Size = UDim2.fromOffset(math.floor(48 * scale), math.floor(56 * scale))
	holder.BackgroundTransparency = 1
	holder.Parent = parent
	local function bar(name: string, x: number, y: number, w: number, h: number): Frame
		local f = Instance.new("Frame")
		f.Name = name
		f.AnchorPoint = Vector2.new(0.5, 0)
		f.Position = UDim2.new(0.5, math.floor(x * scale), 0, math.floor(y * scale))
		f.Size = UDim2.fromOffset(math.max(2, math.floor(w * scale)), math.max(2, math.floor(h * scale)))
		f.BackgroundColor3 = color
		f.BorderSizePixel = 0
		f.Parent = holder
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, math.max(1, math.floor(2 * scale)))
		corner.Parent = f
		return f
	end
	bar("Handle", 0, 0, 16, 5)
	bar("Lid", 0, 6, 46, 6)
	local body = Instance.new("Frame")
	body.Name = "Body"
	body.AnchorPoint = Vector2.new(0.5, 0)
	body.Position = UDim2.new(0.5, 0, 0, math.floor(15 * scale))
	body.Size = UDim2.fromOffset(math.floor(36 * scale), math.floor(40 * scale))
	body.BackgroundTransparency = 1
	body.Parent = holder
	local bodyCorner = Instance.new("UICorner")
	bodyCorner.CornerRadius = UDim.new(0, math.max(2, math.floor(6 * scale)))
	bodyCorner.Parent = body
	local bodyStroke = Instance.new("UIStroke")
	bodyStroke.Color = color
	bodyStroke.Thickness = math.max(2, math.floor(4 * scale))
	bodyStroke.Parent = body
	for index, x in { -9, 0, 9 } do
		bar(`Line{index}`, x, 22, 4, 26)
	end
	return holder
end

-- Giá treo dưới dạng túi đồ cho việc đoán kéo thả (chỉ sáu ô; đồ bên trong không kéo được từ màn này).
local function rackInventory(rack: Types.RackView): Types.Inventory
	return { equipment = table.clone(rack.equipment) :: any, cells = {}, safe = {}, quick = {} }
end

function BagScreen.create(playerGui: PlayerGui, callbacks: Callbacks): Screen
	local size = Tokens.size
	local model: Model? = nil
	local compact = false
	local lastClick: { ref: Ref, at: number }? = nil

	local gui = Instance.new("ScreenGui")
	gui.Name = "BagScreen"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 20
	gui.Enabled = false
	gui.Parent = playerGui
	local uiScale = Scale.attach(gui)

	-- Nền tối cả màn. Bấm ra ngoài thẻ món thì thẻ đóng (xem InputBegan ở cuối hàm).
	local backdrop = Instance.new("Frame")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Theme.Palette.ChassisBg
	backdrop.BackgroundTransparency = 0.87

	backdrop.BorderSizePixel = 0
	backdrop.Parent = gui

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundTransparency = 1
	root.Parent = gui

	local overlay = Instance.new("Frame")
	overlay.Name = "Inventory"
	overlay.BackgroundTransparency = 1
	overlay.AnchorPoint = Vector2.new(0.5, 0.5)
	overlay.Position = UDim2.fromScale(0.5, 0.5)
	overlay.Size = UDim2.fromOffset(Panels.Width, Panels.Height)
	overlay.Parent = root
	local rowFit = Instance.new("UIScale")
	rowFit.Parent = overlay
	local row = Instance.new("Frame")
	row.Name = "Panels"
	row.BackgroundTransparency = 1
	row.Size = UDim2.fromScale(1, 1)
	row.Parent = overlay
	listLayout(row, Panels.Gap, true)
	local panels = Panels.create(row, overlay)
	local col3Panel, col3Scroll, containerTitle, containerNote = scrollingPanel("Other", 374, row)
	col3Panel.LayoutOrder = 3
	col3Panel.Visible = false
	local scrollers = { panels.quick, panels.pack, col3Scroll }

	-- Lớp trên cùng: thẻ món, bóng món đang kéo, bảng tách.
	local layer = Instance.new("Frame")
	layer.Name = "Layer"
	layer.Size = UDim2.fromScale(1, 1)
	layer.BackgroundTransparency = 1
	layer.ZIndex = 30
	layer.Parent = root

	local targetsOf: { [Target]: Cell.Cell } = {}
	local hovered: Target? = nil
	local hoveredAt: number? = nil
	local hoveredTurn: boolean? = nil
	local boxLimit = 0 -- số ô đang vẽ của vật chứa
	local splitDialog = SplitDialog.create(layer)
	local trashDialog = TrashDialog.create(layer)

	local function stackAt(area: Area, key: any): Types.Stack?
		local current = model
		return if current then BagView.stackIn(current.inventory, current.container, area, key) else nil
	end

	local function context(): any
		local current = model :: Model
		local container = if current.container and not current.container.opening then current.container else nil
		-- Giá treo đang mở: không có chỗ vật chứa, chỉ có chỗ "rack" (như server, PR 90 4553935).
		local rack = if container then container.rack else nil
		return {
			inv = current.inventory,
			defs = Items.byId,
			baseCells = Config.baseCells,
			safeCells = Config.safeCells,
			container = if container and rack == nil then container.items else nil,
			containerCells = if container then container.cells else nil,
			containerTakeOnly = if container then container.takeOnly else nil,
			rack = if rack then rackInventory(rack) else nil,
		}
	end

	-- Kéo thả.
	local zones: { [string]: { frame: GuiObject, stroke: UIStroke?, target: Target } } = {}

	-- Một viền có thể thuộc hai vùng (khung lớn là chỗ vứt trong trận, thùng rác ở căn cứ): sáng khi một trong hai sáng.
	-- Chỗ thả có viền (vứt, thùng rác): sáng viền xanh và nền xanh nhạt khi thả được (bản vẽ GĐ2.6-1b ô 2). Viền vẫn
	-- là nét liền vì UIStroke không có nét đứt.
	local function setZoneLit(target: Target?, accept: boolean?)
		local lit: { [UIStroke]: boolean } = {}
		local fills: { [UIStroke]: GuiObject } = {}
		for _, zone in zones do
			local stroke = zone.stroke
			if stroke then
				lit[stroke] = lit[stroke] == true or (target == zone.target and accept == true)
				fills[stroke] = zone.frame
			end
		end
		for stroke, on in lit do
			stroke.Color = Color3.fromHex(if on then "#3FC23F" else Tokens.color.frameTextDim)
			stroke.Thickness = if on then 4 else 2
			local zoneFrame = fills[stroke]
			if zoneFrame == panels.well and not on then
				zoneFrame.BackgroundColor3 = Theme.Palette.TrayWellBg
				zoneFrame.BackgroundTransparency = 0
				stroke.Color = Theme.Palette.TrayWellBorder
				stroke.Thickness = 1
			else
				zoneFrame.BackgroundColor3 = Color3.fromHex(ZONE_FILL)
				zoneFrame.BackgroundTransparency = if on then ZONE_FILL_TRANSPARENCY else 1
			end
		end
	end

	-- Ô neo khi thả món của `source` ở chỗ con trỏ trên lưới của `target`; nil khi đó không phải ô của lưới.
	local marks = SlotGrid.marks(panels.pack)
	local function aim(source: Target, target: Target, turn: boolean?, position: Vector2?): number?
		local geo, cell = target.geo, targetsOf[target]
		local current = model
		if geo == nil or cell == nil or position == nil or current == nil or source.area == nil then
			return nil
		end
		local stack = stackAt(source.area :: Area, source.key)
		if stack == nil then
			return nil
		end
		local x, y = SlotGrid.cursor(geo, cell.instance, position)
		local limit = if target.area == "cell" then current.cells else boxLimit
		return Grid.aim(x, y, Grid.big(Items.byId[stack.id]), turn, geo.cols, limit)
	end
	-- Số ô gửi server: mảng liền (thùng, xác) nhận theo thứ tự món nên giữ key của ô.
	local function dropKey(target: Target, at: number?): any
		local container = if model then model.container else nil
		if at == nil or (target.area == "container" and (container == nil or container.cells == nil)) then
			return target.key
		end
		return at
	end

	local function accepts(source: Target, target: Target, split: boolean, turn: boolean?, at: number?): boolean
		if source.area == nil or not target.active then
			return false
		end
		local from: Ref = { area = source.area :: Area, key = source.key }
		local stack = stackAt(from.area, from.key)
		local def = if stack then Items.byId[stack.id] else nil
		if stack == nil or def == nil then
			return false
		end
		local ctx = context()
		if target.kind == "zone" then
			if target.zone == "drop" then
				return from.area ~= "container"
			elseif target.zone == "trash" then
				return BagView.canTrash(ctx, from.area, from.key)
			elseif target.zone == "container" then
				return BagView.canMove(ctx, from.area, from.key, "container", nil)
			end
			return from.area == "container" and BagView.canMove(ctx, from.area, from.key, "cell", nil)
		end
		local to = target.area :: Area
		local key = dropKey(target, at)
		if to == from.area and key == from.key and turn == nil then
			return false
		end
		if split then
			return stack.count > 1 and BagView.canSplit(ctx, from.area, from.key, 1, to, key)
		end
		return BagView.canMove(ctx, from.area, from.key, to, key, if target.geo then turn else nil)
	end

	-- Hộp hỏi lại rồi mới xóa (bản vẽ GĐ2.6 bảng 1b ô 3).
	local function openTrash(ref: Ref)
		local stack = stackAt(ref.area, ref.key)
		local def = if stack then Items.byId[stack.id] else nil
		local view = BagScreen.viewOf(stack)
		if stack == nil or def == nil or view == nil then
			return
		end
		local uid = stack.uid
		trashDialog.open(view, def.nameKey, function()
			-- Trong lúc hỏi, món có thể đã đổi chỗ (server gửi túi đồ mới): chỉ xóa nếu vẫn đúng món đó.
			local now = stackAt(ref.area, ref.key)
			if now and now.uid == uid then
				callbacks.trash(ref)
			end
		end)
	end

	local drag = BagDrag.new(playerGui, gui, layer, {
		source = function(target: any): Cell.View?
			local t = target :: Target
			if t.kind ~= "cell" or not t.active or t.area == nil then
				return nil
			end
			if model and model.container and model.container.opening and t.area == "container" then
				return nil
			end
			local stack = stackAt(t.area :: Area, t.key)
			return if t.geo then gridView(stack) else BagScreen.viewOf(stack)
		end,
		gap = function(target: any): boolean
			local t = target :: Target
			return t.kind == "zone" and (t.zone == "bag" or t.zone == "container")
		end,
		ghostScale = function(): number
			return rowFit.Scale
		end,
		hover = function(source: any, target: any?, split: boolean, turn: boolean?, position: Vector2?)
			local at = if target then aim(source :: Target, target :: Target, turn, position) else nil
			if target ~= nil and target == hovered and at == hoveredAt and turn == hoveredTurn then
				return
			end
			hoveredAt, hoveredTurn = at, turn
			marks.hide()
			local previous = hovered
			if previous and targetsOf[previous] then
				targetsOf[previous].setDropState(nil)
			end
			hovered = target
			local t = target :: Target?
			if t == nil then
				setZoneLit(nil)
				return
			end
			local ok = accepts(source :: Target, t, split, turn, at)
			if t.kind == "zone" then
				setZoneLit(t, ok)
			else
				setZoneLit(nil)
				local cell = targetsOf[t]
				local from = source :: Target
				if turn ~= nil and at and t.geo then
					local held = stackAt(from.area :: Area, from.key)
					local still = t.area == from.area and at == from.at and turn == (held ~= nil and held.rot == true)
					if cell and not still then
						local limit = if t.area == "cell" then (model :: Model).cells else boxLimit
						marks.show(cell.instance.Parent :: Instance, t.geo, at, turn, limit, ok)
					end
				elseif cell and not (t.area == (source :: Target).area and t.key == (source :: Target).key) then
					cell.setDropState(if ok then "accept" else "reject")
				end
			end
		end,
		drop = function(source: any, target: any?, split: boolean, turn: boolean?, position: Vector2?)
			local s = source :: Target
			local t = target :: Target?
			local at = if t then aim(s, t, turn, position) else nil
			if t == nil or s.area == nil or not accepts(s, t, split, turn, at) then
				return
			end
			local from: Ref = { area = s.area :: Area, key = s.key }
			local stack = stackAt(from.area, from.key)
			if stack == nil then
				return
			end
			if t.kind == "zone" then
				if t.zone == "drop" then
					callbacks.drop(from)
				elseif t.zone == "trash" then
					openTrash(from)
				elseif t.zone == "container" then
					callbacks.move(from, "container", nil)
				else
					callbacks.move(from, "cell", nil)
				end
			elseif split then
				local view = BagScreen.viewOf(stack)
				local def = Items.byId[stack.id]
				if view and def then
					local to, toKey = t.area, dropKey(t, at)
					splitDialog.open(view, def.nameKey, stack.count, function(count: number)
						callbacks.split(from, count, to, toKey)
					end)
				end
			else
				callbacks.move(from, t.area :: Area, dropKey(t, at), if t.geo then turn else nil)
			end
		end,
		started = function()
			for _, scroller in scrollers do
				scroller.ScrollingEnabled = false
			end
		end,
		ended = function()
			for _, scroller in scrollers do
				scroller.ScrollingEnabled = true
			end
		end,
	})

	-- Bấm một ô: chọn (thẻ món mở); bấm hai lần liền: chuyển nhanh (bản vẽ 1b khung 4, bản 6 ô 3).
	-- Chuyển nhanh không có chỗ thì món nằm yên và báo ngắn (món dùng được khi mọi ngăn đã có đồ).
	local function onCellClicked(target: Target)
		if drag.clickBlocked() or not target.active or target.area == nil then
			return
		end
		local ref: Ref = { area = target.area :: Area, key = target.key }
		if stackAt(ref.area, ref.key) == nil then
			callbacks.select(nil)
			lastClick = nil
			return
		end
		local now = os.clock()
		local last = lastClick
		if last and sameRef(last.ref, ref) and now - last.at <= DOUBLE_CLICK then
			lastClick = nil
			local notice = if model then BagView.quickMoveNotice(context(), ref.area, ref.key) else nil
			if notice then
				Toast.show(notice)
			else
				callbacks.quickMove(ref)
			end
			return
		end
		lastClick = { ref = ref, at = now }
		callbacks.select(ref)
	end

	local function makeSlot(
		name: string,
		parent: Instance,
		width: number?,
		height: number?,
		area: Area,
		key: any,
		pouch: boolean?
	): Slot
		local cell =
			BagCell.create({ name = name, width = width or CELL, height = height, pouch = pouch, parent = parent })
		local target: Target = { kind = "cell", area = area, key = key, active = true }
		targetsOf[target] = cell
		drag.register(cell.instance, target, true)
		cell.activated:Connect(function()
			onCellClicked(target)
		end)
		return { cell = cell, target = target }
	end

	-- Khung của lưới ô 62 có `columns` cột; ô đặt bằng SlotGrid.
	local function grid(parent: Instance, order: number, columns: number): Frame
		local holder = Instance.new("Frame")
		holder.Name = "Grid"
		holder.LayoutOrder = order
		holder.BackgroundTransparency = 1
		holder.Size = UDim2.fromOffset(gridWidth(columns), 0)
		holder.Parent = parent
		return holder
	end

	-- Bảo đảm `pool` có ít nhất `count` ô trong `holder`; ô thừa ẩn đi.
	local function ensure(pool: { Slot }, count: number, holder: Instance, area: Area, prefix: string, pouch: boolean?)
		for index = #pool + 1, count do
			local side = if area == "quick" or area == "cell" then 56 else CELL
			local made = makeSlot(`{prefix}{index}`, holder, side, side, area, index, pouch)
			if area == "quick" then
				made.cell.instance.Position = UDim2.fromOffset(8 + (index - 1) * 67, 8)
			else
				made.target.geo = if area == "cell" then SlotGrid.BAG else SlotGrid.BOX
			end
			made.cell.instance.LayoutOrder = index
			pool[index] = made
		end
		for index, slot in pool do
			local shown = index <= count
			slot.cell.instance.Visible = shown
			slot.target.active = shown
		end
	end

	-- Đặt các ô của một lưới: `at[ô neo]` là khóa của món nằm ở đó. Súng lớn rộng 2 ô, ô nó phủ thì ẩn.
	local function lay(pool: { Slot }, count: number, geo: SlotGrid.Geo, entries: { [number]: Types.Stack })
		local map = Grid.map(entries, Items.byId, geo.cols)
		for index = 1, count do
			local slot = pool[index]
			local stack = entries[index]
			local covered = map[index] ~= nil and map[index] ~= index
			slot.cell.instance.Visible = not covered
			slot.target.active = not covered
			slot.target.at = index
			local big = stack ~= nil and Grid.big(Items.byId[stack.id])
			SlotGrid.place(slot.cell, geo, index, big, stack ~= nil and stack.rot)
		end
	end

	local ownEquip: { [string]: Slot } = {}
	for name, pos in panels.slots do
		local made = makeSlot(name, panels.left, pos[3], 90, "equip", name)
		made.cell.instance.Position = UDim2.fromOffset(pos[1], pos[2])
		ownEquip[name] = made
	end
	local rigBox = makeSlot("rig", panels.rig, 94, 92, "equip", "rig")
	rigBox.cell.instance.Position = UDim2.fromOffset(12, 12)
	local packBox = makeSlot("backpack", panels.pack, 94, 94, "equip", "backpack")
	packBox.cell.instance.Position = UDim2.fromOffset(9, 9)
	local pouchGrid, bagGrid = panels.quick, panels.pack
	local pouchSlots: { Slot } = {}
	local bagSlots: { Slot } = {}
	local safeSlots: { Slot } = {}
	for index = 1, Config.safeCells do
		local made = makeSlot(`Safe{index}`, panels.safe, 56, 56, "safe", index)
		made.cell.instance.Position = UDim2.fromOffset(3 + (index - 1) * 67, 36)
		safeSlots[index] = made
	end
	local bagZone: Target = { kind = "zone", zone = "bag", active = true }
	zones.bag = { frame = panels.center, target = bagZone }
	drag.register(panels.equip, bagZone, false)
	drag.register(panels.center, bagZone, false)

	-- Thẻ món cạnh ô vừa chọn (bản vẽ 1a chú thích 4), mũi nhọn chỉ vào ô. Máy tính có các dòng số; điện thoại
	-- chỉ tên, trọng lượng và nút dùng được (bản 1c).
	local openSplit: (Ref) -> ()
	local attachments = BagAttachments.create(layer)
	local function canInspect(ref: Ref, stack: Types.Stack): boolean
		local def = Items.byId[stack.id]
		local slot, item = callbacks.held()
		return def ~= nil and Inspect.allowed(ref.area, ref.key, stack.id, def.kind, slot, item)
	end
	local function onAction(name: BagView.ActionName)
		local current = model
		local selection = if current then current.selection else nil
		if selection == nil then
			return
		end
		if name == "inspect" then
			local stack = stackAt(selection.area, selection.key)
			if stack and canInspect(selection, stack) then
				callbacks.inspect(stack.uid, selection.area == "equip")
			end
			return
		elseif name == "split" then
			openSplit(selection)
			return
		elseif name == "trash" then
			openTrash(selection)
			return
		elseif name == "attachments" and current then
			local stack = stackAt(selection.area, selection.key)
			if stack then
				-- Đóng thẻ trước khi mở bảng để lần nhấn đầu không dựng lại danh sách giữa cú bấm.
				callbacks.select(nil)
				attachments.open(stack.uid, current.inventory)
			end
			return
		end
		callbacks.action(name, selection)
	end
	local cardArrow = Instance.new("Frame")
	cardArrow.Name = "CardArrow"
	cardArrow.AnchorPoint = Vector2.new(0.5, 0.5)
	cardArrow.Size = UDim2.fromOffset(18, 18)
	cardArrow.Rotation = 45
	cardArrow.BackgroundColor3 = Color3.fromHex(Tokens.color.outline)
	cardArrow.BorderSizePixel = 0
	cardArrow.ZIndex = 34
	cardArrow.Visible = false
	cardArrow.Parent = layer
	local cardFrame = Instance.new("Frame")
	cardFrame.Name = "Card"
	cardFrame.Visible = false
	cardFrame.Active = true
	cardFrame.BackgroundTransparency = 1
	cardFrame.ZIndex = 35
	cardFrame.Parent = layer
	local card = { instance = cardFrame }
	local title = U.Label(cardFrame, 16, 15, 100, 36, "", 18, Theme.Palette.TextLight)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 3
	local closeCard = U.Button(cardFrame, "CloseCard", 0, 16, 34, 32, "×", Theme.Button.Danger, function()
		callbacks.select(nil)
	end, 22, 44)
	closeCard.ZIndex = 3
	local content = Instance.new("ScrollingFrame")
	content.Name = "Details"
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.ScrollBarThickness = 4
	content.ScrollingDirection = Enum.ScrollingDirection.Y
	content.Position = UDim2.fromOffset(12, 66)
	content.CanvasSize = UDim2.fromOffset(0, 0)
	content.ZIndex = 2
	content.Parent = cardFrame
	local opts = { action = onAction }
	local cardFull = BagInfo.create(content, CARD_WIDTH - 36, false, opts)
	local cardCompact = BagInfo.create(content, 286 - 36, true, opts)
	local shell: Frame? = nil
	local lastUid: string? = nil

	-- Cột 3: vật đang lục, hoặc chỗ vứt (căn cứ: thùng rác).
	local banner = Instance.new("Frame")
	banner.Name = "Banner"
	banner.LayoutOrder = 0
	banner.BackgroundColor3 = Color3.fromHex(Tokens.color.frameTop)
	banner.BorderSizePixel = 0
	banner.AutomaticSize = Enum.AutomaticSize.XY
	banner.Size = UDim2.fromOffset(0, 0)
	banner.Visible = false
	banner.Parent = col3Scroll
	local bannerCorner = Instance.new("UICorner")
	bannerCorner.CornerRadius = UDim.new(0.5, 0)
	bannerCorner.Parent = banner
	local bannerStroke = Instance.new("UIStroke")
	bannerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	bannerStroke.Color = Color3.fromHex(Tokens.color.outline)
	bannerStroke.Thickness = 2
	bannerStroke.Parent = banner
	local bannerPad = Instance.new("UIPadding")
	bannerPad.PaddingLeft = UDim.new(0, 12)
	bannerPad.PaddingRight = UDim.new(0, 12)
	bannerPad.PaddingTop = UDim.new(0, 4)
	bannerPad.PaddingBottom = UDim.new(0, 4)
	bannerPad.Parent = banner
	local bannerText = Label.create({
		name = "Text",
		style = "small",
		bold = true,
		color = Color3.fromHex(Tokens.color.accent),
		parent = banner,
	})

	local tabsRow = frame("Tabs", 1, col3Scroll)
	local tabsLayout = listLayout(tabsRow, 6, true)
	tabsLayout.Wraps = true
	local tabButtons: { TextButton } = {}
	local tabTargets: { Instance } = {}

	-- Trang bị của xác: hàng ô gọn 62 (đội đầu, giáp, túi ngực, balo, cận chiến), hai súng ở hàng dưới.
	local bodyEquipFrame = frame("Equipment", 3, col3Scroll)
	listLayout(bodyEquipFrame, CELL_GAP)
	local bodyEquip: { [string]: Slot } = {}
	local bodyTop = frame("Top", 1, bodyEquipFrame)
	listLayout(bodyTop, CELL_GAP, true)
	for index, slot in BODY_TOP do
		local made = makeSlot(slot, bodyTop, CELL, CELL, "container", slot)
		made.cell.instance.LayoutOrder = index
		bodyEquip[slot] = made
	end
	local bodyGuns = frame("Guns", 2, bodyEquipFrame)
	listLayout(bodyGuns, CELL_GAP, true)
	local bodyGunWidth = (gridWidth(CONTAINER_COLUMNS) - CELL_GAP) / 2
	for index, slot in BODY_GUNS do
		local made = makeSlot(slot, bodyGuns, bodyGunWidth, CELL, "container", slot)
		made.cell.instance.LayoutOrder = index
		bodyEquip[slot] = made
	end
	-- Giá treo bộ đồ (bản vẽ GĐ2.6 bảng 2a, 2b): sáu ô, đồ bên trong để xem, nút Mặc bộ này.
	local rackPanel = RackPanel.create(col3Scroll, 3, {
		makeSlot = makeSlot,
		header = header,
		frame = frame,
		listLayout = listLayout,
		width = gridWidth(CONTAINER_COLUMNS),
		wear = function()
			if callbacks.wearRack then
				callbacks.wearRack()
			end
		end,
	})
	local bodyBagTitle = header(col3Scroll, 4, "loot.backpack")
	local bodyBagTitleRow = bodyBagTitle.instance.Parent :: Frame
	local containerGrid = grid(col3Scroll, 5, CONTAINER_COLUMNS)
	local containerSlots: { Slot } = {}
	local containerHint = Label.create({
		name = "Hint",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		wrap = true,
		parent = col3Scroll,
	})
	containerHint.instance.LayoutOrder = 6
	containerHint.instance.AutomaticSize = Enum.AutomaticSize.Y
	containerHint.instance.Size = UDim2.fromScale(1, 0)
	local takeAllRow = frame("TakeAll", 7, col3Scroll)
	local takeAll =
		Button.create({ name = "TakeAll", variant = "secondary", key = "loot.take_all", parent = takeAllRow })
	takeAll.activated:Connect(callbacks.takeAll)
	local containerZone: Target = { kind = "zone", zone = "container", active = false }
	zones.container = { frame = col3Panel, target = containerZone }

	local dropZone = panels.well
	local dropStroke = dropZone:FindFirstChildOfClass("UIStroke")
	local bigTrash = trashIcon(dropZone, 1, 1.1)
	bigTrash.AnchorPoint = Vector2.new(0.5, 0)
	bigTrash.Position = UDim2.new(0.5, 0, 0, 142)

	local dropTarget: Target = { kind = "zone", zone = "drop", active = true }
	zones.drop = { frame = dropZone, stroke = dropStroke, target = dropTarget }

	-- Dải thùng rác dưới cùng cột 3 khi đang mở một vật ở căn cứ (bản vẽ GĐ2.6 bảng 1a chú thích 4).
	local trashTarget: Target = { kind = "zone", zone = "trash", active = false }
	zones.trash = { frame = dropZone, stroke = dropStroke, target = trashTarget }
	local trashStrip = Instance.new("Frame")
	trashStrip.Name = "TrashStrip"
	trashStrip.LayoutOrder = 9
	trashStrip.BackgroundTransparency = 1
	trashStrip.Size = UDim2.new(1, -20, 0, 66)
	trashStrip.AnchorPoint = Vector2.new(0, 1)
	trashStrip.Position = UDim2.new(0, 10, 1, -8)
	trashStrip.AutomaticSize = Enum.AutomaticSize.Y
	trashStrip.Visible = false
	trashStrip.Parent = col3Scroll.Parent
	local stripCorner = Instance.new("UICorner")
	stripCorner.CornerRadius = UDim.new(0, size.cellCorner)
	stripCorner.Parent = trashStrip
	local stripStroke = Instance.new("UIStroke")
	stripStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stripStroke.Color = Color3.fromHex(Tokens.color.frameTextDim)
	stripStroke.Thickness = 2
	stripStroke.Transparency = 0.2
	stripStroke.Parent = trashStrip
	local stripPad = Instance.new("UIPadding")
	stripPad.PaddingLeft = UDim.new(0, 16)
	stripPad.PaddingRight = UDim.new(0, 16)
	stripPad.PaddingTop = UDim.new(0, 6)
	stripPad.PaddingBottom = UDim.new(0, 6)
	stripPad.Parent = trashStrip
	local stripRow = listLayout(trashStrip, 14, true)
	stripRow.VerticalAlignment = Enum.VerticalAlignment.Center
	trashIcon(trashStrip, 1, 0.6)
	local stripTexts = Instance.new("Frame")
	stripTexts.Name = "Texts"
	stripTexts.LayoutOrder = 2
	stripTexts.BackgroundTransparency = 1
	stripTexts.Size = UDim2.new(1, -44, 0, 0)
	stripTexts.AutomaticSize = Enum.AutomaticSize.Y
	stripTexts.Parent = trashStrip
	listLayout(stripTexts, 2)
	local stripTitle = Label.create({
		name = "Title",
		key = "bag.trash.title",
		style = "body",
		bold = true,
		color = Color3.fromHex(Tokens.color.frameText),
		wrap = true,
		parent = stripTexts,
	})
	stripTitle.instance.LayoutOrder = 1
	stripTitle.instance.AutomaticSize = Enum.AutomaticSize.Y
	stripTitle.instance.Size = UDim2.fromScale(1, 0)
	local stripNote = Label.create({
		name = "Note",
		key = "bag.trash.zone_title",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		wrap = true,
		parent = stripTexts,
	})
	stripNote.instance.LayoutOrder = 2
	stripNote.instance.AutomaticSize = Enum.AutomaticSize.Y
	stripNote.instance.Size = UDim2.fromScale(1, 0)
	zones.trashStrip = { frame = trashStrip, stroke = stripStroke, target = trashTarget }
	drag.register(trashStrip, trashTarget, false)

	local closePC = U.Button(overlay, "Close", 1164, 546, 40, 36, "×", Theme.Button.Danger, callbacks.close, 26)
	local closeTouch =
		U.Button(overlay, "CloseTouch", 1226, 0, 80, 76, "×", Theme.Button.Danger, callbacks.close, 46, 88)

	-- Ô đang hiện của một vị trí (để đặt thẻ món cạnh nó).
	local function targetOf(ref: Ref): Target?
		for target, cell in targetsOf do
			if
				target.kind == "cell"
				and target.active
				and target.area == ref.area
				and target.key == ref.key
				and cell.instance.Visible
			then
				return target
			end
		end
		return nil
	end
	local function cellOf(ref: Ref): GuiObject?
		local target = targetOf(ref)
		return if target then targetsOf[target].instance else nil
	end

	-- Thẻ món cạnh ô đang chọn: sang phải với món ở cột 1, 2, sang trái với món ở cột 3; tràn màn thì lật bên.
	-- Ô bị cuộn khuất thì thẻ ẩn tới khi ô hiện lại.
	local cardOpen = false
	local function hideCard()
		card.instance.Visible = false
		cardArrow.Visible = false
	end
	local function placeCard()
		local current = model
		local selection = if current then current.selection else nil
		local anchor = if cardOpen and selection and gui.Enabled then cellOf(selection) else nil
		if anchor == nil or selection == nil then
			hideCard()
			return
		end
		local scale = math.max(uiScale.Scale, 0.01)
		local origin = layer.AbsolutePosition
		local left = (anchor.AbsolutePosition.X - origin.X) / scale
		local right = left + anchor.AbsoluteSize.X / scale
		local centerY = (anchor.AbsolutePosition.Y - origin.Y + anchor.AbsoluteSize.Y / 2) / scale
		for _, scroller in scrollers do
			if anchor:IsDescendantOf(scroller) then
				local top = (scroller.AbsolutePosition.Y - origin.Y) / scale
				local bottom = top + scroller.AbsoluteSize.Y / scale
				local centerX = (left + right) / 2
				local startX = (scroller.AbsolutePosition.X - origin.X) / scale
				if
					centerY < top
					or centerY > bottom
					or centerX < startX
					or centerX > startX + scroller.AbsoluteSize.X / scale
				then
					hideCard()
					return
				end
			end
		end
		local layerWidth = layer.AbsoluteSize.X / scale
		local layerHeight = layer.AbsoluteSize.Y / scale
		local width = if compact then 286 else CARD_WIDTH
		local info = if compact then cardCompact else cardFull
		local needed = math.ceil(info.instance.AbsoluteSize.Y / scale) + 12
		local cardHeight = math.min(math.max(needed + 78, 165), math.max(165, math.floor(layerHeight - 16)))
		local sizeNow = UDim2.fromOffset(width, cardHeight)
		if cardFrame.Size ~= sizeNow then
			cardFrame.Size = sizeNow
			if shell then
				shell:Destroy()
			end
			local base = Instance.new("Frame")
			base.Size = UDim2.fromScale(1, 1)
			base.BackgroundTransparency = 1
			base.Parent = cardFrame
			shell = base
			U.Window(base, width, cardHeight, 36, true)
			title.Size = UDim2.fromOffset(width - 76, 36)
			closeCard.Position = UDim2.fromOffset(width - 49, 17)
			content.Size = UDim2.fromOffset(width - 24, cardHeight - 78)
		end
		content.CanvasSize = UDim2.fromOffset(0, needed)
		local toRight = right + ARROW + width <= layerWidth - 8
			or left - ARROW - width < 8 and layerWidth - right >= left
		local x =
			math.clamp(if toRight then right + ARROW else left - ARROW - width, 8, math.max(8, layerWidth - width - 8))
		local y = math.clamp(centerY - ARROW_AT, 8, math.max(8, layerHeight - cardHeight - 8))
		cardFrame.Position = UDim2.fromOffset(x, y)
		cardFrame.Visible = true
		local arrowY = math.clamp(centerY, y + 18, math.max(y + 18, y + cardHeight - 18))
		cardArrow.Position = UDim2.fromOffset(if toRight then x else x + width, arrowY)
		cardArrow.Visible = true
	end
	for _, info in { cardFull, cardCompact } do
		info.instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeCard)
	end
	for _, scroller in scrollers do
		scroller:GetPropertyChangedSignal("CanvasPosition"):Connect(placeCard)
	end

	local function infoFor(current: Model, selection: Ref?): BagInfo.Info?
		if selection == nil then
			return nil
		end
		local stack = stackAt(selection.area, selection.key)
		local def = if stack then Items.byId[stack.id] else nil
		local view = BagScreen.viewOf(stack)
		if stack == nil or def == nil or view == nil then
			return nil
		end
		local container = current.container
		local actions = BagView.actions(context(), selection.area, selection.key, current.atBase)
		if canInspect(selection, stack) then
			table.insert(actions, { name = "inspect", enabled = true })
		end
		local gun = if def.weapon then LiveGuns.forStack(def.weapon, stack) else nil
		if def.kind == "gun" and (selection.area == "cell" or selection.area == "equip") then
			table.insert(actions, { name = "attachments", enabled = true })
		end
		-- Súng lớn nằm trong lưới (balo, rương, thùng): nút Xoay (bản vẽ GD4-1-sung-2-o bảng D).
		local slot = targetOf(selection)
		if
			Grid.big(def)
			and slot
			and slot.geo
			and not (container and selection.area == "container" and container.takeOnly)
		then
			local ok = BagView.canRotate(context(), selection.area, selection.key)
			table.insert(actions, {
				name = "rotate",
				enabled = ok,
				reasonKey = if ok then nil else "bag.reason.rotate",
			})
		end
		local inBag = selection.area == "cell"
		if
			current.atBase
			and Blueprints.isBlueprint(stack.id)
			and (
				inBag
				or selection.area == "quick"
				or (selection.area == "container" and current.container and current.container.kind == "chest")
			)
		then
			table.insert(actions, { name = "use", enabled = true })
		end
		local repair = BagView.repairPreview(current.inventory, stack, def, Items.byId, Combat.armor, inBag)
		if repair then
			-- Nút Dùng của đồ sửa giáp: server dùng đồ sửa trong balo hay trong ngăn dùng nhanh, và không dùng khi
			-- không sửa được.
			local reasonKey: string? = nil
			if not inBag and selection.area ~= "quick" then
				reasonKey = "bag.repair.reason.move_to_bag"
			elseif repair.reason == "no_piece" then
				reasonKey = `hud.notice.repair_no_{repair.target}`
			elseif repair.reason == "tier_low" then
				reasonKey = "bag.repair.reason.tier_low"
			elseif repair.reason == "full" then
				reasonKey = "hud.notice.repair_full"
			elseif repair.reason then
				reasonKey = "hud.notice.repair_no_gain"
			end
			for _, action in actions do
				if action.name == "use" and reasonKey then
					action.enabled = false
					action.reasonKey = reasonKey
					action.reasonArgs = { count = Text.number(Combat.armor.kitMaxGap) }
				end
			end
		end
		local kindKey = `item_kind.{def.kind}`
		local kindArgs: { [string]: any }? = nil
		if def.repair then
			kindKey = `bag.repair.kind_{def.repair.target}`
		elseif def.kind == "rig" then
			kindKey = "bag.rig_kind"
			kindArgs = { count = Text.number(def.pouches or 0) }
		elseif def.kind == "backpack" then
			kindKey = "bag.pack_kind"
			kindArgs = { cells = Text.number(def.cells or 0), kg = Text.number(def.capacity or 0) }
		end
		return {
			view = view,
			nameKey = def.nameKey,
			kindKey = kindKey,
			kindArgs = kindArgs,
			placeKey = if selection.area == "container" and container then container.titleKey else nil,
			rows = BagView.rows(def, stack, magazineOf(def, stack)),
			uid = stack.uid,
			damage = if gun then gun.damage else nil,
			rpm = if gun then gun.rpm else nil,
			repair = repair,
			actions = actions,
			wear = WEAR_KINDS[def.kind] == true,
			tagged = stack.lock ~= nil,
			rankColors = tierColors(def.rank),
		}
	end

	local function render(current: Model)
		model = current
		attachments.refresh(current.inventory)
		local inventory = current.inventory
		local selection = current.selection

		local function show(slot: Slot, stack: Types.Stack?, cornerKey: string?, ghost: string?)
			slot.cell.set(if slot.target.geo then gridView(stack) else BagScreen.viewOf(stack))
			slot.cell.setCornerKey(if stack == nil then cornerKey else nil)
			slot.cell.setGhost(if stack == nil then ghost else nil)
			slot.cell.setSelected(sameRef(selection, { area = slot.target.area :: Area, key = slot.target.key }))
		end

		-- Cột 1 và ô túi ngực, ô balo ở cột 2: ô trống hiện hình mờ.
		for slot, made in ownEquip do
			show(made, inventory.equipment[slot], nil, ghostOf(slot))
		end
		show(rigBox, inventory.equipment.rig, "loot.slot.rig", ghostOf("rig"))
		show(packBox, inventory.equipment.backpack, "loot.slot.backpack", ghostOf("backpack"))

		-- Ngăn dùng nhanh: số phím ở góc trái, thẻ khóa ở góc phải.
		ensure(pouchSlots, current.quick, pouchGrid, "quick", "Pouch", true)
		local pouchesUsed = 0
		for slot = 1, current.quick do
			local made = pouchSlots[slot]
			show(made, inventory.quick[slot])
			made.cell.setKeyMark(Text.number(BagView.quickKey(slot)))
			if inventory.quick[slot] then
				pouchesUsed += 1
			end
		end

		local used = Grid.used(inventory.cells, Items.byId, current.cells)

		ensure(bagSlots, current.cells, bagGrid, "cell", "Cell")
		lay(bagSlots, current.cells, SlotGrid.BAG, inventory.cells)
		for index = 1, current.cells do
			show(bagSlots[index], inventory.cells[index])
		end
		for index, made in safeSlots do
			show(made, inventory.safe[index])
		end
		local weight = BagView.weight(current.weight, current.capacity, Movement.tiers)
		panels.update(
			current.atBase == true,
			current.quick,
			pouchesUsed,
			current.cells,
			used,
			weight.key,
			current.weight,
			current.capacity,
			weight.fraction,
			if weight.level == 1
				then Theme.Palette.AccentSelect
				elseif weight.level == 2 then Theme.Palette.BtnSecondary
				else Theme.Palette.BtnDanger
		)

		-- Cột 3: vật đang lục hoặc chỗ vứt; ở căn cứ chỗ vứt là thùng rác, đang mở vật gì thì có dải thùng rác.
		local container = current.container
		local atBase = current.atBase == true
		local opening = container ~= nil and container.opening == true
		local open = container ~= nil and not opening
		local fixedCells = if open and container then container.cells else nil
		local takeOnly = open and container ~= nil and container.takeOnly == true
		local enemyLoot = open and container ~= nil and container.kind == "enemy_loot"
		containerZone.active = open
		dropTarget.active = container == nil and not atBase
		trashTarget.active = atBase
		panels.bin.Visible = container == nil
		col3Panel.Visible = container ~= nil
		bigTrash.Visible = atBase

		trashStrip.Visible = atBase and container ~= nil
		col3Scroll.Size = UDim2.new(1, -5, 1, if trashStrip.Visible then -85 else -11)
		local idleTarget = if atBase then trashTarget else dropTarget
		drag.register(panels.bin, idleTarget, false)
		drag.register(col3Panel, containerZone, false)
		containerTitle.Text = Text.get(
			if container then container.titleKey elseif atBase then "bag.trash.title" else "container.drop_chest"
		)
		local items: { [number]: Types.Stack } = if open and container then container.items else {}
		-- Số món (bảng thưa của lưới ô không đếm được bằng #).
		local itemCount = 0
		for _ in items do
			itemCount += 1
		end
		-- Không mở gì thì dòng này ẩn; không tra khóa rỗng (chơi thử 20/12: cảnh báo "Thiếu khóa chuỗi").
		local rackOpen = if open and container then container.rack else nil
		if rackOpen then
			local onRack = false
			for _ in rackOpen.equipment do
				onRack = true
			end
			containerNote.Text = Text.get(if onRack then "rack.on_rack" else "rack.empty")
		elseif fixedCells then
			containerNote.Text = Text.get("loot.cells_used", {
				used = Text.number(Grid.used(items, Items.byId, fixedCells)),
				total = Text.number(fixedCells),
			})
		else
			containerNote.Text =
				Text.get(if opening then "bag.opening" else "loot.item_count", { count = Text.number(itemCount) })
		end
		containerNote.Visible = container ~= nil
		local target = if container then container.target else nil
		local isDropChest = target ~= nil and CollectionService:HasTag(target, "DropChest")
		local isBody = open and container ~= nil and container.titleKey == "container.soldier_body"
		local rackView = if open and container then container.rack else nil
		rackPanel.render(rackView, show, ghostOf)
		bodyEquipFrame.Visible = isBody
		bodyBagTitleRow.Visible = isBody
		local rest: { number } = {}
		if isBody then
			local bodyLayout = BagView.bodyLayout(items, Items.byId)
			for slot, made in bodyEquip do
				local index = bodyLayout.equipment[slot]
				made.target.key = index or (#items + 1)
				made.target.active = true
				show(made, if index then items[index] else nil, `loot.slot.{slot}`, ghostOf(slot))
			end
			rest = bodyLayout.rest
		else
			for _, made in bodyEquip do
				made.target.active = false
			end
			for index = 1, #items do
				table.insert(rest, index)
			end
		end
		if fixedCells and not isBody then
			-- Lưới ô cố định (rương kho): ô thứ p là ô số p, có đồ hay trống; thả vào ô trống là đặt vào ô đó.
			boxLimit = fixedCells
			ensure(containerSlots, fixedCells, containerGrid, "container", "Item")
			lay(containerSlots, fixedCells, SlotGrid.BOX, items)
			for position = 1, fixedCells do
				local made = containerSlots[position]
				made.target.key = position
				show(made, items[position])
			end
		else
			-- Mảng liền: món xếp theo thứ tự, súng lớn chiếm 2 ô (Grid.flow).
			local loose: { Types.Stack } = {}
			for _, index in rest do
				table.insert(loose, items[index])
			end
			local anchors, last = Grid.flow(loose, Items.byId, CONTAINER_COLUMNS)
			local placed: { [number]: Types.Stack } = {}
			local keyAt: { [number]: number } = {}
			for order, position in anchors do
				placed[position] = loose[order]
				keyAt[position] = rest[order]
			end
			local shownCells = if open then BagView.containerCells(last, CONTAINER_COLUMNS) else 0
			boxLimit = shownCells
			ensure(containerSlots, shownCells, containerGrid, "container", "Item")
			lay(containerSlots, shownCells, SlotGrid.BOX, placed)
			for position = 1, shownCells do
				local made = containerSlots[position]
				local index = keyAt[position]
				-- Ô trống của vật chứa là chỗ thả "sau món cuối".
				made.target.key = index or (#items + 1)
				show(made, if index then items[index] else nil)
			end
		end
		containerGrid.Visible = open and rackView == nil
		containerGrid.Size = UDim2.fromOffset(gridWidth(CONTAINER_COLUMNS), SlotGrid.height(SlotGrid.BOX, boxLimit))
		local left = if open then BagView.leftOver(context()) else 0
		banner.Visible = left > 0
		bannerText.setKey("bag.full_banner", { count = Text.number(left) })
		if takeOnly then
			containerHint.setKey("bag.take_only_note")
		elseif open and itemCount == 0 and not fixedCells then
			containerHint.setKey(if isDropChest then "bag.drop_chest_note" else "bag.looted_note")
		elseif open and isDropChest then
			containerHint.setKey("bag.drop_chest_note")
		else
			containerHint.setKey(nil)
		end
		containerHint.instance.Visible = rackView == nil
			and (takeOnly or (open and not fixedCells and (isDropChest or itemCount == 0)))
		-- Rương kho không có nút Lấy hết (bản vẽ GĐ2.6 bảng 1a chú thích 5); hòm nhận đồ là Nhận hết.
		takeAllRow.Visible = open and itemCount > 0 and (not fixedCells or enemyLoot) and rackView == nil
		takeAll.setKey(if takeOnly and not enemyLoot then "bag.receive_all" else "loot.take_all")

		-- Hàng thẻ: chỉ khi có từ hai thứ lục được trở lên.
		local tabs = current.tabs
		tabsRow.Visible = #tabs >= 2
		for index, tab in tabs do
			local button: TextButton? = tabButtons[index]
			if button == nil then
				local made = Instance.new("TextButton")
				made.Name = `Tab{index}`
				made.LayoutOrder = index
				made.AutoButtonColor = true
				made.Text = ""
				made.AutomaticSize = Enum.AutomaticSize.X
				made.Size = UDim2.fromOffset(0, size.touchMin)
				made.BorderSizePixel = 0
				made.Parent = tabsRow
				local corner = Instance.new("UICorner")
				corner.CornerRadius = UDim.new(0, 10)
				corner.Parent = made
				local stroke = Instance.new("UIStroke")
				stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				stroke.Color = Color3.fromHex(Tokens.color.outline)
				stroke.Thickness = size.stroke
				stroke.Parent = made
				local pad = Instance.new("UIPadding")
				pad.PaddingLeft = UDim.new(0, 12)
				pad.PaddingRight = UDim.new(0, 12)
				pad.Parent = made
				-- Hình rồi chữ, căn giữa theo chiều dọc.
				local tabRow = Instance.new("UIListLayout")
				tabRow.FillDirection = Enum.FillDirection.Horizontal
				tabRow.VerticalAlignment = Enum.VerticalAlignment.Center
				tabRow.SortOrder = Enum.SortOrder.LayoutOrder
				tabRow.Padding = UDim.new(0, 8)
				tabRow.Parent = made
				local icon = Instance.new("ImageLabel")
				icon.Name = "Icon"
				icon.LayoutOrder = 1
				icon.BackgroundTransparency = 1
				icon.Size = UDim2.fromOffset(TAB_ICON, TAB_ICON)
				icon.ScaleType = Enum.ScaleType.Fit
				icon.Visible = false
				icon.Parent = made
				local text = Label.create({
					name = "Text",
					style = "small",
					bold = true,
					color = Color3.fromHex(Tokens.color.frameText),
					parent = made,
				})
				text.instance.LayoutOrder = 2
				made:SetAttribute("Index", index)
				made.Activated:Connect(function()
					local chosen = tabTargets[index]
					if chosen then
						callbacks.openTab(chosen)
					end
				end)
				tabButtons[index] = made
				button = made
			end
			tabTargets[index] = tab.target
			assert(button, "tab button")
			button.Visible = true
			local active = target == tab.target
			button.BackgroundColor3 = Color3.fromHex(if active then Tokens.color.white else Tokens.color.frameBottom)
			-- Thẻ có hình (rương, hòm nhận đồ, giá): thẻ đang chọn có hình và tên, thẻ khác chỉ còn hình. Hình chưa tải
			-- lên (Config/Room.icons nil) hay vật chứa không có hình (thùng, xác) thì hiện tên như cũ.
			local kind = tab.target:GetAttribute("ContainerKind")
			local iconName = if type(kind) == "string" then TAB_ICONS[kind] else nil
			local image = if iconName then (RoomConfig.icons :: any)[iconName] else nil
			local icon = button:FindFirstChild("Icon")
			if icon and icon:IsA("ImageLabel") then
				if iconName and DevCollectibleIcons.apply(icon, "ui_room_" .. iconName) then
					image = ""
					icon.Visible = true
				else
					icon.Visible = image ~= nil
					icon.ImageRectSize = Vector2.zero
					icon.Image = image or ""
				end
			end
			local text = button:FindFirstChild("Text")
			if text and text:IsA("TextLabel") then
				text.Text = Text.get(tab.titleKey)
				text.Visible = image == nil or active
			end
		end
		for index = #tabs + 1, #tabButtons do
			tabButtons[index].Visible = false
			tabTargets[index] = nil
		end

		-- Thẻ món: máy tính có các dòng số, điện thoại bản gọn.
		local info = infoFor(current, selection)
		title.Text = if info then Text.get(info.nameKey) else ""
		if not info or lastUid ~= info.uid then
			content.CanvasPosition = Vector2.zero
		end
		lastUid = if info then info.uid else nil
		cardFull.set(if compact then nil else info)
		cardCompact.set(if compact then info else nil)
		cardOpen = info ~= nil
		placeCard()
		if cardOpen then
			-- Thẻ vừa đổi nội dung thì cỡ mới có ở khung sau.
			task.defer(placeCard)
		end
	end

	local function layout()
		local scale = math.max(uiScale.Scale, 0.01)
		local width, height = root.AbsoluteSize.X / scale, root.AbsoluteSize.Y / scale
		local wasCompact = compact
		compact = width < COMPACT_BELOW or root.AbsoluteSize.X < 900 or InputMode.touchOnly()
		local mobile = InputMode.touchOnly() or root.AbsoluteSize.X < 900
		closeTouch.Visible = mobile
		closePC.Visible = not mobile
		overlay.AnchorPoint = Vector2.new(if mobile then 0.54 else 0.5, 0.5)
		rowFit.Scale = math.max(0.01, math.min(width / 1344, height / (if mobile then 566 else 710)))
		panels.hints.Visible = not mobile

		if compact ~= wasCompact and model and gui.Enabled then
			render(model :: Model)
		else
			placeCard()
		end
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	uiScale:GetPropertyChangedSignal("Scale"):Connect(layout)
	InputMode.onChanged(layout)

	openSplit = function(selection: Ref)
		local stack = stackAt(selection.area, selection.key)
		local def = if stack then Items.byId[stack.id] else nil
		local view = BagScreen.viewOf(stack)
		if stack == nil or def == nil or view == nil then
			return
		end
		splitDialog.open(view, def.nameKey, stack.count, function(count: number)
			callbacks.split(selection, count, nil, nil)
		end)
	end

	-- Bấm ra ngoài thẻ món (cả nền bảng) hoặc Esc thì thẻ đóng. Bấm vào ô khác thì ô đó được chọn khi nhả.
	UserInputService.InputBegan:Connect(function(input: InputObject)
		if not gui.Enabled or not cardOpen then
			return
		end
		if input.KeyCode == Enum.KeyCode.Escape then
			callbacks.select(nil)
			return
		end
		local kind = input.UserInputType
		if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
			return
		end
		local origin = card.instance.AbsolutePosition
		local extent = card.instance.AbsoluteSize
		local inside = BagView.pressInside(
			{ x = input.Position.X, y = input.Position.Y },
			{ x = origin.X, y = origin.Y },
			{ x = extent.X, y = extent.Y }
		)
		if not inside then
			callbacks.select(nil)
		end
	end)

	-- Roblox giữ phím Esc để mở menu nên phím đó thường không tới game: menu mở thì thẻ món cũng đóng.
	GuiService.MenuOpened:Connect(function()
		if gui.Enabled and cardOpen then
			callbacks.select(nil)
		end
	end)

	Text.onLanguageChanged(function()
		if model and gui.Enabled then
			render(model)
		end
	end)
	layout()

	return {
		gui = gui,
		setOpen = function(value: boolean)
			gui.Enabled = value
			if not value then
				attachments.close()
				drag.cancel()
				splitDialog.close()
				cardOpen = false
				hideCard()
				lastClick = nil
			else
				layout()
			end
		end,
		render = render,
		openSplit = function(ref: Ref)
			openSplit(ref)
		end,
	}
end

return BagScreen
