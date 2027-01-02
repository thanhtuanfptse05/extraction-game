--!strict
-- Hoạt ảnh cầm súng cho mọi người chơi trên máy này (20 khẩu tháo lắp, Models/GunClips).
--   * Mỗi khung chọn một đoạn cho phần dưới (đứng, đi, chạy, ngồi, lăn) và một đoạn cho phần trên (cầm, ngắm, bắn,
--     thay đạn, cầm súng lên, Inspect), trộn dần khi đổi đoạn, rồi Client/Gun/GunRig ghi vào khớp nhân vật.
--   * Trạng thái của người khác đọc từ thuộc tính nhân vật (Contracts/Attributes) và Remote ShotFired, nên không cần
--     tải hoạt ảnh lên Roblox. Inspect gửi mốc thời gian trên khẩu đang cầm.
--   * Thời gian thay đạn và cầm súng lên theo chỉ số súng: đoạn hoạt ảnh tự co giãn cho khớp.
--   * Inspect (phím I): người đứng cạnh thấy tay thật, chỉ người cầm đổi camera và HUD.
-- Người gục, nằm giường, chết, hay cầm món không phải súng thì trả khớp về cho hoạt ảnh mặc định.

local Hands = require(script.Parent.Parent.InspectHands)
local InspectHud = require(script.Parent.Parent.UI.InspectHud)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local CharStats = require(ReplicatedStorage.Shared.Core.CharStats)
local CombatMath = require(ReplicatedStorage.Shared.Core.CombatMath)
local CombatConfig = require(ReplicatedStorage.Shared.Config.Combat)
local AudioConfig = require(ReplicatedStorage.Shared.Config.GunAudio)
local Timeline = require(ReplicatedStorage.Shared.View.GunAudioTimeline)
local GunClip = require(ReplicatedStorage.Shared.Models.GunClip)
local GunModels = require(ReplicatedStorage.Shared.Models.GunModels)
local Guns = require(ReplicatedStorage.Shared.Config.Guns)
local InputActions = require(ReplicatedStorage.Shared.View.InputActions)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local LiveGuns = require(ReplicatedStorage.Shared.Core.LiveGuns)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local CameraController = require(script.Parent.CameraController)
local AudioController = require(script.Parent.AudioController)
local CombatController = require(script.Parent.CombatController)
local CrouchController = require(script.Parent.CrouchController)
local GunEffects = require(script.Parent.Parent.Gun.GunEffects)
local GunMotion = require(script.Parent.Parent.Gun.GunMotion)
local Classic = require(script.Parent.Parent.Gun.ClassicArms)
local GunRig = require(script.Parent.Parent.Gun.GunRig)
local InspectHold = require(script.Parent.Parent.Gun.InspectHold)
local MovementController = require(script.Parent.MovementController)
local Tracers = require(script.Parent.Parent.UI.Tracers)
local UIState = require(script.Parent.Parent.UI.UIState)

local GunAnimController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local HELD_NAME = "HeldItem" -- tên model do HeldVisualService đặt
local FADE = Guns.fade

type Layer = {
	key: string,
	from: GunRig.Poses?,
	left: number,
	total: number,
	last: GunRig.Poses?,
}
type Action = {
	audio: Timeline.Plan,
	kind: string, -- "reload" | "draw" | "roll" | "mode" | "dry" | "inspect"
	name: string,
	clip: GunClip.Clip,
	started: number,
	rate: number,
	spin: number, -- lăn sang ngang: cả người xoay về hướng lăn
}
type Fire = {
	shot: number,
	at: number,
	rate: number,
	cased: boolean,
	pitch: number,
	stopped: number?,
	pump: boolean,
	audio: Timeline.Plan?,
}
type State = {
	player: Player,
	character: Model,
	humanoid: Humanoid,
	rig: GunRig.Rig | Classic.Rig,
	gun: GunMotion.Gun,
	model: Model,
	grip: Motor6D,
	partsChanged: boolean,
	partAdded: RBXScriptConnection?,
	partRemoved: RBXScriptConnection?,
	muzzle: Attachment?,
	eject: Attachment?,
	weapon: Types.GunDef?,
	lower: Layer,
	upper: Layer,
	phase: number,
	idle: number,
	turn: number,
	pitch: number,
	action: Action?,
	fire: Fire?,
	observedInspect: number?,
	rollMark: any,
	reloadMark: any,
	hold: number, -- 0 đến 1: đang chuyển sang dáng khoe súng (chỉ với người khác)
	carry: GunMotion.Carry?,
	rear: { Vector3 }?, -- góc phần sau súng, tính một lần cho mỗi bộ mảnh
	spinSince: number?, -- nòng quay (M134) bắt đầu lấy đà lúc nào
	motor: Sound?,
	motorPhase: string?,
	aiming: boolean?,
	contacts: { [Sound]: { plan: Timeline.Plan, at: number } },
}

local states: { [Player]: State } = {}
local inspecting = false
local replica: Model? = nil
local arms: Hands.State? = nil
local rightContact = CFrame.identity
local leftContact = CFrame.identity
local hiddenParts: { [BasePart]: number } = {}
local addedDuringInspect: RBXScriptConnection?
local removedDuringInspect: RBXScriptConnection?

local bodies: { [GunClip.Clip]: { [string]: GunClip.Track } } = setmetatable({}, { __mode = "k" }) :: any

local function trackOf(clip: GunClip.Clip, name: string): GunClip.Track
	local map = bodies[clip]
	if map == nil then
		map = {}
		for _, track in clip.body do
			map[track[1]] = track
		end
		bodies[clip] = map
	end
	return map[name]
end

