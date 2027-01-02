--!strict
-- Di chuyển, thể lực, trọng lượng (bản giao phần 1, D-005; phiếu A2).
--   * Đi, chạy nhanh (giữ Shift trái), lăn né (Space). Không nhảy.
--   * Thể lực tự hồi cả khi đi bộ; chạy nhanh và lăn né tốn; cạn thì chỉ đi bộ.
--   * Bốn mức trọng lượng: đi chậm hơn và tốn thể lực hơn khi chạy, lăn.
-- Lăn né đi theo phím di chuyển đang giữ; không giữ phím nào thì lăn về phía trước (Tuán duyệt 16/12).
-- Bản này PvE một người: thể lực tính ở máy người chơi. Server kiểm khi có PvP.
-- A4: ngắm đi chậm 40%; lăn né báo server để đạn và đòn không trúng.
-- A6: trọng lượng thật từ túi đồ; đang dùng đồ thì đi chậm, đang mở rương hay đang xem đồ trong rương thì đứng yên;
--     chạy nhanh hoặc lăn khi đang dùng đồ thì ngắt việc đó.
-- GĐ1.5: thời gian chờ lăn né tính từ lúc bắt đầu lăn (Shared/Core/Stamina.rollReadyIn), HUD hiện lúc chờ.
-- GĐ1.4: trạng thái xấu do server ghi vào thuộc tính nhân vật (Contracts/Attributes): gãy xương đi chậm,
--     không chạy nhanh, không lăn; đau tốn thể lực hơn. Server vẫn tự kiểm lăn né.
-- GĐ3.10 (D-106): bấm để ngồi, bấm lại để đứng. Ngồi thì đi chậm; bấm chạy nhanh hoặc lăn là đứng dậy. Đứng dưới
--     trần thấp thì không đứng lên được. Hạ người và gập chân: CrouchController.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Combat = require(ReplicatedStorage.Shared.Config.Combat)
local Config = require(ReplicatedStorage.Shared.Config.Movement)
local InputActions = require(ReplicatedStorage.Shared.View.InputActions)
local InventoryConfig = require(ReplicatedStorage.Shared.Config.Inventory)
local MapRay = require(ReplicatedStorage.Shared.Core.MapRay)
local MoveStats = require(ReplicatedStorage.Shared.Core.MoveStats)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local Shove = require(ReplicatedStorage.Shared.Core.Shove)
local Stamina = require(ReplicatedStorage.Shared.Core.Stamina)
local Survival = require(ReplicatedStorage.Shared.Core.Survival)
local SurvivalConfig = require(ReplicatedStorage.Shared.Config.Survival)
local CameraController = require(script.Parent.CameraController)

local MovementController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

export type Status = {
	stamina: number,
	staminaMax: number,
	exhausted: boolean,
	weight: number,
	capacity: number,
	tierIndex: number,
	tierKey: string,
	rolling: boolean,
	rollWait: number, -- giây còn phải chờ mới lăn lại được (0 là lăn được)
	rollReady: number, -- 0 vừa lăn, 1 lăn lại được
	rollBlocked: boolean, -- gãy xương: không lăn được
}

local stamina = Stamina.new(Config.stamina)
local weight = 0
local capacity = Config.carryCapacity
local packMul = 1 -- balo gọn hay tải nặng: nhân thể lực tốn khi lăn, chạy nhanh (ItemDef.staminaMul)
local aiming = false
local sprinting = false
local rolling = false
local crouching = false
local sprintHeld = false -- đang giữ hành động "sprint" (Shift, khóa chạy)
local lastRoll = -math.huge
local gunMoveMul = 1 -- khẩu đang cầm nặng thì đi, chạy chậm (GunDef.moveMul); 1 khi không cầm súng
local gunAimMul = Combat.aimWalkMul -- nhân tốc độ đi khi ngắm, có thể riêng từng khẩu
local spinning = false -- nòng M134 đang quay hay đang bắn: đi chậm, không chạy, không lăn
local character: Model? = nil
local listeners: { (Status) -> () } = {}

-- Thuộc tính trạng thái xấu trên nhân vật (server ghi). Thiếu nghĩa là 1 hoặc false.
local function statusNumber(name: string): number
	local model = character
	local value = if model then model:GetAttribute(name) else nil
	return if type(value) == "number" and value > 0 then value else 1
