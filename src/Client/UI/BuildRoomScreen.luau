--!strict
-- Direct editing in the owned room. Preview instances are local and never collide.
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Gui = game:GetService("GuiService")
local Shared = game:GetService("ReplicatedStorage").Shared
local Grid = require(Shared.Systems.RoomGrid)
local Objects = require(Shared.Data.RoomObjects)
local RoomConfig = require(Shared.Config.Room)
local Crafting = require(Shared.Systems.Crafting)
local Medical = require(Shared.Config.Medical)
local Items = require(Shared.Data.Items)
local Build = require(Shared.Config.Crafting)
local Text = require(Shared.Util.Text)
local Net = require(Shared.Util.Net)
local Profile = require(Shared.Core.Profile)
local UIState = require(script.Parent.UIState)
local Label = require(script.Parent.Kit.Label)
local T = require(script.Parent.UITheme)
local U = require(script.Parent.UIComponents)
local Panel = require(script.Parent.Kit.Panel)
local RoomIcon = require(script.Parent.RoomIcon)
local RoomUpgrade = require(Shared.Systems.RoomUpgrade)
local RoomView = require(Shared.View.RoomView)
local RoomUpgradeCard = require(script.Parent.RoomUpgradeCard)
local Art = require(script.Parent.DevCollectibleIcons)
local Spawner = require(Shared.Models.Spawner)
local Toast = require(script.Parent.Toast)

type RoomObject = Profile.RoomObject
-- Như Room của ArrangeScreen, thêm cấp từng bàn. Viết liền một bảng: kiểu giao (&) làm bộ kiểm kiểu không so được
-- với Room của RoomGrid.
type Room = {
	level: number,
	width: number,
	depth: number,
	objects: { RoomObject },
	stationLevels: { [string]: number }?,
	money: number?, -- tiền của chủ phòng (RoomState chỉ gửi cho chủ); thẻ nâng phòng cần
}
type Actions = {
	done: () -> (),
	move: (string, number, number, number) -> (),
	build: (string, number, number, number) -> (),
	upgrade: (string) -> (),
	upgradeRoom: () -> (),
}
type Draft = { kind: string, uid: string?, x: number?, y: number?, turn: number, pinned: boolean }
local BuildRoomScreen = {}
local STEP = "RoomBuildCamera"
local CELL = RoomConfig.cellSize
local ART = {
	bench_weapon = "wpn_m4a1",
	bench_med = "med_ct4",
	bench_gear = "gear_armor_t1",
	bench_food = "item_da9",
	bench_salvage = "item_gd4_m23",
}
local ICE = Color3.fromRGB(104, 190, 226)
local GREEN = Color3.fromRGB(77, 222, 147)
local RED = Color3.fromRGB(255, 105, 92)
local EDGE = 16 -- px màn hình chừa ở mép trên, dưới của cột danh mục
local FIELD_OF_VIEW = 41
local RISE, DROP = 10, 7 -- khung bảng nhô lên trên và xuống dưới phần nội dung
local COLUMN, SIDE = 345, 300 -- bề rộng cột danh mục và khung chọn món, trước khi co
local SIDE_TALLEST = 224 -- khung chọn món cao nhất (giường còn nâng được): phòng chừa sẵn chỗ này
local VIEW = Vector3.new(0.80, 1.38, 1.12) -- hướng từ giữa phòng tới camera
local COMPACT_HEIGHT = 469 -- cột danh mục trên màn thấp: danh mục cuộn trong phần còn lại
local CUTAWAY = { WallFrontLeft = true, WallFrontRight = true, WallRight = true, ElevatorDoor = true, Mailbox = true }

local function key(s: string): string
	return Text.get(`buildroom.{s}`)
end
local function frame(parent: Instance, name: string, x: number, y: number, w: number, h: number): Frame
	local root = Instance.new("Frame")
	root.Name = name
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromOffset(w, h)
	root.Position = UDim2.fromOffset(x, y)
	root.Parent = parent
	return root
