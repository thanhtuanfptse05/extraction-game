--!strict
-- Bắn, ngắm, thay đạn, đổi vũ khí, dao phía máy người chơi (bản giao phần 3; kế hoạch A4).
--   * Chuột trái bắn (súng tự động: giữ là bắn liên tục), giữ chuột phải ngắm, R thay đạn,
--     1 2 3 chọn súng 1, súng 2, dao (câu hỏi 3).
--   * T đổi cấp đạn cho lần thay tới (D-020, D-054; phím đề xuất của phiếu GĐ1.2, chờ bản vẽ GĐ1.6).
--   * Choáng (StatusSpreadMul do StatusService đặt trên nhân vật) nhân độ lệch.
--   * Độ lệch theo tư thế (đứng, đi, chạy nhanh), ngắm giảm một nửa, bắn liên tục tản thêm, có giật.
--   * Máy người chơi vẽ vệt đạn ngay; server cho viên đạn bay thật và quyết định trúng hay trượt.
-- Thông số: Data/Weapons (từng súng), Config/Combat (chung).

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local CombatMath = require(ReplicatedStorage.Shared.Util.CombatMath)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)

local CameraController = require(script.Parent.CameraController)
local MovementController = require(script.Parent.MovementController)
local Tracers = require(script.Parent.Parent.UI.Tracers)
local UIState = require(script.Parent.Parent.UI.UIState)

export type WeaponState = {
	slot: string,
	item: string?,
	mag: number?,
	magazine: number?,
	reserve: number?,
	reloadLeft: number?,
	reloadEnds: number?, -- giờ máy người chơi (os.clock) khi thay đạn xong
	ammo: string?, -- id món đạn sẽ nạp ở lần thay tới (đã chọn bằng nút đổi cấp đạn)
	magAmmo: string?, -- id món đạn đang nằm trong băng
	fireMode: string?,
	drawLeft: number?,
}

local CombatController = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local state: WeaponState = { slot = "gun1" }
local triggerHeld = false
local aiming = false
local bloom = 0
local lastShot = -math.huge
local lastMelee = -math.huge
local random = Random.new()
local stateListeners: { (WeaponState) -> () } = {}
local hitListeners: { (boolean, boolean, boolean) -> () } = {}

function CombatController.state(): WeaponState
	return state
end

function CombatController.onState(callback: (WeaponState) -> ())
	table.insert(stateListeners, callback)
end

-- Gọi khi đạn của mình trúng: (trúng đầu, hạ gục, xuyên giáp hay không có giáp; false là giáp chặn).
function CombatController.onHit(callback: (boolean, boolean, boolean) -> ())
	table.insert(hitListeners, callback)
end

local function notify()
	for _, callback in stateListeners do
		task.spawn(callback, state)
	end
end

local function gunDef(): Types.GunDef?
	local id = state.item
	local def = if id then Items.byId[id] else nil
	return if def and def.weapon then Weapons.guns[def.weapon] else nil
end

local function meleeDef(): Types.MeleeDef?
	local id = state.item
	local def = if id then Items.byId[id] else nil
	return if def and def.weapon then Weapons.melee[def.weapon] else nil
end

local function character(): (Model?, BasePart?, BasePart?)
	local player = Players.LocalPlayer
	local model = player and player.Character
	if model == nil then
		return nil, nil, nil
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	local head = model:FindFirstChild("Head")
	if humanoid == nil or humanoid.Health <= 0 or root == nil or head == nil then
		return nil, nil, nil
	end
	if not root:IsA("BasePart") or not head:IsA("BasePart") then
		return nil, nil, nil
	end
	return model, root, head
end

-- Độ lệch hiện tại theo độ (tâm ngắm dùng để vẽ).
function CombatController.currentSpread(): number
	local gun = gunDef()
	if gun == nil then
		return 0
	end
	local _, root = character()
	local speed = if root
		then Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
		else 0
	local posture = CombatMath.posture(speed, Movement.walkSpeed, MovementController.isSprinting())
	local model = Players.LocalPlayer.Character
	local statusMul = if model then model:GetAttribute(Attributes.StatusSpreadMul) else nil
	local mul = if type(statusMul) == "number" and statusMul > 0 then statusMul else 1
	return CombatMath.spread(gun, posture, aiming, bloom) * mul
end

function CombatController.isAiming(): boolean
	return aiming
end

local function canAct(): boolean
	return CameraController.mouseLocked() and not UIState.anyOpen()
end