end

local function statusFlag(name: string): boolean
	local model = character
	return model ~= nil and model:GetAttribute(name) == true
end

local function effectiveCapacity(): number
	return capacity * statusNumber(Attributes.BuffCapacityMul)
end

local function effectiveStaminaConfig(): Stamina.Config
	local maxMul = statusNumber(Attributes.BuffStaminaMaxMul)
	local regenMul = statusNumber(Attributes.BuffStaminaRegenMul)
	if maxMul == 1 and regenMul == 1 then
		return Config.stamina
	end
	return {
		max = Config.stamina.max * maxMul,
		regenFull = Config.stamina.regenFull * regenMul,
		regenEmpty = Config.stamina.regenEmpty * regenMul,
		resprintAt = Config.stamina.resprintAt,
	}
end

function MovementController.status(): Status
	local cap = effectiveCapacity()
	local stamCfg = effectiveStaminaConfig()
	local index, tier = Stamina.tierFor(weight, cap, Config.tiers)
	local now = os.clock()
	return {
		stamina = math.min(stamina.value, stamCfg.max),
		staminaMax = stamCfg.max,
		exhausted = stamina.exhausted,
		weight = weight,
		capacity = cap,
		tierIndex = index,
		tierKey = tier.key,
		rolling = rolling,
		rollWait = Stamina.rollReadyIn(now, lastRoll, Config.rollDuration, Config.rollCooldown),
		rollReady = Stamina.rollReadyFraction(now, lastRoll, Config.rollDuration, Config.rollCooldown),
		rollBlocked = statusFlag(Attributes.StatusNoRoll) or spinning,
	}
end

-- Đăng ký nhận trạng thái mỗi khung hình (HUD dùng).
function MovementController.onStatus(callback: (Status) -> ())
	table.insert(listeners, callback)
end

-- A6 gọi khi túi đồ đổi: trọng lượng đang mang và sức mang (balo thêm sức mang).
function MovementController.setWeight(kg: number, maxKg: number?, staminaMul: number?)
	weight = math.max(0, kg)
	packMul = staminaMul or 1
	if maxKg then
		capacity = maxKg
	end
end

-- A4: đang ngắm thì đi chậm lại.
function MovementController.setAiming(value: boolean)
	aiming = value
end

-- GĐ4-SÚNG: tốc độ theo khẩu đang cầm. `aimMul` nil thì theo số chung.
function MovementController.setGun(moveMul: number, aimMul: number?)
	gunMoveMul = moveMul
	gunAimMul = aimMul or Combat.aimWalkMul
end

function MovementController.setSpinning(value: boolean)
	spinning = value
end

-- A4: đang chạy nhanh (độ lệch súng lớn nhất).
function MovementController.isSprinting(): boolean
	return sprinting
end

-- GĐ3.10: đang ngồi (độ lệch súng nhỏ hơn, CrouchController hạ người).
function MovementController.isCrouching(): boolean
	return crouching
end

-- A6: đồ hồi thể lực (server báo qua Remote ItemEffect).
function MovementController.addStamina(amount: number)
	local stamCfg = effectiveStaminaConfig()
	stamina.value = math.min(stamCfg.max, stamina.value + amount)
	if stamina.value >= stamCfg.resprintAt then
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
-- Đau (GĐ1.4): mọi hành động tốn thể lực hơn. Ở căn cứ chạy nhanh và lăn không tốn (Tuán 22/12).
local function costMul(): number
	local model = character
	local hunger = if model then model:GetAttribute("Hunger") else nil
	local thirst = if model then model:GetAttribute("Thirst") else nil
	return MoveStats.staminaCostMul({
		placeMul = Stamina.placeCostMul(Place.role(), Config.staminaCostByPlace),
		packMul = packMul,
		painMul = statusNumber(Attributes.StatusStaminaMul),
		tonicMul = statusNumber(Attributes.BuffStaminaCostMul),
		survivalMul = if type(hunger) == "number" and type(thirst) == "number"
			then Survival.staminaMul(hunger, thirst, SurvivalConfig)
			else nil,
		hasCharacter = model ~= nil,
	})
end