end
local function caption(
	parent: Instance,
	value: string,
	x: number,
	y: number,
	w: number,
	h: number,
	title: boolean?
): TextLabel
	local label = Instance.new("TextLabel")
	label.Text = value
	label.AutoLocalize = false
	label.Position = UDim2.fromOffset(x, y)
	label.Size = UDim2.fromOffset(w, h)
	label.BackgroundTransparency = 1
	label.TextColor3 = T.Palette.TextDark
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextWrapped = true
	label.TextScaled = true
	label.FontFace = Label.font(if title then "title" else "stat")
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = if title then 30 else 24
	limit.Parent = label
	label.Parent = parent
	return label
end
local function button(
	parent: Instance,
	name: string,
	value: string,
	x: number,
	y: number,
	w: number,
	h: number,
	press: () -> (),
	color: string?
)
	local control = Instance.new("TextButton")
	control.Name = name
	control.Text = ""
	control.AutoButtonColor = color ~= "disabled"
	control.Position = UDim2.fromOffset(x, y)
	control.Size = UDim2.fromOffset(w, h)
	control.Parent = parent
	local style = if color == "green"
		then T.Button.Confirm
		elseif color == "blue" then T.Button.Secondary
		else T.Button.Neutral
	local face = if color == "disabled" then T.Palette.EmptySlotBg else style.face
	Panel.decorate(control, T.Radius.Button, face:ToHex(), face:ToHex())
	if value ~= "" then
		local cap = caption(control, value, 5, 2, w - 10, h - 4)
		cap.TextColor3 = if color == "disabled" then T.Palette.TextMutedDark else style.text
		cap.TextXAlignment = Enum.TextXAlignment.Center
	end
	if color ~= "disabled" then
		control.Activated:Connect(press)
	end
	return control
end
local function previewPart(parent: Instance, name: string): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Vẽ lại một khung nhưng giữ UIScale của nó. ClearAllChildren xóa luôn UIScale, khung sẽ không thu theo màn nữa.
local function clearPanel(host: Frame)
	for _, child in host:GetChildren() do
		if not child:IsA("UIScale") then
			child:Destroy()
		end
	end
end

