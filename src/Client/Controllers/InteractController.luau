--!strict
-- Lục rương, xác và rương đồ rơi phía máy người chơi (kế hoạch A6; GĐ1.1 đợt 2).
--   * Viền sáng quanh vật chứa chỉ hiện khi vật nằm trong vùng nhìn rõ và không bị che (D-009).
--   * Đứng gần, quay về phía vật: hiện gợi ý phím F. Bấm F: server bắt đầu mở (1,5 giây) hoặc mở ngay.
--   * Từ hai thứ lục được trở lên trước mặt: gợi ý thành danh sách cạnh tâm ngắm (bản vẽ GĐ1.6 bản 2b);
--     lăn chuột đổi dòng (camera không thu phóng lúc đó), F hoặc bấm một dòng để mở. Thứ tự: Shared/View/LootPick.
--   * Thanh tiến trình dưới tâm ngắm khi đang lục hoặc dùng đồ.
--   * Căn cứ (GĐ2.6 bản vẽ 3b khung 3): rương, hòm, giá trong phòng của người khác (thuộc tính RoomOwner khác mình)
--     không có viền, không có gợi ý. Server vẫn tự từ chối mở.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local RaidMap = require(ReplicatedStorage.Shared.Core.RaidMap)
local QuestZones = require(ReplicatedStorage.Shared.Systems.QuestZones)
local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local CrateLook = require(ReplicatedStorage.Shared.Core.CrateLook)
local LootPick = require(ReplicatedStorage.Shared.View.LootPick)
local InputActions = require(ReplicatedStorage.Shared.View.InputActions)
local KeyHint = require(ReplicatedStorage.Shared.View.KeyHint)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local CameraController = require(script.Parent.CameraController)
local VisionController = require(script.Parent.VisionController)
local HudSwap = require(script.Parent.Parent.UI.HudSwap)
local LootPicker = require(script.Parent.Parent.UI.LootPicker)
local ProgressHud = require(script.Parent.Parent.UI.ProgressHud)
local Theme = require(script.Parent.Parent.UI.Theme)
local UIState = require(script.Parent.Parent.UI.UIState)
local InputMode = require(script.Parent.Parent.UI.InputMode)

local CONTAINER_TAG = "Container"
local INTERACT_KEY = (Enum.KeyCode :: any)[KeyHint.inputFor("interact") or "F"] :: Enum.KeyCode -- chữ phím trong nhắc (Config/Keys)
local FACING_COS = math.cos(math.rad(60)) -- phải quay về phía vật trong khoảng này
local HIGHLIGHT_RANGE = 70

local InteractController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

export type Nearby = { target: Instance, titleKey: string }

local highlights: { [Instance]: Highlight } = {}
local focused: Instance? = nil
-- Thứ lục được trước mặt (theo thứ tự chọn) và mọi thứ lục được trong tầm (hàng thẻ của màn túi đồ).
local facingList: { Instance } = {}
local inRange: { Nearby } = {}
local selectedIndex = 0
-- Bảng giữ chặt, bỏ khi vật bị xóa: Roblox có thể thu gom vỏ Lua của Instance làm khóa yếu dù vật còn trong game,
-- làm mất id (luồng phòng riêng tìm ra khi chạy thử ngày 22/12).
local ids: { [Instance]: string } = {}
local nextId = 0

local function idOf(target: Instance): string
	local id = ids[target]
	if id == nil then
		nextId += 1
		id = tostring(nextId)
		ids[target] = id
		target.Destroying:Once(function()
			ids[target] = nil
		end)
	end
	return id
end

local function titleOf(target: Instance): string
	local titleKey = target:GetAttribute("TitleKey")
	return if type(titleKey) == "string" then titleKey else "container.crate"
end

-- Mọi thứ lục được trong tầm lục quanh nhân vật, thứ gần hướng nhìn trước (màn túi đồ đọc).
function InteractController.nearby(): { Nearby }
	return inRange
end

local function positionOf(target: Instance): Vector3?
	if target:IsA("BasePart") then
		return target.Position
	elseif target:IsA("Model") then
		return target:GetPivot().Position
	end
	return nil
end

-- Thân nhân vật còn đứng; chết hay gục (D-101) thì không lục, không nhặt, không hiện gợi ý.
local function rootPart(): BasePart?
	local player = Players.LocalPlayer
	local character = player and player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid == nil or humanoid.Health <= 0 then
		return nil
	end
	if (character :: Model):GetAttribute(Attributes.Downed) == true then
		return nil
	end
	local root = (character :: Model):FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function highlightFor(target: Instance): Highlight
	local existing = highlights[target]
	if existing then
		return existing
	end
	local highlight = Instance.new("Highlight")
	highlight.Name = "LootOutline"
	highlight.FillTransparency = 1
	highlight.OutlineColor = Theme.orange
	highlight.OutlineTransparency = 0.2
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Adornee = target
	highlight.Enabled = false
	highlight.Parent = target
	highlights[target] = highlight
	target.Destroying:Connect(function()
		highlights[target] = nil
	end)
	return highlight