-- Gục, nằm giường hay ngồi ghế giao dịch: không tự di chuyển, không cúi, không lăn.
local function pinned(): boolean
	return statusFlag(Attributes.Downed) or statusFlag(Attributes.Resting) or statusFlag(Attributes.Seated)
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

-- Trên đầu có đủ chỗ để đứng lên không.
local function headroom(root: BasePart): boolean
	local model = character
	if model == nil then
		return true
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { model }
	params.RespectCanCollide = true
	MapRay.apply(params)
	-- Đầu cao hơn tâm thân khoảng 2 stud; quét một quả cầu cỡ cái đầu từ tâm thân lên thêm phần sẽ đứng lên.
	local radius = 0.6
	local up = 2 - radius + Config.crouch.drop
	return workspace:Spherecast(root.Position, radius, Vector3.new(0, up, 0), params) == nil
end

local function setCrouching(value: boolean)
	if crouching == value then
		return
	end
	crouching = value
	Net.event("Crouch"):FireServer(value)
end

-- Đứng lên nếu đang ngồi và đủ chỗ. Trả về true khi đang đứng.
local function stand(root: BasePart): boolean
	if crouching and headroom(root) then
		setCrouching(false)
	end
	return not crouching
end

local function toggleCrouch()
	local humanoid, root = parts()
	if humanoid == nil or root == nil or humanoid.Health <= 0 or rolling then
		return
	end
	if crouching then
		stand(root)
	elseif not pinned() then
		setCrouching(true)
	end
end

local function roll()
	local humanoid, root = parts()
	if humanoid == nil or root == nil or rolling or humanoid.Health <= 0 or looting() then
		return
	end
	-- Người gục không lăn (D-101): lực đẩy đặt ở máy này nên phải chặn ở đây, server chỉ chặn phần né đòn.
	if statusFlag(Attributes.StatusNoRoll) or pinned() or spinning then
		return
	end
	if Stamina.rollReadyIn(os.clock(), lastRoll, Config.rollDuration, Config.rollCooldown) > 0 then
		return
	end
	if not stand(root) then
		return
	end
	local _, tier = Stamina.tierFor(weight, effectiveCapacity(), Config.tiers)
	if not Stamina.tryRoll(stamina, Config.rollCost, tier.cost * costMul()) then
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

	Shove.apply(humanoid, root, direction, Config.rollDistance, Config.rollDuration, function()
		rolling = false
	end)
end

-- Bị quái đẩy lùi (GĐ5.6): server đã kiểm là đòn trúng, máy này giữ quyền di chuyển nên tự áp cú đẩy.
local function shoved(direction: any, distance: any, duration: any)
	local humanoid, root = parts()
	if humanoid == nil or root == nil or humanoid.Health <= 0 or rolling or statusFlag(Attributes.Downed) then
		return
	end
	if typeof(direction) ~= "Vector3" or type(distance) ~= "number" or type(duration) ~= "number" then
		return
	end
	local away = Vector3.new(direction.X, 0, direction.Z)
	if away.Magnitude > 0.1 and duration > 0 then
		Shove.apply(humanoid, root, away.Unit, distance, duration)
	end
end

local function onCharacter(model: Model)
	character = model
	rolling = false
	crouching = false
	stamina = Stamina.new(Config.stamina)
	local humanoid = model:WaitForChild("Humanoid", 10)
	if humanoid and humanoid:IsA("Humanoid") then
		humanoid.UseJumpPower = true
		humanoid.JumpPower = 0
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
		humanoid.WalkSpeed = Config.walkSpeed
	end
end

