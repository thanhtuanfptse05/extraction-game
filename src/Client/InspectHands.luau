--!strict
-- Use the avatar's geometry. The clip supplies contact points, not joint angles.
local RunService = game:GetService("RunService")
local GunRig = require(script.Parent.Gun.GunRig)
local Classic = require(script.Parent.Gun.ClassicArms)
local Hands = {}
type Limb = {
	palm: BasePart,
	lower: BasePart?,
	upper: BasePart?,
	grip: Vector3,
	wrist: Vector3,
	lowerWrist: Vector3,
	elbow: Vector3,
	upperElbow: Vector3,
}
export type State = {
	rig: GunRig.Arms?,
	classic: Classic.Rig?,
	torso: BasePart,
	right: Limb?,
	left: Limb?,
	connection: RBXScriptConnection?,
	r: CFrame?,
	l: CFrame?,
}

local function get(model: Model, name: string): BasePart?
	local obj = model:FindFirstChild(name)
	return if obj and obj:IsA("BasePart") then obj else nil
end
local function copy(source: BasePart, view: Model, k: number): BasePart
	local part = if source.Archivable then source:Clone() else Instance.new("Part")
	if not source.Archivable then
		part.Color = source.Color
		part.Material = source.Material
		part.Name = source.Name
	end
	for _, obj in part:GetChildren() do
		if
			not (obj:IsA("DataModelMesh") or obj:IsA("SurfaceAppearance") or obj:IsA("Decal") or obj:IsA("Attachment"))
		then
			obj:Destroy()
		end
	end
	for _, obj in part:GetDescendants() do
		if obj:IsA("LuaSourceContainer") or obj:IsA("Constraint") or obj:IsA("ParticleEmitter") then
			obj:Destroy()
		end
	end
	part.Size = source.Size * k
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.LocalTransparencyModifier = 0
	part.Parent = view
	return part
end

local function limb(model: Model, view: Model?, rig: GunRig.Arms?, side: string): Limb?
	local palm = get(model, side .. "Hand")
	local lower = get(model, side .. "LowerArm")
	local upper = get(model, side .. "UpperArm")
	local block = get(model, side .. " Arm")
	local source = block or (if rig then palm else lower or upper or palm)
	if not source then
		return nil
	end
	local grip = source:FindFirstChild(side .. "GripAttachment")
	local handle = if grip and grip:IsA("Attachment") then grip.Position else Vector3.zero
	local arm = if rig then (if side == "Right" then rig.right else rig.left) else nil
	if block or not palm or not lower or not upper or not arm then
		if not view then
			return nil
		end
		local k = math.min(1, 0.69 / math.max(source.Size.X, source.Size.Z))
		local part = copy(source, view, k)
		-- R6 has no wrist or elbow. Place the grip near the end of the single arm.
		local y = math.clamp(source.Size.Y * 0.5 + handle.Y, 0.2, 0.35) * k
		part.Size = Vector3.new(part.Size.X, math.max(3.95, part.Size.Y), part.Size.Z)
		return {
			palm = part,
			grip = Vector3.new(0, -part.Size.Y * 0.5 + y, 0),
			wrist = Vector3.zero,
			lowerWrist = Vector3.zero,
			elbow = Vector3.zero,
			upperElbow = Vector3.zero,
		}
	end
	local k = if view
		then math.min(
			1,
			0.68 / math.max(palm.Size.X, palm.Size.Z),
			0.8 / math.max(lower.Size.X, lower.Size.Z, upper.Size.X, upper.Size.Z)
		)
		else 1
	local top = if view then copy(upper, view, k) else upper
	local pivot = arm.elbow.c0.Position * k
	if view then
		-- Only the hidden shoulder end needs extra reach. Keep the elbow seam fixed.
		local extra = math.max(0, 3.2 - top.Size.Y)
		top.Size += Vector3.yAxis * extra
		pivot -= Vector3.yAxis * (extra * 0.5)
	end
	return {
		palm = if view then copy(palm, view, k) else palm,
		lower = if view then copy(lower, view, k) else lower,
		upper = top,
		grip = handle * k,
		wrist = arm.wrist.c1.Position * k,
		lowerWrist = arm.wrist.c0.Position * k,
		elbow = arm.elbow.c1.Position * k,
		upperElbow = pivot,
	}
end