local function sample(library: GunClip.Library, clip: GunClip.Clip, frame: number, names: { string }): GunRig.Poses
	local out: GunRig.Poses = {}
	for _, name in names do
		out[name] = GunClip.sample(library, trackOf(clip, name), frame)
	end
	return out
end

local function newLayer(): Layer
	return { key = "", from = nil, left = 0, total = 0, last = nil }
end

-- Trộn từ tư thế đang hiện sang đoạn mới trong `fade` giây.
local function blend(layer: Layer, key: string, target: GunRig.Poses, fade: number, dt: number): GunRig.Poses
	if layer.key ~= key then
		layer.key = key
		layer.from = layer.last
		layer.total = fade
		layer.left = fade
	end
	local from = layer.from
	local out = target
	if from and layer.left > 0 and layer.total > 0 then
		layer.left -= dt
		local t = math.clamp(1 - layer.left / layer.total, 0, 1)
		t = t * t * (3 - 2 * t)
		out = {}
		for name, pose in target do
			out[name] = GunClip.blend(from[name] or pose, pose, t)
		end
	else
		layer.from = nil
	end
	layer.last = out
	return out
end

local function gripOf(model: Model): Motor6D?
	local found = model:FindFirstChild("GunGrip", true)
	return if found and found:IsA("Motor6D") then found else nil
end

local function attachmentOf(model: Model, name: string): Attachment?
	local found = model:FindFirstChild(name, true)
	return if found and found:IsA("Attachment") then found else nil
end

local function restoreHidden()
	if addedDuringInspect then
		addedDuringInspect:Disconnect()
		addedDuringInspect = nil
	end
	if removedDuringInspect then
		removedDuringInspect:Disconnect()
		removedDuringInspect = nil
	end
	for part, value in hiddenParts do
		if part.Parent then
			part.LocalTransparencyModifier = value
		end
	end
	table.clear(hiddenParts)
end

local function stopInspect()
	if inspecting then
		inspecting = false
		local current = states[Players.LocalPlayer]
		if current and current.model.Parent then
			Net.event("InspectGun"):FireServer(current.model, false)
		end
		if replica then
			replica:Destroy()
			replica = nil
		end
		arms = nil
		InspectHud.restore()
		CameraController.setOverride(nil)
		restoreHidden()
		local mine = states[Players.LocalPlayer :: Player]
		if mine and mine.action and mine.action.kind == "inspect" then
			mine.action = nil
		end
	end
end

local function source(state: State): Vector3?
	return if state.player == Players.LocalPlayer then nil else state.rig.root.Position
end

-- Tiếng cơ khí có thể bắt đầu trước lúc chốt chạm. Hủy cả phần lấy đà nếu đổi động tác.
local function cancelPending(state: State, now: number, all: boolean)
	for sound, contact in state.contacts do
		local current = (state.action and state.action.audio == contact.plan)
			or (state.fire and state.fire.audio == contact.plan)
		if all or not current then
			AudioController.stop(sound)
			state.contacts[sound] = nil
		elseif now >= contact.at or sound.Parent == nil then
			state.contacts[sound] = nil
		end
	end
end

local function advance(state: State, plan: Timeline.Plan, elapsed: number, dt: number)
	if plan.next > #plan.events then
		return
	end
	Timeline.advance(plan, elapsed, function(key, skip, remaining)
		local sound = AudioController.gun(state.gun.id, key, source(state), { skip = skip })
		if sound and remaining > 0 then
			state.contacts[sound] = { plan = plan, at = os.clock() + remaining }
		end
	end, dt)
end

local function spinSound(state: State, spinning: boolean)
	local fire = state.fire
	local phase = if fire and not fire.stopped then "hold" elseif spinning and not fire then "start" else nil
	if phase == state.motorPhase then
		local sound = state.motor
		if sound and sound.Parent and sound.Parent:IsA("Attachment") then
			sound.Parent.WorldPosition = state.rig.root.Position
		end
		return
	end
	AudioController.stop(state.motor)
	local old = state.motorPhase
	state.motorPhase = phase
	if phase == "hold" then
		state.motor = AudioController.gun(state.gun.id, phase, source(state), { loop = true })
	elseif phase == "start" then
		local seconds = if state.weapon then state.weapon.spinUpTime or 1 else 1
		state.motor = AudioController.gun(state.gun.id, phase, source(state), { speed = 1 / math.max(0.05, seconds) })
	elseif old == "start" then
		state.motor = AudioController.gun(state.gun.id, "cancel", source(state), { skip = AudioConfig.spinCancel })
	else
		state.motor = AudioController.gun(state.gun.id, "stop", source(state))
	end
end

local function drop(player: Player)
	local state = states[player]
	if state == nil then
		return
	end
	if player == Players.LocalPlayer then
		stopInspect()
	end
	states[player] = nil
	cancelPending(state, os.clock(), true)
	AudioController.stop(state.motor)
	if
		state.character.Parent
		and state.humanoid.Health > 0
		and player.Character == state.character
		and player.Parent
	then
		AudioController.gun("kit", "stow", source(state))
	end
	if state.partAdded then
		state.partAdded:Disconnect()
	end
	if state.partRemoved then
		state.partRemoved:Disconnect()
	end
	CrouchController.setDriven(player, false)
	GunMotion.destroy(state.gun)
	if state.character.Parent then
		if state.rig.classic then
			Classic.release(state.rig)
			state.grip.Transform = CFrame.identity
		else
			GunRig.release(state.rig, state.grip)
		end
	end
end