-- D-112 · Báo khi qua ngưỡng, không truyền số điểm hay hiệu ứng.
local lastLow = false
local function step(dt: number)
	local humanoid = parts()
	if humanoid == nil then
		return
	end
	local _, tier = Stamina.tierFor(weight, effectiveCapacity(), Config.tiers)
	local stamCfg = effectiveStaminaConfig()
	if stamina.value > stamCfg.max then
		stamina.value = stamCfg.max
	end
	local moving = humanoid.MoveDirection.Magnitude > 0.1
	local still = looting()
	-- Gục, nằm giường hay ngồi ghế thì thôi cúi (server cũng tự bỏ thuộc tính).
	if crouching and (humanoid.Health <= 0 or pinned()) then
		setCrouching(false)
	end
	local wantsSprint = sprintHeld
		and not crouching
		and moving
		and not rolling
		and not still
		and not spinning
		and not statusFlag(Attributes.StatusNoSprint)
		and not pinned()
	local wasSprinting = sprinting
	sprinting = wantsSprint and Stamina.canSprint(stamina)
	Stamina.step(stamina, dt, sprinting, Config.sprintCost, tier.cost * costMul(), stamCfg)

	-- Chạy nhanh ngắt việc đang làm (dùng đồ, mở rương).
	local job = busy()
	if sprinting and not wasSprinting and job then
		Net.event("CancelAction"):FireServer()
	end

	-- Tính lại từ số gốc mỗi khung hình bằng công thức chung (Shared/Core/MoveStats, Modifiers).
	-- Người gục nằm yên, không bò (D-101); nằm giường và ngồi ghế cũng đứng yên.
	humanoid.WalkSpeed = MoveStats.walkSpeed({
		base = if sprinting then Config.sprintSpeed else Config.walkSpeed,
		sprinting = sprinting,
		weightMul = tier.speed,
		statusMul = statusNumber(Attributes.StatusSpeedMul),
		gunMul = gunMoveMul,
		spinning = spinning,
		spinMul = Combat.spinWalkMul,
		crouching = crouching,
		crouchMul = Config.crouch.walkMul,
		aiming = aiming,
		aimMul = gunAimMul,
		job = job,
		useMul = InventoryConfig.useWalkMul,
		blocked = still or pinned(),
	})

	local status = MovementController.status()
	local low = status.stamina < status.staminaMax / 2
	if low ~= lastLow then
		lastLow = low
		Net.event("StaminaLow"):FireServer(low)
	end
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

	-- Chạy nhanh và lăn né qua bảng hành động (GĐ2.8): Shift, Space trên PC (Config/Keys; Space còn chặn phím nhảy
	-- mặc định), khóa chạy và nút lăn trên điện thoại.
	InputActions.bind("sprint", function(state: InputActions.State)
		sprintHeld = state == "begin"
		-- Bấm chạy khi đang ngồi thì đứng dậy chạy. Đang giữ chạy mà bấm ngồi thì ngồi, bấm chạy lại mới đứng.
		if sprintHeld then
			local _, root = parts()
			if root then
				stand(root)
			end
		end
	end)
	InputActions.bind("crouch", function()
		toggleCrouch()
	end)
	InputActions.bind("roll", function()
		roll()
	end)

	Net.event("ItemEffect").OnClientEvent:Connect(function(effect: any)
		if type(effect) == "table" and type(effect.stamina) == "number" then
			MovementController.addStamina(effect.stamina)
		end
	end)

	Net.event("Shove").OnClientEvent:Connect(shoved)

	RunService.Heartbeat:Connect(step)
end

-- GĐ2.9: hướng đi từ cần di chuyển trên điện thoại (TouchController). `direction`: x sang phải, y tiến lên, độ dài
-- 0 đến 1, theo hướng camera; nil là thả cần. Chạy ngay sau bước Input của Roblox nên thắng điều khiển mặc định
-- khi đang giữ cần; thả cần thì đứng lại một lần rồi trả quyền cho điều khiển mặc định. Lăn né đi theo hướng này.
local stickDirection: Vector2? = nil
local stickBound = false
local STICK_STEP = "GameTouchStick"

local function applyStick()
	local humanoid = parts()
	if humanoid == nil then
		return
	end
	local direction = stickDirection
	if direction == nil then
		humanoid:Move(Vector3.zero, false)
		RunService:UnbindFromRenderStep(STICK_STEP)
		stickBound = false
		return
	end
	local forward = CameraController.flatForward()
	local right = Vector3.new(-forward.Z, 0, forward.X)
	humanoid:Move(right * direction.X + forward * direction.Y, false)
end

function MovementController.setStick(direction: Vector2?)
	stickDirection = if direction and direction.Magnitude > 0 then direction else nil
	if not stickBound and stickDirection then
		stickBound = true
		RunService:BindToRenderStep(STICK_STEP, Enum.RenderPriority.Input.Value + 1, applyStick)
	end
end

return MovementController