function BuildRoomScreen.create(actions: Actions)
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "BuildRoomScreen"
	gui.AutoLocalize = false
	gui.IgnoreGuiInset = true
	gui.Enabled = false
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 64
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	local catalogBottom = 108 + math.ceil(#Build.stationOrder / 2) * 102
	local left = frame(gui, "Catalog", 24, 25, 345, catalogBottom + 51)
	local right = frame(gui, "Selection", 0, 0, 300, 151)
	right.AnchorPoint = Vector2.new(1, 1)
	right.Position = UDim2.new(1, -24, 1, -26)
	local ls = Instance.new("UIScale")
	ls.Parent = left
	local rs = Instance.new("UIScale")
	rs.Parent = right
	local sizeConnection: RBXScriptConnection? = nil
	local room: Room? = nil
	local model: Model? = nil
	local layer: Folder? = nil
	local origin = Vector3.zero
	local selected: string? = nil
	local draft: Draft? = nil
	local ghost: Part? = nil
	local border: SelectionBox? = nil
	local hint: TextLabel? = nil
	local confirm: TextButton? = nil
	local highlight: Highlight? = nil
	local tag: BillboardGui? = nil
	local savedCamera: { camera: Camera, kind: Enum.CameraType, fov: number, pose: CFrame, focus: CFrame }? = nil
	local walls: { [BasePart]: number } = {}
	local pending = false
	local pendingMove: Draft? = nil
	local operation = 0
	-- Thẻ nâng phòng ở đầu cột trái (UI/RoomUpgradeCard). Màn thấp như điện thoại dùng thẻ thu gọn.
	local compact = false
	local roomConfirm: Instance? = nil
	local catalogScroll = Vector2.zero -- chỗ đang cuộn của danh mục trên màn thấp, giữ qua các lần vẽ lại
	local render: () -> ()
	local function closeRoomConfirm()
		if roomConfirm then
			roomConfirm:Destroy()
			roomConfirm = nil
		end
	end
	-- Phần cột trái dài thêm vì thẻ phòng; 0 khi không có thẻ (chưa có số tiền của chủ phòng).
	local function cardShift(): number
		if not room or room.money == nil then
			return 0
		end
		return RoomUpgradeCard.height(RoomUpgrade.card(room.level, room.money), compact) + 10
	end
	local function openRoomConfirm()
		if not room or room.money == nil then
			return
		end
		closeRoomConfirm()
		local camera = workspace.CurrentCamera
		local extent = if camera then camera.ViewportSize else Vector2.new(1280, 720)
		local fit = math.min(1, extent.Y / 400, extent.X / 520)
		roomConfirm = RoomUpgradeCard.confirm(gui, RoomUpgrade.card(room.level, room.money), compact, fit, function()
			closeRoomConfirm()
			actions.upgradeRoom()
		end, closeRoomConfirm)
	end

	local function objectOf(uid: string?): RoomObject?
		if not room or not uid then
			return nil
		end
		for _, object in room.objects do
			if object.uid == uid then
				return object
			end
		end
		return nil
	end
	local function partOf(uid: string?): BasePart?
		local p = if model and uid then model:FindFirstChild("Object_" .. uid) else nil
		return if p and p:IsA("BasePart") then p else nil
	end
	local function canPlace(d: Draft): boolean
		if not room or not d.x or not d.y then
			return false
		end
		-- RoomGrid chỉ đọc `level` và `objects` (cùng cách với ArrangeScreen.asProfileRoom).
		local asProfile: Profile.Room = { level = room.level, objects = room.objects }
		return Grid.fits(asProfile, Objects.byId, room, d.kind, d.x, d.y, d.turn, d.uid)
	end
	-- Chỗ của hai khung và phần màn còn lại cho phòng (tỉ lệ theo bề ngang, camera dùng). Nút menu, chat của Roblox nằm
	-- góc trên trái và luôn vẽ đè lên game:
	--   * Màn cao: cột danh mục bên trái, dưới hàng nút đó; khung chọn món ở góc dưới phải.
	--   * Màn thấp (điện thoại): một cột sát mép phải cho chữ và nút đủ to; đang chọn món thì khung chọn thay danh mục.
	local viewFrom, viewTo = 0, 1
	local viewMove = 0 -- phòng lệch sang trái để khung chọn món không che ô sàn (Shared/View/RoomView)
	local function viewOffset(extent: Vector2, state: Room): Vector3
		-- Phòng nằm giữa phần màn không bị bảng che (viewFrom tới viewTo), lùi xa thêm khi phần đó hẹp.
		local aspect = extent.X / math.max(1, extent.Y)
		local size = math.max(state.width, state.depth) * CELL
		return VIEW * (size * math.max(1, 1.1 / ((viewTo - viewFrom) * aspect)))
	end
	local function arrangePanels()
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local extent = camera.ViewportSize
		local free = Gui.TopbarInset
		if compact then
			local scale = math.min(1, (extent.Y - EDGE) / (COMPACT_HEIGHT + RISE + DROP), extent.X * 0.38 / COLUMN)
			local margin = math.max(12, if free.Width > 0 then extent.X - free.Max.X else 0)
			local x = extent.X - margin - COLUMN * scale
			ls.Scale = scale
			left.Position = UDim2.fromOffset(x, EDGE / 2 + RISE * scale)
			rs.Scale = scale * COLUMN / SIDE
			right.AnchorPoint = Vector2.zero
			right.Position = UDim2.fromOffset(x, EDGE / 2 + RISE * rs.Scale)
			viewFrom, viewTo = 0, x / extent.X
			viewMove = 0
			Toast.setLeft(nil)
		else
			local top = (if free.Height > 0 then free.Height else 58) + 4
			local height = catalogBottom + 51 + cardShift() + RISE + DROP
			ls.Scale = math.min(1, (extent.Y - top - EDGE / 2) / height, extent.X / 1170)
			left.Position = UDim2.fromOffset(24, top + RISE * ls.Scale)
			rs.Scale = math.min(1, extent.Y / 630, extent.X / 1170)
			right.AnchorPoint = Vector2.new(1, 1)
			right.Position = UDim2.new(1, -24, 1, -26)
			viewFrom, viewTo = (24 + COLUMN * ls.Scale) / extent.X, 1
			if room then
				local offset = viewOffset(extent, room)
				viewMove = RoomView.move({
					screenWidth = extent.X,
					screenHeight = extent.Y,
					fov = FIELD_OF_VIEW,
					from = viewFrom,
					to = viewTo,
					width = room.width * CELL,
					depth = room.depth * CELL,
					offset = { offset.X, offset.Y, offset.Z },
					panelLeft = extent.X - 24 - SIDE * rs.Scale,
					panelTop = extent.Y - 26 - (SIDE_TALLEST + RISE) * rs.Scale,
				})
			end
			-- Báo ngắn nằm cạnh cột, không đè thẻ phòng.
			Toast.setLeft(viewFrom * extent.X + 14)
		end
	end
	local function resize()
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local wasCompact = compact
		compact = camera.ViewportSize.Y < 560
		arrangePanels()
		if compact ~= wasCompact and gui.Enabled and room then
			closeRoomConfirm()
			render()
		end
	end
	local function positionGhost()
		local d = draft
		if not (ghost and border and d and d.x and d.y and room) then
			if ghost then
				ghost.Transparency = 1
			end
			if border then
				border.Visible = false
			end
			if hint then
				hint.Text = key("pick_tile")
			end
			if confirm then
				confirm.Active = false
			end
			return
		end
		local def = Objects.byId[d.kind]
		local h = RoomConfig.heights[def.kind] or 3
		local cx, cz, yaw =
			Grid.center({ uid = d.uid or "", kind = d.kind, x = d.x, y = d.y, turn = d.turn }, def, CELL)
		ghost.Size = Vector3.new(def.size.x * CELL - 0.4, h, def.size.y * CELL - 0.4)
		ghost.CFrame = CFrame.new(origin + Vector3.new(cx - room.width * CELL / 2, h / 2, room.depth * CELL / 2 - cz))
			* CFrame.Angles(0, math.rad(yaw), 0)
		local valid = canPlace(d)
		local tint = if valid then GREEN else RED
		ghost.Color = tint
		ghost.Transparency = 0.32
		border.Color3 = tint
		border.Visible = true
		if hint then
			hint.Text = key(if valid then "allowed" else "blocked")
			hint.TextColor3 = Color3.fromHex(if valid then "27643B" else "A33123")
		end
		if confirm then
			confirm.Active = valid and d.pinned and not pending
			confirm.AutoButtonColor = confirm.Active
			local label = confirm:FindFirstChildOfClass("TextLabel")
			if label then
				label.TextTransparency = if confirm.Active then 0 else 0.43
			end
		end
	end
	local function chooseDraft(kind: string, uid: string?)
		local object = objectOf(uid)
		draft = {
			kind = kind,
			uid = uid,
			x = if object then object.x else nil,
			y = if object then object.y else nil,
			turn = if object then object.turn else 0,
			pinned = false,
		}
		render()
	end
	local function rotate()
		if pending or UIState.anyOpenExcept({ "arrange" }) then
			return
		end
		if not draft then
			local object = objectOf(selected)
			if not object then
				return
			end
			chooseDraft(object.kind, object.uid)
		end
		if draft then
			draft.turn = (draft.turn + 1) % 4
			positionGhost()
		end
	end
	local function submit()
		local d = draft
		if not d or pending or not d.pinned or not canPlace(d) or not d.x or not d.y then
			return
		end
		pending = true
		operation += 1
		local sent = operation
		if d.uid then
			pendingMove = table.clone(d)
			actions.move(d.uid, d.x, d.y, d.turn)
		else
			actions.build(d.kind, d.x, d.y, d.turn)
		end
		positionGhost()
		task.delay(2, function()
			if operation == sent and pending then
				pending = false
				pendingMove = nil
				positionGhost()
			end
		end)
	end
	render = function()
		clearPanel(left)
		clearPanel(right)
		hint = nil
		confirm = nil
		local function shell(host: Frame, title: number)
			local back = frame(host, "Shell", 0, -10, host.Size.X.Offset, host.Size.Y.Offset + 17)
			back.ZIndex = 0
			U.Window(back, host.Size.X.Offset, host.Size.Y.Offset + 17, title, true)
		end
		local shift = cardShift()
		local top = if compact then 80 else 62 -- mép trên của phần dưới tiêu đề
		left.Size = UDim2.fromOffset(COLUMN, if compact then COMPACT_HEIGHT else catalogBottom + 51 + shift)
		shell(left, if compact then 58 else 43)
		caption(left, key("title"), 15, if compact then 15 else 9, if compact then 196 else 214, 44, true).TextColor3 =
			Color3.new(1, 1, 1)
		if compact then
			button(left, "Done", key("done_touch"), 219, 10, 112, 50, actions.done)
		else
			button(left, "Done", key("done"), 244, 14, 85, 35, actions.done)
		end
		if room and room.money ~= nil then
			local card = RoomUpgrade.card(room.level, room.money)
			RoomUpgradeCard.build(left, 15, top, card, compact, function()
				if not pending and not roomConfirm then
					openRoomConfirm()
				end
			end)
		end
		-- Màn thấp bỏ dòng tiêu đề danh mục và cho danh mục cuộn.
		local catalog: GuiObject = left
		local catalogX, catalogY = 15, 105 + shift
		if compact then
			local scroller = Instance.new("ScrollingFrame")
			scroller.Name = "Benches"
			scroller.BackgroundTransparency = 1
			scroller.BorderSizePixel = 0
			scroller.ScrollBarThickness = 6
			scroller.ScrollBarImageColor3 = T.Palette.TextMutedDark
			scroller.ScrollingDirection = Enum.ScrollingDirection.Y
			scroller.Position = UDim2.fromOffset(13, top + shift)
			scroller.Size = UDim2.fromOffset(324, COMPACT_HEIGHT - 42 - top - shift)
			scroller.CanvasSize = UDim2.fromOffset(0, math.ceil(#Build.stationOrder / 2) * 102)
			scroller.CanvasPosition = catalogScroll
			scroller:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				catalogScroll = scroller.CanvasPosition
			end)
			scroller.Parent = left
			catalog = scroller
			catalogX, catalogY = 2, 3
		else
			caption(left, key("catalog"), 15, 60 + shift, 295, 37, true)
		end
		local installed = {}
		if room then
			for _, object in room.objects do
				installed[object.kind] = true
			end
		end
		for i, kind in Build.stationOrder do
			local isBuilt = installed[kind] or kind == "bench_basic"
			local color = if isBuilt
				then "disabled"
				elseif draft and draft.kind == kind and not draft.uid then "blue"
				else nil
			local card = button(
				catalog,
				kind,
				"",
				catalogX + ((i - 1) % 2) * (if compact then 157 else 160),
				catalogY + math.floor((i - 1) / 2) * 102,
				151,
				93,
				function()
					if not pending then
						selected = nil
						chooseDraft(kind, nil)
					end
				end,
				color
			)
			local icon = RoomIcon("bench", 40, card)
			local itemId = ART[kind]
			if itemId then
				local atlas = Art.forItem(itemId)
				local image = Spawner.icon(itemId)
				if atlas then
					Art.display(icon, atlas)
				elseif image then
					icon.ImageRectSize = Vector2.zero
					icon.ImageRectOffset = Vector2.zero
					icon.Image = image
				end
			end
			icon.Position = UDim2.fromOffset(55, 5)
			icon.ImageTransparency = if isBuilt then 0.35 else 0
			caption(card, Text.get(Objects.byId[kind].nameKey), 5, 46, 141, 29).TextXAlignment =
				Enum.TextXAlignment.Center
			if isBuilt then
				caption(card, key("built"), 5, 74, 141, 16).TextXAlignment = Enum.TextXAlignment.Center
			end
		end
		caption(
			left,
			key(if draft then "pick_tile" else "pick_object"),
			15,
			if compact then COMPACT_HEIGHT - 39 else catalogBottom + shift,
			316,
			if compact then 34 else 37
		)
		local object = objectOf(selected)
		local chosen = partOf(selected)
		if highlight then
			highlight.Adornee = chosen
			highlight.Enabled = chosen ~= nil
		end
		if tag then
			tag.Adornee = chosen
			tag.Enabled = chosen ~= nil and not draft
			local name = tag:FindFirstChild("Name")
			if name and name:IsA("TextLabel") and object then
				name.Text = Text.get(Objects.byId[object.kind].nameKey)
			end
		end
		right.Visible = draft ~= nil or object ~= nil
		left.Visible = not (compact and right.Visible)
		-- Màn thấp: nút phụ xuống hàng riêng cho đủ to để chạm.
		local rowExtra = if compact then 54 else 0
		right.Size = UDim2.fromOffset(SIDE, (if draft and not draft.uid then 201 else 151) + rowExtra)
		if draft then
			caption(right, Text.get(Objects.byId[draft.kind].nameKey), 13, 8, 273, 34).TextColor3 = Color3.new(1, 1, 1)
			hint = caption(right, key("pick_tile"), 13, 42, 273, 35)
			local extra = if draft.uid then 0 else 50
			if not draft.uid then
				local need = {}
				for id, count in Crafting.requirements(draft.kind, 1) do
					table.insert(need, Text.get(Items.byId[id].nameKey) .. " ×" .. count)
				end
				table.sort(need)
				caption(right, table.concat(need, " · "), 13, 78, 273, 52)
			end
			confirm = button(
				right,
				"Confirm",
				key(if draft.uid then "confirm_move" else "confirm_build"),
				12,
				88 + extra,
				if compact then 276 else 167,
				46,
				submit,
				"green"
			)
			local function cancel()
				if not pending then
					draft = nil
					render()
				end
			end
			if compact then
				button(right, "Rotate", key("rotate_touch"), 12, 142 + extra, 133, 46, rotate)
				button(right, "Cancel", key("cancel"), 155, 142 + extra, 133, 46, cancel)
			else
				button(right, "Rotate", key("rotate"), 187, 86 + extra, 101, 32, rotate)
				button(right, "Cancel", key("cancel"), 187, 121 + extra, 101, 24, cancel)
			end
		elseif object then
			local def = Objects.byId[object.kind]
			local name = Text.get(def.nameKey)
			local upgradable = false -- có nút Nâng bên trái thì nút Di chuyển thu lại một nửa
			if def.kind == "bed" then
				local level = if room and room.stationLevels then room.stationLevels[object.kind] or 1 else 1
				name = Text.get(Medical.beds[level].nameKey)
				local nextTier = Medical.beds[level + 1]
				if nextTier and nextTier.upgradeCost then
					upgradable = true
					right.Size = UDim2.fromOffset(SIDE, 224 + rowExtra)
					local costs = {}
					for _, entry in nextTier.upgradeCost do
						table.insert(costs, Text.get(Items.byId[entry.id].nameKey) .. " ×" .. entry.count)
					end
					caption(right, table.concat(costs, " · "), 12, 120 + rowExtra, 275, 90)
					button(
						right,
						"Upgrade",
						Text.get("medical.bed.upgrade", { level = level + 1 }),
						12,
						70,
						133,
						45,
						function()
							Net.event("BedUpgrade"):FireServer()
						end,
						"blue"
					)
				end
			end
			if def.kind == "bench" and object.kind ~= "bench_upgrade" then
				name ..= " · " .. Text.get(
					"craft.level",
					{ n = if room and room.stationLevels then room.stationLevels[object.kind] or 1 else 1 }
				)
			end
			caption(right, name, 13, 8, 273, 46).TextColor3 = Color3.new(1, 1, 1)
			if def.kind == "bench" and object.kind ~= "bench_upgrade" then
				upgradable = true
				button(right, "Upgrade", Text.get("craft.upgrade"), 12, 70, 133, 45, function()
					actions.upgrade(object.uid)
				end, "blue")
			end
			button(
				right,
				"Move",
				key("move"),
				if upgradable then 153 else 12,
				70,
				if upgradable then 135 else 276,
				45,
				function()
					chooseDraft(object.kind, object.uid)
				end
			)
			if compact then
				-- Danh mục đang ẩn sau khung này: bỏ chọn để quay lại.
				button(right, "Back", key("back"), 12, 122, 276, 46, function()
					selected = nil
					render()
				end)
			end
		end
		if right.Visible then
			shell(right, if draft then 28 else 44)
		end
		arrangePanels()
		positionGhost()
	end

	local function rayAt(point: Vector2): Ray?
		local camera = workspace.CurrentCamera
		return if camera then camera:ViewportPointToRay(point.X, point.Y) else nil
	end
	local function floorAt(ray: Ray): (number?, number?)
		if not room or math.abs(ray.Direction.Y) < 1e-5 then
			return nil, nil
		end
		local t = (origin.Y - ray.Origin.Y) / ray.Direction.Y
		if t < 0 then
			return nil, nil
		end
		local p = ray.Origin + ray.Direction * t - origin
		local x = math.floor((p.X + room.width * CELL / 2) / CELL) + 1
		local y = math.floor((room.depth * CELL / 2 - p.Z) / CELL) + 1
		if x < 1 or x > room.width or y < 1 or y > room.depth then
			return nil, nil
		end
		return x, y
	end
	local function handlePoint(point: Vector2, click: boolean)
		if not gui.Enabled or pending or UIState.anyOpenExcept({ "arrange" }) then
			return
		end
		-- `point` tính từ góc màn hình; AbsolutePosition tính từ dưới thanh trên của Roblox, lệch đúng vị trí của gui.
		local function over(panel: GuiObject): boolean
			local p, s = panel.AbsolutePosition - gui.AbsolutePosition, panel.AbsoluteSize
			return panel.Visible and point.X >= p.X and point.X < p.X + s.X and point.Y >= p.Y and point.Y < p.Y + s.Y
		end
		if over(left) or over(right) then
			return
		end
		local ray = rayAt(point)
		if not ray then
			return
		end
		if draft then
			if not click and draft.pinned then
				return
			end
			local x, y = floorAt(ray)
			if click and not x then
				return
			end
			if draft.x ~= x or draft.y ~= y or click then
				draft.x, draft.y = x, y
				draft.pinned = click
				positionGhost()
			end
		elseif click and model then
			local parts: { Instance } = {}
			for _, part in model:GetChildren() do
				if part:IsA("BasePart") and part:GetAttribute("ObjectUid") then
					table.insert(parts, part)
				end
			end
			local parameters = RaycastParams.new()
			parameters.FilterType = Enum.RaycastFilterType.Include
			parameters.FilterDescendantsInstances = parts
			local hit = workspace:Raycast(ray.Origin, ray.Direction * 500, parameters)
			selected = if hit then hit.Instance:GetAttribute("ObjectUid") else nil
			render()
		end
	end
	Input.InputChanged:Connect(function(input, processed)
		if not processed and input.UserInputType == Enum.UserInputType.MouseMovement then
			handlePoint(Input:GetMouseLocation(), false)
		end
	end)
	Input.InputEnded:Connect(function(input, processed)
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			handlePoint(Input:GetMouseLocation(), true)
		elseif input.UserInputType == Enum.UserInputType.Touch then
			-- Vị trí chạm cùng hệ với AbsolutePosition: đổi về góc màn hình như chuột.
			handlePoint(Vector2.new(input.Position.X, input.Position.Y) - gui.AbsolutePosition, true)
		end
	end)
	Net.event("RoomBuildResult").OnClientEvent:Connect(function(message)
		if not gui.Enabled or not pending or pendingMove then
			return
		end
		pending = false
		if message == "complete" then
			draft = nil
			render()
		else
			positionGhost()
		end
		Toast.show(`craft.{message}`)
	end)
	Text.onLanguageChanged(function()
		if gui.Enabled then
			render()
			if roomConfirm then
				openRoomConfirm() -- vẽ lại hộp đang mở bằng ngôn ngữ mới
			end
		end
	end)
	return {
		show = function(state: Room)
			local rooms = workspace:FindFirstChild("Rooms")
			local instance = rooms and rooms:FindFirstChild(`Room_{player.UserId}`)
			local floor = instance and instance:FindFirstChild("Floor")
			local camera = workspace.CurrentCamera
			if not instance or not instance:IsA("Model") or not floor or not floor:IsA("BasePart") or not camera then
				return
			end
			-- Vừa nâng bậc: phòng cũ có thể còn trên máy này một nhịp. Chỉ mở khi sàn đúng cỡ của `state`.
			if math.abs(floor.Size.X - (state.width * CELL + 2)) > 0.5 then
				return
			end
			model = instance
			room = state
			origin = floor.Position + Vector3.new(0, floor.Size.Y / 2, 0)
			savedCamera = {
				camera = camera,
				kind = camera.CameraType,
				fov = camera.FieldOfView,
				pose = camera.CFrame,
				focus = camera.Focus,
			}
			for _, p in instance:GetChildren() do
				if p:IsA("BasePart") and CUTAWAY[p.Name] then
					walls[p] = p.LocalTransparencyModifier
					p.LocalTransparencyModifier = 1
				end
			end
			local folder = Instance.new("Folder")
			folder.Name = "RoomBuildPreview"
			folder.Parent = workspace
			layer = folder
			for y = 1, state.depth do
				for x = 1, state.width do
					local tile = previewPart(folder, `Tile_{x}_{y}`)
					tile.Size = Vector3.new(CELL - 0.095, 0.025, CELL - 0.095)
					tile.Position = origin
						+ Vector3.new((x - 0.5 - state.width / 2) * CELL, 0.028, (state.depth / 2 - y + 0.5) * CELL)
					tile.Color = if Grid.isDoor(x, y) then Color3.fromRGB(240, 169, 98) else ICE
					tile.Transparency = if (x + y) % 2 == 0 then 0.40 else 0.55
				end
			end
			ghost = previewPart(folder, "Ghost")
			local newBorder = Instance.new("SelectionBox")
			newBorder.Adornee = ghost
			newBorder.LineThickness = 0.055
			newBorder.Parent = folder
			border = newBorder
			local newHighlight = Instance.new("Highlight")
			newHighlight.FillColor = ICE
			newHighlight.FillTransparency = 0.45
			newHighlight.OutlineColor = ICE
			newHighlight.DepthMode = Enum.HighlightDepthMode.Occluded
			newHighlight.Parent = folder
			highlight = newHighlight
			local newTag = Instance.new("BillboardGui")
			newTag.AutoLocalize = false -- chữ đã dịch qua Text.get
			newTag.Size = UDim2.fromOffset(178, 34)
			newTag.AlwaysOnTop = true
			newTag.StudsOffsetWorldSpace = Vector3.new(0, 2.7, 0)
			newTag.Parent = folder
			tag = newTag
			local plate = U.Frame(newTag, "Plate", 0, 0, 178, 34, T.Palette.ChassisBg, 6)
			plate.BackgroundTransparency = 0.1
			local name = caption(newTag, "", 8, 3, 162, 28, true)
			name.Name = "Name"
			name.ZIndex = 2
			name.TextColor3 = T.Palette.TextLight
			name.TextXAlignment = Enum.TextXAlignment.Center
			sizeConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
			resize()
			Run:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 20, function()
				local extent = camera.ViewportSize
				local aspect = extent.X / math.max(1, extent.Y)
				local offset = viewOffset(extent, state)
				local pose = CFrame.lookAt(origin + offset, origin)
				local halfWidth = math.tan(math.rad(FIELD_OF_VIEW / 2)) * aspect * offset.Magnitude
				camera.CameraType = Enum.CameraType.Scriptable
				camera.FieldOfView = FIELD_OF_VIEW
				camera.CFrame = pose - pose.RightVector * halfWidth * (viewFrom + viewTo - 1 - 2 * viewMove)
				camera.Focus = CFrame.new(origin)
			end)
			gui.Enabled = true
			render()
		end,
		update = function(state: Room)
			room = state
			resize() -- thẻ phòng có thể đổi chiều cao (bậc tối đa)
			if pendingMove then
				local actual = objectOf(pendingMove.uid)
				if
					actual
					and actual.x == pendingMove.x
					and actual.y == pendingMove.y
					and actual.turn == pendingMove.turn
				then
					pending = false
					pendingMove = nil
					draft = nil
				end
			end
			if selected and not objectOf(selected) then
				selected = nil
				draft = nil
			end
			render()
		end,
		hide = function()
			gui.Enabled = false
			Toast.setLeft(nil)
			Run:UnbindFromRenderStep(STEP)
			if sizeConnection then
				sizeConnection:Disconnect()
				sizeConnection = nil
			end
			if savedCamera then
				local camera = savedCamera.camera
				camera.CameraType = savedCamera.kind
				camera.FieldOfView = savedCamera.fov
				camera.CFrame = savedCamera.pose
				camera.Focus = savedCamera.focus
				savedCamera = nil
			end
			for p, value in walls do
				if p.Parent then
					p.LocalTransparencyModifier = value
				end
			end
			table.clear(walls)
			if layer then
				layer:Destroy()
			end
			layer = nil
			model = nil
			room = nil
			selected = nil
			draft = nil
			pending = false
			pendingMove = nil
			ghost = nil
			border = nil
			highlight = nil
			tag = nil
			hint = nil
			confirm = nil
			closeRoomConfirm()
			operation += 1
		end,
		isOpen = function()
			return gui.Enabled
		end,
		rotate = rotate,
	}
end
return BuildRoomScreen
