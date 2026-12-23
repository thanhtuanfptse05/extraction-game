--!strict
-- Xem góc nhìn đồng đội sau khi chết hay rút trước (phiếu GĐ3.6; bản vẽ GĐ3.1-5). Chỉ ở place trận.
--   * RaidController hỏi `offer` khi trận của mình hết: còn đồng đội trong trận (đứng hay gục) thì hiện bảng chọn
--     "Xem {name}" hay "Về căn cứ" thay cho màn tổng kết; không còn ai thì vào thẳng tổng kết như GĐ2.
--   * Xem: báo server (WatchMate, server đặt ReplicationFocus), camera theo người đó (CameraController.watch), người
--     xem không điều khiển camera và không mở bản đồ lớn (màn "watch" đang mở trong UIState).
--   * Người đang được xem ra khỏi trận: sang đồng đội kế tiếp còn trong trận, hết người thì thôi xem, vào tổng kết.
--   * "Về căn cứ" lúc nào cũng được: thôi xem rồi hiện tổng kết của riêng mình (nút trên đó về căn cứ).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Net = require(ReplicatedStorage.Shared.Util.Net)

local CameraController = require(script.Parent.CameraController)
local DownController = require(script.Parent.DownController)
local UIState = require(script.Parent.Parent.UI.UIState)
local WatchScreen = require(script.Parent.Parent.UI.WatchScreen)

local SCREEN = "watch"

local WatchController = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local screen: WatchScreen.Screen? = nil
local mode: "idle" | "choice" | "watching" = "idle"
local target: number? = nil -- userId người đang chọn hay đang xem
local onDone: (() -> ())? = nil

local function inRaid(state: string): boolean
	return state == "alive" or state == "down"
end

-- Đồng đội còn trong trận: giữ `current` nếu còn, không thì người đầu tiên.
local function pick(current: number?): DownController.Mate?
	local first: DownController.Mate? = nil
	for _, mate in DownController.mates() do
		if inRaid(mate.state) then
			if mate.userId == current then
				return mate
			end
			first = first or mate
		end
	end
	return first
end

local function finish()
	if mode == "idle" then
		return
	end
	if mode == "watching" then
		Net.event("WatchMate"):FireServer(nil)
	end
	CameraController.watch(nil)
	mode = "idle"
	target = nil
	if screen then
		screen.hide()
	end
	UIState.set(SCREEN, false)
	local done = onDone
	onDone = nil
	if done then
		done()
	end
end

local function follow(mate: DownController.Mate)
	target = mate.userId
	mode = "watching"
	Net.event("WatchMate"):FireServer(mate.userId)
	local other = Players:GetPlayerByUserId(mate.userId)
	CameraController.watch(if other then other.Character else nil)
	if screen then
		screen.showWatching(mate.name)
	end
end

-- RaidController: trận của mình vừa hết. Trả về true khi đã hiện bảng chọn (tổng kết chờ tới lúc `done` được gọi).
function WatchController.offer(outcome: "dead" | "extracted", done: () -> ()): boolean
	local mate = pick(nil)
	if mate == nil or screen == nil or mode ~= "idle" then
		return false
	end
	mode = "choice"
	target = mate.userId
	onDone = done
	UIState.set(SCREEN, true)
	screen.showChoice(outcome, mate.name)
	return true
end

-- Vào trận mới (một place, Studio): bỏ mọi thứ đang xem, không gọi tổng kết.
function WatchController.reset()
	onDone = nil
	finish()
end

function WatchController:Start()
	local player = Players.LocalPlayer :: Player
	local created = WatchScreen.create(player:WaitForChild("PlayerGui"))
	screen = created
	created.onWatch(function()
		local mate = pick(target)
		if mate then
			follow(mate)
		else
			finish()
		end
	end)
	created.onLeave(finish)

	DownController.onMates(function()
		if mode == "idle" then
			return
		end
		local mate = pick(target)
		if mate == nil then
			finish()
		elseif mode == "watching" and mate.userId ~= target then
			follow(mate)
		elseif mode == "choice" and mate.userId ~= target then
			target = mate.userId
			created.showChoice(
				if player:GetAttribute(Attributes.MateState) == "out" then "extracted" else "dead",
				mate.name
			)
		end
	end)

	RunService.RenderStepped:Connect(function()
		if mode ~= "watching" or target == nil then
			return
		end
		local other = Players:GetPlayerByUserId(target :: number)
		local model = other and other.Character
		CameraController.watch(model)
		local humanoid = model and model:FindFirstChildOfClass("Humanoid")
		if humanoid then
			created.setHealth(humanoid.Health / math.max(1, humanoid.MaxHealth))
		end
	end)
end

return WatchController