local function play(state: State, kind: string, name: string, seconds: number?, spin: number?): boolean
	local clip = state.gun.library.clips[name]
	if clip == nil then
		return false
	end
	local length = GunClip.seconds(clip)
	local rate = if seconds and seconds > 0.05 then length / seconds else 1
	local count, interval = nil :: number?, nil :: number?
	local weapon = state.weapon
	if kind == "reload" and weapon and weapon.reloadPerShell and seconds then
		local buff = CharStats.mul(state.character:GetAttribute(Attributes.BuffReloadMul))
		interval = weapon.reloadTime
		count = math.max(
			1,
			math.round((CharStats.reloadBase(seconds, buff) - CombatConfig.shellReloadOpen) / weapon.reloadTime)
		)
	end
	state.action = {
		audio = Timeline.action(state.gun.id, kind, clip, rate, count, CombatConfig.shellReloadOpen, interval),
		kind = kind,
		name = name,
		clip = clip,
		started = os.clock(),
		rate = rate,
		spin = spin or 0,
	}
	return true
end

local function reloadClip(state: State, empty: boolean): string
	local clips = state.gun.library.clips
	if empty then
		return if clips.reloadEmpty then "reloadEmpty" else "reload"
	end
	return if clips.reload then "reload" else "reloadEmpty"
end

local function weaponOf(model: Model): Types.GunDef?
	local id = model:GetAttribute("ItemId")
	local def = if type(id) == "string" then Items.byId[id] else nil
	return if def and def.weapon then LiveGuns.get(def.weapon) else nil
end

local function start(player: Player, character: Model, humanoid: Humanoid, model: Model): State?
	local rig = GunRig.new(character) or Classic.new(character)
	local grip = gripOf(model)
	if rig == nil or grip == nil then
		return nil
	end
	local gun = GunMotion.new(model)
	if gun == nil then
		return nil
	end
	local weapon = weaponOf(model)
	local state: State = {
		player = player,
		character = character,
		humanoid = humanoid,
		rig = rig,
		gun = gun,
		model = model,
		grip = grip,
		partsChanged = false,
		muzzle = attachmentOf(model, "Muzzle"),
		eject = attachmentOf(model, "Eject"),
		weapon = weapon,
		lower = newLayer(),
		upper = newLayer(),
		phase = 0,
		idle = 0,
		turn = 0,
		pitch = 0,
		action = nil,
		fire = nil,
		rollMark = if player == Players.LocalPlayer then false else character:GetAttribute(Attributes.RollUntil),
		reloadMark = nil,
		hold = 0,
		carry = nil,
		rear = nil,
		spinSince = nil,
		contacts = {},
	}
	-- Coalesce a whole replication batch. Refresh before animating or framing
	-- the weapon, without scanning its hierarchy every frame.
	local function invalidate(item: Instance)
		if item:IsA("BasePart") or item.Name == "GunPart" or item:IsA("Attachment") then
			state.partsChanged = true
		end
	end
	state.partAdded = model.DescendantAdded:Connect(invalidate)
	state.partRemoved = model.DescendantRemoving:Connect(invalidate)
	states[player] = state
	CrouchController.setDriven(player, not rig.classic)
	-- Cả lần cất món cũ và cầm súng lên (WeaponService), để tay giơ xong đúng lúc bắn được.
	local wait = character:GetAttribute(Attributes.DrawFor)
	play(state, "draw", "draw", if type(wait) == "number" then wait elseif weapon then weapon.drawTime else nil)
	return state
end

-- Nhân vật có đang cầm súng tháo lắp và còn cử động bình thường không.
local function find(player: Player): (Model?, Humanoid?, Model?)
	local character = player.Character
	if character == nil or character.Parent == nil then
		return nil, nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local model = character:FindFirstChild(HELD_NAME)
	if humanoid == nil or humanoid.Health <= 0 or humanoid.Sit or model == nil or not model:IsA("Model") then
		return nil, nil, nil
	end
	if model:GetAttribute("Gun") == nil then
		return nil, nil, nil
	end
	if character:GetAttribute(Attributes.Downed) == true or character:GetAttribute(Attributes.Resting) == true then
		return nil, nil, nil
	end
	return character, humanoid, model
end

-- Một phát vừa nổ. `direction` để người khác thấy súng chỉ đúng hướng ngẩng, cúi.
local function onShot(player: Player, direction: Vector3?, pumpMode: boolean)
	local state = states[player]
	if state == nil then
		return
	end
	if player == Players.LocalPlayer then
		stopInspect()
	elseif state.action and state.action.kind == "inspect" then
		state.action = nil
	end
	local clips = state.gun.library.clips
	local pump = pumpMode and clips.firePump ~= nil
	local clip = if pump then clips.firePump else clips.fire
	local now = os.clock()
	local fire = state.fire
	local shot = 1
	if fire and fire.stopped == nil and now - fire.at < 1.6 then
		shot = fire.shot + 1
	end
	-- Khẩu phải kéo khóa mỗi phát: súng bắn nhanh hơn đoạn dựng thì chạy nhanh lên cho kịp.
	local rate = 1
	if (Guns.cycle[state.gun.id] or pump) and state.weapon then
		local rpm = if pump then CombatMath.rpmOf(state.weapon, "pump") else state.weapon.rpm
		rate = Timeline.fireRate(clip, CombatMath.fireInterval(rpm))
	end
	local pitch = if direction then math.asin(math.clamp(direction.Unit.Y, -1, 1)) else 0
	local cycle = if pump or Guns.cycle[state.gun.id] then Timeline.cycle(state.gun.id, rate) else nil
	state.fire =
		{ shot = shot, at = now, rate = rate, cased = false, pitch = pitch, stopped = nil, pump = pump, audio = cycle }
	if state.action and state.action.kind ~= "roll" then
		state.action = nil
	end
	-- Lửa và vỏ đạn của người đang ngắm góc nhìn thứ nhất do AimViewController vẽ.
	local muzzle = state.muzzle
	if muzzle and not (player == Players.LocalPlayer and CameraController.firstPerson() > 0.5) then
		GunEffects.flash(muzzle.WorldCFrame, Tracers.folder())
	end
