--!strict
-- Lục rương, xác và nhặt đồ dưới đất phía máy người chơi (kế hoạch A6).
--   * Viền sáng quanh vật chứa chỉ hiện khi vật nằm trong vùng nhìn rõ và không bị che (D-009).
--   * Đứng gần, quay về phía vật: hiện gợi ý phím F. Bấm F: server bắt đầu mở (1,5 giây) hoặc nhặt ngay.
--   * Thanh tiến trình dưới tâm ngắm khi đang lục hoặc dùng đồ.

local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Net = require(ReplicatedStorage.Shared.Util.Net)

local CameraController = require(script.Parent.CameraController)
local VisionController = require(script.Parent.VisionController)
local ProgressHud = require(script.Parent.Parent.UI.ProgressHud)
local Theme = require(script.Parent.Parent.UI.Theme)
local UIState = require(script.Parent.Parent.UI.UIState)

local CONTAINER_TAG = "Container"
local GROUND_TAG = "GroundItem"
local INTERACT_KEY = Enum.KeyCode.F
local FACING_COS = math.cos(math.rad(60)) -- phải quay về phía vật trong khoảng này
local HIGHLIGHT_RANGE = 70

local InteractController = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local highlights: { [Instance]: Highlight } = {}
local focused: Instance? = nil

local function positionOf(target: Instance): Vector3?
	if target:IsA("BasePart") then
		return target.Position
	elseif target:IsA("Model") then
		return target:GetPivot().Position
	end
	return nil
end

-- Thân nhân vật còn sống; chết thì không lục, không nhặt, không hiện gợi ý.
local function rootPart(): BasePart?
	local player = Players.LocalPlayer
	local character = player and player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid == nil or humanoid.Health <= 0 then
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

-- Vật có thấy được (trong vùng nhìn rõ, không bị che) không.
local function visible(target: Instance, position: Vector3): boolean
	return not VisionController.isHidden(target) and VisionController.inClearZone(position)
end

local function update()
	local root = rootPart()
	local candidates: { Instance } = {}
	for _, target in CollectionService:GetTagged(CONTAINER_TAG) do
		table.insert(candidates, target)
	end
	for _, target in CollectionService:GetTagged(GROUND_TAG) do
		table.insert(candidates, target)
	end

	local best: Instance? = nil
	local bestScore = math.huge
	local look = CameraController.flatForward()
	for _, target in candidates do
		local position = positionOf(target)
		if position == nil or root == nil or isCorpseAlive(target) then
			if highlights[target] then
				highlights[target].Enabled = false
			end
			continue
		end
		local offset = Vector3.new(position.X - root.Position.X, 0, position.Z - root.Position.Z)
		local distance = offset.Magnitude
		local seen = distance <= HIGHLIGHT_RANGE and visible(target, position)
		if CollectionService:HasTag(target, CONTAINER_TAG) then
			local highlight = highlightFor(target)
			highlight.Enabled = seen
			highlight.OutlineColor = if target:GetAttribute("Looted") == true then Theme.textDim else Theme.orange
		end
		if seen and distance <= Config.interactRange then
			local facing = if distance < 2 then 1 else offset.Unit:Dot(look)
			if facing >= FACING_COS and distance < bestScore then
				best, bestScore = target, distance
			end
		end
	end
	focused = best
end

local function promptFor(target: Instance?): (string?, { [string]: any }?)
	if target == nil then
		return nil, nil
	end
	if CollectionService:HasTag(target, GROUND_TAG) then
		local id = target:GetAttribute("ItemId")
		local def = if type(id) == "string" then Items.byId[id] else nil
		return "interact.pick_up", { name = if def then def.nameKey else "" }
	end
	local titleKey = target:GetAttribute("TitleKey")
	return "interact.search", { name = if type(titleKey) == "string" then titleKey else "container.crate" }
end

function InteractController:Start()
	local player = Players.LocalPlayer :: Player
	local hud = ProgressHud.create(player:WaitForChild("PlayerGui"))
	local keyName = UserInputService:GetStringForKeyCode(INTERACT_KEY)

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

	ContextActionService:BindAction(
		"GameInteract",
		function(_: string, inputState: Enum.UserInputState): Enum.ContextActionResult
			if inputState ~= Enum.UserInputState.Begin or UIState.anyOpen() then
				return Enum.ContextActionResult.Pass
			end
			local target = focused
			if target then
				Net.event("Interact"):FireServer(target)
				return Enum.ContextActionResult.Sink
			end
			return Enum.ContextActionResult.Pass
		end,
		false,
		INTERACT_KEY
	)

	local elapsed = 0
	RunService.RenderStepped:Connect(function(dt: number)
		elapsed += dt
		if elapsed >= 0.1 then
			elapsed = 0
			update()
		end
		local textKey, args = promptFor(if UIState.anyOpen() then nil else focused)
		-- Tên trong gợi ý là khóa chuỗi: dịch trước khi ghép vào câu.
		if args and type(args.name) == "string" and args.name ~= "" then
			args = { name = require(ReplicatedStorage.Shared.Util.Text).get(args.name) }
		end
		hud.setPrompt(if textKey then keyName else nil, textKey, args)
		hud.tick()
	end)
end

return InteractController
