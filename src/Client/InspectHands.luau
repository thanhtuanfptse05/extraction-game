--!strict
-- The authored poses are contact points only. Never substitute another character's hands.
local RunService = game:GetService("RunService")
local GunRig = require(script.Parent.Gun.GunRig)
local Hands = {}
type Limb = {
	palm: BasePart,
	lower: BasePart,
	upper: BasePart,
	upperSize: Vector3,
	grip: Vector3,
	wrist: Vector3,
	lowerWrist: Vector3,
	elbow: Vector3,
	upperElbow: Vector3,
}
export type State = {
	rig: GunRig.Rig,
	torso: BasePart,
	right: Limb,
	left: Limb,
	connection: RBXScriptConnection?,
	r: CFrame?,
	l: CFrame?,
}

local function part(model: Model, name: string, view: Model?): BasePart
	local source = model:FindFirstChild(name) :: BasePart
	if not view then
		return source
	end
	local copy = source:Clone()
	for _, obj in copy:GetDescendants() do
		if
			obj:IsA("JointInstance")
			or obj:IsA("Constraint")
			or obj:IsA("LuaSourceContainer")
			or obj:IsA("Sound")
			or obj:IsA("ParticleEmitter")
		then
			obj:Destroy()
		end
	end
	copy.Anchored = true
	copy.CanCollide = false
	copy.CanQuery = false
	copy.CanTouch = false
	copy.LocalTransparencyModifier = 0
	copy.Parent = view
	return copy
end

local function limb(model: Model, view: Model?, rig: GunRig.Rig, side: string): Limb
	local arm = if side == "Right" then rig.right else rig.left
	local palm = part(model, side .. "Hand", view)
	local grip = palm:FindFirstChild(side .. "GripAttachment") :: Attachment?
	return {
		palm = palm,
		lower = part(model, side .. "LowerArm", view),
		upper = part(model, side .. "UpperArm", view),
		upperSize = (model:FindFirstChild(side .. "UpperArm") :: BasePart).Size,
		grip = if grip then grip.Position else Vector3.zero,
		wrist = arm.wrist.c1.Position,
		lowerWrist = arm.wrist.c0.Position,
		elbow = arm.elbow.c1.Position,
		upperElbow = arm.elbow.c0.Position,
	}
end

function Hands.new(model: Model, view: Model?): State?
	local rig = GunRig.new(model)
	local torso = model:FindFirstChild("UpperTorso") :: BasePart?
	if not rig or not torso then
		return nil
	end
	if view then
		for _, child in model:GetChildren() do
			if child:IsA("Shirt") or child:IsA("BodyColors") or child:IsA("CharacterMesh") then
				child:Clone().Parent = view
			end
		end
	end
	local state: State =
		{ rig = rig, torso = torso, right = limb(model, view, rig, "Right"), left = limb(model, view, rig, "Left") }
	if view then
		local dummy = Instance.new("Humanoid")
		dummy.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		dummy.RequiresNeck = false
		dummy.Parent = view
	else
		state.connection = RunService.PreSimulation:Connect(function()
			local r, l = state.r, state.l
			if torso.Parent and r and l then
				GunRig.poseHands(rig, torso.CFrame, r, l)
			end
		end)
	end
	return state
end

function Hands.base(state: State, right: CFrame, left: CFrame): CFrame
	-- Keep both grip points in front of the chest as the item turns toward the viewer.
	local clearance = state.torso.Size.Z * 0.5 + 0.24
	local depth = math.max(1.24 * state.rig.reach, clearance + math.max(right.Z, left.Z))
	return state.torso.CFrame * CFrame.new(0, state.torso.Size.Y * 0.16, -depth)
end

-- Rotate Roblox's downward hand axis into the authored forward direction.
local function grip(arm: Limb, at: CFrame, side: number): CFrame
	local outward = side * math.max(0, arm.palm.Size.X - 0.46) * 0.35
	return (at + Vector3.new(outward, 0, 0)) * CFrame.Angles(math.pi / 2, 0, 0) * CFrame.new(-arm.grip)
end

-- Keep the shoulder end below the viewport even for short arms when the
-- authored camera pulls back. Only extend the off-screen end of the replica.
local function preview(arm: Limb, pose: CFrame, side: number)
	arm.palm.CFrame = pose
	local wrist = pose * arm.wrist
	local axis = Vector3.new(side * 0.45, -0.8, 0.45).Unit
	local turn = CFrame.fromRotationBetweenVectors((arm.elbow - arm.lowerWrist).Unit, axis)
	arm.lower.CFrame = CFrame.new(wrist) * turn * CFrame.new(-arm.lowerWrist)
	local elbow = arm.lower.CFrame * arm.elbow
	local length = math.max(arm.upperSize.Y, elbow.Y - elbow.Z * 0.45 + 0.65)
	local scale = Vector3.new(1, length / arm.upperSize.Y, 1)
	arm.upper.Size = arm.upperSize * scale
	local back = CFrame.fromRotationBetweenVectors(Vector3.yAxis, Vector3.new(side * 0.21, -0.95, 0.25).Unit)
	arm.upper.CFrame = CFrame.new(elbow) * back * CFrame.new(-arm.upperElbow * scale)
end

function Hands.pose(state: State, origin: CFrame, r: CFrame, l: CFrame, handles: boolean)
	local right = origin * grip(state.right, r, if handles then 0 else 1)
	local left = origin * grip(state.left, l, if handles then 0 else -1)
	if state.connection then
		state.r = right
		state.l = left
	else
		preview(state.right, right, 1)
		preview(state.left, left, -1)
	end
end

function Hands.release(state: State)
	if state.connection then
		state.connection:Disconnect()
		GunRig.releaseHands(state.rig)
	end
end
return Hands