end

local function fireSpin(state: State, clip: GunClip.Clip, fire: Fire, now: number): number?
	-- M134: đang bắn thì chạy vòng đoạn quay đều, ngừng bắn thì chạy đoạn hãm.
	local ready, down = 0, clip.n - 1
	for _, mark in clip.marks do
		if mark[2] == "SpinReady" then
			ready = mark[1]
		elseif mark[2] == "SpinDown" then
			down = mark[1]
		end
	end
	local interval = if state.weapon then CombatMath.fireInterval(state.weapon.rpm) else 0.1
	if fire.stopped == nil and now - fire.at > interval * 2.5 then
		fire.stopped = now
	end
	if fire.stopped then
		local frame = down + (now - fire.stopped) * GunClip.FPS
		return if frame < clip.n - 1 then frame else nil
	end
	return ready + (now * GunClip.FPS) % math.max(1, down - ready)
end

-- Project each visible part onto the four sides of the camera frustum.
-- The invisible Main pivot can be well outside the actual weapon.
local function extent(frame: CFrame, half: Vector3, normal: Vector3): number
	local axis = frame:VectorToObjectSpace(normal)
	return frame.Position:Dot(normal)
		+ math.abs(axis.X) * half.X
		+ math.abs(axis.Y) * half.Y
		+ math.abs(axis.Z) * half.Z
end

local function frameGun(state: State, eye: CFrame, fov: number, previous: Vector3, dt: number): Vector3
	local camera = workspace.CurrentCamera
	local size = if camera then camera.ViewportSize else Vector2.new(16, 9)
	local tangent = math.tan(math.rad(fov / 2))
	local y = tangent * 0.78
	local x = tangent * math.clamp(size.X / math.max(1, size.Y), 0.1, 2) * 0.67
	local r, l, u, d = Vector3.new(1, 0, x), Vector3.new(-1, 0, x), Vector3.new(0, 1, y), Vector3.new(0, -1, y)
	local right, left, up, down = -math.huge, -math.huge, -math.huge, -math.huge
	local function include(part: BasePart)
		if part.Transparency >= 1 then
			return
		end
		local cf = eye:ToObjectSpace(part.CFrame)
		local half = part.Size * 0.5
		right = math.max(right, extent(cf, half, r))
		left = math.max(left, extent(cf, half, l))
		up = math.max(up, extent(cf, half, u))
		down = math.max(down, extent(cf, half, d))
	end
	for _, piece in state.gun.pieces do
		include(piece.part)
	end
	-- Follow the held magazine, not spent shells falling away.
	local main = state.grip.Part1
	if main then
		GunMotion.alignInspect(state.gun, main)
		local hand = main.CFrame * leftContact.Position
		for _, piece in state.gun.loose do
			if (piece.instance.Position - hand).Magnitude < 1.4 and piece.instance.Size.Magnitude > 0.4 then
				include(piece.instance)
			end
		end
	end
	if right == -math.huge then
		return previous
	end
	-- Solve for the nearest depth that fits. Smooth the return but never clip a moving muzzle.
	local needed = math.max(0, (right + left) / (2 * x), (up + down) / (2 * y))
	local back = needed + math.max(0, previous.Z - needed) * math.exp(-dt * 3)
	local target = Vector3.new((right - left) * 0.5, (up - down) * 0.5, back)
	local smooth = previous:Lerp(target, 1 - math.exp(-dt * 8))
	return Vector3.new(
		math.clamp(smooth.X, right - x * back, math.max(right - x * back, x * back - left)),
		math.clamp(smooth.Y, up - y * back, math.max(up - y * back, y * back - down)),
		back
	)
end

local function inspectCamera(state: State): (CFrame, number) -> (CFrame, number)
	local config = Guns.inspect
	local begun = os.clock()
	local offset = CFrame.lookAt(Vector3.new(table.unpack(config.eye)), Vector3.new(table.unpack(config.look)))
	local shift = Vector3.zero
	local last = begun
	local fov = config.fovOf[state.gun.id] or config.fov
	return function(normal: CFrame, normalFov: number): (CFrame, number)
		local action = state.action
		local left = math.huge
		if action and action.kind == "inspect" then
			left = GunClip.seconds(action.clip) / action.rate - (os.clock() - action.started)
		end
		local t = math.clamp(math.min(os.clock() - begun, left) / config.ease, 0, 1)
		t = t * t * (3 - 2 * t)
		local now = os.clock()
		local eye = state.rig.root.CFrame * offset
		shift = frameGun(state, eye, fov, shift, now - last)
		last = now
		return normal:Lerp(eye * CFrame.new(shift), t), normalFov + (fov - normalFov) * t
	end
end

local function hideForInspect(state: State)
	restoreHidden()
	-- Keep the same camera arms for every rig.
	local view = Instance.new("Model")
	view.Name = "GunInspectArms"
	local fitted = Hands.new(state.character, view, true)
	if fitted and fitted.right and fitted.left then
		arms = fitted
		replica = view
	else
		view:Destroy()
	end
	-- Equipment and accessories can finish loading or change during the clip.
	local function hide(item: Instance)
		if not item:IsA("BasePart") or item:IsDescendantOf(state.model) or hiddenParts[item] ~= nil then
			return
		end
		local isArm = item.Parent == state.character and (item.Name:match("Arm$") or item.Name:match("Hand$"))
		if arms or not isArm then
			hiddenParts[item] = item.LocalTransparencyModifier
			item.LocalTransparencyModifier = 1
		end
	end
	addedDuringInspect = state.character.DescendantAdded:Connect(hide)
	removedDuringInspect = state.character.DescendantRemoving:Connect(function(item)
		if item:IsA("BasePart") and hiddenParts[item] ~= nil then
			item.LocalTransparencyModifier = hiddenParts[item]
			hiddenParts[item] = nil
		end
	end)
	for _, item in state.character:GetDescendants() do
		hide(item)
	end
