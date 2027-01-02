--!strict
-- Vẽ tư thế ngồi (GĐ3.10, D-106) cho mọi người chơi trên máy này.
--   * Nhân vật của mình: hạ Humanoid.HipHeight nên cả thân thấp xuống thật (núp sau vật chắn được), camera theo thân
--     nên mắt cũng thấp theo. Roblox gửi vị trí thân cho server và người khác.
--   * Chân: gập hông, gối, cổ chân chồng lên hoạt ảnh đang chạy, để bàn chân vẫn ở mặt đất. Chưa cần hoạt ảnh riêng.
-- Người khác ngồi: đọc thuộc tính Crouching (StanceService). Phép tính ở Shared/Core/Crouch, số ở Config/Movement.crouch.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Movement)
local Crouch = require(ReplicatedStorage.Shared.Core.Crouch)
local MovementController = require(script.Parent.MovementController)

local CrouchController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

type Leg = { hip: any, knee: any, ankle: any, upper: number, lower: number }
type Rig = {
	character: Model,
	humanoid: Humanoid,
	legs: { Leg },
	blend: number,
	standHeight: number, -- HipHeight lúc đứng, đo lại mỗi lần bắt đầu ngồi
	-- Khớp nào không có hoạt ảnh ghi đè ở khung này thì vẫn giữ số ta ghi khung trước: nhớ để không gập chồng.
	written: { [any]: CFrame },
	base: { [any]: CFrame },
}

local rigs: { [Player]: Rig } = {}
local driven: { [Player]: boolean? } = {} -- GunAnimController đang tự đặt chân: ở đây chỉ hạ người

local function between(part: Instance?, from: string, to: string): number?
	local a = part and part:FindFirstChild(from)
	local b = part and part:FindFirstChild(to)
	if a and b and a:IsA("Attachment") and b:IsA("Attachment") then
		return (a.Position - b.Position).Magnitude
	end
	return nil
end

-- Khớp là Motor6D hoặc AnimationConstraint tùy avatar; cả hai đều có Transform.
local function joint(part: Instance?, name: string): any
	local found = part and part:FindFirstChild(name)
	if found and (found:IsA("Motor6D") or found:IsA("AnimationConstraint")) then
		return found
	end
	return nil
end

local function build(character: Model): Rig?
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid == nil then
		return nil
	end
	local legs: { Leg } = {}
	for _, side in { "Left", "Right" } do
		local thigh = character:FindFirstChild(side .. "UpperLeg")
		local shin = character:FindFirstChild(side .. "LowerLeg")
		local foot = character:FindFirstChild(side .. "Foot")
		local hip = joint(thigh, side .. "Hip")
		local knee = joint(shin, side .. "Knee")
		local ankle = joint(foot, side .. "Ankle")
		local upper = between(thigh, side .. "HipRigAttachment", side .. "KneeRigAttachment")
		local lower = between(shin, side .. "KneeRigAttachment", side .. "AnkleRigAttachment")
		if hip and knee and ankle and upper and lower then
			table.insert(legs, { hip = hip, knee = knee, ankle = ankle, upper = upper, lower = lower })
		end
	end
	if #legs < 2 then
		return nil -- nhân vật chưa nạp đủ chân: khung sau thử lại
	end
	return {
		character = character,
		humanoid = humanoid,
		legs = legs,
		blend = 0,
		standHeight = humanoid.HipHeight,
		written = {},
		base = {},
	}
end

-- `swing`: phần của hoạt ảnh đang chạy còn giữ lại ở khớp này.
local function rotate(rig: Rig, target: any, angle: number, swing: number)
	local current = target.Transform :: CFrame
	local base = if rig.written[target] == current then rig.base[target] else current
	local value = CFrame.Angles(angle, 0, 0) * CFrame.new():Lerp(base, swing)
	target.Transform = value
	rig.base[target] = base
	rig.written[target] = target.Transform
end

local function update(player: Player, dt: number)
	local character = player.Character
	local rig: Rig? = rigs[player]
	if character == nil or character.Parent == nil then
		rigs[player] = nil
		return
	end
	local mine = player == Players.LocalPlayer
	local crouching = if mine
		then MovementController.isCrouching()
		else character:GetAttribute(Attributes.Crouching) == true
	if rig and (rig.character ~= character or rig.humanoid.Parent ~= character) then
		rigs[player] = nil
		rig = nil
	end
	if rig == nil then
		if not crouching then
			return
		end
		rig = build(character)
		if rig == nil then
			return
		end
		rigs[player] = rig
	end
	local active = rig :: Rig
	if active.blend == 0 then
		if not crouching then
			return
		end
		active.standHeight = active.humanoid.HipHeight
	end
	active.blend = Crouch.step(active.blend, crouching, dt, Config.crouch.seconds)
	local drop = Config.crouch.drop * active.blend
	if mine then
		active.humanoid.HipHeight = active.standHeight - drop
	end
	if driven[player] then
		table.clear(active.written)
		table.clear(active.base)
		return
	end
	local swing = 1 + (Config.crouch.legSwing - 1) * active.blend
	for _, leg in active.legs do
		local bend = Crouch.bend(leg.upper, leg.lower, drop)
		rotate(active, leg.hip, bend.hip, swing)
		rotate(active, leg.knee, bend.knee, swing)
		rotate(active, leg.ankle, bend.ankle, swing)
	end
	if active.blend == 0 then
		table.clear(active.written)
		table.clear(active.base)
	end
end

-- Hoạt ảnh cầm súng tự đặt cả chân (GunAnimController): phần gập chân ở đây nghỉ.
function CrouchController.setDriven(player: Player, value: boolean)
	driven[player] = if value then true else nil
end

-- Người chơi này đang bị hạ thấp bao nhiêu stud so với lúc đứng.
function CrouchController.lowered(player: Player): number
	local rig = rigs[player]
	return if rig then Config.crouch.drop * rig.blend else 0
end

function CrouchController:Start()
	Players.PlayerRemoving:Connect(function(player: Player)
		rigs[player] = nil
		driven[player] = nil
	end)
	-- Sau khi hoạt ảnh của khung này đã tính xong, trước khi vật lý chạy.
	RunService.PreSimulation:Connect(function(dt: number)
		for _, player in Players:GetPlayers() do
			update(player, dt)
		end
	end)
end

return CrouchController
