--!strict
-- Hai tay khi Inspect. Người cầm súng thấy tay ba khúc của Gun/InspectArms (D-202, Tuán chọn giữ ngày 02/01/2027).
-- Người cầm món cấp 7 thấy tay khối vuông R15 giơ lên từ mép dưới màn hình, chỉ đỡ hoặc bấm, không có ngón (D-212).
-- Người ngoài thấy tay thật của nhân vật, dáng theo Gun/InspectHold.
local RunService = game:GetService("RunService")
local GunRig = require(script.Parent.Gun.GunRig)
local Classic = require(script.Parent.Gun.ClassicArms)
local CameraArms = require(script.Parent.Gun.InspectArms)
local InspectHold = require(script.Parent.Gun.InspectHold)
local Inspect = require(game:GetService("ReplicatedStorage").Shared.Systems.Inspect)
local Hands = {}
type Limb = { hand: BasePart, forearm: BasePart, source: BasePart?, segments: CameraArms.Segments? }
export type State = {
	rig: GunRig.Arms?,
	classic: Classic.Rig?,
	torso: BasePart,
	right: Limb?,
	left: Limb?,
	connection: RBXScriptConnection?,
	r: Vector3?, -- đầu tay trong hệ thân trên
	l: Vector3?,
}

local WIDTH = 0.64
local PALM = 0.3
local SEAM = 0.015 -- khe mảnh giữa bàn tay và cẳng tay, như khớp R15

local function get(model: Model, name: string): BasePart?
	local obj = model:FindFirstChild(name)
	return if obj and obj:IsA("BasePart") then obj else nil
end

local function block(name: string, size: Vector3, view: Model): BasePart
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Parent = view
	return part
end

local function limb(model: Model, view: Model, torso: BasePart, side: string, weapon: boolean?): Limb
	local source = get(model, side .. "Hand")
		or get(model, side .. " Arm")
		or get(model, side .. "LowerArm")
		or get(model, side .. "UpperArm")
	local color = (source or get(model, "Head") or torso).Color
	if weapon then
		local pieces = CameraArms.make(model, view, side, color)
		return { hand = pieces.palm, forearm = pieces.lower, source = source, segments = pieces }
	end
	local made: Limb = {
		hand = block(side .. " Hand", Vector3.new(WIDTH, PALM, WIDTH), view),
		forearm = block(side .. " Arm", Vector3.new(WIDTH * 0.97, 4, WIDTH * 0.97), view),
		source = source,
	}
	made.hand.Color = color
	made.forearm.Color = color
	return made
end

-- `weapon`: tay của người cầm súng, không phải món cấp 7.
function Hands.new(model: Model, view: Model?, weapon: boolean?): State?
	local torso = get(model, "UpperTorso") or get(model, "Torso") or get(model, "HumanoidRootPart")
	if not torso then
		return nil
	end
	if view then
		local camera: State = {
			torso = torso,
			right = limb(model, view, torso, "Right", weapon),
			left = limb(model, view, torso, "Left", weapon),
		}
		if weapon then
			CameraArms.dress(model, view)
		end
		return camera
	end
	local rig = GunRig.arms(model)
	local classic = if not rig then Classic.new(model) else nil
	if not rig and not classic then
		return nil
	end
	local state: State = { rig = rig, classic = classic, torso = torso }
	state.connection = RunService.PreSimulation:Connect(function()
		local r, l = state.r, state.l
		if not torso.Parent or not r or not l then
			return
		end
		if classic then
			Classic.reach(classic, r, l)
		elseif rig then
			GunRig.reachHands(rig, r, l)
		end
	end)
	return state
end

-- Gốc của món trước ngực người đang khoe.
function Hands.base(state: State, right: CFrame, left: CFrame): CFrame
	local size = state.torso.Size
	local reach = if state.rig then state.rig.reach else 1
	local depth = math.max(1.98 * reach, size.Z * 0.5 + 0.24 + math.max(right.Z, left.Z))
	return state.torso.CFrame * CFrame.new(0, size.Y * -0.1, -depth)
end

-- `tip` là đầu bàn tay trong hệ camera. Cánh tay luôn đi ra khỏi mép dưới khung hình.
local function raise(arm: Limb, camera: CFrame, tip: Vector3, side: number, fov: number)
	if arm.source and arm.source.Parent then
		arm.hand.Color = arm.source.Color
		arm.forearm.Color = arm.source.Color
	end
	local down = Vector3.new(side * (0.34 + 0.1 * math.max(0, 1 - side * tip.X)), -1, 0.16).Unit
	local edge = math.max(1, -tip.Z) * math.tan(math.rad(fov * 0.5))
	local length = math.max(0.5, (tip.Y + edge) / -down.Y + 2.2)
	local frame = camera * CFrame.fromMatrix(tip, (-down):Cross(Vector3.zAxis).Unit, -down)
	arm.hand.CFrame = frame * CFrame.new(0, -PALM * 0.5, 0)
	arm.forearm.Size = Vector3.new(WIDTH * 0.97, length, WIDTH * 0.97)
	arm.forearm.CFrame = frame * CFrame.new(0, -PALM - SEAM - length * 0.5, 0)
end

-- Tay của người cầm súng. `right`, `left` là chỗ chạm trong hệ súng.
function Hands.weapon(state: State, camera: CFrame, gun: CFrame, right: CFrame, left: CFrame)
	local view = camera:ToObjectSpace(gun)
	for side, arm in { [1] = state.right, [-1] = state.left } do
		if arm and arm.segments then
			if arm.source and arm.source.Parent then
				arm.hand.Color = arm.source.Color
			end
			CameraArms.pose(arm.segments, camera, view * (if side == 1 then right else left), side)
		end
	end
end

-- Tay khi khoe món cấp 7. `origin` là gốc món: hệ camera với người cầm, hệ thế giới với người ngoài.
function Hands.pose(state: State, origin: CFrame, r: CFrame, l: CFrame, code: string, time: number, fov: number)
	local pressR, pressL = Inspect.press(code, "right", time), Inspect.press(code, "left", time)
	if state.connection then
		local frame = state.torso.CFrame:ToObjectSpace(origin)
		local right, left, scale = Vector3.new(1, 0.5, 0), Vector3.new(-1, 0.5, 0), 1
		if state.rig then
			right, left, scale = GunRig.shoulders(state.rig)
		elseif state.classic then
			right, left = Classic.shoulders(state.classic)
		end
		state.r = InspectHold.item(right, 1, scale, frame * r, pressR)
		state.l = InspectHold.item(left, -1, scale, frame * l, pressL)
		return
	end
	local function tip(contact: CFrame, side: number, press: number): Vector3
		local lean = -contact.UpVector.X
		local hold = contact.Position + Vector3.new(lean * 0.26, 0.12 + 0.08 * math.abs(lean), 0)
		return hold:Lerp(contact * Vector3.new(side * 0.14, 0, -0.6), press)
	end
	if state.right then
		raise(state.right, CFrame.identity, tip(origin * r, 1, pressR), 1, fov)
	end
	if state.left then
		raise(state.left, CFrame.identity, tip(origin * l, -1, pressL), -1, fov)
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
