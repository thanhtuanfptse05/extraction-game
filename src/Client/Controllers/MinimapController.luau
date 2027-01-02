--!strict
-- Bản đồ nhỏ góc trên phải và bản đồ toàn màn ở cả hai place (kế hoạch A7, D-010; bản vẽ GĐ1.6-9a, 9b, 9d, 9f, 9g).
-- Hình tĩnh do place cấp (Shared/View/MinimapShapes): place trận lấy bảng map đang dùng (Shared/Core/RaidMap), căn cứ lấy các
-- khối khu mang tag
-- BaseZone (Contracts/BaseMarkers), nên sảnh dựng lại không phải sửa file này.
-- Bản đồ toàn màn: mở bằng bấm hay chạm bản đồ nhỏ, hoặc hành động map (phím M). Đóng bằng nút ✕, map lần nữa, bấm
-- ra ngoài bảng; tự đóng khi mở màn khác (túi đồ...) hay bị trúng đạn. Đang mở vẫn đi lại được; UIState "map" chặn
-- bắn, ngắm, dùng đồ, thay đạn, tương tác (các controller đó không nhận khi có màn mở) và nhả chuột để bấm.
-- Bản đồ nhỏ trong trận có chấm đỏ cho địch đang thấy trên màn hình (D-025): trong khung nhìn và không bị che.
-- Trong phòng riêng không có bản đồ (HUD căn cứ ẩn ở đó).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local BaseMarkers = require(ReplicatedStorage.Shared.Contracts.BaseMarkers)
local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local InputActions = require(ReplicatedStorage.Shared.View.InputActions)
local MapRay = require(ReplicatedStorage.Shared.Core.MapRay)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local MinimapShapes = require(ReplicatedStorage.Shared.View.MinimapShapes)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local PvpMatch = require(ReplicatedStorage.Shared.Systems.PvpMatch)
local RaidLayout = require(ReplicatedStorage.Shared.Core.RaidLayout)
local RaidMaps = require(ReplicatedStorage.Shared.Config.RaidMaps)
local RaidMap = require(ReplicatedStorage.Shared.Core.RaidMap)
local HudSwap = require(script.Parent.Parent.UI.HudSwap)
local InputMode = require(script.Parent.Parent.UI.InputMode)
local MapScreen = require(script.Parent.Parent.UI.MapScreen)
local MateRoster = require(script.Parent.Parent.UI.MateRoster)
local Minimap = require(script.Parent.Parent.UI.Minimap)
local UIState = require(script.Parent.Parent.UI.UIState)

local MinimapController = {}

local SCREEN = "map" -- tên màn trong UIState; cụm cảm ứng giữ cần di chuyển khi chỉ màn này mở
local ENEMY_FOLDER = "Enemies" -- folder kẻ địch trong Workspace (EnemyService)
local FOE_SCAN = 0.15 -- giây giữa hai lần dò địch đang thấy
local BASE_MARGIN = 8 -- stud chừa quanh các khu trên bản đồ toàn màn của căn cứ

-- Các khối khu của sảnh, trong Workspace (bỏ khối nằm ngoài Workspace, ví dụ còn trong ReplicatedStorage).
local function zoneBlocks(): { MinimapShapes.Block }
	local blocks: { MinimapShapes.Block } = {}
	for _, instance in CollectionService:GetTagged(BaseMarkers.Tags.Zone) do
		if instance:IsA("BasePart") and instance:IsDescendantOf(workspace) then
			local _, yaw, _ = instance.CFrame:ToOrientation()
			local nameKey = instance:GetAttribute(BaseMarkers.Attributes.NameKey)
			table.insert(blocks, {
				x = instance.Position.X,
				z = instance.Position.Z,
				w = instance.Size.X,
				d = instance.Size.Z,
				turn = math.deg(yaw),
				nameKey = if type(nameKey) == "string" then nameKey else nil,
			})
		end
	end
	return blocks
end

-- Người gục chỉ chờ hoặc giữ bỏ cuộc (Tuán 23/12): không mở bản đồ toàn màn.
local function isDowned(character: Model?): boolean
	return character ~= nil and character:GetAttribute(Attributes.Downed) == true
end

local function inRoom(character: Model?): boolean
	local owner = if character then character:GetAttribute(Attributes.RoomOwner) else nil
	return type(owner) == "number" and owner ~= 0
end

