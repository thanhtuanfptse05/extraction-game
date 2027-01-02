--!strict
-- Bắn, ngắm, thay đạn, đổi vũ khí, dao phía máy người chơi (bản giao phần 3; kế hoạch A4).
--   * Chuột trái bắn (súng tự động: giữ là bắn liên tục), giữ chuột phải ngắm, R thay đạn,
--     1 2 3 chọn súng 1, súng 2, dao (câu hỏi 3).
--   * T đổi cấp đạn cho lần thay tới (D-020, D-054; bản vẽ GĐ1.6-4a): mỗi lần nhấn sang cấp kế, HUD mở bảng cấp.
--   * B đổi chế độ bắn (D-022; phím đề xuất của phiếu GĐ1.3). Một phát: mỗi lần bấm một viên; loạt: mỗi lần
--     bấm đủ số viên của loạt; liên thanh: giữ là bắn. Đổi sang ô súng thì chờ cầm súng lên rồi mới bắn.
--   * Choáng (StatusSpreadMul do StatusService đặt trên nhân vật) nhân độ lệch.
--   * Độ lệch theo tư thế (đứng, đi, chạy nhanh), nâng ngắm dần thì chụm dần về spread.aim, bắn liên tục tản thêm, có giật.
--   * GĐ4-SÚNG: đang chạy nhanh mà bóp cò thì chờ giơ súng (sprintFireDelay); M134 chờ quay nòng (spinUpTime). Server đo
--     cùng thời gian đó từ Remote Trigger. Số súng đọc qua Util/LiveGuns.
--   * Máy người chơi vẽ vệt đạn ngay, từ đầu nòng tới chỗ viên đạn chạm; server cho viên đạn bay thật và quyết định trúng hay trượt.
--   * Căn cứ (GĐ2.7): súng chỉ lên tay trong khu tập bắn (server quyết); ở đó bắn không tốn đạn, băng rỗng vẫn bắn
--     (Util/Range).
-- Thông số: Data/Weapons (từng súng), Config/Combat (chung).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Assets = require(ReplicatedStorage.Shared.Contracts.Assets)
local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local CombatMath = require(ReplicatedStorage.Shared.Util.CombatMath)
local Guns = require(ReplicatedStorage.Shared.Config.Guns)
local InputActions = require(ReplicatedStorage.Shared.Util.InputActions)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Config = require(ReplicatedStorage.Shared.Config.Combat)
local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local LiveGuns = require(ReplicatedStorage.Shared.Util.LiveGuns)
local MapRay = require(ReplicatedStorage.Shared.Util.MapRay)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Util.Place)
local Range = require(ReplicatedStorage.Shared.Util.Range)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)

local AimViewController = require(script.Parent.AimViewController)
local CameraController = require(script.Parent.CameraController)
local AudioController = require(script.Parent.AudioController)
local MovementController = require(script.Parent.MovementController)
local Tracers = require(script.Parent.Parent.UI.Tracers)
local MiniInput = require(script.Parent.Parent.UI.DevMiniInput)
local RoomState = require(script.Parent.Parent.UI.RoomState)
local UIState = require(script.Parent.Parent.UI.UIState)

export type WeaponState = {
	slot: string,
	item: string?,
	mag: number?,
	magazine: number?,
	parts: { [string]: string }?,
	reserve: number?,
	reloadLeft: number?,
	reloadTotal: number?, -- cả lần thay đạn đang chạy dài bấy nhiêu giây
	reloadEnds: number?, -- giờ máy người chơi (os.clock) khi thay đạn xong
	ammo: string?, -- id món đạn sẽ nạp ở lần thay tới (đã chọn bằng nút đổi cấp đạn)
	magAmmo: string?, -- id món đạn đang nằm trong băng
	fireMode: string?,
	drawLeft: number?,
	drawEnds: number?, -- giờ máy người chơi (os.clock) khi cầm súng lên xong
	-- Chỉ có trong lần gửi ngay sau lần thay đạn đã trả đạn cũ khỏi băng (đổi cấp đạn); `dropped` viên không vừa
	-- balo đã vào rương đồ rơi (Contracts/Remotes, WeaponState).
	unloaded: { ammo: string, count: number, dropped: number }?,
	devPractice: boolean?,
	devInfiniteAmmo: boolean?,
	trial: boolean?, -- đang cầm súng thử của menu chỉnh súng: thay đạn không tốn đạn
}

local CombatController = { Places = { "base", "raid" } } -- căn cứ: chỉ trong khu tập bắn (docs/places.md)

