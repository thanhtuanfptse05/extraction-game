--!strict
-- Điều khiển cảm ứng trên điện thoại (GĐ2.9, D-097; bản vẽ GĐ1.6-9b, 9c, 9d đã duyệt 22/12).
--   * Chỉ chạy trên máy chỉ có cảm ứng (UI/InputMode). Tắt nút di chuyển và nút nhảy mặc định của Roblox.
--   * Mọi nút chỉ gọi InputActions.trigger (Contracts/UIActions); nút ẩn hay hiện theo hành động đang dùng được
--     (InputActions.onAvailableChanged). Không gọi thẳng vào controller làm hành động.
--   * Cần di chuyển tự làm (MovementController.setStick), đẩy núm lên chốt để khóa chạy (hành động "sprint").
--   * Vuốt nửa phải màn, hoặc kéo ngón trên nút bắn, để xoay camera (CameraController.turn). Ngắm thì có hỗ trợ
--     ngắm nhẹ về địch gần tâm (Config/Touch.aimAssist, TẠM).
--   * Thay đạn: chạm là thay; giữ hay kéo thì mở quạt chọn cấp đạn, thả trên ô nào thì thay cấp đó.
--   * Dùng nhanh: nút hiện "món đang cần nhất" (Util/QuickPick); chạm là dùng; giữ thì mở bảng các ngăn.
--   * Tương tác: vật InteractController đang nhắm (hành động "interact"), không có thì nhắc bấm (ProximityPrompt)
--     đang hiện. Trên máy cảm ứng giao diện nhắc bấm mặc định bị ẩn, chữ việc sẽ làm nằm cạnh nút.
--   * Ẩn hết khi đang mở một màn phủ cả màn (túi đồ, rương...).
-- Thông số: Shared/Config/Touch.luau (vị trí theo bản vẽ, số TẠM ghi rõ).

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local BagView = require(ReplicatedStorage.Shared.Util.BagView)
local CombatConfig = require(ReplicatedStorage.Shared.Config.Combat)
local CombatMath = require(ReplicatedStorage.Shared.Util.CombatMath)
local Config = require(ReplicatedStorage.Shared.Config.Touch)
local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local TouchLayout = require(ReplicatedStorage.Shared.Util.TouchLayout)
local InputActions = require(ReplicatedStorage.Shared.Util.InputActions)
local Inventory = require(ReplicatedStorage.Shared.Util.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Light = require(ReplicatedStorage.Shared.Util.Light)
local LiveGuns = require(ReplicatedStorage.Shared.Util.LiveGuns)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Util.Place)
local QuickPick = require(ReplicatedStorage.Shared.Util.QuickPick)
local Status = require(ReplicatedStorage.Shared.Util.Status)
local Strings = require(ReplicatedStorage.Shared.Localization.Strings)
local SurvivalConfig = require(ReplicatedStorage.Shared.Config.Survival)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local TouchMath = require(ReplicatedStorage.Shared.Util.TouchMath)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local CameraController = require(script.Parent.CameraController)
local CombatController = require(script.Parent.CombatController)
local InteractController = require(script.Parent.InteractController)
local InventoryController = require(script.Parent.InventoryController)
local MovementController = require(script.Parent.MovementController)
local BagScreen = require(script.Parent.Parent.UI.BagScreen)
local Cell = require(script.Parent.Parent.UI.Kit.Cell)
local DownState = require(script.Parent.Parent.UI.DownState)
local HoldPicker = require(script.Parent.Parent.UI.Touch.HoldPicker)
local InputMode = require(script.Parent.Parent.UI.InputMode)
local Style = require(script.Parent.Parent.UI.Kit.Style)
local Tokens = require(script.Parent.Parent.UI.Kit.Tokens)
local UIState = require(script.Parent.Parent.UI.UIState)
local Widgets = require(script.Parent.Parent.UI.Touch.Widgets)
local Space = require(script.Parent.Parent.UI.Touch.Space)

-- Màn mở mà cụm cảm ứng vẫn bật (tên đặt qua UIState.set). Bản vẽ 9g: mở bản đồ toàn màn vẫn đi lại được.
local MODELESS = { "map" }

local TouchController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local WHITE = Color3.new(1, 1, 1)
local ACCENT = Color3.fromHex(Tokens.color.accent)
local OUTLINE = Color3.fromHex(Tokens.color.outline)
local RING_COLOR = Color3.fromHex(Tokens.bar.stamina) -- vành vàng của bản vẽ
local ENEMY_FOLDER = "Enemies" -- folder kẻ địch trong Workspace (EnemyService)

type Hold = { input: InputObject, started: number, origin: Vector3, open: boolean }

local function tierColor(tier: number): Color3
	local colors = Style.tierColors(math.clamp(math.floor(tier), 1, Tokens.tierCount))
	return Color3.fromHex(colors[1])
end

local function tierColors(tier: number): { Color3 }
	local list: { Color3 } = {}
	for _, hex in Style.tierColors(math.clamp(math.floor(tier), 1, Tokens.tierCount)) do
		table.insert(list, Color3.fromHex(hex))
	end
	return list
end