end

local function isCorpseAlive(target: Instance): boolean
	if not target:IsA("Model") then
		return false
	end
	local humanoid = target:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

-- Vật trong phòng riêng của người khác (luồng phòng riêng gắn RoomOwner = userId chủ phòng).
local function othersRoom(target: Instance): boolean
	local owner = target:GetAttribute(Attributes.RoomOwner)
	return type(owner) == "number" and owner ~= 0 and owner ~= (Players.LocalPlayer :: Player).UserId
end

-- Vật có thấy được (trong vùng nhìn rõ, không bị che) không.
local function visible(target: Instance, position: Vector3): boolean
	return not VisionController.isHidden(target) and VisionController.inClearZone(position)
end

local function update()
	local root = rootPart()
	local look = CameraController.flatForward()
	local facingCandidates: { LootPick.Candidate } = {}
	local rangeCandidates: { LootPick.Candidate } = {}
	local byId: { [string]: Instance } = {}
	for _, target in CollectionService:GetTagged(CONTAINER_TAG) do
		local position = positionOf(target)
		if position == nil or root == nil or isCorpseAlive(target) or othersRoom(target) then
			if highlights[target] then
				highlights[target].Enabled = false
			end
			continue
		end
		local offset = Vector3.new(position.X - root.Position.X, 0, position.Z - root.Position.Z)
		local distance = offset.Magnitude
		local seen = distance <= HIGHLIGHT_RANGE and visible(target, position)
		if target:GetAttribute(CrateLook.LOOK) == nil then
			local highlight = highlightFor(target)
			highlight.Enabled = seen
			highlight.OutlineColor = if target:GetAttribute("Looted") == true then Theme.textDim else Theme.orange
			highlight.OutlineTransparency = 0.2
		elseif highlights[target] then
			highlights[target].Enabled = false -- hòm có mẫu đã mang viền màu cấp, chỉ hòm đang chọn mới thêm viền sáng
		end
		local level = math.abs(position.Y - root.Position.Y) <= Config.reachHeight -- server cũng kiểm (khác tầng)
		if seen and level and distance <= Config.interactRange then
			local id = idOf(target)
			byId[id] = target
			local candidate: LootPick.Candidate =
				{ id = id, position = { x = position.X, y = position.Y, z = position.Z } }
			table.insert(rangeCandidates, candidate)
			local facing = if distance < 2 then 1 else offset.Unit:Dot(look)
			if facing >= FACING_COS then
				table.insert(facingCandidates, candidate)
			end
		end
	end

	local from = if root
		then { x = root.Position.X, y = root.Position.Y, z = root.Position.Z }
		else { x = 0, y = 0, z = 0 }
	local lookPoint = { x = look.X, y = 0, z = look.Z }
	local previous = if selectedIndex > 0 and facingList[selectedIndex] then idOf(facingList[selectedIndex]) else nil
	local ordered = LootPick.order(facingCandidates, from, lookPoint, Config.interactRange, Config.lootPickAngleStep)
	facingList = {}
	for _, candidate in ordered do
		table.insert(facingList, byId[candidate.id])
	end
	selectedIndex = LootPick.keep(ordered, previous)
	focused = if selectedIndex > 0 then facingList[selectedIndex] else nil
	if focused then
		-- Thứ đang chọn sáng đậm hơn (bản vẽ 2b khung 1).
		local highlight = highlightFor(focused)
		highlight.Adornee = focused:FindFirstChild(CrateLook.MODEL) or focused
		highlight.Enabled = true
		highlight.OutlineTransparency = 0
		highlight.OutlineColor = Color3.new(1, 1, 1)
	end

	inRange = {}
	for _, candidate in LootPick.order(rangeCandidates, from, lookPoint, Config.interactRange, Config.lootPickAngleStep) do
		local target = byId[candidate.id]
		table.insert(inRange, { target = target, titleKey = titleOf(target) })
	end
end

local function promptFor(target: Instance?): (string?, { [string]: any }?)
	if target == nil then
		return nil, nil
	end
	return "interact.search", { name = titleOf(target) }
end

-- GĐ2.9: nút tương tác trên điện thoại cần biết chữ việc sẽ làm. Gọi cb(textKey, args) mỗi khi đổi; nil là không
-- nhắm vật nào. `args.name` đã dịch.
local focusListeners: { (string?, { [string]: any }?) -> () } = {}
local lastFocus: string? = nil

local function reportFocus(textKey: string?, args: { [string]: any }?)
	local signature = if textKey then `{textKey}|{if args then tostring(args.name) else ""}` else nil
	if signature == lastFocus then
		return
	end
	lastFocus = signature
	for _, callback in focusListeners do
		task.spawn(callback, textKey, args)
	end
end

function InteractController.onFocus(callback: (string?, { [string]: any }?) -> ())
	table.insert(focusListeners, callback)
end