function Hands.new(model: Model, view: Model?): State?
	local torso = get(model, "UpperTorso") or get(model, "Torso") or get(model, "HumanoidRootPart")
	if not torso then
		return nil
	end
	local rig = GunRig.arms(model)
	local classic = if not rig then Classic.new(model) else nil
	if not view and not rig and not classic then
		return nil
	end
	local state: State = {
		rig = rig,
		classic = classic,
		torso = torso,
		right = limb(model, view, rig, "Right"),
		left = limb(model, view, rig, "Left"),
	}
	if view then
		for _, child in model:GetChildren() do
			if child.Archivable and (child:IsA("Shirt") or child:IsA("BodyColors") or child:IsA("CharacterMesh")) then
				child:Clone().Parent = view
			end
		end
		local dummy = Instance.new("Humanoid")
		dummy.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		dummy.RequiresNeck = false
		dummy.Parent = view
	else
		state.connection = RunService.PreSimulation:Connect(function()
			local r, l = state.r, state.l
			if not torso.Parent or not r or not l then
				return
			end
			if classic then
				Classic.pose(classic, r.Position, l.Position)
			elseif rig then
				GunRig.poseHands(rig, torso.CFrame, r, l)
			end
		end)
	end
	return state
end

function Hands.base(state: State, right: CFrame, left: CFrame): CFrame
	local clearance = state.torso.Size.Z * 0.5 + 0.24
	local depth = math.max(if state.rig then 1.24 * state.rig.reach else 1.35, clearance + math.max(right.Z, left.Z))
	return state.torso.CFrame * CFrame.new(0, state.torso.Size.Y * 0.16, -depth)
end

local function preview(arm: Limb, at: CFrame, side: number, handles: boolean, camera: CFrame?)
	local center = at.Position
	local away = math.clamp((side * center.X - 0.15) * 1.6, 0, 1)
	local margin = if handles then 0 else math.max(0, arm.palm.Size.X - 0.46) * 0.4
	local grip = center + Vector3.new(side * margin * away, -margin * (1 - away), 0)
	-- All three segments use the same elbow direction and twist reference.
	-- Keep a continuous frame even when the item flips or crosses the screen.
	local x = math.clamp(0.46 - side * center.X * 0.17, 0.19, 0.72) * side
	local axis = Vector3.new(x, -0.85, 0.72).Unit
	local frame = CFrame.fromMatrix(Vector3.zero, axis:Cross(Vector3.new(0, -1, -1)).Unit, axis)
	if camera then
		grip = camera * grip
		frame = camera.Rotation * frame
	end
	local lower, upper = arm.lower, arm.upper
	if not lower or not upper then
		arm.palm.CFrame = CFrame.new(grip) * frame * CFrame.new(-arm.grip)
		return
	end
	-- Flat block hands have no thumb and stay flush with the forearm.
	local curl = math.clamp((arm.palm.Size.Y / math.max(0.01, arm.palm.Size.X) - 0.7) * 2.5, 0, 1)
	local twist = side * 1.12 * curl + at.RightVector.Y * (0.08 + 0.16 * curl)
	local fore = frame * CFrame.Angles(0, twist, 0)
	local hand = fore * CFrame.Angles(curl * (-0.14 + 0.08 * at.LookVector.Y), 0, side * 0.08 * curl)
	arm.palm.CFrame = CFrame.new(grip) * hand * CFrame.new(-arm.grip)
	local wrist = arm.palm.CFrame * arm.wrist
	lower.CFrame = CFrame.new(wrist) * fore * CFrame.new(-arm.lowerWrist)
	local elbow = lower.CFrame * arm.elbow
	local shoulder = fore * CFrame.Angles(0.12, 0, side * 0.065)
	upper.CFrame = CFrame.new(elbow) * shoulder * CFrame.new(-arm.upperElbow)
end

function Hands.weapon(state: State, camera: CFrame, gun: CFrame, right: CFrame, left: CFrame)
	local localGun = camera:ToObjectSpace(gun)
	if state.right then
		preview(state.right, localGun * right, 1, true, camera)
	end
	if state.left then
		preview(state.left, localGun * left, -1, true, camera)
	end
end

local function world(arm: Limb?, at: CFrame): CFrame
	if not arm then
		return at
	end
	return at * CFrame.Angles(math.pi / 2, 0, 0) * CFrame.new(-arm.grip)
end
function Hands.pose(state: State, origin: CFrame, r: CFrame, l: CFrame, handles: boolean)
	if state.connection then
		state.r = origin * world(state.right, r)
		state.l = origin * world(state.left, l)
	else
		if state.right then
			preview(state.right, origin * r, 1, handles)
		end
		if state.left then
			preview(state.left, origin * l, -1, handles)
		end
	end
end
function Hands.release(state: State)
	if state.connection then
		state.connection:Disconnect()
		if state.rig then
			GunRig.releaseHands(state.rig)
		end
		if state.classic then
			Classic.release(state.classic)
		end
	end
end
return Hands
