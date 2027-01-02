--!strict
-- Khung Âm thanh 4 kênh chuẩn GĐ6.3 (D-026, D-061, CX-025): sfx, ambient, ui, music.
-- Nối trực tiếp 4 SoundGroup trong SoundService với 4 thanh âm lượng của màn Cài đặt.
-- ID tệp âm thanh nằm trong Config/Audio.luau (hiện để "" TẠM, điền rbxassetid:// là phát ngay).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local AudioConfig = require(ReplicatedStorage.Shared.Config.Audio)
local Config = require(ReplicatedStorage.Shared.Config.GunAudio)
local Timeline = require(ReplicatedStorage.Shared.Util.GunAudioTimeline)
local Net = require(ReplicatedStorage.Shared.Util.Net)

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

-- Một bản gốc tải sẵn mỗi nhóm. Mỗi giọng phát có vùng riêng, không dùng chung con trỏ.
local templates: { [string]: Sound } = {}
local voices: { [Sound]: Instance } = {}
local count = 0

function AudioController.stop(sound: Sound?)
	if not sound then
		return
	end
	local owner = voices[sound]
	if owner then
		voices[sound] = nil
		count -= 1
		owner:Destroy()
	end
end

local function distance(position: Vector3): number
	local camera = workspace.CurrentCamera
	return if camera then (camera.CFrame.Position - position).Magnitude else math.huge
end

type Options = { volume: number?, range: number?, loop: boolean?, skip: number?, mine: boolean?, speed: number? }
function AudioController.gun(id: string, key: string, position: Vector3?, options: Options?): Sound?
	local cap = if options and options.mine or not position then Config.voices else Config.voices - Config.prioritySlots
	local range = if options and options.range then options.range else Config.mechanismDistance
	if count >= cap or (position and distance(position) > range) then
		return nil
	end
	local bank, first, duration = Timeline.lookup(id, key)
	local template = if bank then templates[bank] else nil
	local skip = if options and options.skip then math.max(0, options.skip) else 0
	if not template or not template.IsLoaded or skip >= duration then
		return nil
	end
	local sound = template:Clone()
	sound.Name = id .. "_" .. key
	sound.PlaybackRegionsEnabled = true
	sound.PlaybackRegion = NumberRange.new(first, first + duration)
	sound.PlaybackSpeed = if options and options.speed then options.speed else 1
	sound.Volume = if options and options.volume then options.volume else Config.handlingVolume
	sound.Looped = options ~= nil and options.loop == true
	sound.SoundGroup = groups.sfx
	if position then
		local anchor = Instance.new("Attachment")
		anchor.Name = "GunSound"
		anchor.Parent = workspace.Terrain
		anchor.WorldPosition = position
		sound.RollOffMode = Enum.RollOffMode.Linear
		sound.RollOffMinDistance = Config.minDistance
		sound.RollOffMaxDistance = range
		sound.Parent = anchor
		voices[sound] = anchor
	else
		sound.Parent = SoundService
		voices[sound] = sound
	end
	count += 1
	sound.TimePosition = first + skip
	if not sound.Looped then
		sound.Ended:Once(function()
			AudioController.stop(sound)
		end)
		-- File lỗi hoặc bị ngắt có thể không báo Ended.
		task.delay(duration / sound.PlaybackSpeed + 1, function()
			AudioController.stop(sound)
		end)
	end
	sound:Play()
	return sound
end

function AudioController.shot(id: string, muted: boolean, both: boolean, position: Vector3, mine: boolean)
	local key = Timeline.shot(id, muted, both, not mine and distance(position) >= Config.farDistance)
	if not key then
		return
	end
	local boost = Players.LocalPlayer:GetAttribute(Attributes.HearingMul) or 1
	AudioController.gun(id, key, position, {
		mine = mine,
		volume = Config.shotVolume,
		range = (if muted then Config.suppressedDistance else Config.maxDistance) * boost,
	})
end

local lastCase, lastPass = -math.huge, -math.huge
function AudioController.casing(id: string, position: Vector3, material: Enum.Material)
	local now = os.clock()
	if now - lastCase < Config.caseCooldown then
		return
	end
	local bank = Timeline.lookup(id, "live")
	local key = if Timeline.material(material.Name) == "soil"
		then "brass_soft"
		elseif bank == "shotgun" then "case_plastic"
		elseif bank == "pistol" or bank == "smg" then "case_small"
		else "case"
	if AudioController.gun("kit", key, position, { volume = Config.caseVolume }) then
		lastCase = now
	end
end

function AudioController.flyby(position: Vector3)
	local now = os.clock()
	if now - lastPass >= Config.passCooldown and distance(position) <= Config.passRadius then
		lastPass = now
		AudioController.gun("kit", "flyby", position, { mine = true })
	end
end

function AudioController:Init()
	ensureGroups()
	local files = {}
	for bank, url in Config.banks do
		local sound = Instance.new("Sound")
		sound.Name = "GunBank_" .. bank
		sound.SoundId = url
		sound.Parent = SoundService
		templates[bank] = sound
		table.insert(files, sound)
	end
	task.spawn(function()
		ContentProvider:PreloadAsync(files)
	end)
end

function AudioController:Start()
	Net.event("GunSound").OnClientEvent:Connect(function(key: string, position: Vector3?)
		if key == "ammo" then
			AudioController.gun("kit", key, nil)
		elseif position then
			AudioController.gun("kit", key, position, { volume = Config.impactVolume, range = Config.impactDistance })
		end
	end)
	Net.event("GunAttachmentResult").OnClientEvent:Connect(function(_: string, ok: boolean, installed: boolean?)
		if ok and installed ~= nil then
			AudioController.gun("kit", if installed then "attach" else "detach", nil)
		end
	end)
end

return AudioController