local state: WeaponState = { slot = "gun1" }
local triggerHeld = false
local shotsLeft = 0 -- số viên còn được bắn trong lần bấm cò này (theo chế độ bắn)
local aiming = false -- đang thật sự nhìn qua kính
local aimHeld = false -- đang giữ nút ngắm: lúc thay đạn, kéo khóa thì tạm rời góc ngắm rồi tự trở lại
local bloom = 0
local lastShot = -math.huge
local fireDue = 0 -- giờ phát kế tiếp theo đúng nhịp
local readyAt = 0 -- giơ súng lúc đang chạy, quay nòng: từ lúc này mới bắn được
local triggerSent = false
local lastMelee = -math.huge
local drawEnds: number? = nil -- giờ máy người chơi khi cầm súng lên xong
local random = Random.new()
local stateListeners: { (WeaponState) -> () } = {}
local hitListeners: { (boolean, boolean, boolean) -> () } = {}
local ammoKeyListeners: { () -> () } = {}
local shootListeners: { (Vector3) -> () } = {}
local dryListeners: { () -> () } = {}
local lastDry = 0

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

-- Gọi mỗi khi máy này bắn một phát, kèm hướng đạn (hoạt ảnh súng).
function CombatController.onShoot(callback: (Vector3) -> ())
	table.insert(shootListeners, callback)
end

-- Gọi khi bóp cò mà băng rỗng.
function CombatController.onDry(callback: () -> ())
	table.insert(dryListeners, callback)
end

-- Gọi khi người chơi nhấn phím đổi cấp đạn (HUD mở bảng chọn cấp).
function CombatController.onAmmoKey(callback: () -> ())
	table.insert(ammoKeyListeners, callback)
end

-- Chọn cấp đạn cho lần thay tới: nil = cấp kế tiếp, số = đúng cấp đó (bấm vào dòng trong bảng chọn cấp).
-- Cầm món ở ô vũ khí `slot` ("gun1", "gun2", "melee"): như nhấn phím 1, 2, 3 (chạm ô trên thanh vũ khí).
function CombatController.equip(slot: string)
	if not UIState.anyOpen() then
		Net.event("Equip"):FireServer(slot)
	end
end

function CombatController.switchAmmo(tier: number?)
	if tier == nil then
		Net.event("SwitchAmmo"):FireServer()
	else
		Net.event("SwitchAmmo"):FireServer(tier)
	end
end

local function notify()
	for _, callback in stateListeners do
		task.spawn(callback, state)
	end
end

local function gunDef(): Types.GunDef?
	local id = state.item
	local def = if id then Items.byId[id] else nil
	return if def and def.weapon then LiveGuns.get(def.weapon, state.parts) else nil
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
	local buffMul = if model then model:GetAttribute(Attributes.BuffSpreadMul) else nil
	local mul = (if type(statusMul) == "number" and statusMul > 0 then statusMul else 1)
		* (if type(buffMul) == "number" and buffMul > 0 then buffMul else 1)
	if MovementController.isCrouching() then
		mul *= Movement.crouch.spreadMul -- ngồi bắn chuẩn hơn (D-106)
	end
	return CombatMath.spread(gun, posture, CameraController.aimProgress(), bloom, Config.aimBloomMul) * mul
end

function CombatController.isAiming(): boolean
	return aiming
end

local function canAct(): boolean
	local model = Players.LocalPlayer.Character
	if model and model:GetAttribute(Attributes.InspectCode) then
		return false
	end
	return CameraController.mouseLocked() and not UIState.anyOpen() and not MiniInput.editing()
end

