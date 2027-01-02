--!strict
-- Đặt tư thế nhân vật R15 đang cầm súng tháo lắp: thân, đầu, chân theo rãnh của Models/GunClip, hai tay tự giải theo
-- chỗ bàn tay nắm trên súng. Mỗi khung chỉ ghi Transform của khớp, nên không cần tải hoạt ảnh lên Roblox và áp được
-- cho mọi vóc người. Cách giải tay chép đúng cách lúc dựng hoạt ảnh (khuỷu là bản lề, hướng khuỷu theo rãnh ER, EL).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GunClip = require(ReplicatedStorage.Shared.Models.GunClip)
local GunModels = require(ReplicatedStorage.Shared.Models.GunModels)
local InspectHold = require(script.Parent.InspectHold)

export type Poses = { [string]: GunClip.Pose }
type Joint = { object: any, c0: CFrame, c1: CFrame }
type Arm = {
	shoulder: Joint,
	elbow: Joint,
	wrist: Joint,
	upper: Vector3, -- vai tới khuỷu, trong hệ cánh tay trên
	lower: Vector3, -- khuỷu tới cổ tay, trong hệ cẳng tay
}
type Leg = { hip: Joint, knee: Joint, ankle: Joint }
export type Rig = {
	classic: false,
	character: Model,
	root: BasePart,
	base: Joint,
	waist: Joint,
	neck: Joint,
	right: Arm,
	left: Arm,
	legs: { R: Leg, L: Leg },
	reach: number, -- tay dài gấp bao nhiêu lần khung chuẩn lúc dựng
	height: number, -- chân dài gấp bao nhiêu lần khung chuẩn
}
export type Options = {
	inspecting: boolean?,
	hold: InspectHold.Contacts?, -- dáng khoe súng cho người ngoài nhìn
	pitch: number, -- ngẩng (dương), radian: thân trên chịu một nửa, súng và đầu chịu nửa còn lại
	lift: number, -- HumanoidRootPart đang bị hạ bấy nhiêu stud (ngồi)
	turn: number, -- hông và chân xoay về hướng đi, radian
	spin: number, -- cả người xoay (lăn sang ngang), radian
}

local GunRig = {}

local ARM = 1.488 -- vai tới cổ tay của khung chuẩn

GunRig.UPPER = { "UT", "HD", "GN", "HR", "HL", "ER", "EL" }
GunRig.LOWER = { "LT", "1R", "1L", "2R", "2L", "3R", "3L" }

local function joint(character: Model, partName: string, name: string): Joint?
	local part = character:FindFirstChild(partName)
	local found: any = part and part:FindFirstChild(name)
	if found == nil then
		return nil
	end
	if found:IsA("Motor6D") then
		return { object = found, c0 = found.C0, c1 = found.C1 }
	end
	-- Avatar mới: AnimationConstraint nối hai Attachment, cũng có Transform.
	if found:IsA("AnimationConstraint") and found.Attachment0 and found.Attachment1 then
		return { object = found, c0 = found.Attachment0.CFrame, c1 = found.Attachment1.CFrame }
	end
	return nil
end

local function arm(character: Model, side: string): Arm?
	local shoulder = joint(character, side .. "UpperArm", side .. "Shoulder")
	local elbow = joint(character, side .. "LowerArm", side .. "Elbow")
	local wrist = joint(character, side .. "Hand", side .. "Wrist")
	if shoulder == nil or elbow == nil or wrist == nil then
		return nil
	end
	return {
		shoulder = shoulder,
		elbow = elbow,
		wrist = wrist,
		upper = elbow.c0.Position - shoulder.c1.Position,
		lower = wrist.c0.Position - elbow.c1.Position,
	}
end

local function leg(character: Model, side: string): Leg?
	local hip = joint(character, side .. "UpperLeg", side .. "Hip")
	local knee = joint(character, side .. "LowerLeg", side .. "Knee")
	local ankle = joint(character, side .. "Foot", side .. "Ankle")
	if hip == nil or knee == nil or ankle == nil then
		return nil
	end
	return { hip = hip, knee = knee, ankle = ankle }
end