end

local function startInspect()
	local character = Players.LocalPlayer.Character
	if character and character:GetAttribute(Attributes.InspectCode) then
		return
	end
	local state = states[Players.LocalPlayer :: Player]
	if inspecting then
		stopInspect()
		return
	end
	if state == nil or CombatController.isAiming() or UIState.anyOpen() then
		return
	end
	local action = state.action
	if
		action
		and (
			action.kind == "reload"
			or action.kind == "roll"
			or (action.kind == "draw" and os.clock() - action.started < GunClip.seconds(action.clip) / action.rate)
		)
	then
		return
	end
	if MovementController.isRolling() or MovementController.isSprinting() then
		return
	end
	state.fire = nil
	if play(state, "inspect", "inspect") then
		inspecting = true
		Net.event("InspectGun"):FireServer(state.model, true)
		InspectHud.hide()
		hideForInspect(state)
		CameraController.setOverride(inspectCamera(state))
	end
end

local function rollHeading(rig: GunRig.Rig | Classic.Rig): (number, boolean)
	local velocity = rig.root.CFrame:VectorToObjectSpace(rig.root.AssemblyLinearVelocity)
	local heading = if Vector2.new(velocity.X, velocity.Z).Magnitude > Guns.walkFrom
		then math.atan2(-velocity.X, -velocity.Z)
		else 0
	local back = math.abs(heading) > math.rad(100)
	return if back then heading - math.sign(heading) * math.pi else heading, back
end

-- Cùng clip lăn R15 đã có trong game, dùng riêng phần cơ thể khi không có súng.
local bodyRolls: {
	[Player]: {
		character: Model,
		mark: boolean | number,
		rig: GunRig.Rig?,
		started: number?,
		heading: number,
		back: boolean,
	},
} =
	{}
local rollLibrary = GunModels.library("m4a1")
local rollDuration = Movement.rollDuration + 0.12

local function clearBodyRoll(player: Player)
	local roll = bodyRolls[player]
	if roll and roll.rig then
		GunRig.release(roll.rig, nil)
		CrouchController.setDriven(player, false)
	end
	bodyRolls[player] = nil
end

local function updateBodyRoll(player: Player)
	local character = player.Character
	local human = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if
		not character
		or not human
		or human.Health <= 0
		or human.Sit
		or character:GetAttribute(Attributes.Downed)
		or character:GetAttribute(Attributes.Resting)
	then
		clearBodyRoll(player)
		return
	end
	local mine = player == Players.LocalPlayer
	local replicated = character:GetAttribute(Attributes.RollUntil)
	local mark = if mine
		then MovementController.isRolling()
		else if type(replicated) == "number" then replicated else false
	local roll = bodyRolls[player]
	if not roll or roll.character ~= character then
		clearBodyRoll(player)
		local created = { character = character, mark = if mine then false else mark, heading = 0, back = false }
		bodyRolls[player] = created
		roll = created
	end
	if mark ~= roll.mark then
		roll.mark = mark
		if mark then
			local rig = GunRig.new(character)
			if rig then
				roll.rig = rig
				roll.started = os.clock()
				roll.heading, roll.back = rollHeading(rig)
				CrouchController.setDriven(player, true)
			end
		end
	end
	local rig, started = roll.rig, roll.started
	if rig and started then
		local progress = (os.clock() - started) / rollDuration
		if progress >= 1 then
			GunRig.release(rig, nil)
			roll.rig, roll.started = nil, nil
			CrouchController.setDriven(player, false)
			return
		end
		local clip = if roll.back then rollLibrary.clips.rollBack else rollLibrary.clips.roll
		local frame = progress * (clip.n - 1)
		GunRig.apply(
			rig,
			sample(rollLibrary, clip, frame, GunRig.LOWER),
			sample(rollLibrary, clip, frame, GunRig.UPPER),
			{
				pitch = 0,
				lift = CrouchController.lowered(player),
				turn = 0,
				spin = roll.heading,
			},
			nil
		)
	end
end

local function shellAt(state: State, fire: Fire, now: number)
	if fire.cased or Guns.keepsCase[state.gun.id] then
		return
	end
	local delay = (if fire.pump then AudioConfig.pumpEject else Guns.cycle[state.gun.id] or 0) / fire.rate
	if now - fire.at < delay then
		return
	end
	fire.cased = true
	local eject = state.eject
	if eject and not (state.player == Players.LocalPlayer and CameraController.firstPerson() > 0.5) then
		GunEffects.case(
			eject.WorldCFrame,
			state.rig.root.AssemblyLinearVelocity,
			0.45 * state.gun.library.scale,
			Tracers.folder(),
			state.gun.id
		)
	end
end

-- Số súng vừa đổi trong menu chỉnh súng: hoạt ảnh theo số mới.
local function refreshWeapons()
	for _, state in states do
		state.weapon = weaponOf(state.model)
	end
end

-- HR and HL describe palm origins. A block hand ends at its contact point.
-- Ease out of the attachment when the clip deliberately takes a hand away.
-- Also returns how close the hand is to that point (0 to 1).
local function contact(frame: CFrame, main: BasePart?, name: string): (CFrame, number)
	local point = main and main:FindFirstChild(name)
	if not point or not point:IsA("Attachment") then
		return frame, 0
	end
	local delta = point.Position - frame.Position
	local near = math.clamp((1.05 - delta.Magnitude) / 0.43, 0, 1)
	local weight = near * near * (3 - 2 * near)
	return frame + delta * weight, weight
