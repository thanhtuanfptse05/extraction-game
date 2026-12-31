--!strict
-- Màn túi đồ và lục đồ (GĐ1.1). Dựng theo bản vẽ GĐ1.6 Tuán duyệt 20/12/2026 (docs/design/GD1/, khung ba cột
-- phương án A): bản 1a, 1b (túi đồ, các trạng thái), 1c (điện thoại, chữ dài), 2a, 2b (lục đồ), 6 (túi ngực và
-- ngăn dùng nhanh). Số đo theo docs/design/GD1/nguon/common.js (col1, col2, itemCard).
-- Máy tính, 1600 × 900 ở UIScale 1: ba bảng cùng cao, cách nhau 14, cách đỉnh 100, nằm giữa màn.
--   * Cột 1 (trang bị mặc trên người): lưới ô 110, mũ trên giáp ở giữa, súng 1 (226 × 110) với dao bên phải,
--     súng 2 dưới súng 1; thanh trọng lượng ở chân cột.
--   * Cột 2: túi ngực (ô túi 100 và lưới ngăn dùng nhanh 4 cột, phím 4..7 rồi 8, 9, 0), balo (ô balo 100 và lưới
--     5 cột, cả cột cuộn khi balo to), ô an toàn (hình hộp và 2 ô). Mỗi khu có tiêu đề và số đếm.
--   * Cột 3: vật đang lục, hoặc chỗ vứt khi không mở gì. Trang bị của xác là hàng ô gọn 62.
--   * Thẻ món mở cạnh ô vừa bấm, mũi nhọn chỉ vào ô: món ở cột 1, 2 mở sang phải, món ở cột 3 mở sang trái.
--     Bấm chỗ khác hoặc Esc thì thẻ đóng.
--   * Không có hàng ngăn dùng nhanh ở đáy màn: ngăn nằm ở cột 2. Muốn dùng nhanh thì kéo món vào ngăn, hoặc
--     nhấp đúp món dùng được trong balo (Tuán chốt 20/12).
--   * Dưới trái là dòng phím (chỉ khi có bàn phím), trên phải nút Đóng.
-- Điện thoại (màn hẹp hơn 1100 sau UIScale): hai bảng. Bảng trái cuộn dọc: cột 1 rồi cột 2, ô túi ngực và ô balo
-- thu còn 62, lưới balo 4 cột. Bảng phải là cột 3.
-- Căn cứ (GĐ2.1; bản vẽ GĐ2.6 bảng 1a, 1b đã duyệt 22/12/2026, docs/design/GD2/):
--   * Không vứt đồ ra đất: cột 3 khi không mở gì là thùng rác (khung lớn, bảng 1b ô 1); khi đang mở rương kho hay
--     hòm nhận đồ thì là dải thùng rác dưới cùng cột 3 (bảng 1a chú thích 4). Thả món vào thì hiện hộp hỏi lại
--     (UI/TrashDialog), đồng ý mới xóa. Nút Vứt trên thẻ món thành Xóa, cũng hỏi lại.
--   * Rương kho là lưới ô cố định (ContainerView.cells): món nằm đúng ô của nó (`items` là bảng thưa khóa số ô),
--     kéo vào ô trống nào thì nằm ở ô đó, số "đã dùng / tổng ô"; không có nút Lấy hết.
--   * Hòm nhận đồ chỉ lấy ra (ContainerView.takeOnly): ô báo đỏ khi kéo đồ vào, dòng "Chỉ lấy ra", nút Nhận hết.
-- Màn không đổi túi đồ: mọi thao tác báo Controller (callbacks), server làm và gửi túi đồ mới về.

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Blueprints = require(ReplicatedStorage.Shared.Util.Blueprints)
local BagView = require(ReplicatedStorage.Shared.Util.BagView)
local AttachmentItems = require(ReplicatedStorage.Shared.Data.ItemGroups.AttachmentItems)
local Combat = require(ReplicatedStorage.Shared.Config.Combat)
local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local Guns = require(ReplicatedStorage.Shared.Config.Guns)
local Inventory = require(ReplicatedStorage.Shared.Util.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local Spawner = require(ReplicatedStorage.Shared.Models.Spawner)
local Icons = require(ReplicatedStorage.Shared.Models.Icons)
local LiveGuns = require(ReplicatedStorage.Shared.Util.LiveGuns)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local BagDrag = require(script.Parent.BagDrag)
local InputMode = require(script.Parent.InputMode)
local KeyLabel = require(script.Parent.KeyLabel)
local BagInfo = require(script.Parent.BagInfo)
local BagAttachments = require(script.Parent.BagAttachments)
local DevCollectibleIcons = require(script.Parent.DevCollectibleIcons)
local GunPreview = require(script.Parent.GunPreview)
local Bar = require(script.Parent.Kit.Bar)
local Button = require(script.Parent.Kit.Button)
local Cell = require(script.Parent.Kit.Cell)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local RackPanel = require(script.Parent.RackPanel)
local RoomIcon = require(script.Parent.RoomIcon)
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
	select: (Ref?) -> (),
	action: (name: BagView.ActionName, ref: Ref) -> (),
	move: (from: Ref, to: Area, toKey: any) -> (),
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
}

type Slot = { cell: Cell.Cell, target: Target }

local CELL = Tokens.size.cell -- 62
local CELL_GAP = Tokens.size.cellGap -- 6
local PANEL_INSET = (Tokens.size.stroke + Tokens.size.panelPadding) * 2 -- viền và đệm hai bên bảng

local function gridWidth(columns: number): number
	return columns * CELL + (columns - 1) * CELL_GAP
end

