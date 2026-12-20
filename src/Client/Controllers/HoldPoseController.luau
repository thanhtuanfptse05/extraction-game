--!strict
-- Tư thế cầm món trên tay (phiếu GĐ1.3 mục 8): đang cầm súng, dao hay đèn thì tay phải giơ ra trước, để món chĩa
-- theo hướng nhân vật thay vì buông dọc người. Máy người chơi chạy hoạt ảnh trên nhân vật của mình; Roblox tự gửi
-- hoạt ảnh đó cho người khác. Hoạt ảnh là thông số tạm (Config/Combat.holdPose) tới khi có hoạt ảnh riêng.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Combat)
local Log = require(ReplicatedStorage.Shared.Util.Log)

local HoldPoseController = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local function watch(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid == nil or not humanoid:IsA("Humanoid") then
		return
	end
	local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:WaitForChild("Animator", 10)
	if animator == nil or not animator:IsA("Animator") then
		return
	end
	local animation = Instance.new("Animation")
	animation.AnimationId = Config.holdPose.animation
	local track: AnimationTrack? = nil
	local failed = false

	local function update()
		local held = character:GetAttribute(Attributes.Held)
		local holding = type(held) == "string" and held ~= ""
		if holding and track == nil and not failed then
			local ok, result = pcall(function(): AnimationTrack
				return animator:LoadAnimation(animation)
			end)
			if ok then
				result.Priority = Enum.AnimationPriority.Action
				result.Looped = true
				track = result
			else
				failed = true
				Log.warn(`không nạp được hoạt ảnh cầm món: {result}`)
			end
		end
		local current = track
		if current == nil then
			return
		end
		if holding and not current.IsPlaying then
			current:Play(Config.holdPose.fade)
		elseif not holding and current.IsPlaying then
			current:Stop(Config.holdPose.fade)
		end
	end

	character:GetAttributeChangedSignal(Attributes.Held):Connect(update)
	update()
end

function HoldPoseController:Start()
	local player = Players.LocalPlayer
	player.CharacterAdded:Connect(function(character: Model)
		task.spawn(watch, character)
	end)
	if player.Character then
		task.spawn(watch, player.Character)
	end
end

return HoldPoseController