-- nil khi nhân vật chưa nạp đủ khớp (thử lại khung sau).
function GunRig.new(character: Model): Rig?
	local root = character:FindFirstChild("HumanoidRootPart")
	local base = joint(character, "LowerTorso", "Root")
	local waist = joint(character, "UpperTorso", "Waist")
	local neck = joint(character, "Head", "Neck")
	local right, left = arm(character, "Right"), arm(character, "Left")
	local rightLeg, leftLeg = leg(character, "Right"), leg(character, "Left")
	if root == nil or not root:IsA("BasePart") or base == nil or waist == nil or neck == nil then
		return nil
	end
	if right == nil or left == nil or rightLeg == nil or leftLeg == nil then
		return nil
	end
	local shin = rightLeg.ankle.c0.Position - rightLeg.knee.c1.Position
	local thigh = rightLeg.knee.c0.Position - rightLeg.hip.c1.Position
	return {
		classic = false,
		character = character,
		root = root,
		base = base,
		waist = waist,
		neck = neck,
		right = right,
		left = left,
		legs = { R = rightLeg, L = leftLeg },
		reach = math.clamp((math.abs(right.upper.Y) + math.abs(right.lower.Y)) / ARM, 0.6, 1.6),
		height = math.clamp((math.abs(shin.Y) + math.abs(thigh.Y)) / 1.748, 0.6, 1.6),
	}
end

local function rotation(pose: GunClip.Pose): CFrame
	return CFrame.new(0, 0, 0, pose.qx, pose.qy, pose.qz, pose.qw)
end

-- Ghi Transform để phần con có hướng `child` khi phần cha có hướng `parent` (cùng hệ).
local function turnTo(target: Joint, parent: CFrame, child: CFrame)
	target.object.Transform = target.c0.Rotation:Inverse()
		* parent.Rotation:Inverse()
		* child.Rotation
		* target.c1.Rotation
end

-- CFrame phần con khi khớp nối đúng chỗ và phần con có hướng `child`.
local function follow(target: Joint, parent: CFrame, child: CFrame): CFrame
	local pivot = parent * target.c0.Position
	local turned = child.Rotation
	return turned + (pivot - turned * target.c1.Position)
end

local function basis(first: Vector3, second: Vector3): CFrame
	return CFrame.fromMatrix(Vector3.zero, first, second, first:Cross(second))
end

-- Tay hai đoạn: hướng cánh tay trên và cẳng tay để đầu tay tới `target`, khuỷu nhô về phía `pole` (pole ngắn hơn
-- STRAIGHT: khuỷu duỗi quá thẳng). `extra` nối dài cẳng tay, để bàn tay thẳng hàng cũng được tính vào tầm với.
local function bendArm(limb: Arm, torso: CFrame, target: Vector3, pole: Vector3, extra: number): (CFrame?, CFrame?)
	local shoulder = torso * limb.shoulder.c0.Position
	local toward = target - shoulder
	local distance = toward.Magnitude
	if distance < 1e-3 then
		return nil, nil
	end
	local upper, lower = limb.upper, limb.lower
	local side = upper.X + lower.X
	local a = math.abs(upper.Y)
	local b = math.sqrt(lower.Y ^ 2 + lower.Z ^ 2)
	if a < 0.001 or b < 0.001 then
		return nil, nil
	end
	if extra > 0 then
		local grow = (b + extra) / b
		lower = Vector3.new(lower.X, lower.Y * grow, lower.Z * grow)
		b += extra
	end
	local lean = math.atan2(lower.Z, -lower.Y)
	local longest = math.sqrt(side * side + (a + b) ^ 2) - 0.003
	local shortest = math.sqrt(side * side + (a - b) ^ 2) + 0.02
	if shortest >= longest then
		return nil, nil
	end
	local reach = math.clamp(distance, shortest, longest)
	local open = math.acos(math.clamp((reach * reach - side * side - a * a - b * b) / (2 * a * b), -1, 1))
	local bend = (if pole.Magnitude < GunClip.STRAIGHT then -open else open) + lean
	local hinge = CFrame.Angles(bend, 0, 0)
	local whole = (upper + hinge * lower).Unit
	local elbow = Vector3.new(0, upper.Y, 0)
	local across = (elbow - whole * elbow:Dot(whole)).Unit
	local direction = toward / distance
	local out = pole - direction * pole:Dot(direction)
	if out.Magnitude < 1e-3 then
		out = torso:VectorToWorldSpace(Vector3.new(0, -1, 0.3))
		out -= direction * out:Dot(direction)
	end
	if out.Magnitude < 1e-3 then
		out = direction:Cross(if math.abs(direction.X) < 0.9 then Vector3.xAxis else Vector3.yAxis)
	end
	local upperTurn = basis(direction, out.Unit) * basis(whole, across):Inverse()
	return upperTurn, upperTurn * hinge
end

