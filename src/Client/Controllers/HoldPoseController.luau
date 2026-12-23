--!strict
-- Tư thế cầm món trên tay (phiếu GĐ1.3 mục 8): đang cầm súng, dao hay đèn thì tay phải giơ ra trước, để món chĩa
-- theo hướng nhân vật thay vì buông dọc người. Máy người chơi chạy hoạt ảnh trên nhân vật của mình; Roblox tự gửi
-- hoạt ảnh đó cho người khác. Hoạt ảnh là thông số tạm (Config/Combat.holdPose) tới khi có hoạt ảnh riêng.
--
-- Chơi thử 20/12: đang cầm súng mà không có track nào của hoạt ảnh này, cũng không có dòng lỗi. Nên: tự giữ cờ
-- "muốn chạy" thay vì đọc IsPlaying (đổi Held nhanh trong lúc track đang mờ dần thì IsPlaying vẫn true, Play bị bỏ
-- qua), nạp lại nếu lần nạp đầu hỏng (nhân vật chưa vào workspace), và chạy lại khi track bị dừng từ chỗ khác.
-- Output ghi lúc bắt đầu chạy và lúc bị dừng từ chỗ khác, để lần chơi thử sau biết chuyện gì xảy ra.
--
-- Lượt chạy cuối GĐ2 (23/12): mỗi lần vào trận, track "bị dừng từ chỗ khác" chỉ 2 ms sau khi chạy rồi tự chạy lại.
-- Lượt chạy cuối đợt P3 (main d25eb31) đo được track dài 0,042 giây (một khung, hoạt ảnh toolnone là một tư thế)
-- chứ không phải 0. Gốc lỗi: Roblox ghi đè Looped của track bằng Looped của hoạt ảnh lúc tải xong, nên Looped đặt
-- ngay sau LoadAnimation bị mất, track chạy hết một khung là dừng. Nên: đặt Looped = true ngay trước mỗi lần Play.
-- Vẫn tải trước hoạt ảnh (ContentProvider); track dài 0 lúc dừng thì chờ rồi chạy lại.

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Combat)
local Log = require(ReplicatedStorage.Shared.Util.Log)

local HoldPoseController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local MAX_LOAD_TRIES = 3
local LOADING_RETRY = 0.1 -- giây chờ trước khi chạy lại track dừng vì hoạt ảnh chưa tải xong

-- Một Animation dùng chung cho mọi nhân vật của người chơi này, tải trước lúc bắt đầu.
local animation = Instance.new("Animation")
animation.AnimationId = Config.holdPose.animation

-- Chạy track lặp lại: Looped đặt lại mỗi lần vì Roblox có thể ghi đè nó khi hoạt ảnh tải xong.
local function playLooped(track: AnimationTrack)
	track.Looped = true
	track:Play(Config.holdPose.fade)
end

local function watch(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid == nil or not humanoid:IsA("Humanoid") then
		Log.warn("tư thế cầm: không thấy Humanoid")
		return
	end
	local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:WaitForChild("Animator", 10)
	if animator == nil or not animator:IsA("Animator") then
		Log.warn("tư thế cầm: không thấy Animator")
		return
	end
	local track: AnimationTrack? = nil
	local tries = 0
	local wanted = false
	local announced = false
	local warnedStop = false
	local loggedLoading = false

	local function load(): AnimationTrack?
		if track ~= nil or tries >= MAX_LOAD_TRIES then
			return track
		end
		if not character:IsDescendantOf(workspace) then
			return nil -- chưa vào workspace thì Animator chưa nạp được; lần đổi Held sau thử lại
		end
		tries += 1
		local ok, result = pcall(function(): AnimationTrack
			return animator:LoadAnimation(animation)
		end)
		if not ok then
			Log.warn(`tư thế cầm: không nạp được hoạt ảnh (lần {tries}): {result}`)
			return nil
		end
		local loaded = result
		loaded.Priority = Enum.AnimationPriority.Action
		loaded.Looped = true
		loaded.Stopped:Connect(function()
			if wanted and character.Parent ~= nil then
				if loaded.Length <= 0 then
					-- Đang tải: chờ một chút rồi chạy lại, không chạy lại ngay kẻo dừng rồi chạy liên tục.
					if not loggedLoading then
						loggedLoading = true
						Log.info("tư thế cầm: hoạt ảnh chưa tải xong (dài 0 giây), chạy lại sau")
					end
					task.delay(LOADING_RETRY, function()
						if wanted and character:IsDescendantOf(workspace) and not loaded.IsPlaying then
							playLooped(loaded)
						end
					end)
					return
				end
				if not warnedStop then
					warnedStop = true
					Log.warn(
						`tư thế cầm: hoạt ảnh bị dừng từ chỗ khác khi đang cầm (dài {loaded.Length} giây), chạy lại`
					)
				end
				playLooped(loaded)
			end
		end)
		track = loaded
		return loaded
	end

	local function update()
		local held = character:GetAttribute(Attributes.Held)
		local holding = type(held) == "string" and held ~= ""
		local current = load()
		if current == nil then
			wanted = false -- chưa có track: lần đổi Held sau tính lại từ đầu
			return
		end
		if holding == wanted then
			return
		end
		wanted = holding
		if holding then
			playLooped(current)
			if not announced then
				announced = true
				Log.info(`tư thế cầm: chạy {Config.holdPose.animation} (Held = {held})`)
			end
		else
			current:Stop(Config.holdPose.fade)
		end
	end

	character:GetAttributeChangedSignal(Attributes.Held):Connect(update)
	character.AncestryChanged:Connect(function()
		if character:IsDescendantOf(workspace) then
			update()
		end
	end)
	update()
end

function HoldPoseController:Start()
	task.spawn(function()
		local ok, err = pcall(function()
			ContentProvider:PreloadAsync({ animation })
		end)
		if not ok then
			Log.warn(`tư thế cầm: không tải trước được hoạt ảnh: {err}`)
		end
	end)
	local player = Players.LocalPlayer
	player.CharacterAdded:Connect(function(character: Model)
		task.spawn(watch, character)
	end)
	if player.Character then
		task.spawn(watch, player.Character)
	end
end

return HoldPoseController
