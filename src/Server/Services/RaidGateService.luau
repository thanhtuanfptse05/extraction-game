--!strict
-- Cổng vào trận ở place căn cứ (đợt 2 của phiếu GĐ0.5): bấm nhắc của cổng thì vào trận một mình,
-- mỗi trận một server riêng. Cổng là mọi ProximityPrompt có tag Config.gate.tag (GĐ0: khối xám của
-- BaseMapService; GĐ2: cổng thật của căn cứ chỉ cần mang tag này).
-- Server không tin client: kiểm hồ sơ đã tải, khoảng cách tới cổng, không đang chuyển.
-- Tổ đội, chọn map, mức độ: GĐ3.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Places)
local Log = require(ReplicatedStorage.Shared.Util.Log)

local DataService = require(script.Parent.DataService)
local PlaceService = require(script.Parent.PlaceService)

local RaidGateService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local function gatePosition(prompt: ProximityPrompt): Vector3?
	local parent = prompt.Parent
	if parent and parent:IsA("BasePart") then
		return parent.Position
	elseif parent and parent:IsA("Attachment") then
		return parent.WorldPosition
	elseif parent and parent:IsA("Model") then
		return parent:GetPivot().Position
	end
	return nil
end

local function onTriggered(prompt: ProximityPrompt, player: Player)
	if DataService.get(player) == nil or PlaceService.isSending(player) then
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local gate = gatePosition(prompt)
	if root == nil or not root:IsA("BasePart") or gate == nil then
		return
	end
	local distance = (root.Position - gate).Magnitude
	if distance > prompt.MaxActivationDistance + Config.gate.serverSlack then
		Log.warn(`{player.Name}: bấm cổng vào trận từ xa {math.floor(distance)} stud, bỏ qua`)
		return
	end
	if PlaceService.send(player, "raid", { reserved = true }) then
		Log.info(`{player.Name}: vào trận từ căn cứ`)
	end
end

local function watch(instance: Instance)
	if not instance:IsA("ProximityPrompt") then
		return
	end
	local prompt = instance
	prompt.Triggered:Connect(function(player: Player)
		onTriggered(prompt, player)
	end)
end

function RaidGateService:Start()
	for _, instance in CollectionService:GetTagged(Config.gate.tag) do
		watch(instance)
	end
	CollectionService:GetInstanceAddedSignal(Config.gate.tag):Connect(watch)
end

return RaidGateService