-- Kẻ địch còn sống (lính, quái và người chơi tổ đội khác trong PvP, D-025), trong vùng bản đồ nhỏ quanh `center`,
-- nằm trong khung nhìn và không bị vật của map che.
local function seenFoes(character: Model, center: Vector3): { BasePart }
	local seen: { BasePart } = {}
	local folder = workspace:FindFirstChild(ENEMY_FOLDER)
	local camera = workspace.CurrentCamera
	if camera == nil then
		return seen
	end
	local eye = camera.CFrame.Position
	local reach = Hud.minimap.viewStuds / 2
	local exclude: { Instance } = { character }
	if folder then
		table.insert(exclude, folder)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	MapRay.apply(params)

	local function checkModel(model: Model)
		local root = model:FindFirstChild("HumanoidRootPart")
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		if root == nil or not root:IsA("BasePart") or humanoid == nil or humanoid.Health <= 0 then
			return
		end
		local away = root.Position - center
		if away.X * away.X + away.Z * away.Z > reach * reach then
			return
		end
		-- Thấy đầu hoặc thân là thấy (địch núp sau vật thấp vẫn ló đầu).
		local head = model:FindFirstChild("Head")
		local parts: { BasePart } = if head and head:IsA("BasePart") then { head, root } else { root }
		for _, part in parts do
			local _, onScreen = camera:WorldToViewportPoint(part.Position)
			if onScreen and workspace:Raycast(eye, part.Position - eye, params) == nil then
				table.insert(seen, root)
				break
			end
		end
	end

	if folder then
		for _, model in folder:GetChildren() do
			if model:IsA("Model") then
				checkModel(model)
			end
		end
	end

	-- GĐ7.2 (D-025): trong PvP, người chơi tổ đội khác đang thấy trực tiếp trên màn hình cũng hiện chấm đỏ.
	if ReplicatedStorage:GetAttribute(Attributes.RaidMode) == "pvp" then
		local me = Players.LocalPlayer
		local mates: { [Player]: boolean } = {}
		for _, mate in MateRoster.get() do
			mates[mate] = true
		end
		for _, other in Players:GetPlayers() do
			if other ~= me and not mates[other] and other.Character then
				table.insert(exclude, other.Character)
			end
		end
		params.FilterDescendantsInstances = exclude
		for _, other in Players:GetPlayers() do
			if other ~= me and not mates[other] and other.Character then
				checkModel(other.Character)
			end
		end
	end
	return seen
end