end

-- Dáng khoe súng của người khác: chuyển dần vào và ra, bị ngắt thì về nhanh.
local HOLD_EASE, HOLD_CUT = 0.3, 0.1
local CHEST_GAP = 0.3 -- chừa cho tấm giáp ngực
local function holdOf(state: State, upper: GunRig.Poses, frame: number, dt: number): InspectHold.Contacts?
	local action = state.action
	if action and action.kind == "inspect" then
		state.hold = math.min(1, state.hold + dt / HOLD_EASE)
	else
		local busy = action ~= nil or state.fire ~= nil or state.character:GetAttribute(Attributes.Aiming) == true
		state.hold = math.max(0, state.hold - dt / (if busy then HOLD_CUT else HOLD_EASE))
	end
	local main = state.grip.Part1
	if state.hold <= 0 or not main then
		return nil
	end
	local right = contact(GunModels.poseCFrame(upper.HR, 1), main, "Grip")
	local left, support = contact(GunModels.poseCFrame(upper.HL, 1), main, "Support")
	local magazine
	left, magazine = GunMotion.magazineHold(state.gun, left, frame)
	local grip, rest = main:FindFirstChild("Grip"), main:FindFirstChild("Support")
	local hold = if grip and grip:IsA("Attachment") then grip.Position else right.Position
	local rear = state.rear or GunMotion.rearCorners(state.gun, hold)
	state.rear = rear
	local torso = state.character:FindFirstChild("UpperTorso") or state.character:FindFirstChild("Torso")
	return {
		rear = rear,
		front = -(if torso and torso:IsA("BasePart") then torso.Size.Z / 2 else 0.5) - CHEST_GAP,
		weight = state.hold * state.hold * (3 - 2 * state.hold),
		right = right.Position,
		grip = hold,
		left = left.Position,
		support = support,
		magazine = magazine,
		long = grip ~= nil and rest ~= nil and grip:IsA("Attachment") and rest:IsA("Attachment") and (
			grip.Position - rest.Position
		).Magnitude > 0.7,
	}
end

