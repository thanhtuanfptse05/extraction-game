--!strict
-- Di chuyển, thể lực, trọng lượng (bản giao phần 1, D-005; phiếu A2).
--   * Đi, chạy nhanh (giữ Shift trái), lăn né (Space). Không nhảy, không cúi.
--   * Thể lực tự hồi cả khi đi bộ; chạy nhanh và lăn né tốn; cạn thì chỉ đi bộ.
--   * Bốn mức trọng lượng: đi chậm hơn và tốn thể lực hơn khi chạy, lăn.
-- Lăn né đi theo phím di chuyển đang giữ; không giữ phím nào thì lăn về phía trước (Tuán duyệt 16/12).
-- Bản này PvE một người: thể lực tính ở máy người chơi. Server kiểm khi có PvP.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config.Movement)
local Stamina = require(ReplicatedStorage.Shared.Util.Stamina)
local CameraController = require(script.Parent.CameraController)

local MovementController = {}

export type Status = {
	stamina: number,
	staminaMax: number,
	exhausted: boolean,
	weight: number,
	capacity: number,
	tierIndex: number,
	tierKey: string,
	rolling: boolean,
}

local stamina = Stamina.new(Config.stamina)
local weight = 0
local rolling = false
local lastRoll = -math.huge
local character: Model? = nil
local listeners: { (Status) -> () } = {}

function MovementController.status(): Status
	local capacity = Config.carryCapacity
	local index, tier = Stamina.tierFor(weight, capacity, Config.tiers)
	return {
		stamina = stamina.value,
		staminaMax = Config.stamina.max,
		exhausted = stamina.exhausted,
		weight = weight,
		capacity = capacity,
		tierIndex = index,
		tierKey = tier.key,
		rolling = rolling,
	}
end

-- Đăng ký nhận trạng thái mỗi khung hình (HUD dùng).
function MovementController.onStatus(callback: (Status) -> ())
	table.insert(listeners, callback)
end

-- A6 gọi khi balo đổi trọng lượng.
function MovementController.setWeight(kg: number)
	weight = math.max(0, kg)
end

-- Đang lăn: A4 dùng để đạn và đòn không trúng.
function MovementController.isRolling(): boolean
	return rolling
end

local function parts(): (Humanoid?, BasePart?)
	local model = character
	if model == nil or model.Parent == nil then
		return nil, nil
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if humanoid and root and root:IsA("BasePart") then
		return humanoid, root
	end
	return nil, nil
end

local function roll()
	local humanoid, root = parts()
	if humanoid == nil or root == nil or rolling or humanoid.Health <= 0 then
		return
	end
	if os.clock() - lastRoll < Config.rollDuration + Config.rollCooldown then
		return
	end
	local _, tier = Stamina.tierFor(weight, Config.carryCapacity, Config.tiers)
	if not Stamina.tryRoll(stamina, Config.rollCost, tier.cost) then
		return
	end
	lastRoll = os.clock()
	rolling = true

	local direction = humanoid.MoveDirection
	if direction.Magnitude < 0.1 then
		direction = CameraController.flatForward()
	end
	direction = Vector3.new(direction.X, 0, direction.Z).Unit

	local attachment = Instance.new("Attachment")
	attachment.Name = "RollAttachment"
	attachment.Parent = root
	local push = Instance.new("LinearVelocity")
	push.Name = "RollVelocity"
	push.Attachment0 = attachment
	push.RelativeTo = Enum.ActuatorRelativeTo.World
	push.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	push.MaxAxesForce = Vector3.new(1e6, 0, 1e6)
	push.VectorVelocity = direction * (Config.rollDistance / Config.rollDuration)
	push.Parent = root

	task.delay(Config.rollDuration, function()
		push:Destroy()
		attachment:Destroy()
		rolling = false
	end)
end

local function onCharacter(model: Model)
	character = model
	rolling = false
	stamina = Stamina.new(Config.stamina)
	local humanoid = model:WaitForChild("Humanoid", 10)
	if humanoid and humanoid:IsA("Humanoid") then
		humanoid.UseJumpPower = true
		humanoid.JumpPower = 0
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
		humanoid.WalkSpeed = Config.walkSpeed
	end
end

local function step(dt: number)
	local humanoid = parts()
	if humanoid == nil then
		return
	end
	local _, tier = Stamina.tierFor(weight, Config.carryCapacity, Config.tiers)
	local moving = humanoid.MoveDirection.Magnitude > 0.1
	local wantsSprint = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and moving and not rolling
	local sprinting = wantsSprint and Stamina.canSprint(stamina)
	Stamina.step(stamina, dt, sprinting, Config.sprintCost, tier.cost, Config.stamina)

	local base = if sprinting then Config.sprintSpeed else Config.walkSpeed
	humanoid.WalkSpeed = base * tier.speed

	local status = MovementController.status()
	for _, callback in listeners do
		callback(status)
	end
end

function MovementController:Start()
	local player = Players.LocalPlayer :: Player
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
	player.CharacterAdded:Connect(onCharacter)

	-- Space là lăn né. Chặn luôn phím nhảy mặc định.
	ContextActionService:BindActionAtPriority(
		"GameRoll",
		function(_: string, state: Enum.UserInputState): Enum.ContextActionResult
			if state == Enum.UserInputState.Begin then
				roll()
			end
			return Enum.ContextActionResult.Sink
		end,
		false,
		Enum.ContextActionPriority.High.Value,
		Enum.KeyCode.Space
	)

	if RunService:IsStudio() then
		UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
			if processed then
				return
			end
			if input.KeyCode == Enum.KeyCode.RightBracket then
				MovementController.setWeight(weight + Config.debugWeightStep)
			elseif input.KeyCode == Enum.KeyCode.LeftBracket then
				MovementController.setWeight(weight - Config.debugWeightStep)
			end
		end)
	end

	RunService.Heartbeat:Connect(step)
end

return MovementController