local function solveArm(limb: Arm, torso: CFrame, target: Vector3, pole: Vector3, hand: CFrame, limit: boolean?): CFrame
	local upperTurn, lowerTurn = bendArm(limb, torso, target, pole, 0)
	if not upperTurn or not lowerTurn then
		return hand.Rotation
	end
	turnTo(limb.shoulder, torso, upperTurn)
	turnTo(limb.elbow, upperTurn, lowerTurn)
	local palm = hand.Rotation
	if limit then
		-- Limit swing while keeping the twist around the forearm.
		local dot = math.clamp(lowerTurn.UpVector:Dot(palm.UpVector), -1, 1)
		local angle = math.acos(dot)
		local maxAngle = math.rad(35)
		if angle > maxAngle then
			local axis = palm.UpVector:Cross(lowerTurn.UpVector)
			palm = if axis.Magnitude > 0.001
				then CFrame.fromAxisAngle(axis.Unit, angle - maxAngle) * palm
				else lowerTurn.Rotation
		end
	end
	turnTo(limb.wrist, lowerTurn, palm)
	return palm
end

-- Đưa đầu bàn tay tới `tip` (hệ thân trên), cổ tay thẳng. Trả về CFrame bàn tay trong hệ đó.
local function reachTip(limb: Arm, tip: Vector3, side: number, extra: number): CFrame?
	local pole = Vector3.new(InspectHold.POLE.X * side, InspectHold.POLE.Y, InspectHold.POLE.Z)
	local upperTurn, lowerTurn = bendArm(limb, CFrame.identity, tip, pole, extra)
	if not upperTurn or not lowerTurn then
		return nil
	end
	turnTo(limb.shoulder, CFrame.identity, upperTurn)
	turnTo(limb.elbow, upperTurn, lowerTurn)
	turnTo(limb.wrist, lowerTurn, lowerTurn)
	local elbow = limb.shoulder.c0.Position + upperTurn * limb.upper
	local wrist = elbow + lowerTurn * limb.lower
	return lowerTurn.Rotation + (wrist - lowerTurn * limb.wrist.c1.Position)
end

-- Tay này dài gấp bao nhiêu lần khung chuẩn, tính cả bàn tay.
local function armScale(limb: Arm, extra: number): number
	local upper, lower = limb.upper, limb.lower
	local straight = math.abs(upper.Y) + math.sqrt(lower.Y ^ 2 + lower.Z ^ 2) + extra
	return math.sqrt((upper.X + lower.X) ^ 2 + straight ^ 2) / InspectHold.LONGEST
end

-- Dáng khoe súng: trộn từ tư thế vừa ghi. Trả về đầu tay trái trong hệ thân trên, để đặt băng đạn lên.
local function holdGun(rig: Rig, turn: CFrame, hold: InspectHold.Contacts, grip: Motor6D?): Vector3
	local extra = InspectHold.HAND * rig.reach
	local before: { [any]: CFrame } = {}
	for _, limb in { rig.right, rig.left } do
		for _, item in { limb.shoulder, limb.elbow, limb.wrist } do
			before[item.object] = item.object.Transform
		end
	end
	local gun, rightTip, leftTip = InspectHold.gun(
		rig.right.shoulder.c0.Position,
		rig.left.shoulder.c0.Position,
		armScale(rig.right, extra),
		turn,
		hold
	)
	local hand = reachTip(rig.right, rightTip, 1, extra)
	reachTip(rig.left, leftTip, -1, extra)
	for object, transform in before do
		object.Transform = transform:Lerp(object.Transform, hold.weight)
	end
	if grip and hand then
		grip.Transform = grip.Transform:Lerp(grip.C0:Inverse() * hand:ToObjectSpace(gun) * grip.C1, hold.weight)
	end
	return leftTip
end

