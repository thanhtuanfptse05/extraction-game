--!strict
-- Khung Âm thanh 4 kênh chuẩn GĐ6.3 (D-026, D-061, CX-025): sfx, ambient, ui, music.
-- Nối trực tiếp 4 SoundGroup trong SoundService với 4 thanh âm lượng của màn Cài đặt.
-- ID tệp âm thanh nằm trong Config/Audio.luau (hiện để "" TẠM, điền rbxassetid:// là phát ngay).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local AudioConfig = require(ReplicatedStorage.Shared.Config.Audio)

local AudioController = {}

-- Khóa là tên kênh trong AudioConfig.channels.
local groups: { [string]: SoundGroup } = {}

local function ensureGroups()
	for _, channel in AudioConfig.channels do
		if not groups[channel] then
			local existing = SoundService:FindFirstChild(`Group_{channel}`)
			if existing and existing:IsA("SoundGroup") then
				groups[channel] = existing
			else
				local sg = Instance.new("SoundGroup")
				sg.Name = `Group_{channel}`
				sg.Volume = 0.8
				sg.Parent = SoundService
				groups[channel] = sg
			end
		end
	end
end

function AudioController.setVolumes(sfx: number, ambient: number, ui: number, music: number)
	ensureGroups()
	groups.sfx.Volume = math.clamp(sfx, 0, 1)
	groups.ambient.Volume = math.clamp(ambient, 0, 1)
	groups.ui.Volume = math.clamp(ui, 0, 1)
	groups.music.Volume = math.clamp(music, 0, 1)
end

-- Phát một âm thanh khai báo trong Config/Audio.luau; nếu assetId == "" (chưa nạp) thì bỏ qua an toàn.
function AudioController.play(soundId: string, worldPos: Vector3?)
	local spec = AudioConfig.sounds[soundId]
	if spec == nil or spec.assetId == "" then
		return
	end
	ensureGroups()
	local sound = Instance.new("Sound")
	sound.SoundId = spec.assetId
	sound.Volume = spec.volume
	sound.Looped = spec.looped == true
	sound.SoundGroup = groups[spec.channel]
	if worldPos then
		local anchor = Instance.new("Part")
		anchor.Name = "AudioAnchor"
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.CanQuery = false
		anchor.CanTouch = false
		anchor.Transparency = 1
		anchor.Size = Vector3.new(0.2, 0.2, 0.2)
		anchor.Position = worldPos
		anchor.Parent = workspace
		sound.RollOffMinDistance = spec.minDist or 10
		local boosted = soundId == "gun_shot_generic" or soundId == "monster_growl"
		sound.RollOffMaxDistance = (spec.maxDist or 120)
			* (if boosted then game:GetService("Players").LocalPlayer:GetAttribute(Attributes.HearingMul) or 1 else 1)
		sound.Parent = anchor
		sound:Play()
		if not sound.Looped then
			sound.Ended:Connect(function()
				anchor:Destroy()
			end)
		end
	else
		sound.Parent = SoundService
		sound:Play()
		if not sound.Looped then
			sound.Ended:Connect(function()
				sound:Destroy()
			end)
		end
	end
end

function AudioController:Init()
	ensureGroups()
end

return AudioController