-- Điểm tâm ngắm đang chỉ vào (tia từ camera qua giữa màn hình).
local function aimPoint(model: Model, range: number): Vector3
	local camera = workspace.CurrentCamera :: Camera
	local ray = camera:ViewportPointToRay(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { model, Tracers.folder() }
	local result = workspace:Raycast(ray.Origin, ray.Direction * range, params)
	return if result then result.Position else ray.Origin + ray.Direction * range
end

local function shoot(gun: Types.GunDef)
	local model, _, head = character()
	if model == nil or head == nil then
		return
	end
	local origin = head.Position
	local target = aimPoint(model, gun.range)
	local direction = (target - origin)
	if direction.Magnitude < 1 then
		direction = (workspace.CurrentCamera :: Camera).CFrame.LookVector
	end
	local spread = CombatController.currentSpread()
	local yaw, pitch = CombatMath.coneOffset(spread, random:NextNumber(), random:NextNumber())
	local look = CFrame.lookAt(Vector3.zero, direction.Unit)
	local final = (look * CFrame.Angles(pitch, yaw, 0)).LookVector

	Net.event("Fire"):FireServer(origin, final)
	Tracers.fire(model, origin, final, gun.bulletSpeed, gun.range)
	state.mag = math.max(0, (state.mag or 0) - 1)
	bloom = CombatMath.addBloom(gun, bloom)
	CameraController.kick(gun.recoilPitch, (random:NextNumber() * 2 - 1) * gun.recoilYaw)
	notify()
end

local function step(dt: number)
	local gun = gunDef()
	if gun then
		bloom = CombatMath.recoverBloom(gun, bloom, dt)
	end
	if not triggerHeld or not canAct() then
		return
	end
	local now = os.clock()
	if gun then
		local reloading = state.reloadEnds ~= nil and now < (state.reloadEnds :: number)
		if not reloading and (state.mag or 0) > 0 and now - lastShot >= CombatMath.fireInterval(gun.rpm) then
			lastShot = now
			shoot(gun)
		end
		return
	end
	local melee = meleeDef()
	if melee and now - lastMelee >= melee.cooldown then
		lastMelee = now
		Net.event("Melee"):FireServer(CameraController.flatForward())
	end
end

local function setAiming(value: boolean)
	aiming = value and gunDef() ~= nil
	CameraController.setAiming(aiming)
	MovementController.setAiming(aiming)
end

local function bind(name: string, keys: { Enum.KeyCode | Enum.UserInputType }, handler: (Enum.UserInputState) -> ())
	ContextActionService:BindAction(name, function(_: string, inputState: Enum.UserInputState): Enum.ContextActionResult
		if UIState.anyOpen() then
			return Enum.ContextActionResult.Pass
		end
		handler(inputState)
		return Enum.ContextActionResult.Pass
	end, false, table.unpack(keys))
end

function CombatController:Start()
	Net.event("WeaponState").OnClientEvent:Connect(function(incoming: any)
		if type(incoming) ~= "table" then
			return
		end
		local slotChanged = incoming.slot ~= state.slot or incoming.item ~= state.item
		state = incoming :: WeaponState
		state.reloadEnds = if type(incoming.reloadLeft) == "number" then os.clock() + incoming.reloadLeft else nil
		if slotChanged then
			bloom = 0
			setAiming(aiming)
		end
		notify()
	end)

	Net.event("HitConfirm").OnClientEvent:Connect(function(headshot: any, killed: any, penetrated: any)
		for _, callback in hitListeners do
			task.spawn(callback, headshot == true, killed == true, penetrated ~= false)
		end
	end)

	Net.event("ShotFired").OnClientEvent
		:Connect(function(shooter: any, origin: any, direction: any, speed: any, range: any)
			if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" then
				return
			end
			local ignore = if typeof(shooter) == "Instance" then shooter else nil
			Tracers.fire(ignore, origin, direction, tonumber(speed) or 600, tonumber(range) or 400)
		end)

	bind("GameFire", { Enum.UserInputType.MouseButton1 }, function(inputState)
		triggerHeld = inputState == Enum.UserInputState.Begin and canAct()
	end)
	bind("GameAim", { Enum.UserInputType.MouseButton2 }, function(inputState)
		setAiming(inputState == Enum.UserInputState.Begin)
	end)
	bind("GameReload", { Enum.KeyCode.R }, function(inputState)
		if inputState == Enum.UserInputState.Begin then
			Net.event("Reload"):FireServer()
		end
	end)
	bind("GameSwitchAmmo", { Enum.KeyCode.T }, function(inputState)
		if inputState == Enum.UserInputState.Begin then
			Net.event("SwitchAmmo"):FireServer()
		end
	end)
	local slots = { [Enum.KeyCode.One] = "gun1", [Enum.KeyCode.Two] = "gun2", [Enum.KeyCode.Three] = "melee" }
	ContextActionService:BindAction(
		"GameWeaponSlot",
		function(_: string, inputState: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
			if inputState == Enum.UserInputState.Begin and not UIState.anyOpen() then
				local slot = slots[input.KeyCode]
				if slot then
					Net.event("Equip"):FireServer(slot)
				end
			end
			return Enum.ContextActionResult.Pass
		end,
		false,
		Enum.KeyCode.One,
		Enum.KeyCode.Two,
		Enum.KeyCode.Three
	)

	UIState.onChanged(function()
		if UIState.anyOpen() then
			triggerHeld = false
			setAiming(false)
		end
	end)

	RunService.Heartbeat:Connect(step)
end

return CombatController