-- Đặt cả người theo hai lớp rãnh. `grip` là Motor6D nối bàn tay phải với súng (nil thì bỏ qua).
function GunRig.apply(rig: Rig, lower: Poses, upper: Poses, options: Options, grip: Motor6D?): Vector3?
	-- Mọi CFrame dưới đây tính trong hệ của HumanoidRootPart.
	local spin = CFrame.Angles(0, options.spin, 0)
	local rest = rig.base.c0 * rig.base.c1:Inverse()
	local hipTurn = CFrame.Angles(0, options.turn, 0)
	local lt = lower.LT
	local offset = Vector3.new(lt.x, lt.y, lt.z) * rig.height
	local hips = spin * (hipTurn * rotation(lt)).Rotation
	hips = hips + (rest.Position + spin * hipTurn * offset + Vector3.new(0, options.lift, 0))
	rig.base.object.Transform = rig.base.c0:Inverse() * hips * rig.base.c1

	local half = CFrame.Angles(options.pitch / 2, 0, 0)
	local torsoTurn = spin * half * rotation(upper.UT)
	turnTo(rig.waist, hips, torsoTurn)
	local torso = follow(rig.waist, hips, torsoTurn)
	turnTo(rig.neck, torso, half * torsoTurn * rotation(upper.HD))

	for side, limb in rig.legs :: { [string]: Leg } do
		for index, target in { limb.hip, limb.knee, limb.ankle } do
			turnTo(target, CFrame.identity, rotation(lower[index .. side]))
		end
	end

	local gunTurn = half * torsoTurn
	local gn = upper.GN
	local shoulder = torso * rig.right.shoulder.c0.Position
	local gun = (gunTurn * rotation(gn)).Rotation + (shoulder + gunTurn * (Vector3.new(gn.x, gn.y, gn.z) * rig.reach))
	local rightHand = GunModels.poseCFrame(upper.HR, 1)
	local right = gun * rightHand
	local left = gun * GunModels.poseCFrame(upper.HL, 1)
	local er, el = upper.ER, upper.EL
	local palm = solveArm(
		rig.right,
		torso,
		right * rig.right.wrist.c1.Position,
		gunTurn * Vector3.new(er.x, er.y, er.z),
		right,
		options.inspecting
	)
	solveArm(
		rig.left,
		torso,
		left * rig.left.wrist.c1.Position,
		gunTurn * Vector3.new(el.x, el.y, el.z),
		left,
		options.inspecting
	)
	if grip then
		local contact = rightHand:Inverse()
		if options.inspecting then
			-- Counter-rotate around the wrist, so the weapon keeps its authored pose.
			local pivot = rig.right.wrist.c1.Position
			contact = (CFrame.new(right * pivot) * palm * CFrame.new(-pivot)):ToObjectSpace(gun)
		end
		grip.Transform = grip.C0:Inverse() * contact * grip.C1
	end
	if options.hold and options.hold.weight > 0 then
		return holdGun(rig, torso:ToObjectSpace(gun).Rotation, options.hold, grip)
	end
	return nil
end

-- Trả nhân vật về cho hoạt ảnh mặc định.
function GunRig.release(rig: Rig, grip: Motor6D?)
	local list = { rig.base, rig.waist, rig.neck }
	for _, limb in { rig.right, rig.left } do
		table.insert(list, limb.shoulder)
		table.insert(list, limb.elbow)
		table.insert(list, limb.wrist)
	end
	for _, limb in rig.legs :: { [string]: Leg } do
		table.insert(list, limb.hip)
		table.insert(list, limb.knee)
		table.insert(list, limb.ankle)
	end
	for _, item in list do
		item.object.Transform = CFrame.identity
	end
	if grip and grip.Parent then
		grip.Transform = CFrame.identity
	end
end

export type Arms = { right: Arm, left: Arm, reach: number }
function GunRig.arms(character: Model): Arms?
	local right, left = arm(character, "Right"), arm(character, "Left")
	if not right or not left then
		return nil
	end
	for _, jointArm in { right, left } do
		if math.abs(jointArm.upper.Y) < 0.01 or math.abs(jointArm.lower.Y) < 0.01 then
			return nil
		end
	end
	return {
		right = right,
		left = left,
		reach = math.clamp((math.abs(right.upper.Y) + math.abs(right.lower.Y)) / ARM, 0.6, 1.6),
	}
end

-- Hai vai trong hệ thân trên và độ dài tay so với khung chuẩn.
function GunRig.shoulders(rig: Arms): (Vector3, Vector3, number)
	return rig.right.shoulder.c0.Position,
		rig.left.shoulder.c0.Position,
		armScale(rig.right, InspectHold.HAND * rig.reach)
end
-- Hai đầu tay tới `right`, `left` (hệ thân trên).
function GunRig.reachHands(rig: Arms, right: Vector3, left: Vector3)
	local extra = InspectHold.HAND * rig.reach
	reachTip(rig.right, right, 1, extra)
	reachTip(rig.left, left, -1, extra)
end
function GunRig.releaseHands(rig: Arms)
	for _, limb in { rig.right, rig.left } do
		for _, jointInfo in { limb.shoulder, limb.elbow, limb.wrist } do
			if jointInfo.object.Parent then
				jointInfo.object.Transform = CFrame.identity
			end
		end
	end
end
return GunRig
