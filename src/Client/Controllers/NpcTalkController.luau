--!strict
-- Phím F ở NPC chỉ hiện khi người chơi đứng trước quầy và camera nhìn vào NPC (D-211, luật ở Shared/Systems/NpcTalk).
-- Nhắc bấm do hệ của từng NPC tạo (cửa hàng, chữa trị, khởi đầu, chủ quán). Ở đây chỉ chỉnh khoảng hiện của nhắc đó trên
-- máy người chơi: không đủ điều kiện thì đặt 0. Không đụng `Enabled`, vì các hệ kia dùng nó lúc mở bảng.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local BaseMarkers = require(ReplicatedStorage.Shared.Contracts.BaseMarkers)
local Npcs = require(ReplicatedStorage.Shared.Config.Npcs)
local NpcTalk = require(ReplicatedStorage.Shared.Systems.NpcTalk)

local NpcTalkController = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local Attr = BaseMarkers.Attributes

local function vec(v: Vector3): NpcTalk.Vec
	return { x = v.X, y = v.Y, z = v.Z }
end

local function step()
	local camera = Workspace.CurrentCamera
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if camera == nil or root == nil or not root:IsA("BasePart") then
		return
	end
	local person = vec(root.Position)
	local eye, look = vec(camera.CFrame.Position), vec(camera.CFrame.LookVector)
	for _, marker in CollectionService:GetTagged(BaseMarkers.Tags.Label) do
		local range = NpcTalk.range(marker:GetAttribute(Attr.TalkRange), 0)
		if range == 0 or not marker:IsA("BasePart") then
			continue
		end
		local prompt = marker:FindFirstChildWhichIsA("ProximityPrompt")
		if prompt == nil then
			continue
		end
		local at = vec(marker.Position)
		local yaw = marker:GetAttribute(Attr.FaceYaw)
		local ready = NpcTalk.inFront(at, if type(yaw) == "number" then yaw else 0, person)
			and NpcTalk.lookingAt(eye, look, at, prompt.MaxActivationDistance > 0)
		local distance = if ready then range else 0
		if prompt.MaxActivationDistance ~= distance then
			prompt.MaxActivationDistance = distance
		end
	end
end

function NpcTalkController:Start()
	task.spawn(function()
		while true do
			step()
			task.wait(Npcs.talk.checkEvery)
		end
	end)
end

return NpcTalkController