local function update(player: Player, dt: number)
	local character, humanoid, model = find(player)
	local state: State? = states[player]
	if character and character:GetAttribute(Attributes.InspectCode) then
		drop(player)
		return
	end
	if state and (state.model ~= model or state.character ~= character) then
		drop(player)
		state = nil
	end
	if character == nil or humanoid == nil or model == nil then
		updateBodyRoll(player)
		return
	end
	clearBodyRoll(player)
	local active = state or start(player, character, humanoid, model)
	if active == nil then
		return
	end
	if active.partsChanged then
		active.gun.pieces = GunMotion.collectPieces(model)
		active.rear = nil
		active.muzzle = attachmentOf(model, "Muzzle")
		active.eject = attachmentOf(model, "Eject")
		active.partsChanged = false
	end
	local now = os.clock()
	local mine = player == Players.LocalPlayer
	local clips = active.gun.library.clips
	local root = active.rig.root

	-- Đang làm gì.
	local crouching = if mine
		then MovementController.isCrouching()
		else character:GetAttribute(Attributes.Crouching) == true
	local aiming = if mine then CombatController.isAiming() else character:GetAttribute(Attributes.Aiming) == true
	if active.aiming ~= aiming then
		if aiming or active.aiming ~= nil then
			AudioController.gun("kit", if aiming then "aim" else "lower", source(active))
		end
		active.aiming = aiming
	end
	local velocity = root.CFrame:VectorToObjectSpace(root.AssemblyLinearVelocity)
	local speed = math.sqrt(velocity.X ^ 2 + velocity.Z ^ 2)
	local moving = speed > Guns.walkFrom
	local running = speed > Guns.runFrom and not crouching and not aiming

	if not mine then
		local stamp = model:GetAttribute(Attributes.GunInspectStart) :: number?
		local changed = stamp ~= active.observedInspect
		active.observedInspect = stamp
		if aiming or running or stamp == nil then
			if active.action and active.action.kind == "inspect" then
				active.action = nil
			end
		elseif
			changed
			and type(stamp) == "number"
			and clips.inspect
			and not character:GetAttribute(Attributes.ReloadFor)
			and not character:GetAttribute(Attributes.RollUntil)
		then
			local elapsed = math.max(0, workspace:GetServerTimeNow() - stamp)
			if elapsed < GunClip.seconds(clips.inspect) and play(active, "inspect", "inspect") then
				active.fire = nil
				if active.action then
					active.action.started = now - elapsed
				end
			end
		end
	end

	-- Lăn: của mình đọc thẳng, người khác báo bằng thuộc tính RollUntil đổi giá trị.
	local rollMark: any = if mine then MovementController.isRolling() else character:GetAttribute(Attributes.RollUntil)
	if rollMark ~= active.rollMark then
		active.rollMark = rollMark
		if rollMark then
			local heading, back = rollHeading(active.rig)
			if mine then
				stopInspect()
			end
			active.fire = nil
			play(active, "roll", if back then "rollBack" else "roll", rollDuration, heading)
		end
	end
	-- Thay đạn: cả lần thay dài ReloadFor giây.
	local reloadFor = character:GetAttribute(Attributes.ReloadFor)
	if reloadFor ~= active.reloadMark then
		active.reloadMark = reloadFor
		local action = active.action
		if type(reloadFor) == "number" then
			if mine then
				stopInspect()
			end
			active.fire = nil
			play(
				active,
				"reload",
				reloadClip(active, character:GetAttribute(Attributes.ReloadEmpty) == true),
				reloadFor
			)
		elseif
			action
			and action.kind == "reload"
			and now - action.started < GunClip.seconds(action.clip) * 0.95 / action.rate
		then
			active.action = nil -- bị hủy giữa chừng
		end
	end
	if inspecting and mine and (aiming or running or UIState.anyOpen()) then
		stopInspect()
	end

	local action = active.action
	local actionFrame = 0
	cancelPending(active, now, false)
	if action then
		local elapsed = math.max(0, now - action.started)
		actionFrame = Timeline.frame(action.audio, elapsed, elapsed * action.rate * GunClip.FPS)
		advance(active, action.audio, elapsed, dt)
		if actionFrame >= action.clip.n - 1 then
			if action.kind == "inspect" and mine then
				stopInspect()
			end
			active.action = nil
			action = nil
		end
	end

	-- Phần dưới: hông và chân.
	local name = "stand"
	if crouching then
		name = if moving then "crouchWalk" else "crouch"
	elseif running then
		name = "run"
	elseif moving then
		name = if aiming and clips.aimWalk then "aimWalk" else "walk"
	end
	local heading = if moving then math.atan2(-velocity.X, -velocity.Z) else 0
	local direction = 1
	if math.abs(heading) > math.rad(95) then
		heading -= math.sign(heading) * math.pi
		direction = -1
	end
	local limit = math.rad(Guns.hipTurn)
	active.turn += (math.clamp(heading, -limit, limit) - active.turn) * math.min(1, dt * 10)
	local moveClip = clips[name]
	active.idle += dt
	local moveFrame
	if moving and moveClip.speed then
		active.phase += dt * GunClip.FPS * direction * math.clamp(speed / moveClip.speed, 0.4, 1.6) / math.max(
			1,
			moveClip.n - 1
		)
		active.phase %= 1
		moveFrame = active.phase * (moveClip.n - 1)
	else
		moveFrame = GunClip.frameAt(moveClip, active.idle)
	end

	-- Phần trên.
	local upperKey, upperClip, upperFrame = name, moveClip, moveFrame
	local fade = FADE.move
	local partClip: GunClip.Clip?, partFrame = nil, 0
	if aiming and clips.aim then
		upperKey, upperClip = "aim", if moving and not crouching then clips.aimWalk or clips.aim else clips.aim
		upperFrame = if upperClip == moveClip then moveFrame else 0
	end
	local fire = active.fire
	-- Nòng quay lấy đà trước viên đầu (GunDef.spinUpTime): chạy phần đầu đoạn bắn cho vừa số giây đó.
	if character:GetAttribute(Attributes.Spinning) == true then
		local since = active.spinSince or now
		active.spinSince = since
		if fire == nil and Guns.spin[active.gun.id] then
			local ready = clips.fire.n - 1
			for _, mark in clips.fire.marks do
				if mark[2] == "SpinReady" then
					ready = mark[1]
				end
			end
			local seconds = math.max(0.05, if active.weapon then active.weapon.spinUpTime or 1 else 1)
			upperKey, upperClip, fade = "fire", clips.fire, FADE.action
			upperFrame = ready * math.min(1, (now - since) / seconds)
			partClip, partFrame = upperClip, upperFrame
		end
	else
		active.spinSince = nil
	end
	if fire then
		local elapsed = (now - fire.at) * fire.rate
		local clip = if fire.pump then clips.firePump else clips.fire
		if fire.audio then
			advance(active, fire.audio, now - fire.at, dt)
		end
		if Guns.spin[active.gun.id] then
			local frame = fireSpin(active, clip, fire, now)
			if frame then
				upperKey, upperClip, upperFrame, fade = "fire", clip, frame, FADE.action
				partClip, partFrame = clip, frame
			else
				active.fire = nil
			end
		else
			local aimed = aiming and not fire.pump and clips.fireAim ~= nil
			local body = if aimed then clips.fireAim else clip
			local frame = GunClip.fireFrame(body, fire.shot, elapsed)
			partClip, partFrame = clip, GunClip.actionFrame(clip, fire.shot, elapsed)
			local over = frame >= body.n - 1 or (running and not fire.audio and now - fire.at > Guns.fireHoldRunning)
			if over then
				active.fire = nil
				partClip = nil
			else
				upperKey, upperClip, upperFrame, fade = if aimed then "fireAim" else "fire", body, frame, FADE.fire
			end
		end
		shellAt(active, fire, now)
	end
	if Guns.spin[active.gun.id] then
		spinSound(active, active.spinSince ~= nil)
	end
	local lowerKey, lowerClip, lowerFrame, spin = name, moveClip, moveFrame, 0
	if action then
		upperKey, upperClip, upperFrame, fade = action.name, action.clip, actionFrame, FADE.action
		partClip, partFrame = action.clip, actionFrame
		if action.kind == "roll" then
			lowerKey, lowerClip, lowerFrame, spin = action.name, action.clip, actionFrame, action.spin
		end
	end

	-- Ngẩng, cúi theo hướng nhìn khi súng đang giơ lên bắn hay ngắm.
	local wanted = 0
	if fire or (aiming and action == nil) then
		if mine then
			local camera = workspace.CurrentCamera
			wanted = if camera then math.asin(math.clamp(camera.CFrame.LookVector.Y, -1, 1)) else 0
		elseif fire then
			wanted = fire.pitch
		end
	end
	local most = math.rad(Guns.pitchMax)
	active.pitch += (math.clamp(wanted, -most, most) - active.pitch) * math.min(1, dt * 16)

	local lift = CrouchController.lowered(player)
	local lower =
		blend(active.lower, lowerKey, sample(active.gun.library, lowerClip, lowerFrame, GunRig.LOWER), FADE.move, dt)
	local upper =
		blend(active.upper, upperKey, sample(active.gun.library, upperClip, upperFrame, GunRig.UPPER), fade, dt)
	if mine and inspecting and arms then
		rightContact = contact(GunModels.poseCFrame(upper.HR, 1), active.grip.Part1, "Grip")
		leftContact = contact(GunModels.poseCFrame(upper.HL, 1), active.grip.Part1, "Support")
	end
	local hold = if mine then nil else holdOf(active, upper, partFrame, dt)
	local tip: Vector3?
	if active.rig.classic then
		tip = Classic.weapon(active.rig, upper, active.pitch, active.grip, hold)
	else
		tip = GunRig.apply(active.rig, lower, upper, {
			pitch = active.pitch,
			inspecting = action ~= nil and action.kind == "inspect",
			hold = hold,
			lift = lift,
			turn = if spin ~= 0 or lowerKey == "roll" or lowerKey == "rollBack" then 0 else active.turn,
			spin = spin,
		}, active.grip)
	end
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local hand = character:FindFirstChild("LeftHand") or character:FindFirstChild("Left Arm")
	active.carry = if tip
			and hold
			and torso
			and torso:IsA("BasePart")
		then {
			torso = torso,
			tip = tip,
			weight = hold.magazine * hold.weight,
			thick = if hand and hand:IsA("BasePart") then hand.Size.Z / 2 else 0.5,
		}
		else nil
	GunMotion.apply(
		active.gun,
		partClip,
		partFrame,
		root.CFrame * CFrame.new(0, lift, 0),
		Tracers.folder(),
		action ~= nil and (action.kind == "inspect" or active.upper.from ~= nil)
	)
	if mine and inspecting and arms then
		leftContact = GunMotion.magazineContact(active.gun, leftContact, partFrame)
	end