function MinimapController:Start()
	local player = Players.LocalPlayer :: Player
	local playerGui = player:WaitForChild("PlayerGui")
	local map = HudSwap.wrap(function()
		return Minimap.create(playerGui)
	end, function(old)
		old.destroy()
	end)
	local screen = MapScreen.create(playerGui)
	local isBase = Place.role() == "base"

	local shapes: { MinimapShapes.Shape } = {}
	local detail: { MinimapShapes.Shape } = {}
	local bounds: MinimapShapes.Bounds
	local subtitleKey: string? = nil
	if isBase then
		bounds = MinimapShapes.bounds({}, 0)
		-- Khu có thể tới sau (sảnh dựng lúc chạy, nhân bản chậm): vẽ lại khi có khối khu mới hay mất khối.
		local pending = false
		local function redraw()
			if pending then
				return
			end
			pending = true
			task.defer(function()
				pending = false
				shapes = MinimapShapes.fromZones(zoneBlocks())
				bounds = MinimapShapes.bounds(shapes, BASE_MARGIN)
				map.setShapes(shapes)
			end)
		end
		CollectionService:GetInstanceAddedSignal(BaseMarkers.Tags.Zone):Connect(redraw)
		CollectionService:GetInstanceRemovedSignal(BaseMarkers.Tags.Zone):Connect(redraw)
		redraw()
	else
		local layout = RaidMap.get()
		local needsZone = false
		-- Trận: bản đồ toàn màn thấy cả khung map (map xám: vuông quanh gốc; MAP08: khung trong bảng map).
		bounds = RaidLayout.bounds(layout)
		subtitleKey = layout.subtitleKey
		detail = MinimapShapes.detail(layout)
		-- Map ghép điểm rút theo điểm vào: server ghi điểm vào của trận lên ReplicatedStorage, mỗi trận vẽ lại để
		-- chỉ thấy các điểm rút đang mở. Riêng PvP (D-023) chỉ vẽ đúng điểm rút riêng của tổ đội người chơi.
		local function redraw()
			local spawn = ReplicatedStorage:GetAttribute(RaidMaps.spawnAttribute)
			local pvpIndices = PvpMatch.decodeIndices(playerGui:GetAttribute(Attributes.PvpExtractIndices))
			shapes = MinimapShapes.fromRaidMap(
				layout,
				if type(spawn) == "number" then spawn else nil,
				needsZone,
				if ReplicatedStorage:GetAttribute(Attributes.RaidMode) == "pvp" then pvpIndices else nil
			)
			map.setShapes(shapes)
			-- Vé trận có thể đến khi bản đồ lớn đã mở.
			if screen.isOpen() then
				screen.open("raid", shapes, bounds, subtitleKey, detail)
			end
		end
		Net.event("QuestState").OnClientEvent:Connect(function(state)
			if needsZone ~= state.needsZone then
				needsZone = state.needsZone == true
				redraw()
			end
		end)
		Net.event("QuestAction"):FireServer("sync")
		ReplicatedStorage:GetAttributeChangedSignal(RaidMaps.spawnAttribute):Connect(redraw)
		ReplicatedStorage:GetAttributeChangedSignal(Attributes.RaidMode):Connect(redraw)
		playerGui:GetAttributeChangedSignal(Attributes.PvpExtractIndices):Connect(redraw)
		redraw()
	end

	local function close()
		if screen.isOpen() then
			screen.close()
			UIState.set(SCREEN, false)
		end
	end
	local function allowed(): boolean
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		return humanoid ~= nil and humanoid.Health > 0 and not inRoom(character) and not isDowned(character)
	end
	local function toggle()
		if screen.isOpen() then
			close()
		elseif allowed() and not UIState.anyOpenExcept({ SCREEN }) then
			screen.open(if isBase then "base" else "raid", shapes, bounds, subtitleKey, detail)
			UIState.set(SCREEN, true)
		end
	end

	map.onClick(toggle)
	screen.onCloseRequest(close)
	-- Máy đổi giữa bàn phím và cảm ứng: đóng rồi dựng lại theo cỡ của kiểu mới (như HUD, UI/HudSwap).
	InputMode.onChanged(function()
		close()
		screen.destroy()
		screen = MapScreen.create(playerGui)
		screen.onCloseRequest(close)
	end)
	InputActions.bind("map", function(state: InputActions.State)
		if state == "begin" then
			toggle()
		end
	end)
	-- Mở màn khác (túi đồ, lục đồ...) thì bản đồ tự đóng.
	UIState.onChanged(function()
		if screen.isOpen() and UIState.anyOpenExcept({ SCREEN }) then
			close()
		end
	end)

	local lastHealth: number? = nil
	local function watchCharacter(character: Model)
		close()
		local humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid == nil or not humanoid:IsA("Humanoid") then
			return
		end
		lastHealth = humanoid.Health
		-- Trúng đạn (máu giảm) thì bản đồ tự đóng.
		humanoid.HealthChanged:Connect(function(health: number)
			if lastHealth and health < lastHealth then
				close()
			end
			lastHealth = health
		end)
		humanoid.Died:Connect(close)
	end
	if player.Character then
		task.spawn(watchCharacter, player.Character)
	end
	player.CharacterAdded:Connect(watchCharacter)

	-- Đồng đội còn trong trận (sống hay gục, UI/MateRoster): chấm xanh lam (bản vẽ GĐ3.1-3 mục 3).
	local matePoints: { Minimap.Point } = {}
	local function updateMates()
		table.clear(matePoints)
		for _, other in MateRoster.get() do
			local model = if other.Parent then other.Character else nil
			local mateRoot = model and model:FindFirstChild("HumanoidRootPart")
			if mateRoot and mateRoot:IsA("BasePart") then
				table.insert(matePoints, { x = mateRoot.Position.X, z = mateRoot.Position.Z })
			end
		end
		map.setMates(matePoints)
		if screen.isOpen() then
			screen.setMates(matePoints)
		end
	end

	local foes: { BasePart } = {}
	local foePoints: { Minimap.Point } = {}
	local lastScan = 0
	local function updateFoes(character: Model, center: Vector3)
		local now = os.clock()
		if now - lastScan >= FOE_SCAN then
			lastScan = now
			foes = seenFoes(character, center)
		end
		table.clear(foePoints)
		for _, root in foes do
			if root.Parent then
				table.insert(foePoints, { x = root.Position.X, z = root.Position.Z })
			end
		end
		map.setFoes(foePoints)
	end

	local wasRoom = false
	local wasOff = false
	RunService.RenderStepped:Connect(function()
		local character = player.Character
		local room = inRoom(character)
		if room ~= wasRoom then
			wasRoom = room
			map.setVisible(not room)
		end
		local off = room or isDowned(character)
		if off ~= wasOff then
			wasOff = off
			InputActions.setAvailable("map", not off)
			if off then
				close()
			end
		end
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if character == nil or root == nil or not root:IsA("BasePart") or humanoid == nil or humanoid.Health <= 0 then
			map.setPlayer(nil, nil, nil, nil)
			map.setFoes({})
			map.setMates({})
			screen.setPlayer(nil, nil, nil, nil)
			return
		end
		local camera = workspace.CurrentCamera
		local look = if camera then camera.CFrame.LookVector else root.CFrame.LookVector
		map.setPlayer(root.Position.X, root.Position.Z, look.X, look.Z)
		if screen.isOpen() then
			screen.setPlayer(root.Position.X, root.Position.Z, look.X, look.Z)
		end
		updateMates()
		if not isBase then
			updateFoes(character, root.Position)
		end
	end)
end

return MinimapController