local function rankOf(ammoId: string?): number?
	local def = if ammoId then Items.byId[ammoId] else nil
	return if def then def.rank or 1 else nil
end

local function gunDef(state: CombatController.WeaponState): Types.GunDef?
	local def = if state.item then Items.byId[state.item] else nil
	return if def and def.weapon then LiveGuns.get(def.weapon, state.parts) else nil
end

local function attribute(model: Model?, name: string, default: number): number
	local value = if model then model:GetAttribute(name) else nil
	return if type(value) == "number" then value else default
end

-- Nút dùng nhanh: hình tròn trắng chứa hình món (bản vẽ 9b số 7), viền đỏ khi gấp, mũi tên nhỏ góc trên trái
-- (giữ để mở bảng).
type QuickButton = {
	frame: Frame,
	hit: TextButton,
	set: (view: Cell.View?, urgent: boolean) -> (),
}

local function quickButton(parent: Instance): QuickButton
	local spot = Config.spots.quick
	local frame = Instance.new("Frame")
	frame.Name = "QuickUse"
	frame.BackgroundTransparency = 1
	Widgets.place(frame, spot)
	frame.Parent = parent
	local hit = Instance.new("TextButton")
	hit.Name = "Hit"
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.BackgroundColor3 = WHITE
	hit.Size = UDim2.fromScale(1, 1)
	hit.ZIndex = 2
	hit.Selectable = false
	hit.Parent = frame
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = hit
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = OUTLINE
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = hit
	local image = Instance.new("ImageLabel")
	image.Name = "Item"
	image.BackgroundTransparency = 1
	image.AnchorPoint = Vector2.new(0.5, 0.5)
	image.Position = UDim2.fromScale(0.5, 0.5)
	image.Size = UDim2.fromScale(0.64, 0.64)
	image.ScaleType = Enum.ScaleType.Fit
	image.ZIndex = 3
	image.Parent = hit
	local name = Instance.new("TextLabel")
	name.Name = "Name"
	name.BackgroundTransparency = 1
	name.AnchorPoint = Vector2.new(0.5, 0.5)
	name.Position = UDim2.fromScale(0.5, 0.5)
	name.Size = UDim2.fromScale(0.8, 0.6)
	name.TextScaled = true
	name.TextWrapped = true
	name.Font = Enum.Font.BuilderSansBold
	name.TextColor3 = Color3.fromHex(Tokens.color.cellText)
	name.ZIndex = 3
	name.Parent = hit
	local arrow = Instance.new("TextLabel")
	arrow.Font = Enum.Font.BuilderSansBold
	arrow.Name = "HoldMark"
	arrow.Text = "▲" -- i18n-ignore: mũi tên, không phải chữ
	arrow.TextScaled = true
	arrow.TextColor3 = WHITE
	arrow.BackgroundColor3 = OUTLINE
	arrow.Position = UDim2.fromOffset(-3, -7)
	arrow.Size = UDim2.fromOffset(22, 22)
	arrow.ZIndex = 4
	arrow.Parent = frame
	local arrowCorner = Instance.new("UICorner")
	arrowCorner.CornerRadius = UDim.new(0.5, 0)
	arrowCorner.Parent = arrow
	local arrowStroke = Instance.new("UIStroke")
	arrowStroke.Thickness = 2
	arrowStroke.Color = WHITE
	arrowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	arrowStroke.Parent = arrow

	return {
		frame = frame,
		hit = hit,
		set = function(view: Cell.View?, urgent: boolean)
			local asset = if view then view.image else nil
			local art = if view then view.atlasArt else nil
			if art then
				image.ImageContent = art.content
				image.ImageRectOffset = art.offset
				image.ImageRectSize = art.size
			else
				image.ImageRectOffset = Vector2.zero
				image.ImageRectSize = Vector2.zero
				image.Image = asset or ""
			end
			image.Visible = art ~= nil or asset ~= nil
			name.Visible = not image.Visible and view ~= nil
			name.Text = if view and view.nameKey then Text.get(view.nameKey) else ""
			stroke.Color = if urgent then ACCENT else OUTLINE
			stroke.Thickness = if urgent then 4 else 3
		end,
	}
end