end

function GunAnimController:Start()
	RunService:BindToRenderStep("GunInspectArms", Enum.RenderPriority.Camera.Value + 4, function()
		for player, other in states do
			local action, main = other.action, other.grip.Part1
			if action and main then
				if action.kind ~= "inspect" then
					-- Súng còn đang chuyển sang dáng của đoạn mới: vật rời đi theo súng, không theo chỗ cuối của dáng.
					GunMotion.alignInspect(other.gun, main)
				elseif player ~= Players.LocalPlayer then
					GunMotion.alignInspect(other.gun, main, other.carry)
				end
			end
		end
		local view, fit = replica, arms
		if not view or not fit then
			return
		end
		local state = states[Players.LocalPlayer]
		local camera = workspace.CurrentCamera
		local main = state and state.grip.Part1
		if not main or not camera or not state or state.action == nil then
			return
		end
		for part in hiddenParts do
			if part.Parent then
				part.LocalTransparencyModifier = 1
			end
		end
		-- Lưng sát tường thì camera làm mờ cả nhân vật, kể cả súng; lúc khoe chỉ còn súng và hai tay nên luôn vẽ rõ.
		for _, piece in state.gun.pieces do
			piece.part.LocalTransparencyModifier = 0
		end
		Hands.weapon(fit, camera.CFrame, main.CFrame, rightContact, leftContact)
		view.Parent = camera
	end)
	Players.PlayerRemoving:Connect(function(player)
		drop(player)
		clearBodyRoll(player)
	end)
	LiveGuns.onChanged(refreshWeapons)
	CombatController.onShoot(function(direction: Vector3)
		onShot(Players.LocalPlayer :: Player, direction, CombatController.state().fireMode == "pump")
	end)
	CombatController.onDry(function()
		local state = states[Players.LocalPlayer :: Player]
		if state and state.action == nil then
			play(state, "dry", "dry")
		elseif not state then
			local item = CombatController.state().item
			if item and Guns.byItem[item] then
				AudioController.gun(Guns.byItem[item], "dry", nil)
			end
		end
	end)
	Net.event("ShotFired").OnClientEvent
		:Connect(function(shooter: any, _: any, direction: any, _speed: any, _range: any, audio: any)
			if audio == false then
				return
			end
			local player = if typeof(shooter) == "Instance" and shooter:IsA("Model")
				then Players:GetPlayerFromCharacter(shooter)
				else nil
			if player and player ~= Players.LocalPlayer then
				onShot(
					player,
					if typeof(direction) == "Vector3" then direction else nil,
					type(audio) == "table" and audio.pump == true
				)
			end
		end)
	local mode: string? = nil
	local item, slot = nil :: string?, nil :: string?
	CombatController.onState(function(incoming)
		local state = states[Players.LocalPlayer :: Player]
		if
			state
			and item == incoming.item
			and slot == incoming.slot
			and mode
			and incoming.fireMode
			and incoming.fireMode ~= mode
		then
			if state.action or not play(state, "mode", "mode") then
				AudioController.gun(state.gun.id, "selector", nil)
			end
		end
		item, slot = incoming.item, incoming.slot
		mode = incoming.fireMode
	end)
	InputActions.bind("inspect", function(actionState: InputActions.State)
		if actionState == "begin" then
			startInspect()
		end
	end)

	local failed: { [Player]: number } = {}
	-- Sau khi hoạt ảnh mặc định của khung này đã tính xong, trước khi vật lý chạy (như CrouchController).
	RunService.PreSimulation:Connect(function(dt: number)
		for _, player in Players:GetPlayers() do
			local ok, err = pcall(function()
				update(player, dt)
			end)
			if not ok then
				-- Một người lỗi không làm hỏng hoạt ảnh của người khác; ghi tối đa vài dòng.
				failed[player] = (failed[player] or 0) + 1
				if failed[player] <= 3 then
					Log.error(`hoạt ảnh súng của {player.Name}: {err}`)
				end
			end
		end
	end)
end

return GunAnimController