local EQUIP_CELL = 110 -- ô vuông cột 1
local GUN_WIDTH = EQUIP_CELL * 2 + CELL_GAP -- 226: ô súng rộng bằng hai ô vuông
local COL1_CONTENT = EQUIP_CELL * 3 + CELL_GAP * 2 -- 342
local BOX = 100 -- ô túi ngực, ô balo, hình hộp ô an toàn (máy tính); điện thoại 62
local ROW_GAP = 12 -- giữa ô túi hay ô balo và lưới bên phải
local POUCH_COLUMNS = 4
local BAG_COLUMNS = 5
local BAG_COLUMNS_COMPACT = 4
local COL2_CONTENT = BOX + ROW_GAP + gridWidth(BAG_COLUMNS) -- 446
local COL3_CONTENT = 386 -- bảng 420 như bản vẽ
local COL3_CONTENT_COMPACT = gridWidth(BAG_COLUMNS) -- 334
local CONTAINER_COLUMNS = 5
local GAP = 14
local TOP = 100
local BOTTOM = 80 -- chỗ cho dòng phím
local PANEL_MAX = 640
local PANEL_MIN = 280
local CARD_WIDTH = 296
local ARROW = 14 -- mũi nhọn của thẻ món
local ARROW_AT = 45 -- tâm mũi nhọn cách đỉnh thẻ (bản vẽ: 34 + nửa mũi 11)
local FIT_MARGIN = 6 -- khe tối thiểu giữa hàng bảng và mép màn (TẠM)
-- Hình của thẻ theo loại vật chứa (thuộc tính ContainerKind do RoomService đặt; bản vẽ GĐ2.6-1a chú thích 1, 1b ô 4).
local TAB_ICONS: { [string]: RoomIcon.Name } = { chest = "chest", mailbox = "mail", rack = "rack" }
local TAB_ICON = 22
local ZONE_FILL = "#BFE8A8" -- nền xanh nhạt của chỗ thả đang sáng (bản vẽ GĐ2.6-1b ô 2)
local ZONE_FILL_TRANSPARENCY = 0.35
local COMPACT_BELOW = 1100 -- bề rộng (sau UIScale) dưới mức này thì dùng bố cục điện thoại
local DOUBLE_CLICK = 0.35
-- Cột 1 theo hình Tuán vẽ (lưới 3 cột ô 110, khe 6): vị trí (cột, hàng) và cỡ theo số ô.
local EQUIP_LAYOUT: { { slot: string, column: number, row: number, wide: boolean } } = {
	{ slot = "head", column = 2, row = 1, wide = false },
	{ slot = "armor", column = 2, row = 2, wide = false },
	{ slot = "gun1", column = 1, row = 3, wide = true },
	{ slot = "melee", column = 3, row = 3, wide = false },
	{ slot = "gun2", column = 1, row = 4, wide = true },
}
-- Trang bị của xác ở cột 3: hàng ô gọn 62 (bản vẽ 2a chú thích 2), hai súng ở hàng dưới.
local BODY_TOP = { "head", "armor", "rig", "backpack", "melee" }
local BODY_GUNS = { "gun1", "gun2" }
local WEAR_KINDS = { armor = true, helmet = true, headgear = true, backpack = true, rig = true }
-- Màu thanh trọng lượng theo bốn mức (bản vẽ 1b khung 6): trắng, vàng, cam, đỏ.
local WEIGHT_COLORS = { Tokens.bar.weight, Tokens.bar.stamina, Tokens.bar.hunger, Tokens.bar.health }
local SAFE_ICON = "#6A6055" -- hình hộp ô an toàn (chỉ để thẳng hàng, không bấm được)
local SAFE_ICON_LATCH = "#F6E3A6"
local SAFE_ICON_TRANSPARENCY = 0.55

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
	local info = BagView.cell(def, stack, magazineOf(def, stack))
	local ratio = info.ratio
	return {
		nameKey = info.nameKey,
		-- Ảnh món khi luồng model đã tải icon lên Roblox (Contracts/Assets iconId); chưa có thì ô hiện tên ngắn.
		image = Icons.itemImage(def.id) or Spawner.icon(def.model or def.id),
		atlasArt = DevCollectibleIcons.forItem(def.id),
		modelIcon = if def.kind == "attachment" then attachmentIcon(def.id) else nil,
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
	}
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
		color = Color3.fromHex(Tokens.color.white),
		outline = true,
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

-- Vạch ngăn 2 px giữa các khu của cột 2 (bản vẽ: .sec7 border-top).
local function divider(parent: Instance, order: number): Frame
	local line = Instance.new("Frame")
	line.Name = "Divider"
	line.LayoutOrder = order
	line.Size = UDim2.new(1, 0, 0, 2)
	line.BackgroundColor3 = Color3.fromHex(Tokens.color.frameLine)
	line.BackgroundTransparency = Tokens.color.frameLineTransparency
	line.BorderSizePixel = 0
	line.Parent = parent
	return line
end

-- Bảng có nội dung cuộn dọc; thanh cuộn nằm trong lề phải của bảng nên không che ô.
local function scrollingPanel(name: string, width: number, parent: Instance): (Panel.Panel, ScrollingFrame)
	local panel = Panel.create({ name = name, size = UDim2.fromOffset(width, PANEL_MAX), parent = parent })
	panel.content.AutomaticSize = Enum.AutomaticSize.None
	panel.content.Size = UDim2.fromScale(1, 1)
	local scroller = Instance.new("ScrollingFrame")
	scroller.Name = "Scroll"
	scroller.BackgroundTransparency = 1
	scroller.BorderSizePixel = 0
	scroller.Size = UDim2.new(1, Tokens.size.panelPadding - 2, 1, 0)
	scroller.CanvasSize = UDim2.new()
	scroller.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroller.ScrollingDirection = Enum.ScrollingDirection.Y
	scroller.ScrollBarThickness = 6
	scroller.ScrollBarImageColor3 = Color3.fromHex(Tokens.color.outline)
	scroller.VerticalScrollBarInset = Enum.ScrollBarInset.None
	scroller.Parent = panel.content
	local inner = Instance.new("UIPadding")
	inner.PaddingRight = UDim.new(0, Tokens.size.panelPadding - 2)
	inner.PaddingBottom = UDim.new(0, 8)
	inner.Parent = scroller
	listLayout(scroller, Tokens.size.panelHeaderGap)
	return panel, scroller