-- Điểm tâm ngắm đang chỉ vào (tia từ camera qua giữa màn hình).
local function aimPoint(model: Model, range: number): Vector3
	local camera = workspace.CurrentCamera :: Camera
	local ray = camera:ViewportPointToRay(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { model, Tracers.folder() }
	MapRay.apply(params)
	local result = workspace:Raycast(ray.Origin, ray.Direction * range, params)
	return if result then result.Position else ray.Origin + ray.Direction * range
end

-- Đầu nòng của khẩu đang cầm trên nhân vật (HeldVisualService, phiếu GĐ1.3 mục 8); nil khi chưa có model súng.
local function heldMuzzle(model: Instance): Vector3?
	local held = model:FindFirstChild("HeldItem")
	local muzzle = if held then held:FindFirstChild(Assets.HELD_POINTS.muzzle, true) else nil
	return if muzzle and muzzle:IsA("Attachment") then muzzle.WorldPosition else nil
end

-- Chế độ bắn đang chọn của khẩu đang cầm.
local function modeOf(gun: Types.GunDef): Types.FireMode
	local modes: { Types.FireMode } = gun.fireModes
	for index = 1, #modes do
		if modes[index] == state.fireMode then
			return modes[index]
		end
	end
	return modes[1]
end

-- Báo server bóp cò, nhả cò, và tính lúc bắn được: đang chạy nhanh mà súng chưa giơ thì chờ, M134 chờ quay nòng.
local function sendTrigger(value: boolean)
	local gun = gunDef()
	value = value and gun ~= nil
	if value == triggerSent then
		return
	end
	triggerSent = value
	CameraController.setFiring(value)
	Net.event("Trigger"):FireServer(value)
	MovementController.setSpinning(value and gun ~= nil and gun.spinUpTime ~= nil)
	if not value or gun == nil then
		return
	end
	local now = os.clock()
	local wait = 0
	if MovementController.isSprinting() and now - lastShot > Config.raisedFor then
		wait = gun.sprintFireDelay
	end
	readyAt = now + math.max(wait, gun.spinUpTime or 0)
end

local function shoot(gun: Types.GunDef)
	local mode: Types.FireMode = modeOf(gun)
	local usesAmmo = not state.devInfiniteAmmo
		and (Range.usesAmmo(Place.role()) or state.trial == true or state.devPractice == true)
	local rounds = CombatMath.roundsPerShot(mode, if usesAmmo then state.mag else nil)
	gun = CombatMath.volley(gun, rounds, Config.bothBarrelsMul)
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
	-- Góc nhìn thứ nhất thấy bản súng trước camera, góc sau lưng thấy súng trên tay nhân vật.
	local muzzle = AimViewController.muzzlePosition() or heldMuzzle(model)
	local parts = LiveGuns.look(gun.id, state.parts)
	AudioController.shot(
		Guns.byItem[gun.id],
		parts ~= nil and parts.dau == "giam_thanh",
		rounds > 1,
		muzzle or origin,
		true
	)
	AimViewController.shot(if mode == "pump" then CombatMath.fireInterval(CombatMath.rpmOf(gun, mode)) else nil)
	for _, callback in shootListeners do
		callback(final)
	end
	local pellets = math.max(1, gun.pellets or 1)
	if pellets == 1 then
		Tracers.fire(model, origin, final, gun.bulletSpeed, gun.range, muzzle)
	else
		-- Súng săn: vẽ từng viên chì; server tự tỏa viên chì và quyết định trúng.
		local finalLook = CFrame.lookAt(Vector3.zero, final)
		local wide, tall = CombatMath.pelletCone(gun)
		for _ = 1, pellets do
			local py, pp = CombatMath.ovalOffset(wide, tall, random:NextNumber(), random:NextNumber())
			local pellet = (finalLook * CFrame.Angles(pp, py, 0)).LookVector
			Tracers.fire(model, origin, pellet, gun.bulletSpeed, gun.range, muzzle)
		end
	end
	for _ = 1, rounds do
		state.mag = Range.afterShot(state.mag, usesAmmo)
	end
	bloom = CombatMath.addBloom(gun, bloom)
	local up, side = CombatMath.recoil(gun, mode)
	local yawKick = (random:NextNumber() * 2 - 1) * side
	CameraController.kick(up, yawKick, gun.recoilRecover)
	MiniInput.lastRecoil = Vector2.new(up, yawKick).Magnitude
	notify()
end

-- Khẩu phải kéo khóa hay lên đạn từng phát: rời góc ngắm trong lúc kéo.
local function cycling(gun: Types.GunDef, now: number): boolean
	local model = (Players.LocalPlayer :: Player).Character
	local held = if model then model:FindFirstChild("HeldItem") else nil
	local id = if held then held:GetAttribute("Gun") else nil
	if type(id) ~= "string" or Guns.cycle[id] == nil then
		return false
	end
	local since = now - lastShot
	return since > Guns.cycleDelay and since < CombatMath.fireInterval(CombatMath.rpmOf(gun, modeOf(gun))) - 0.15
end

local function refreshAim()
	local gun = gunDef()
	local now = os.clock()
	local wanted = aimHeld and gun ~= nil and gun.aimTime ~= nil
	if wanted and gun then
		local reloading = state.reloadEnds ~= nil and now < (state.reloadEnds :: number)
		wanted = (aiming and MovementController.isRolling()) or (not reloading and not cycling(gun, now))
	end
	if wanted ~= aiming then
		aiming = wanted
		CameraController.setAiming(aiming)
	end
end

local function step(dt: number)
	refreshAim()
	local gun = gunDef()
	if gun then
		bloom = CombatMath.recoverBloom(gun, bloom, dt)
	end
	if not canAct() then
		triggerHeld = false
		shotsLeft = 0
		sendTrigger(false)
		return
	end
	local now = os.clock()
	if gun then
		-- Loạt bắn đi hết dù đã nhả cò; một phát và liên thanh theo cò.
		if shotsLeft <= 0 then
			return
		end
		local reloading = state.reloadEnds ~= nil and now < (state.reloadEnds :: number)
		local usesAmmo = not state.devInfiniteAmmo
			and (Range.usesAmmo(Place.role()) or state.trial == true or state.devPractice == true)
		if reloading and gun.reloadPerShell and (state.mag or 0) > 0 then
			reloading = false -- nạp từng viên: bắn là ngắt nạp
		end
		if not Range.canFire(state.mag, usesAmmo) then
			shotsLeft = 0
			if not reloading and now - lastDry > 0.4 then
				lastDry = now
				for _, callback in dryListeners do
					callback()
				end
			end
			return
		end
		if reloading or not CombatMath.drawn(now, drawEnds) or now < readyAt then
			return
		end
		local interval = CombatMath.fireInterval(CombatMath.rpmOf(gun, modeOf(gun)))
		-- Súng bắn dày hơn khung hình thì một khung có thể nổ hai phát; tới muộn không quá một nhịp thì giữ đúng nhịp.
		for _ = 1, 2 do
			if shotsLeft <= 0 or not Range.canFire(state.mag, usesAmmo) then
				break
			end
			local allowed, due = CombatMath.clientShotDue(fireDue, now, interval, lastShot < readyAt)
			if not allowed then
				break
			end
			fireDue = due
			lastShot = now
			shotsLeft -= 1
			shoot(gun)
		end
		return
	end
	if not triggerHeld then
		return
	end
	local melee = meleeDef()
	if melee and now - lastMelee >= melee.cooldown then
		lastMelee = now
		Net.event("Melee"):FireServer(CameraController.flatForward())
	end
end

-- Tốc độ đi và thời gian nâng ngắm theo khẩu đang cầm; gọi lại khi đổi món hay khi số súng đổi.
local function refreshGun()
	local gun = gunDef()
	MovementController.setGun(if gun then gun.moveMul else 1, if gun then gun.aimWalkMul else nil)
	CameraController.setAimTime(if gun and gun.aimTime then gun.aimTime else 0.1)
end

local function setAiming(value: boolean)
	local gun = gunDef()
	local held = value and gun ~= nil and gun.aimTime ~= nil
	if held ~= aimHeld then
		Net.event("Aim"):FireServer(held)
	end
	aimHeld = held
	MovementController.setAiming(held)
	refreshAim()
end

-- Hành động bắn, ngắm, thay đạn, đổi chế độ, cầm món đi qua bảng hành động (GĐ2.8): phím trong Config/Keys, nút
-- cảm ứng, thanh vũ khí. Lúc đang mở màn (túi đồ...) thì bỏ qua, như trước.
local function bind(name: string, handler: (begin: boolean, arg: any?) -> ())
	InputActions.bind(name, function(actionState: InputActions.State, arg: any?)
		if actionState == "begin" and (UIState.anyOpen() or MiniInput.editing()) then
			return
		end
		handler(actionState == "begin", arg)
	end)
end

-- Ở căn cứ chỉ dùng súng, dao trong khu tập bắn (D-089). Người gục không bắn, không ngắm (D-101). Không cầm súng thì
-- không có ngắm, thay đạn, đổi chế độ.
local function refreshAvailable()
	local model = (Players.LocalPlayer :: Player).Character
	local allowed = Place.role() ~= "base"
		or state.trial == true
		or state.devPractice == true -- súng thử của menu dev ra tay ở mọi chỗ
		or (model ~= nil and model:GetAttribute(Attributes.InShootingRange) == true)
	if model and model:GetAttribute(Attributes.Downed) == true then
		allowed = false
		triggerHeld = false
		shotsLeft = 0 -- loạt đang bắn dở cũng dừng
		sendTrigger(false)
	end
	local def = gunDef()
	local gun = allowed and def ~= nil
	InputActions.setAvailable("weapon", allowed)
	InputActions.setAvailable("fire", allowed and (gun or meleeDef() ~= nil))
	InputActions.setAvailable("aim", gun and def ~= nil and def.aimTime ~= nil)
	InputActions.setAvailable("inspect", gun)
	InputActions.setAvailable("reload", gun)
	InputActions.setAvailable("fire_mode", gun)
	InputActions.setAvailable("ammo_tier", gun)
end

function CombatController:Start()
	Net.event("WeaponState").OnClientEvent:Connect(function(incoming: any)
		if type(incoming) ~= "table" then
			return
		end
		local slotChanged = incoming.slot ~= state.slot or incoming.item ~= state.item
		state = incoming :: WeaponState
		state.reloadEnds = if type(incoming.reloadLeft) == "number" then os.clock() + incoming.reloadLeft else nil
		drawEnds = if type(incoming.drawLeft) == "number" then os.clock() + incoming.drawLeft else nil
		state.drawEnds = drawEnds
		refreshGun()
		if slotChanged then
			-- Đổi món thì phải bóp cò lại (server cũng coi như đã nhả).
			bloom = 0
			shotsLeft = 0
			fireDue = 0
			sendTrigger(false)
			setAiming(aimHeld)
		end
		refreshAvailable()
		notify()
	end)

	Net.event("HitConfirm").OnClientEvent:Connect(function(headshot: any, killed: any, penetrated: any)
		for _, callback in hitListeners do
			task.spawn(callback, headshot == true, killed == true, penetrated ~= false)
		end
	end)

	Net.event("ShotFired").OnClientEvent
		:Connect(function(shooter: any, origin: any, direction: any, speed: any, range: any, audio: any)
			if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" then
				return
			end
			local ignore = if typeof(shooter) == "Instance" then shooter else nil
			local muzzle = if ignore then heldMuzzle(ignore) else nil
			if type(audio) == "table" then
				AudioController.shot(Guns.byItem[audio.id], audio.muted, audio.both, muzzle or origin, false)
			end
			Tracers.fire(
				ignore,
				origin,
				direction,
				tonumber(speed) or 600,
				tonumber(range) or 400,
				muzzle,
				audio ~= false
			)
		end)

	bind("fire", function(begin: boolean)
		triggerHeld = begin and canAct()
		local gun = gunDef()
		local mode: Types.FireMode = if gun then modeOf(gun) else "semi"
		sendTrigger(triggerHeld)
		if triggerHeld then
			shotsLeft = CombatMath.shotsPerPull(mode, if gun then gun.burstCount else nil)
		elseif mode == "auto" then
			shotsLeft = 0
		end
	end)
	bind("aim", function(begin: boolean)
		setAiming(begin)
	end)
	-- arg = cấp đạn (kéo nút thay đạn trên điện thoại để chọn cấp): đổi sang cấp đó rồi thay đạn.
	bind("reload", function(begin: boolean, tier: any?)
		if begin then
			if type(tier) == "number" then
				CombatController.switchAmmo(tier)
			end
			Net.event("Reload"):FireServer()
		end
	end)
	bind("fire_mode", function(begin: boolean)
		local building = RoomState.own and UserInputService:IsKeyDown(Enum.KeyCode.B)
		if begin and not building then
			Net.event("SwitchFireMode"):FireServer()
		end
	end)
	bind("weapon", function(begin: boolean, slot: any?)
		if begin and (slot == "gun1" or slot == "gun2" or slot == "melee") then
			Net.event("Equip"):FireServer(slot)
		end
	end)
	-- Đổi cấp đạn cho lần thay đạn sau (phím T); arg = cấp, nil = cấp kế tiếp.
	bind("ammo_tier", function(begin: boolean, tier: any?)
		if begin then
			CombatController.switchAmmo(if type(tier) == "number" then tier else nil)
			for _, callback in ammoKeyListeners do
				task.spawn(callback)
			end
		end
	end)

	local function watchCharacter(model: Model)
		model:GetAttributeChangedSignal(Attributes.InShootingRange):Connect(refreshAvailable)
		model:GetAttributeChangedSignal(Attributes.Downed):Connect(refreshAvailable)
		refreshAvailable()
	end
	local player = Players.LocalPlayer :: Player
	if player.Character then
		watchCharacter(player.Character)
	end
	player.CharacterAdded:Connect(watchCharacter)
	refreshAvailable()

	UIState.onChanged(function()
		if UIState.anyOpen() then
			triggerHeld = false
			shotsLeft = 0
			sendTrigger(false)
			-- Trả cả trạng thái giữ của hành động: ngắm trên điện thoại là chạm bật, chạm tắt nên không có lần nhả.
			InputActions.trigger("aim", "end")
			setAiming(false)
		end
	end)

	LiveGuns.onChanged(function()
		refreshGun()
		refreshAvailable()
		notify()
	end)
	RunService.Heartbeat:Connect(step)
end

return CombatController
