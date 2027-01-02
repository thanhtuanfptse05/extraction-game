--!strict
-- R6 has a single rigid segment on each side. Never move the shoulder pivot.
local GunClip = require(game:GetService("ReplicatedStorage").Shared.Models.GunClip)
local GunModels = require(game:GetService("ReplicatedStorage").Shared.Models.GunModels)
local InspectHold = require(script.Parent.InspectHold)
local Classic = {}
export type Arm = { motor: Motor6D, grip: Vector3 }
export type Rig = { root: BasePart, torso: BasePart, right: Arm, left: Arm, classic: true }

local function readArm(torso: BasePart, side: string): Arm?
	local motor = torso:FindFirstChild(side .. " Shoulder")
	if not motor or not motor:IsA("Motor6D") or motor.Part0 ~= torso or not motor.Part1 then
		return nil
	end
	local part = motor.Part1
	local grip = part:FindFirstChild(side .. "GripAttachment")
	local pos = if grip and grip:IsA("Attachment") then grip.Position else Vector3.new(0, -part.Size.Y * 0.38, 0)
	pos = Vector3.new(pos.X, math.max(pos.Y, -part.Size.Y * 0.4), pos.Z)
	return { motor = motor, grip = pos }
end
function Classic.new(model: Model): Rig?
	local torso = model:FindFirstChild("Torso")
	local root = model:FindFirstChild("HumanoidRootPart")
	if not torso or not torso:IsA("BasePart") or not root or not root:IsA("BasePart") then
		return nil
	end
	local right, left = readArm(torso, "Right"), readArm(torso, "Left")
	if not right or not left then
		return nil
	end
	return { classic = true, torso = torso, root = root, right = right, left = left }
end

local function point(arm: Arm, goal: Vector3): CFrame
	local m = arm.motor
	local delta = goal - m.C0.Position
	local localAxis = arm.grip - m.C1.Position
	local rest = m.C0.Rotation * m.C1.Rotation:Inverse()
	local turn = if delta.Magnitude > 0.001 and localAxis.Magnitude > 0.001
		then CFrame.fromRotationBetweenVectors(rest * localAxis.Unit, delta.Unit) * rest
		else rest
	m.Transform = m.C0.Rotation:Inverse() * turn * m.C1.Rotation
	return m.C0 * m.Transform * m.C1:Inverse()
end

function Classic.shoulders(rig: Rig): (Vector3, Vector3)
	return rig.right.motor.C0.Position, rig.left.motor.C0.Position
end

-- Hai tay chỉ về `right`, `left` (hệ thân).
function Classic.reach(rig: Rig, right: Vector3, left: Vector3)
	point(rig.right, right)
	point(rig.left, left)
end

-- Trả về đầu tay trái trong hệ thân khi đang khoe súng (`hold`), để đặt băng đạn lên.
function Classic.weapon(
	rig: Rig,
	upper: { [string]: GunClip.Pose },
	pitch: number,
	grip: Motor6D,
	hold: InspectHold.Contacts?
): Vector3?
	local frame = CFrame.Angles(pitch, 0, 0) * GunModels.poseCFrame(upper.UT, 1).Rotation
	local gun = CFrame.new(rig.right.motor.C0.Position) * frame * GunModels.poseCFrame(upper.GN, 1)
	local goal = gun * GunModels.poseCFrame(upper.HR, 1)
	local armFrame = point(rig.right, goal.Position)
	local actual = armFrame * rig.right.grip
	gun += actual - goal.Position
	point(rig.left, (gun * GunModels.poseCFrame(upper.HL, 1)).Position)
	grip.Transform = grip.C0:Inverse() * armFrame:Inverse() * gun * grip.C1
	if not hold or hold.weight <= 0 then
		return nil
	end
	local right, left = rig.right.motor, rig.left.motor
	local beforeRight, beforeLeft, beforeGrip = right.Transform, left.Transform, grip.Transform
	local held, rightTip, leftTip = InspectHold.gun(right.C0.Position, left.C0.Position, 1, gun.Rotation, hold)
	local heldArm = point(rig.right, rightTip)
	held += heldArm * rig.right.grip - held * hold.right
	local leftEnd = point(rig.left, leftTip) * rig.left.grip
	right.Transform = beforeRight:Lerp(right.Transform, hold.weight)
	left.Transform = beforeLeft:Lerp(left.Transform, hold.weight)
	grip.Transform = beforeGrip:Lerp(grip.C0:Inverse() * heldArm:Inverse() * held * grip.C1, hold.weight)
	return leftEnd
end

function Classic.release(rig: Rig)
	for _, armData in { rig.right, rig.left } do
		if armData.motor.Parent then
			armData.motor.Transform = CFrame.identity
		end
	end
end
return Classic