end

-- Hình hộp trang trí bên trái hai ô an toàn (bản vẽ 1a chú thích 7): thân, quai, khóa, mờ 55%.
local function safeIcon(parent: Instance): Frame
	local holder = Instance.new("Frame")
	holder.Name = "SafeIcon"
	holder.LayoutOrder = 1
	holder.Size = UDim2.fromOffset(BOX, CELL)
	holder.BackgroundTransparency = 1
	holder.Parent = parent
	local box = Instance.new("Frame")
	box.Name = "Box"
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.Size = UDim2.fromOffset(52, 40)
	box.BackgroundTransparency = 1
	box.Parent = holder
	local handle = Instance.new("Frame")
	handle.Name = "Handle"
	handle.AnchorPoint = Vector2.new(0.5, 0)
	handle.Position = UDim2.fromScale(0.5, 0)
	handle.Size = UDim2.fromOffset(16, 12)
	handle.BackgroundTransparency = 1
	handle.Parent = box
	local handleCorner = Instance.new("UICorner")
	handleCorner.CornerRadius = UDim.new(0, 4)
	handleCorner.Parent = handle
	local handleStroke = Instance.new("UIStroke")
	handleStroke.Color = Color3.fromHex(SAFE_ICON)
	handleStroke.Thickness = 3
	handleStroke.Transparency = SAFE_ICON_TRANSPARENCY
	handleStroke.Parent = handle
	local body = Instance.new("Frame")
	body.Name = "Body"
	body.AnchorPoint = Vector2.new(0.5, 1)
	body.Position = UDim2.fromScale(0.5, 1)
	body.Size = UDim2.fromOffset(46, 29)
	body.BackgroundColor3 = Color3.fromHex(SAFE_ICON)
	body.BackgroundTransparency = SAFE_ICON_TRANSPARENCY
	body.BorderSizePixel = 0
	body.Parent = box
	local bodyCorner = Instance.new("UICorner")
	bodyCorner.CornerRadius = UDim.new(0, 6)
	bodyCorner.Parent = body
	local latch = Instance.new("Frame")
	latch.Name = "Latch"
	latch.AnchorPoint = Vector2.new(0.5, 0.5)
	latch.Position = UDim2.fromScale(0.5, 0.5)
	latch.Size = UDim2.fromOffset(9, 9)
	latch.BackgroundColor3 = Color3.fromHex(SAFE_ICON_LATCH)
	latch.BackgroundTransparency = SAFE_ICON_TRANSPARENCY
	latch.BorderSizePixel = 0
	latch.Parent = body
	local latchCorner = Instance.new("UICorner")
	latchCorner.CornerRadius = UDim.new(0, 2)
	latchCorner.Parent = latch
	return holder
end

