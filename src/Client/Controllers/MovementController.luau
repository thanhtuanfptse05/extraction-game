--!strict
-- Di chuyển, thể lực, trọng lượng (bản giao phần 1, D-005; phiếu A2).
--   * Đi, chạy nhanh (giữ Shift trái), lăn né (Space). Không nhảy, không cúi.
--   * Thể lực tự hồi cả khi đi bộ; chạy nhanh và lăn né tốn; cạn thì chỉ đi bộ.
--   * Bốn mức trọng lượng: đi chậm hơn và tốn thể lực hơn khi chạy, lăn.
-- Lăn né đi theo phím di chuyển đang giữ; không giữ phím nào thì lăn về phía trước (Tuán duyệt 16/12).
-- Bản này PvE một người: thể lực tính ở máy người chơi. Server kiểm khi có PvP.
-- A4: ngắm đi chậm 40%; lăn né báo server để đạn và đòn không trúng.
-- A6: trọng lượng thật từ túi đồ; đang dùng đồ thì đi chậm, đang mở rương hay đang xem đồ trong rương thì đứng yên;
--     chạy nhanh hoặc lăn khi đang dùng đồ thì ngắt việc đó.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Combat = require(ReplicatedStorage.Shared.Config.Combat)
local Config = require(ReplicatedStorage.Shared.Config.Movement)
local InventoryConfig = require(ReplicatedStorage.Shared.Config.Inventory)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Stamina = require(ReplicatedStorage.Shared.Util.Stamina)
local Survival = require(ReplicatedStorage.Shared.Util.Survival)
local SurvivalConfig = require(ReplicatedStorage.Shared.Config.Survival)
local CameraController = require(script.Parent.CameraController)

local MovementController = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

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
local capacity = Config.carryCapacity
local aiming = false
local sprinting = false
local rolling = false
local lastRoll = -math.huge
local character: Model? = nil
local listeners: { (Status) -> () } = {}

function MovementController.status(): Status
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

-- A6 gọi khi túi đồ đổi: trọng lượng đang mang và sức mang (balo thêm sức mang).
function MovementController.setWeight(kg: number, maxKg: number?)
	weight = math.max(0, kg)
	if maxKg then
		capacity = maxKg
	end
end

-- A4: đang ngắm thì đi chậm lại.
function MovementController.setAiming(value: boolean)
	aiming = value
end

-- A4: đang chạy nhanh (độ lệch súng lớn nhất).
function MovementController.isSprinting(): boolean
	return sprinting
end

-- A6: đồ hồi thể lực (server báo qua Remote ItemEffect).
function MovementController.addStamina(amount: number)
	stamina.value = math.min(Config.stamina.max, stamina.value + amount)
	if stamina.value >= Config.stamina.resprintAt then
		stamina.exhausted = false
	end
end

local function busy(): string?
	local model = character
	return if model then model:GetAttribute("Busy") :: string? else nil
end

-- Đang xem đồ trong vật chứa (server ghi): đứng yên, không chạy, không lăn.
local function looting(): boolean
	local model = character
	return model ~= nil and model:GetAttribute("Looting") == true
end

-- Đang lăn: A4 dùng để đạn và đòn không trúng.
function MovementController.isRolling(): boolean
	return rolling
end

-- Đói hoặc khát cạn (A8): thể lực tốn gấp đôi. Server ghi hai thanh vào thuộc tính nhân vật.
local function survivalMul(): number
	local model = character
	if model == nil then
		return 1
	end
	local hunger = model:GetAttribute("Hunger")
	local thirst = model:GetAttribute("Thirst")
	if type(hunger) ~= "number" or type(thirst) ~= "number" then
		return 1
	end
	return Survival.staminaMul(hunger, thirst, SurvivalConfig)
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
	if humanoid == nil or root == nil or rolling or humanoid.Health <= 0 or looting() then
		return
	end
	if os.clock() - lastRoll < Config.rollDuration + Config.rollCooldown then
		return
	end
	local _, tier = Stamina.tierFor(weight, capacity, Config.tiers)
	if not Stamina.tryRoll(stamina, Config.rollCost, tier.cost * survivalMul()) then
		return
	end
	lastRoll = os.clock()
	rolling = true
	Net.event("Roll"):FireServer()
	if busy() then
		Net.event("CancelAction"):FireServer()
	end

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
	local _, tier = Stamina.tierFor(weight, capacity, Config.tiers)
	local moving = humanoid.MoveDirection.Magnitude > 0.1
	local still = looting()
	local wantsSprint = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and moving and not rolling and not still
	local wasSprinting = sprinting
	sprinting = wantsSprint and Stamina.canSprint(stamina)
	Stamina.step(stamina, dt, sprinting, Config.sprintCost, tier.cost * survivalMul(), Config.stamina)

	-- Chạy nhanh ngắt việc đang làm (dùng đồ, mở rương).
	local job = busy()
	if sprinting and not wasSprinting and job then
		Net.event("CancelAction"):FireServer()
	end

	local base = if sprinting then Config.sprintSpeed else Config.walkSpeed
	local mul = tier.speed
	if aiming and not sprinting then
		mul *= Combat.aimWalkMul
	end
	if job == "use" and not sprinting then
		mul *= InventoryConfig.useWalkMul
	elseif job == "open" then
		mul = 0
	end
	if still then
		mul = 0
	end
	humanoid.WalkSpeed = base * mul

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

	Net.event("ItemEffect").OnClientEvent:Connect(function(effect: any)
		if type(effect) == "table" and type(effect.stamina) == "number" then
			MovementController.addStamina(effect.stamina)
		end
	end)

	RunService.Heartbeat:Connect(step)
end

return MovementController