function InteractController:Start()
	local player = Players.LocalPlayer :: Player
	local playerGui = player:WaitForChild("PlayerGui")
	local hud = HudSwap.wrap(function()
		return ProgressHud.create(playerGui)
	end, function(old)
		old.destroy()
	end)
	local picker = LootPicker.create(playerGui)
	local keyName = UserInputService:GetStringForKeyCode(INTERACT_KEY)

	-- Danh sách hiện khi từ hai thứ trở lên trước mặt và không có màn nào đang mở.
	local function pickerShown(): boolean
		return #facingList >= 2 and not UIState.anyOpen()
	end
	picker.onChosen(function(index: number)
		local target = facingList[index]
		if target and not UIState.anyOpen() then
			selectedIndex = index
			Net.event("Interact"):FireServer(target)
		end
	end)
	-- Lăn chuột đổi dòng; lúc danh sách hiện thì camera không thu phóng (CameraController hỏi hàm này).
	CameraController.setWheelBlocked(pickerShown)
	UserInputService.InputChanged:Connect(function(input: InputObject, processed: boolean)
		if processed or input.UserInputType ~= Enum.UserInputType.MouseWheel or not pickerShown() then
			return
		end
		local delta = if input.Position.Z > 0 then -1 else 1
		selectedIndex = LootPick.step(selectedIndex, #facingList, delta)
		focused = facingList[selectedIndex]
	end)

	Net.event("ActionProgress").OnClientEvent:Connect(function(action: any)
		if type(action) ~= "table" then
			hud.setAction(nil)
			return
		end
		hud.setAction({
			labelKey = tostring(action.labelKey),
			labelArgs = action.labelArgs,
			duration = tonumber(action.duration) or 1,
			startedAt = os.clock() - (tonumber(action.elapsed) or 0),
		})
	end)

	-- Hành động interact (GĐ2.8): F trên PC, nút tương tác trên điện thoại. Chỉ dùng được khi đang nhắm một vật và
	-- không mở màn nào (ProximityPrompt của xe, NPC, thang máy không đi qua đây).
	local canPlace = false
	local placing = false
	if Place.role() == "raid" then
		Net.event("QuestState").OnClientEvent:Connect(function(state)
			canPlace = state.canPlaceBeacon == true
		end)
		Net.event("QuestAction"):FireServer("sync")
	end
	local function insideZone(): boolean
		if not canPlace then
			return false
		end
		local root = rootPart()
		local map = RaidMap.get()
		local z = map.questZone
		return root ~= nil
			and z ~= nil
			and QuestZones.inside(root.Position.X, root.Position.Z, z, map.questZoneSize / 2)
	end
	InputActions.bind("interact", function(state)
		if state == "end" then
			if placing then
				placing = false
				Net.event("QuestZoneInteract"):FireServer(false)
			end
			return
		end
		if insideZone() and not UIState.anyOpen() then
			placing = true
			Net.event("QuestZoneInteract"):FireServer(true)
			return
		end
		local target = focused
		if target and not UIState.anyOpen() then
			Net.event("Interact"):FireServer(target)
		end
	end)
	local function refreshAvailable()
		InputActions.setAvailable(
			"interact",
			(if placing then insideZone() else focused ~= nil or insideZone()) and not UIState.anyOpen()
		)
	end
	UIState.onChanged(refreshAvailable)
	refreshAvailable()

	local elapsed = 0
	local lastSignature = ""
	Text.onLanguageChanged(function()
		lastSignature = "" -- dựng lại chữ của danh sách
	end)
	RunService.RenderStepped:Connect(function(dt: number)
		elapsed += dt
		if elapsed >= 0.1 then
			elapsed = 0
			update()
			refreshAvailable()
		end
		local showList = pickerShown()
		local textKey, args = promptFor(if UIState.anyOpen() or showList then nil else focused)
		if insideZone() and not UIState.anyOpen() then
			textKey = "quest.hold"
			args = nil
		end
		-- Tên trong gợi ý là khóa chuỗi: dịch trước khi ghép vào câu.
		if args and type(args.name) == "string" and args.name ~= "" then
			args = { name = Text.get(args.name) }
		end
		-- Máy chỉ có cảm ứng: chữ việc sẽ làm nằm cạnh nút tương tác (GĐ2.9), không hiện gợi ý dưới tâm ngắm.
		local touch = InputMode.touchOnly()
		hud.setPrompt(if textKey and not touch then keyName else nil, if touch then nil else textKey, args)
		reportFocus(textKey, args)
		-- Chỉ dựng lại danh sách khi đổi thứ trong danh sách hay dòng đang chọn.
		local signature = ""
		if showList then
			for _, target in facingList do
				signature ..= idOf(target) .. ","
			end
			signature ..= `#{selectedIndex}`
		end
		if signature ~= lastSignature then
			lastSignature = signature
			if showList then
				local rows: { LootPicker.Row } = {}
				for _, target in facingList do
					table.insert(rows, { titleKey = titleOf(target) })
				end
				picker.set(rows, selectedIndex)
			else
				picker.hide()
			end
		end
		hud.tick()
	end)
end

return InteractController