-- Hình thùng rác (bản vẽ GĐ2.6 bảng 1): nắp, quai, thân có ba vạch. `scale` 1 là cỡ khung lớn (48 × 56).
local function trashIcon(parent: Instance, order: number, scale: number): Frame
	local color = Color3.fromHex(Tokens.color.frameTextDim)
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
	backdrop.BackgroundColor3 = Color3.new(0, 0, 0)
	backdrop.BackgroundTransparency = 0.5
	backdrop.BorderSizePixel = 0
	backdrop.Parent = gui

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundTransparency = 1
	root.Parent = gui

	-- Ba bảng nằm giữa màn.
	local row = Instance.new("Frame")
	row.Name = "Panels"
	row.AnchorPoint = Vector2.new(0.5, 0)
	row.Position = UDim2.new(0.5, 0, 0, TOP)
	row.BackgroundTransparency = 1
	row.AutomaticSize = Enum.AutomaticSize.XY
	row.Size = UDim2.fromOffset(0, 0)
	row.Parent = root
	listLayout(row, GAP, true)
	-- Màn hẹp hơn hai bảng (điện thoại 749 x 388, chạy thử 22/12: tràn khoảng 5 px mỗi bên) thì thu cả hàng bảng.
	local rowFit = Instance.new("UIScale")
	rowFit.Name = "Fit"
	rowFit.Parent = row

	local col1Panel, col1Scroll = scrollingPanel("Equipment", COL1_CONTENT + PANEL_INSET, row)
	col1Panel.instance.LayoutOrder = 1
	local col2Panel, col2Scroll = scrollingPanel("Bag", COL2_CONTENT + PANEL_INSET, row)
	col2Panel.instance.LayoutOrder = 2
	local col3Panel, col3Scroll = scrollingPanel("Other", COL3_CONTENT + PANEL_INSET, row)
	col3Panel.instance.LayoutOrder = 3
	local scrollers = { col1Scroll, col2Scroll, col3Scroll }

	-- Lớp trên cùng: thẻ món, bóng món đang kéo, bảng tách.
	local layer = Instance.new("Frame")
	layer.Name = "Layer"
	layer.Size = UDim2.fromScale(1, 1)
	layer.BackgroundTransparency = 1
	layer.ZIndex = 30
	layer.Parent = root

	local targetsOf: { [Target]: Cell.Cell } = {}
	local hovered: Target? = nil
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
			zoneFrame.BackgroundColor3 = Color3.fromHex(ZONE_FILL)
			zoneFrame.BackgroundTransparency = if on then ZONE_FILL_TRANSPARENCY else 1
		end
	end

	local function accepts(source: Target, target: Target, split: boolean): boolean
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
		if to == from.area and target.key == from.key then
			return false
		end
		if split then
			return stack.count > 1 and BagView.canSplit(ctx, from.area, from.key, 1, to, target.key)
		end
		return BagView.canMove(ctx, from.area, from.key, to, target.key)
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
			return BagScreen.viewOf(stackAt(t.area :: Area, t.key))
		end,
		hover = function(source: any, target: any?, split: boolean)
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
			local ok = accepts(source :: Target, t, split)
			if t.kind == "zone" then
				setZoneLit(t, ok)
			else
				setZoneLit(nil)
				local cell = targetsOf[t]
				if cell and not (t.area == (source :: Target).area and t.key == (source :: Target).key) then
					cell.setDropState(if ok then "accept" else "reject")
				end
			end
		end,
		drop = function(source: any, target: any?, split: boolean)
			local s = source :: Target
			local t = target :: Target?
			if t == nil or s.area == nil or not accepts(s, t, split) then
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
					local to, toKey = t.area, t.key
					splitDialog.open(view, def.nameKey, stack.count, function(count: number)
						callbacks.split(from, count, to, toKey)
					end)
				end
			else
				callbacks.move(from, t.area :: Area, t.key)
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
		local cell = Cell.create({ name = name, width = width, height = height, pouch = pouch, parent = parent })
		local target: Target = { kind = "cell", area = area, key = key, active = true }
		targetsOf[target] = cell
		drag.register(cell.instance, target, true)
		cell.activated:Connect(function()
			onCellClicked(target)
		end)
		return { cell = cell, target = target }
	end

	-- Lưới ô 62 có `columns` cột.
	local function grid(parent: Instance, order: number, columns: number): (Frame, UIGridLayout)
		local holder = Instance.new("Frame")
		holder.Name = "Grid"
		holder.LayoutOrder = order
		holder.BackgroundTransparency = 1
		holder.Size = UDim2.fromOffset(gridWidth(columns), 0)
		holder.AutomaticSize = Enum.AutomaticSize.Y
		holder.Parent = parent
		local layout = Instance.new("UIGridLayout")
		layout.CellSize = UDim2.fromOffset(CELL, CELL)
		layout.CellPadding = UDim2.fromOffset(CELL_GAP, CELL_GAP)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = holder
		return holder, layout
	end

	-- Bảo đảm `pool` có ít nhất `count` ô trong `holder`; ô thừa ẩn đi.
	local function ensure(pool: { Slot }, count: number, holder: Instance, area: Area, prefix: string, pouch: boolean?)
		for index = #pool + 1, count do
			local made = makeSlot(`{prefix}{index}`, holder, nil, nil, area, index, pouch)
			made.cell.instance.LayoutOrder = index
			pool[index] = made
		end
		for index, slot in pool do
			local shown = index <= count
			slot.cell.instance.Visible = shown
			slot.target.active = shown
		end
	end

	-- Hàng tiêu đề và một hàng ô (ô túi hay ô balo bên trái, lưới bên phải), như .srow7 của bản vẽ.
	local function sideRow(parent: Instance, order: number): Frame
		local holder = Instance.new("Frame")
		holder.Name = "Row"
		holder.LayoutOrder = order
		holder.BackgroundTransparency = 1
		holder.Size = UDim2.fromScale(1, 0)
		holder.AutomaticSize = Enum.AutomaticSize.Y
		holder.Parent = parent
		local layout = listLayout(holder, ROW_GAP, true)
		layout.VerticalAlignment = Enum.VerticalAlignment.Top
		return holder
	end

	-- Cột 1: trang bị mặc trên người (bản vẽ 1a chú thích 1). Điện thoại: khối này chuyển lên đầu bảng trái.
	local equipBlock = frame("EquipBlock", 1, col1Scroll)
	listLayout(equipBlock, size.panelHeaderGap)
	header(equipBlock, 1, "loot.equipment")
	local equipGrid = Instance.new("Frame")
	equipGrid.Name = "Grid"
	equipGrid.LayoutOrder = 2
	equipGrid.BackgroundTransparency = 1
	equipGrid.Size = UDim2.fromOffset(COL1_CONTENT, EQUIP_CELL * 4 + CELL_GAP * 3)
	equipGrid.Parent = equipBlock
	local ownEquip: { [string]: Slot } = {}
	for _, place in EQUIP_LAYOUT do
		local width = if place.wide then GUN_WIDTH else EQUIP_CELL
		local made = makeSlot(place.slot, equipGrid, width, EQUIP_CELL, "equip", place.slot)
		made.cell.instance.Position =
			UDim2.fromOffset((place.column - 1) * (EQUIP_CELL + CELL_GAP), (place.row - 1) * (EQUIP_CELL + CELL_GAP))
		ownEquip[place.slot] = made
	end

	-- Thanh trọng lượng ở chân cột 1, đứng yên khi cột cuộn (bản vẽ 1b khung 6, bốn mức D-005).
	local col1Footer = Instance.new("Frame")
	col1Footer.Name = "Footer"
	col1Footer.AnchorPoint = Vector2.new(0, 1)
	col1Footer.Position = UDim2.fromScale(0, 1)
	col1Footer.Size = UDim2.fromScale(1, 0)
	col1Footer.AutomaticSize = Enum.AutomaticSize.Y
	col1Footer.BackgroundTransparency = 1
	col1Footer.Parent = col1Panel.content
	local weightBlock = frame("Weight", 2, col1Footer)
	listLayout(weightBlock, 6)
	local weightRow = frame("Line", 1, weightBlock)
	local weightLeft = Label.create({
		name = "Level",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		parent = weightRow,
	})
	local weightRight = Label.create({
		name = "Value",
		style = "small",
		bold = true,
		color = Color3.fromHex(Tokens.color.frameText),
		xAlign = Enum.TextXAlignment.Right,
		parent = weightRow,
	})
	weightRight.instance.AnchorPoint = Vector2.new(1, 0)
	weightRight.instance.Position = UDim2.fromScale(1, 0)
	local weightBar = Bar.create({ name = "Bar", color = Color3.fromHex(Tokens.bar.weight), layoutOrder = 2 })
	weightBar.instance.Parent = weightBlock
	local function fitCol1()
		local scale = math.max(uiScale.Scale, 0.01)
		local footer = col1Footer.AbsoluteSize.Y / scale
		col1Scroll.Size = UDim2.new(1, size.panelPadding - 2, 1, -(footer + size.panelHeaderGap))
	end
	col1Footer:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitCol1)
	fitCol1()

	-- Cột 2, khu 1: túi ngực và các ngăn dùng nhanh (bản vẽ 6 ô 1). Mọi ngăn là ô trắng như nhau.
	local rigSection = frame("Rig", 10, col2Scroll)
	listLayout(rigSection, size.panelHeaderGap)
	local rigDivider = divider(rigSection, 0) -- chỉ hiện trên điện thoại, khi khu trang bị nằm phía trên
	local _, rigNote = header(rigSection, 1, "bag.rig")
	local rigRow = sideRow(rigSection, 2)
	local rigBox = makeSlot("rig", rigRow, BOX, BOX, "equip", "rig")
	rigBox.cell.instance.LayoutOrder = 1
	local pouchGrid = grid(rigRow, 2, POUCH_COLUMNS)
	local pouchSlots: { Slot } = {}

	-- Khu 2: balo.
	local packSection = frame("Backpack", 20, col2Scroll)
	listLayout(packSection, size.panelHeaderGap)
	divider(packSection, 0)
	local _, bagNote = header(packSection, 1, "loot.backpack")
	local packRow = sideRow(packSection, 2)
	local packBox = makeSlot("backpack", packRow, BOX, BOX, "equip", "backpack")
	packBox.cell.instance.LayoutOrder = 1
	local bagGrid = grid(packRow, 2, BAG_COLUMNS)
	local bagSlots: { Slot } = {}

	-- Khu 3: ô an toàn (bản vẽ 1a chú thích 7): hình hộp để thẳng hàng, rồi 2 ô.
	local safeSection = frame("Safe", 30, col2Scroll)
	listLayout(safeSection, size.panelHeaderGap)
	divider(safeSection, 0)
	local _, safeNote = header(safeSection, 1, "bag.safe")
	safeNote.setKey("bag.safe_note")
	local safeRow = sideRow(safeSection, 2)
	local safeBox = safeIcon(safeRow)
	local safeCells = Instance.new("Frame")
	safeCells.Name = "Cells"
	safeCells.LayoutOrder = 2
	safeCells.BackgroundTransparency = 1
	safeCells.AutomaticSize = Enum.AutomaticSize.XY
	safeCells.Size = UDim2.fromOffset(0, 0)
	safeCells.Parent = safeRow
	listLayout(safeCells, CELL_GAP, true)
	local safeSlots: { Slot } = {}
	for index = 1, Config.safeCells do
		local made = makeSlot(`Safe{index}`, safeCells, nil, nil, "safe", index)
		made.cell.instance.LayoutOrder = index
		safeSlots[index] = made
	end

	-- Thả món lên bảng của mình (cột 1, cột 2) là cất vào balo.
	local bagZone: Target = { kind = "zone", zone = "bag", active = true }
	zones.bag = { frame = col2Panel.instance, target = bagZone }
	drag.register(col1Panel.instance, bagZone, false)
	drag.register(col2Panel.instance, bagZone, false)

	-- Thẻ món cạnh ô vừa chọn (bản vẽ 1a chú thích 4), mũi nhọn chỉ vào ô. Máy tính có các dòng số; điện thoại
	-- chỉ tên, trọng lượng và nút dùng được (bản 1c).
	local openSplit: (Ref) -> ()
	local attachments = BagAttachments.create(layer)
	local function onAction(name: BagView.ActionName)
		local current = model
		local selection = if current then current.selection else nil
		if selection == nil then
			return
		end
		if name == "split" then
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
	local card = Panel.create({ name = "Card", size = UDim2.fromOffset(CARD_WIDTH, 10), parent = layer })
	card.instance.Visible = false
	card.instance.Active = true -- bấm trong thẻ không lọt xuống nền (không bỏ chọn)
	card.instance.ZIndex = 35
	card.content.AutomaticSize = Enum.AutomaticSize.Y
	card.instance.AutomaticSize = Enum.AutomaticSize.Y
	card.body.AutomaticSize = Enum.AutomaticSize.Y
	card.body.Size = UDim2.fromScale(1, 0)
	local cardInner = CARD_WIDTH - PANEL_INSET
	local cardFull = BagInfo.create(card.content, cardInner, false, { action = onAction })
	local cardCompact = BagInfo.create(card.content, cardInner, true, { action = onAction })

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

	local containerTitle, containerNote = header(col3Scroll, 2, nil)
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
	zones.container = { frame = col3Panel.instance, target = containerZone }

	-- Chỗ vứt (không mở gì): khung viền đứt, hộp có mũi tên, chữ hướng dẫn (bản vẽ 1a chú thích 8). Ở căn cứ cùng
	-- khung đó là thùng rác: hình thùng rác thay hộp, chữ của thùng rác (bản vẽ GĐ2.6 bảng 1b ô 1).
	local dropZone = Instance.new("Frame")
	dropZone.Name = "DropZone"
	dropZone.LayoutOrder = 8
	dropZone.BackgroundTransparency = 1
	dropZone.Size = UDim2.new(1, 0, 0, 480)
	dropZone.Parent = col3Scroll
	local dropCorner = Instance.new("UICorner")
	dropCorner.CornerRadius = UDim.new(0, size.cellCorner)
	dropCorner.Parent = dropZone
	local dropStroke = Instance.new("UIStroke")
	dropStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	dropStroke.Color = Color3.fromHex(Tokens.color.frameTextDim)
	dropStroke.Thickness = 2
	dropStroke.Transparency = 0.2
	dropStroke.Parent = dropZone
	local dropInner = Instance.new("Frame")
	dropInner.Name = "Inner"
	dropInner.AnchorPoint = Vector2.new(0.5, 0.5)
	dropInner.Position = UDim2.fromScale(0.5, 0.5)
	dropInner.BackgroundTransparency = 1
	dropInner.Size = UDim2.new(1, -40, 0, 0)
	dropInner.AutomaticSize = Enum.AutomaticSize.Y
	dropInner.Parent = dropZone
	local dropList = listLayout(dropInner, 10)
	dropList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	local box = Instance.new("Frame")
	box.Name = "Box"
	box.LayoutOrder = 1
	box.Size = UDim2.fromOffset(56, 40)
	box.BackgroundColor3 = Color3.fromRGB(176, 128, 72)
	box.BorderSizePixel = 0
	box.Parent = dropInner
	local boxCorner = Instance.new("UICorner")
	boxCorner.CornerRadius = UDim.new(0, 6)
	boxCorner.Parent = box
	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color = Color3.fromHex(Tokens.color.outline)
	boxStroke.Thickness = 3
	boxStroke.Parent = box
	local boxSlot = Instance.new("Frame")
	boxSlot.Name = "Slot"
	boxSlot.AnchorPoint = Vector2.new(0.5, 0.5)
	boxSlot.Position = UDim2.fromScale(0.5, 0.55)
	boxSlot.Size = UDim2.fromOffset(16, 6)
	boxSlot.BackgroundColor3 = Color3.fromHex(Tokens.color.outline)
	boxSlot.BorderSizePixel = 0
	boxSlot.Parent = box
	local bigTrash = trashIcon(dropInner, 1, 1)
	bigTrash.Visible = false
	local dropTitle = Label.create({
		name = "Title",
		key = "bag.drop_zone_title",
		style = "body",
		bold = true,
		color = Color3.fromHex(Tokens.color.frameText),
		xAlign = Enum.TextXAlignment.Center,
		wrap = true,
		parent = dropInner,
	})
	dropTitle.instance.LayoutOrder = 2
	dropTitle.instance.AutomaticSize = Enum.AutomaticSize.Y
	dropTitle.instance.Size = UDim2.fromScale(1, 0)
	local dropNote = Label.create({
		name = "Note",
		key = "bag.drop_zone_note",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		xAlign = Enum.TextXAlignment.Center,
		wrap = true,
		parent = dropInner,
	})
	dropNote.instance.LayoutOrder = 3
	dropNote.instance.AutomaticSize = Enum.AutomaticSize.Y
	dropNote.instance.Size = UDim2.fromScale(1, 0)
	local dropTarget: Target = { kind = "zone", zone = "drop", active = true }
	zones.drop = { frame = dropZone, stroke = dropStroke, target = dropTarget }
	drag.register(col3Panel.instance, dropTarget, false)

	-- Dải thùng rác dưới cùng cột 3 khi đang mở một vật ở căn cứ (bản vẽ GĐ2.6 bảng 1a chú thích 4).
	local trashTarget: Target = { kind = "zone", zone = "trash", active = false }
	zones.trash = { frame = dropZone, stroke = dropStroke, target = trashTarget }
	local trashStrip = Instance.new("Frame")
	trashStrip.Name = "TrashStrip"
	trashStrip.LayoutOrder = 9
	trashStrip.BackgroundTransparency = 1
	trashStrip.Size = UDim2.fromScale(1, 0)
	trashStrip.AutomaticSize = Enum.AutomaticSize.Y
	trashStrip.Visible = false
	trashStrip.Parent = col3Scroll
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
	stripPad.PaddingTop = UDim.new(0, 12)
	stripPad.PaddingBottom = UDim.new(0, 12)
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

	-- Nút Đóng (phím Tab) trên phải (bản vẽ 1a: phải 24, trên 16).
	local close = Button.create({
		name = "Close",
		variant = "neutral",
		key = "loot.close",
		keyHint = KeyLabel(Enum.KeyCode.Tab),
		parent = root,
	})
	close.instance.AnchorPoint = Vector2.new(1, 0)
	close.instance.Position = UDim2.new(1, -24, 0, 16)
	close.activated:Connect(callbacks.close)

	-- Dòng phím dưới trái, thẳng mép trái cột 1, chỉ khi máy có bàn phím (bản vẽ 1a chú thích 10, keyRow7).
	local hints = Instance.new("Frame")
	hints.Name = "Hints"
	hints.AnchorPoint = Vector2.new(0, 1)
	hints.Position = UDim2.new(0, 24, 1, -30)
	hints.BackgroundTransparency = 1
	hints.AutomaticSize = Enum.AutomaticSize.XY
	hints.Size = UDim2.fromOffset(0, 0)
	hints.Parent = root
	listLayout(hints, 22, true)
	local function keyChip(parent: Instance, order: number, key: string?, value: string?)
		local chip = Instance.new("Frame")
		chip.Name = "Key"
		chip.LayoutOrder = order
		chip.BackgroundColor3 = Color3.fromHex(Tokens.color.white)
		chip.BorderSizePixel = 0
		chip.AutomaticSize = Enum.AutomaticSize.XY
		chip.Size = UDim2.fromOffset(0, 0)
		chip.Parent = parent
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, size.keyChipCorner)
		corner.Parent = chip
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, size.keyChipPaddingX)
		pad.PaddingRight = UDim.new(0, size.keyChipPaddingX)
		pad.PaddingTop = UDim.new(0, size.keyChipPaddingY)
		pad.PaddingBottom = UDim.new(0, size.keyChipPaddingY)
		pad.Parent = chip
		local label = Label.create({
			name = "Text",
			style = "key",
			key = key,
			color = Color3.fromHex(Tokens.color.frameText),
			parent = chip,
		})
		if value then
			label.setValue(value)
		end
	end
	local function hintText(parent: Instance, order: number, key: string?, value: string?)
		local text = Label.create({
			name = "Text",
			style = "small",
			bold = true,
			key = key,
			color = Color3.fromHex(Tokens.color.white),
			outline = true,
			drop = false,
			parent = parent,
		})
		text.instance.LayoutOrder = order
		if value then
			text.setValue(value)
		end
	end
	-- Một mục: các phím (khóa chuỗi hoặc chữ số), dấu nối giữa hai phím, rồi chữ.
	type Chip = { key: string?, value: string? }
	local function hintRow(order: number, chips: { Chip }, joiner: string?, textKey: string)
		local line = Instance.new("Frame")
		line.Name = `Hint{order}`
		line.LayoutOrder = order
		line.BackgroundTransparency = 1
		line.AutomaticSize = Enum.AutomaticSize.XY
		line.Size = UDim2.fromOffset(0, 0)
		line.Parent = hints
		local layout = listLayout(line, 6, true)
		layout.VerticalAlignment = Enum.VerticalAlignment.Center
		local at = 0
		for index, chip in chips do
			if index > 1 and joiner then
				at += 1
				hintText(line, at, nil, joiner)
			end
			at += 1
			keyChip(line, at, chip.key, chip.value)
		end
		hintText(line, at + 1, textKey, nil)
	end
	hintRow(1, { { key = "bag.key.drag" } }, nil, "bag.hint.move")
	hintRow(2, { { key = "bag.key.double_click" } }, nil, "bag.hint.quick_move")
	hintRow(3, { { key = "bag.key.ctrl" }, { key = "bag.key.drag" } }, "+", "bag.hint.split")
	hintRow(4, {
		{ value = Text.number(BagView.quickKey(1)) },
		{ value = Text.number(BagView.quickKey(Config.quickMax)) },
	}, "…", "bag.hint.use_pouch")

	-- Ô đang hiện của một vị trí (để đặt thẻ món cạnh nó).
	local function cellOf(ref: Ref): GuiObject?
		for target, cell in targetsOf do
			if
				target.kind == "cell"
				and target.active
				and target.area == ref.area
				and target.key == ref.key
				and cell.instance.Visible
			then
				return cell.instance
			end
		end
		return nil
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
				if centerY < top or centerY > bottom then
					hideCard()
					return
				end
			end
		end
		local layerWidth = layer.AbsoluteSize.X / scale
		local layerHeight = layer.AbsoluteSize.Y / scale
		local toRight = selection.area ~= "container"
		if toRight and right + ARROW + CARD_WIDTH > layerWidth - 8 then
			toRight = false
		elseif not toRight and left - ARROW - CARD_WIDTH < 8 then
			toRight = true
		end
		local x = if toRight then right + ARROW else left - ARROW - CARD_WIDTH
		x = math.clamp(x, 8, math.max(8, layerWidth - CARD_WIDTH - 8))
		local cardHeight = card.instance.AbsoluteSize.Y / scale
		local y = math.clamp(centerY - ARROW_AT, 8, math.max(8, layerHeight - cardHeight - 8))
		card.instance.Position = UDim2.fromOffset(x, y)
		card.instance.Visible = true
		local arrowY = math.clamp(centerY, y + 18, math.max(y + 18, y + cardHeight - 18))
		cardArrow.Position = UDim2.fromOffset(if toRight then x else x + CARD_WIDTH, arrowY)
		cardArrow.Visible = true
	end
	card.instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeCard)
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
		if def.kind == "gun" and (selection.area == "cell" or selection.area == "equip") then
			table.insert(actions, { name = "attachments", enabled = true })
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
		end
		return {
			view = view,
			nameKey = def.nameKey,
			kindKey = kindKey,
			kindArgs = kindArgs,
			placeKey = if selection.area == "container" and container then container.titleKey else nil,
			rows = BagView.rows(def, stack, magazineOf(def, stack)),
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
			slot.cell.set(BagScreen.viewOf(stack))
			slot.cell.setCornerKey(if stack == nil then cornerKey else nil)
			slot.cell.setGhost(if stack == nil then ghost else nil)
			slot.cell.setSelected(sameRef(selection, { area = slot.target.area :: Area, key = slot.target.key }))
		end

		-- Cột 1 và ô túi ngực, ô balo ở cột 2: ô trống ghi tên ô và hình mờ.
		for slot, made in ownEquip do
			show(made, inventory.equipment[slot], `loot.slot.{slot}`, ghostOf(slot))
		end
		show(rigBox, inventory.equipment.rig, "loot.slot.rig", ghostOf("rig"))
		show(packBox, inventory.equipment.backpack, "loot.slot.backpack", ghostOf("backpack"))

		-- Ngăn dùng nhanh: số phím to giữa ngăn trống, nhỏ ở góc trên phải ngăn có đồ.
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
		rigNote.setKey("bag.pouches_used", { used = Text.number(pouchesUsed), total = Text.number(current.quick) })

		local used = 0
		for index in inventory.cells do
			if index <= current.cells then
				used += 1
			end
		end
		bagNote.setKey("loot.cells_used", { used = Text.number(used), total = Text.number(current.cells) })
		ensure(bagSlots, current.cells, bagGrid, "cell", "Cell")
		for index = 1, current.cells do
			show(bagSlots[index], inventory.cells[index])
		end
		for index, made in safeSlots do
			show(made, inventory.safe[index])
		end
		local weight = BagView.weight(current.weight, current.capacity, Movement.tiers)
		weightLeft.setKey("hud.weight_line", { tier = Text.get(weight.key) })
		weightRight.setKey(
			"hud.weight_value",
			{ current = Text.fixed(current.weight, 1), capacity = Text.fixed(current.capacity, 1) }
		)
		weightBar.set(weight.fraction)
		weightBar.setColor(Color3.fromHex(WEIGHT_COLORS[weight.level] or Tokens.bar.weight))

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
		dropZone.Visible = container == nil
		box.Visible = not atBase
		bigTrash.Visible = atBase
		dropTitle.setKey(if atBase then "bag.trash.zone_title" else "bag.drop_zone_title")
		dropNote.setKey(if atBase then "bag.trash.zone_note" else "bag.drop_zone_note")
		trashStrip.Visible = atBase and container ~= nil
		local idleTarget = if atBase then trashTarget else dropTarget
		drag.register(col3Panel.instance, if container == nil then idleTarget else containerZone, false)
		containerTitle.setKey(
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
			containerNote.setKey(if onRack then "rack.on_rack" else "rack.empty")
		elseif fixedCells then
			containerNote.setKey("loot.cells_used", { used = Text.number(itemCount), total = Text.number(fixedCells) })
		else
			containerNote.setKey(
				if opening then "bag.opening" elseif container then "loot.item_count" else nil,
				{ count = Text.number(itemCount) }
			)
		end
		containerNote.instance.Visible = container ~= nil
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
			ensure(containerSlots, fixedCells, containerGrid, "container", "Item")
			for position = 1, fixedCells do
				local made = containerSlots[position]
				made.target.key = position
				show(made, items[position])
			end
		else
			local shownCells = if open then BagView.containerCells(#rest, CONTAINER_COLUMNS) else 0
			ensure(containerSlots, shownCells, containerGrid, "container", "Item")
			for position = 1, shownCells do
				local made = containerSlots[position]
				local index = rest[position]
				-- Ô trống của vật chứa là chỗ thả "sau món cuối".
				made.target.key = index or (#items + 1)
				show(made, if index then items[index] else nil)
			end
		end
		containerGrid.Visible = open and rackView == nil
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
				icon.Visible = image ~= nil
				icon.Image = image or ""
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
		cardFull.set(if compact then nil else info)
		cardCompact.set(if compact then info else nil)
		cardOpen = info ~= nil
		placeCard()
		if cardOpen then
			-- Thẻ vừa đổi nội dung thì cỡ mới có ở khung sau.
			task.defer(placeCard)
		end
	end

	-- Bố cục theo bề rộng và chiều cao màn sau UIScale. Điện thoại: cột 1 chuyển lên đầu bảng trái (cột 2),
	-- ô túi ngực và ô balo thu còn 62, lưới balo 4 cột, hình hộp ô an toàn ẩn.
	local function layout()
		local scale = math.max(uiScale.Scale, 0.01)
		local width = root.AbsoluteSize.X / scale
		local height = root.AbsoluteSize.Y / scale
		local wasCompact = compact
		compact = width < COMPACT_BELOW
		local top = if compact then 56 else TOP
		local bottom = if compact then 12 else BOTTOM

		col1Panel.instance.Visible = not compact
		equipBlock.Parent = if compact then col2Scroll else col1Scroll
		weightBlock.Parent = if compact then col2Scroll else col1Footer
		col1Footer.Visible = not compact
		rigDivider.Visible = compact
		local boxSize = if compact then CELL else BOX
		rigBox.cell.setSize(boxSize, boxSize)
		packBox.cell.setSize(boxSize, boxSize)
		safeBox.Visible = not compact
		local bagColumns = if compact then BAG_COLUMNS_COMPACT else BAG_COLUMNS
		bagGrid.Size = UDim2.fromOffset(gridWidth(bagColumns), 0)
		local col2Content = if compact
			then math.max(COL1_CONTENT, CELL + ROW_GAP + gridWidth(BAG_COLUMNS_COMPACT))
			else COL2_CONTENT
		local col3Content = if compact then COL3_CONTENT_COMPACT else COL3_CONTENT
		local widths = {
			if compact then 0 else COL1_CONTENT + PANEL_INSET,
			col2Content + PANEL_INSET,
			col3Content + PANEL_INSET,
		}
		local total = widths[2] + widths[3] + GAP
		if not compact then
			total += widths[1] + GAP
		end
		local fit = math.min(1, (width - 2 * FIT_MARGIN) / total)
		rowFit.Scale = fit
		local panelHeight = math.clamp((height - top - bottom) / fit, PANEL_MIN, PANEL_MAX)
		col1Panel.instance.Size = UDim2.fromOffset(widths[1], panelHeight)
		col2Panel.instance.Size = UDim2.fromOffset(widths[2], panelHeight)
		col3Panel.instance.Size = UDim2.fromOffset(widths[3], panelHeight)
		row.Position = UDim2.new(0.5, 0, 0, top)

		hints.Visible = not compact and not InputMode.touchOnly()
		hints.Position = UDim2.new(0, math.max(24, (width - total) / 2), 1, -30)
		close.instance.Position = UDim2.new(1, if compact then -12 else -24, 0, if compact then 8 else 16)
		dropZone.Size = UDim2.new(1, 0, 0, math.max(160, panelHeight - 110))
		fitCol1()
		if compact ~= wasCompact and model and gui.Enabled then
			render(model :: Model)
		else
			placeCard()
		end
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	uiScale:GetPropertyChangedSignal("Scale"):Connect(layout)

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
