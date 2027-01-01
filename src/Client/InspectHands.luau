--!strict
-- Collectibles keep the original block hands. The weapon camera has its own articulated arms.
local RunService = game:GetService("RunService")
local GunRig = require(script.Parent.Gun.GunRig)
local Classic = require(script.Parent.Gun.ClassicArms)
local CameraArms = require(script.Parent.Gun.InspectArms)
local Hands = {}
type Limb = { palm: BasePart, grip: Vector3, source: BasePart?, segments: CameraArms.Segments? }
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
local function limb(model: Model, view: Model?, torso: BasePart, side: string, weapon: boolean?): Limb?
	local source = get(model, side .. "Hand")
		or get(model, side .. " Arm")
		or get(model, side .. "LowerArm")
		or get(model, side .. "UpperArm")
	if not view then
		if not source then
			return nil
		end
		local grip = source:FindFirstChild(side .. "GripAttachment")
		return { palm = source, grip = if grip and grip:IsA("Attachment") then grip.Position else Vector3.zero }
	end
	if weapon then
		local skin = (source or get(model, "Head") or torso).Color
		local pieces = CameraArms.make(model, view, side, skin)
		return { palm = pieces.palm, grip = Vector3.new(0, -0.056, 0), source = source, segments = pieces }
	end
	-- Mesh outlines vary even when the attachment positions coincide.
	local part = Instance.new("Part")
	part.Name = side .. " Arm"
	part.Size = Vector3.new(0.64, 3.95, 0.64)
	part.Color = (source or get(model, "Head") or torso).Color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Parent = view
	local made: Limb = { palm = part, source = source, grip = Vector3.new(0, -part.Size.Y * 0.5 + 0.22, 0) }
	return made
end

function Hands.new(model: Model, view: Model?, weapon: boolean?): State?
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
		right = limb(model, view, torso, "Right", weapon),
		left = limb(model, view, torso, "Left", weapon),
	}
	if view and weapon then
		CameraArms.dress(model, view)
	end
	if not view then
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
	if arm.source and arm.source.Parent then
		arm.palm.Color = arm.source.Color
	end
	if camera and arm.segments then
		CameraArms.pose(arm.segments, camera, at, side)
		return
	end
	local center = at.Position
	local away = math.clamp((side * center.X - 0.15) * 1.6, 0, 1)
	local margin = if handles then 0 else math.max(0, arm.palm.Size.X - 0.46) * 0.4
	local grip = center + Vector3.new(side * margin * away, -margin * (1 - away), 0)
	-- Keep a continuous frame even when the item flips or crosses the screen.
	local x = math.clamp(0.46 - side * center.X * 0.17, 0.19, 0.72) * side
	local axis = Vector3.new(x, -0.85, 0.72).Unit
	local frame = CFrame.fromMatrix(Vector3.zero, axis:Cross(Vector3.new(0, -1, -1)).Unit, axis)
	arm.palm.CFrame = CFrame.new(grip) * frame * CFrame.new(-arm.grip)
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