function TouchController:Start()
	local player = Players.LocalPlayer :: Player
	local atBase = Place.role() == "base"

	local gui = Instance.new("ScreenGui")
	gui.Name = "Touch"
	gui.ResetOnSpawn = false
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 12
	-- ZIndex chỉ so giữa các anh em (chạy thử 22/12: để Global thì nền bảng dùng nhanh che hết các ô).
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- Vùng an toàn dưới thanh của Roblox và ngoài tai thỏ (đường kẻ an toàn của bản vẽ). Tọa độ AbsolutePosition
	-- của gui này cùng hệ với InputObject.Position (cùng nằm dưới thanh của Roblox).
	gui.IgnoreGuiInset = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.Enabled = false

	local uiScale = Instance.new("UIScale")
	uiScale.Parent = gui
	local function scale(): number
		return uiScale.Scale
	end
	-- Tỉ lệ theo chiều cao màn, co thêm khi đáy không đủ chỗ cho cụm giữa đáy (Util/TouchLayout, lỗi P1 22/12 màn
	-- 780 x 360), rồi báo khoảng trống ở đáy cho UI/Dock qua UI/Touch/Space.
	local function rescale()
		local camera = Workspace.CurrentCamera
		local height = if camera then camera.ViewportSize.Y else Config.designHeight
		local safeLeft = gui.AbsolutePosition.X
		local safeWidth = gui.AbsoluteSize.X
		if safeWidth <= 0 then
			uiScale.Scale = TouchLayout.heightScale(height, Config)
			return
		end
		local s = TouchLayout.clusterScale(height, safeWidth, Hud.dock.phoneWidth, Config.dockBand, Config)
		uiScale.Scale = s
		if gui.Enabled then
			Space.set(TouchLayout.freeBottom(safeLeft, safeLeft + safeWidth, s, Config.dockBand, Config))
		else
			Space.set(nil)
		end
	end

	local spots = Config.spots

	-- Cần di chuyển và chốt khóa chạy (bản vẽ 9b số 1, 2).
	local stickFrame = Instance.new("Frame")
	stickFrame.Name = "Stick"
	stickFrame.BackgroundColor3 = WHITE
	stickFrame.BackgroundTransparency = 0.88
	stickFrame.Active = true
	Widgets.place(stickFrame, spots.stick)
	stickFrame.Parent = gui
	local stickCorner = Instance.new("UICorner")
	stickCorner.CornerRadius = UDim.new(0.5, 0)
	stickCorner.Parent = stickFrame
	local stickStroke = Instance.new("UIStroke")
	stickStroke.Thickness = 3
	stickStroke.Color = WHITE
	stickStroke.Transparency = 0.55
	stickStroke.Parent = stickFrame
	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.fromScale(0.5, 0.5)
	knob.Size = UDim2.fromOffset(Config.stick.knob, Config.stick.knob)
	knob.BackgroundColor3 = WHITE
	knob.BackgroundTransparency = 0.45
	knob.Parent = stickFrame
	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(0.5, 0)
	knobCorner.Parent = knob
	local lockButton = Widgets.roundButton(gui, "SprintLock", spots.sprintLock, "run")
	lockButton.hit.Active = false -- chỉ là đích để đẩy núm tới, không bấm riêng

	local fire = Widgets.roundButton(gui, "Fire", spots.fire, "fire")
	local inspect = Widgets.roundButton(gui, "Inspect", spots.inspect, "")
	require(script.Parent.Parent.UI.InspectEye)(inspect.hit, WHITE, UDim.new(0.5, 0))
	local aim = Widgets.roundButton(gui, "Aim", spots.aim, "aim")
	local reload = Widgets.roundButton(gui, "Reload", spots.reload, "reload")
	local roll = Widgets.roundButton(gui, "Roll", spots.roll, "roll")
	local crouch = Widgets.roundButton(gui, "Crouch", spots.crouch, "crouch")
	local interact = Widgets.roundButton(gui, "Interact", spots.interact, "hand")
	local quick = quickButton(gui)
	-- Bản vẽ GĐ3.1-4: đang gục thì chỗ nút tương tác là nút đỏ ✕, giữ ~2 giây để bỏ cuộc (vòng chạy quanh nút).
	-- Chạy thử 23/12: ký tự ✕ không có trong font (hiện ô vuông) và nền nút mờ như các nút khác nên không thấy đỏ;
	-- giờ nền đỏ đặc, dấu ✕ vẽ bằng hai vạch trắng.
	local giveUp = Widgets.roundButton(gui, "GiveUp", spots.interact, "")
	giveUp.hit.BackgroundColor3 = Color3.fromHex(Style.buttonColors("danger").bottom)
	giveUp.hit.BackgroundTransparency = 0.05
	for _, angle in { 45, -45 } do
		local stroke = Instance.new("Frame")
		stroke.Name = "Cross"
		stroke.AnchorPoint = Vector2.new(0.5, 0.5)
		stroke.Position = UDim2.fromScale(0.5, 0.5)
		stroke.Size = UDim2.new(0.5, 0, 0, 5)
		stroke.Rotation = angle
		stroke.BackgroundColor3 = Color3.new(1, 1, 1)
		stroke.BorderSizePixel = 0
		stroke.ZIndex = 3
		stroke.Parent = giveUp.hit
		local strokeCorner = Instance.new("UICorner")
		strokeCorner.CornerRadius = UDim.new(0.5, 0)
		strokeCorner.Parent = stroke
	end
	giveUp.setVisible(false)
	local giveUpLabel = Instance.new("TextLabel")
	giveUpLabel.Name = "Label"
	giveUpLabel.BackgroundTransparency = 1
	giveUpLabel.AnchorPoint = Vector2.new(0.5, 0)
	giveUpLabel.Position = UDim2.new(0.5, 0, 1, 4)
	giveUpLabel.Size = UDim2.fromOffset(0, 16)
	giveUpLabel.AutomaticSize = Enum.AutomaticSize.X
	giveUpLabel.Font = Enum.Font.BuilderSansBold
	giveUpLabel.TextSize = 13
	giveUpLabel.TextColor3 = Color3.new(1, 1, 1)
	giveUpLabel.BackgroundColor3 = Color3.fromHex(Tokens.color.outline)
	giveUpLabel.BackgroundTransparency = 0.15
	giveUpLabel.BorderSizePixel = 0
	giveUpLabel.Parent = giveUp.frame

	-- Balo và đèn có vành ngoài (trọng lượng, pin): vành to hơn nút, cùng tâm.
	local function ringed(
		name: string,
		spot: Config.Spot,
		ringSize: number,
		iconName: string
	): (Widgets.RoundButton, Widgets.Ring, Frame)
		local holder = Instance.new("Frame")
		holder.Name = name .. "Ring"
		holder.BackgroundTransparency = 1
		Widgets.place(holder, spot, ringSize)
		holder.Parent = gui
		local ring = Widgets.ring(holder, "Ring", Config.ring.thickness)
		local button = Widgets.roundButton(gui, name, spot, iconName)
		return button, ring, holder
	end
	local bag, bagRing, bagHolder = ringed("Bag", spots.bag, Config.ring.bag, "bag")
	local light, lightRing, lightHolder = ringed("Light", spots.light, Config.ring.light, "bulb")

	-- Chữ cạnh nút: dùng nhanh và tương tác (mép phải chữ cách mép trái nút 8).
	local quickChip = Widgets.chip(quick.frame, "Chip")
	-- Bản vẽ 9b đặt nhãn ngang tâm nút, bên trái. Chạy thử lần 4: ở đó nhãn đè số máu của dải giữa đáy (dải nằm cao
	-- hơn bản vẽ khi màn thấp), nên nhãn lên góc trên trái nút: đáy nhãn ngang mép trên nút.
	quickChip.frame.AnchorPoint = Vector2.new(1, 1)
	quickChip.frame.Position = UDim2.fromOffset(-2, 4)
	local interactChip = Widgets.chip(interact.frame, "Chip")
	interactChip.frame.Position = UDim2.new(0, -6, 0.5, 0)

	local fan = HoldPicker.create(reload.frame, "AmmoFan", Config.reloadFan.cell, scale)
	local quickPanel = HoldPicker.create(quick.frame, "QuickPanel", Config.quickPanel.cell, scale)

	gui.Parent = player:WaitForChild("PlayerGui")

	-- Trạng thái xấu đang có (Remote StatusState, như StatusHudController).
	local statuses: { string } = {}
	Net.event("StatusState").OnClientEvent:Connect(function(list: any)
		table.clear(statuses)
		if type(list) ~= "table" then
			return
		end
		for _, entry in list do
			if type(entry) == "table" and Status.isStatus(entry.id) and not table.find(statuses, entry.id) then
				table.insert(statuses, entry.id)
			end
		end
	end)

	-- Nhắc bấm (ProximityPrompt): giao diện mặc định của Roblox luôn ẩn (kiểu Custom). Trên máy cảm ứng nút tương tác
	-- bấm thay; máy có bàn phím thì PromptController vẽ gợi ý theo bản vẽ.
	local shown: { ProximityPrompt } = {}
	local function styleOf(prompt: ProximityPrompt)
		prompt.Style = Enum.ProximityPromptStyle.Custom
	end
	local function restyleAll()
		for _, item in Workspace:GetDescendants() do
			if item:IsA("ProximityPrompt") then
				styleOf(item)
			end
		end
	end
	Workspace.DescendantAdded:Connect(function(item: Instance)
		if item:IsA("ProximityPrompt") then
			styleOf(item)
		end
	end)
	ProximityPromptService.PromptShown:Connect(function(prompt: ProximityPrompt)
		if not table.find(shown, prompt) then
			table.insert(shown, prompt)
		end
	end)
	ProximityPromptService.PromptHidden:Connect(function(prompt: ProximityPrompt)
		local index = table.find(shown, prompt)
		if index then
			table.remove(shown, index)
		end
	end)
	local function shownPrompt(): ProximityPrompt?
		for index = #shown, 1, -1 do
			local prompt = shown[index]
			if prompt.Parent and prompt.Enabled then
				return prompt
			end
		end
		return nil
	end

	-- Chữ việc sẽ làm của vật lục đồ đang nhắm (InteractController).
	local focusText: string? = nil
	local questFocus = false
	InteractController.onFocus(function(textKey: string?, args: { [string]: any }?)
		questFocus = textKey == "quest.hold"
		focusText = if textKey then Text.get(textKey, args) else nil
	end)

	-- Ẩn hay hiện từng nút.
	local function canUse(name: string): boolean
		return InputActions.isAvailable(name)
	end
	local currentPick: QuickPick.Pick? = nil
	local function refreshButtons()
		-- Bản vẽ 9g: đang mở bản đồ thì vẫn đi lại được nhưng không bắn, không ngắm, không dùng đồ.
		local downed = DownState.isDowned()
		local avatar = Players.LocalPlayer.Character
		local fight = not UIState.anyOpen()
			and not downed
			and not (avatar and avatar:GetAttribute(Attributes.InspectCode))
		fire.setVisible(fight and canUse("fire"))
		inspect.setVisible(fight and canUse("inspect"))
		aim.setVisible(fight and canUse("aim"))
		reload.setVisible(fight and canUse("reload"))
		roll.setVisible(not downed and canUse("roll"))
		bag.setVisible(canUse("bag"))
		bagHolder.Visible = canUse("bag")
		local lightShown = canUse("light") and not atBase -- bản vẽ 9d: căn cứ không có nút đèn
		light.setVisible(lightShown)
		lightHolder.Visible = lightShown
		quick.frame.Visible = fight and canUse("quick_use") and currentPick ~= nil
		giveUp.setVisible(downed)
		giveUpLabel.Text = Text.get("down.give_up")
		local reviveName = if downed then nil else DownState.reviveName()
		if downed then
			interact.setVisible(false)
			interactChip.set(nil)
		elseif reviveName then
			-- Bản vẽ GĐ3.1-4: đứng gần đồng đội gục thì nút tương tác thành nút giữ để cứu.
			interact.setVisible(true)
			interactChip.set(Text.get("down.hold", { name = reviveName }))
		else
			local prompt = shownPrompt()
			local lootFocus = canUse("interact") and focusText ~= nil
			interact.setVisible(lootFocus or prompt ~= nil)
			interactChip.set(if lootFocus then focusText elseif prompt then prompt.ActionText else nil)
		end
	end
	DownState.onChanged(function()
		refreshButtons()
	end)
	InputActions.onAvailableChanged(function()
		refreshButtons()
	end)

	local function refreshEnabled()
		local on = InputMode.touchOnly()
		-- Bản đồ toàn màn (bản vẽ 9g) không tắt cụm cảm ứng: cần di chuyển vẫn chạy, nút nào không dùng được thì
		-- ẩn theo InputActions.
		gui.Enabled = on and not UIState.anyOpenExcept(MODELESS)
		GuiService.TouchControlsEnabled = not on -- nút di chuyển và nút nhảy mặc định của Roblox
	end

	-- Cần di chuyển.
	local stickInput: InputObject? = nil
	local sprintLocked = false
	local function setSprint(value: boolean)
		if value ~= sprintLocked then
			sprintLocked = value
			InputActions.trigger("sprint", if value then "begin" else "end")
		end
	end
	local function updateStick(position: Vector3)
		local s = scale()
		local center = stickFrame.AbsolutePosition + stickFrame.AbsoluteSize / 2
		local radius = spots.stick.size / 2
		local read = TouchMath.stick(
			(position.X - center.X) / s,
			(position.Y - center.Y) / s,
			radius,
			sprintLocked,
			Config.stick
		)
		knob.Position = UDim2.new(0.5, read.knob.x, 0.5, read.knob.y)
		MovementController.setStick(Vector2.new(read.move.x, read.move.y))
		setSprint(read.sprint)
	end
	local function releaseStick()
		stickInput = nil
		knob.Position = UDim2.fromScale(0.5, 0.5)
		MovementController.setStick(nil)
		setSprint(false)
	end
	stickFrame.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch and stickInput == nil then
			stickInput = input
			updateStick(input.Position)
		end
	end)

	local function insideOf(button: GuiObject, position: Vector3): boolean
		local from, size = button.AbsolutePosition, button.AbsoluteSize
		return position.X >= from.X
			and position.X <= from.X + size.X
			and position.Y >= from.Y
			and position.Y <= from.Y + size.Y
	end

	-- Xoay camera: vuốt nửa phải màn ngoài các nút, hoặc kéo ngón trên nút bắn.
	local cameraInput: InputObject? = nil
	local cameraLast = Vector3.zero
	local fireInput: InputObject? = nil
	local fireLast = Vector3.zero
	local function turnBy(delta: Vector3)
		local s = scale()
		local k = Config.camera.degPerPixel / s
		CameraController.turn(delta.X * k, delta.Y * k)
	end
	-- Chạm bắt đầu trên một nút của cụm (kể cả nút bắn, đã tự xoay camera) không xoay camera (chạy thử lần 3: kéo
	-- trên bảng dùng nhanh và quạt đạn làm camera lật lên trời).
	local function onScreen(object: GuiObject): boolean
		local current: Instance? = object
		while current and current ~= gui do
			if current:IsA("GuiObject") and not current.Visible then
				return false
			end
			current = current.Parent
		end
		return current == gui
	end
	local function onAnyButton(position: Vector3): boolean
		for _, target in
			{
				fire.hit,
				aim.hit,
				inspect.hit,
				reload.hit,
				roll.hit,
				crouch.hit,
				interact.hit,
				giveUp.hit,
				quick.hit,
				bag.hit,
				light.hit,
			}
		do
			if onScreen(target) and insideOf(target, position) then
				return true
			end
		end
		return false
	end
	UserInputService.TouchStarted:Connect(function(input: InputObject, processed: boolean)
		if processed or cameraInput or not gui.Enabled or onAnyButton(input.Position) then
			return
		end
		local camera = Workspace.CurrentCamera
		if camera and input.Position.X >= camera.ViewportSize.X / 2 then
			cameraInput = input
			cameraLast = input.Position
		end
	end)

	-- Bắn: giữ để bắn (hành động "fire").
	fire.hit.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch and fireInput == nil then
			fireInput = input
			fireLast = input.Position
			InputActions.trigger("fire", "begin")
		end
	end)

	-- Ngắm: chạm bật, chạm tắt.
	inspect.hit.Activated:Connect(function()
		InputActions.trigger("inspect", "begin")
	end)
	aim.hit.Activated:Connect(function()
		InputActions.trigger("aim", if InputActions.isHolding("aim") then "end" else "begin")
	end)
	roll.hit.Activated:Connect(function()
		InputActions.trigger("roll", "begin")
	end)
	-- Ngồi: chạm để ngồi, chạm lại để đứng (bản vẽ NG-1).
	crouch.hit.Activated:Connect(function()
		InputActions.trigger("crouch", "begin")
	end)
	bag.hit.Activated:Connect(function()
		InputActions.trigger("bag", "begin")
	end)
	light.hit.Activated:Connect(function()
		InputActions.trigger("light", "begin")
	end)
	-- Cứu: chạm giữ nút tương tác, thả ra là dừng (máy chủ đếm 7 giây).
	local reviveInput: InputObject? = nil
	interact.hit.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch and reviveInput == nil and DownState.reviveName() then
			reviveInput = input
			DownState.revive(true)
		end
	end)
	-- Bỏ cuộc: chạm giữ nút đỏ, thả ra là dừng.
	local giveUpInput: InputObject? = nil
	giveUp.hit.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch and giveUpInput == nil then
			giveUpInput = input
			DownState.giveUpHold(true)
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input == reviveInput then
			reviveInput = nil
			DownState.revive(false)
		elseif input == giveUpInput then
			giveUpInput = nil
			DownState.giveUpHold(false)
		end
	end)
	local questTouch: InputObject? = nil
	local lastQuestTouch: InputObject? = nil
	interact.hit.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.Touch
			and questTouch == nil
			and reviveInput == nil
			and not DownState.reviveName()
			and questFocus
			and InputActions.trigger("interact", "begin")
		then
			questTouch = input
			lastQuestTouch = input
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input == questTouch then
			questTouch = nil
			InputActions.trigger("interact", "end")
		end
	end)
	interact.hit.Activated:Connect(function(input)
		if (input ~= nil and input == lastQuestTouch) or questFocus then
			return
		end
		if reviveInput ~= nil or DownState.reviveName() then
			return
		end
		if InputActions.isAvailable("interact") and focusText ~= nil then
			InputActions.trigger("interact", "begin")
			InputActions.trigger("interact", "end")
			return
		end
		local prompt = shownPrompt()
		if prompt then
			prompt:InputHoldBegin()
			task.delay(prompt.HoldDuration + 0.05, function()
				prompt:InputHoldEnd()
			end)
		end
	end)

	-- Giữ và kéo: thay đạn (quạt cấp đạn) và dùng nhanh (bảng các ngăn).
	local reloadHold: Hold? = nil
	local quickHold: Hold? = nil
	local ammoChoices: { CombatMath.AmmoOption } = {}

	local function openFan()
		local state = CombatController.state()
		local gun = gunDef(state)
		if gun == nil then
			return
		end
		local inv = InventoryController.get()
		ammoChoices = CombatMath.sortAmmo(
			CombatMath.ammoOptions(Inventory.carried(inv), Items.byId, gun.ammoType, state.magAmmo, state.mag)
		)
		if #ammoChoices == 0 then
			return
		end
		local f = Config.reloadFan
		local views: { Cell.View? } = {}
		for index, option in ammoChoices do
			local def = Items.byId[option.id]
			views[index] = {
				nameKey = if def then def.nameKey else nil,
				chip = option.tier,
				chipColors = tierColors(option.tier),
				count = InventoryController.countOf(option.id),
			}
		end
		fan.show(views, { points = TouchMath.fan(#ammoChoices, f.radius, f.fromDeg, f.toDeg), origin = "center" })
	end

	local function openQuickPanel()
		local inv, info = InventoryController.get()
		local p = Config.quickPanel
		local count = math.max(info.quick, 1)
		local points, width, height = TouchMath.grid(count, p.columns, p.cell, p.gap, p.padding)
		local views: { Cell.View? } = {}
		for slot = 1, count do
			views[slot] = BagScreen.viewOf(inv.quick[slot])
		end
		quickPanel.show(views, {
			points = points,
			origin = "topLeft",
			panel = { x = p.dx, y = -(p.dy + height), width = width, height = height },
		}, Text.get("touch.quick.panel_hint"))
	end

	reload.hit.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch and reloadHold == nil then
			reloadHold = { input = input, started = os.clock(), origin = input.Position, open = false }
		end
	end)
	quick.hit.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch and quickHold == nil then
			quickHold = { input = input, started = os.clock(), origin = input.Position, open = false }
		end
	end)

	local function holdWantsOpen(hold: Hold, position: Vector3): boolean
		if hold.open then
			return false
		end
		local moved = (position - hold.origin).Magnitude / scale()
		return moved >= Config.hold.dragPixels or os.clock() - hold.started >= Config.hold.seconds
	end

	local function useQuick(slot: number)
		InputActions.trigger("quick_use", "begin", BagView.quickKey(slot))
	end

	UserInputService.TouchMoved:Connect(function(input: InputObject)
		if input == stickInput then
			updateStick(input.Position)
		elseif input == cameraInput then
			turnBy(input.Position - cameraLast)
			cameraLast = input.Position
		elseif input == fireInput then
			turnBy(input.Position - fireLast)
			fireLast = input.Position
		elseif reloadHold and input == reloadHold.input then
			if holdWantsOpen(reloadHold, input.Position) then
				reloadHold.open = true
				openFan()
			end
			fan.hover(input.Position)
		elseif quickHold and input == quickHold.input then
			if holdWantsOpen(quickHold, input.Position) then
				quickHold.open = true
				openQuickPanel()
			end
			quickPanel.hover(input.Position)
		end
	end)

	UserInputService.TouchEnded:Connect(function(input: InputObject)
		if input == stickInput then
			releaseStick()
		end
		if input == cameraInput then
			cameraInput = nil
		end
		if input == fireInput then
			fireInput = nil
			InputActions.trigger("fire", "end")
		end
		local r = reloadHold
		if r and input == r.input then
			reloadHold = nil
			if r.open then
				local index = fan.hover(input.Position)
				fan.hide()
				local choice = if index then ammoChoices[index] else nil
				if choice then
					InputActions.trigger("reload", "begin", choice.tier)
				elseif insideOf(reload.hit, input.Position) then
					-- Thả lại trên nút: thay đạn như chạm (chạy thử 22/12: trước đây là hủy).
					InputActions.trigger("reload", "begin")
				end
			else
				InputActions.trigger("reload", "begin")
			end
		end
		local q = quickHold
		if q and input == q.input then
			quickHold = nil
			if q.open then
				local index = quickPanel.hover(input.Position)
				quickPanel.hide()
				if index then
					useQuick(index)
				end
			elseif currentPick then
				useQuick(currentPick.slot)
			end
		end
	end)

	-- Thả hết khi màn bị ẩn (mở túi đồ...), để không kẹt nút đang giữ.
	local function releaseAll()
		if stickInput then
			releaseStick()
		end
		cameraInput = nil
		if fireInput then
			fireInput = nil
			InputActions.trigger("fire", "end")
		end
		reloadHold = nil
		quickHold = nil
		fan.hide()
		quickPanel.hide()
	end

	UIState.onChanged(function()
		refreshEnabled()
		refreshButtons()
		if not gui.Enabled then
			releaseAll()
		elseif UIState.anyOpen() then
			-- Màn không tắt cụm (bản đồ): nhả bắn và các bảng giữ, cần di chuyển giữ nguyên.
			if fireInput then
				fireInput = nil
				InputActions.trigger("fire", "end")
			end
			reloadHold = nil
			quickHold = nil
			fan.hide()
			quickPanel.hide()
		end
	end)
	InputMode.onChanged(function()
		refreshEnabled()
		restyleAll()
		if not gui.Enabled then
			releaseAll()
		end
	end)

	local function busyNow(): boolean
		local character = player.Character
		return character ~= nil and character:GetAttribute("Busy") ~= nil
	end

	-- Món đang cần nhất cho nút dùng nhanh.
	local function refreshQuick()
		local character = player.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		local inv, info = InventoryController.get()
		local healthMax = if humanoid then math.max(humanoid.MaxHealth, 1) else CombatConfig.maxHealth
		local pick = QuickPick.pick(inv.quick, info.quick, Items.byId, {
			statuses = statuses,
			health = if humanoid then humanoid.Health / healthMax else 1,
			hunger = attribute(character, "Hunger", SurvivalConfig.max) / SurvivalConfig.max,
			thirst = attribute(character, "Thirst", SurvivalConfig.max) / SurvivalConfig.max,
		}, Config.quickPick)
		currentPick = pick
		if pick then
			quick.set(BagScreen.viewOf(inv.quick[pick.slot]), pick.urgent)
			local reason = pick.reason
			local chipText: string? = nil
			if reason == "cure" then
				local key = `touch.quick.cure.{pick.status}`
				chipText = if Strings[key] then Text.get(key) else Text.get("touch.quick.cure")
			elseif reason then
				chipText = Text.get(`touch.quick.{reason}`)
			end
			-- Bản vẽ 9e: lúc bảng tiến độ hiện thì chữ gợi ý ẩn đi, nhường chỗ cho nút hủy.
			quickChip.set(if busyNow() then nil else chipText, pick.urgent)
		else
			quick.set(nil, false)
			quickChip.set(nil)
		end
	end
	InventoryController.onChanged(refreshQuick)
	local function watchBusy(character: Model)
		character:GetAttributeChangedSignal("Busy"):Connect(refreshQuick)
	end
	if player.Character then
		watchBusy(player.Character)
	end
	player.CharacterAdded:Connect(watchBusy)
	Text.onLanguageChanged(refreshQuick)

	-- Hỗ trợ ngắm: kéo camera nhẹ về địch gần tâm khi đang ngắm (chỉ địch, chỉ thấy được).
	local function aimAssist(dt: number)
		local camera = Workspace.CurrentCamera
		local folder = Workspace:FindFirstChild(ENEMY_FOLDER)
		local character = player.Character
		if camera == nil or folder == nil or character == nil then
			return
		end
		local s = scale()
		local center = camera.ViewportSize / 2
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { character }
		local targets: { TouchMath.Point } = {}
		for _, model in folder:GetChildren() do
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			local part = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
			if humanoid and humanoid.Health > 0 and part and part:IsA("BasePart") then
				local offset = part.Position - camera.CFrame.Position
				if offset.Magnitude <= Config.aimAssist.range then
					local screen, visible = camera:WorldToViewportPoint(part.Position)
					if visible then
						local hit = Workspace:Raycast(camera.CFrame.Position, offset, params)
						if hit == nil or hit.Instance:IsDescendantOf(model) then
							table.insert(targets, { x = (screen.X - center.X) / s, y = (screen.Y - center.Y) / s })
						end
					end
				end
			end
		end
		local dx, dy = TouchMath.aimPull(targets, Config.aimAssist.radius, Config.aimAssist.rate, dt)
		if dx ~= 0 or dy ~= 0 then
			-- Điểm ảnh (ở tỉ lệ 1) sang độ theo góc nhìn dọc của camera.
			local degPerPixel = camera.FieldOfView / camera.ViewportSize.Y * s
			CameraController.turn(dx * degPerPixel, dy * degPerPixel)
		end
	end

	local quickElapsed = 0
	RunService.RenderStepped:Connect(function(dt: number)
		if not gui.Enabled then
			return
		end
		local status = MovementController.status()
		local character = player.Character
		if DownState.isDowned() then
			local held = DownState.giveUpProgress()
			giveUp.setSweep(if held > 0 then held else nil)
		end

		-- Lăn né: kim quét lúc chờ, dấu cấm khi gãy xương.
		roll.setBlocked(status.rollBlocked)
		roll.setState(if status.rollBlocked then "disabled" else "normal")
		roll.setSweep(if status.rollWait > 0 and not status.rollBlocked then status.rollReady else nil)

		-- Ngồi: sáng khi đang ngồi. Ở căn cứ chỉ hiện trong khu tập bắn (cùng điều kiện với cầm súng), hoặc khi đang
		-- ngồi để còn đứng lên được.
		local crouching = MovementController.isCrouching()
		crouch.setVisible(
			not UIState.anyOpen()
				and not DownState.isDowned()
				and not (character and character:GetAttribute(Attributes.InspectCode))
				and (InputActions.isAvailable("weapon") or crouching)
		)
		crouch.setState(if crouching then "on" else "normal")

		-- Khóa chạy: sáng khi đang chạy; mờ khi hết thể lực hay gãy xương.
		local noSprint = status.exhausted
			or (character ~= nil and character:GetAttribute(Attributes.StatusNoSprint) == true)
		lockButton.setState(if noSprint then "disabled" elseif sprintLocked then "on" else "normal")

		aim.setState(if InputActions.isHolding("aim") then "on" else "normal")
		fire.setState(if InputActions.isHolding("fire") then "on" else "normal")

		-- Vành trọng lượng của balo: đỏ khi quá sức mang.
		local load = if status.capacity > 0 then status.weight / status.capacity else 0
		bagRing.set(load, if load > 1 then ACCENT else RING_COLOR)

		-- Vành pin của đèn, nút sáng khi đèn bật.
		local source = if character
			then Light.activeSource(
				InventoryController.get(),
				character:GetAttribute(Attributes.Held),
				character:GetAttribute(Attributes.HeldItem),
				Items.byId
			)
			else nil
		if source then
			lightRing.set(Light.fraction(source.stack.durability, source.stack.maxDurability or source.def.durability))
			light.setState(if character and character:GetAttribute(Attributes.LightOn) == true then "on" else "normal")
		end

		-- Cấp đạn đang trong băng trên nút thay đạn.
		local weapon = CombatController.state()
		local inMag = if (weapon.mag or 0) > 0 then rankOf(weapon.magAmmo) else rankOf(weapon.ammo)
		reload.setBadge(if inMag then Text.number(inMag) else nil, if inMag then tierColor(inMag) else nil)

		-- Giữ đủ lâu thì mở bảng dù ngón chưa kéo.
		local r = reloadHold
		if r and holdWantsOpen(r, r.input.Position) then
			r.open = true
			openFan()
		end
		local q = quickHold
		if q and holdWantsOpen(q, q.input.Position) then
			q.open = true
			openQuickPanel()
		end

		quickElapsed += dt
		if quickElapsed >= 0.2 then
			quickElapsed = 0
			refreshQuick()
			refreshButtons()
		end

		if InputActions.isHolding("aim") then
			aimAssist(dt)
		end
	end)

	local camera = Workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end
	Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		local current = Workspace.CurrentCamera
		if current then
			current:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
		end
		rescale()
	end)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(rescale)
	gui:GetPropertyChangedSignal("AbsolutePosition"):Connect(rescale)
	gui:GetPropertyChangedSignal("Enabled"):Connect(rescale)
	rescale()
	refreshQuick()
	refreshButtons()
	refreshEnabled()
	restyleAll()
end

return TouchController
