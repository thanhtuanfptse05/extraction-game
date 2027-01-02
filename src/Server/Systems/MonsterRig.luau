--!strict
-- Dựng khối tạm bốn chân cho năm con quái (GĐ5.6). Không phải Service. Hình khối ở Config/MonsterLook.
-- Đúng một khối tên `Head`: bắn trúng là trúng đầu, mọi khối khác là thân (CombatService.zoneOf). Gai, tai, nanh không chặn đạn.
-- Khớp Waist, Neck, Tail, LegFL... để MonsterPoseController (máy người chơi) bẻ dáng.
-- Có model thật thì thay phần dựng hình ở đây, giữ khối gốc, `Head` và Humanoid.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Look = require(ReplicatedStorage.Shared.Config.MonsterLook)
local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local MonsterRig = {}

local LEGS: { [string]: { number } } = { LegFL = { -1, -1 }, LegFR = { 1, -1 }, LegBL = { -1, 1 }, LegBR = { 1, 1 } }

local function rgb(color: { number }): Color3
	return Color3.fromRGB(color[1], color[2], color[3])
end

local function block(model: Model, name: string, size: Vector3, color: Color3, solidToShots: boolean): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = solidToShots
	part.Massless = true
	part.Parent = model
	return part
end

local function joint(name: string, from: BasePart, to: BasePart, c0: CFrame, c1: CFrame)
	local motor = Instance.new("Motor6D")
	motor.Name = name
	motor.Part0 = from
	motor.Part1 = to
	motor.C0 = c0
	motor.C1 = c1
	motor.Parent = from
end

local function decorate(model: Model, name: string, on: BasePart, size: Vector3, color: Color3, offset: CFrame): Part
	local part = block(model, name, size, color, false)
	part.CastShadow = false
	local weld = Instance.new("Weld")
	weld.Part0 = on
	weld.Part1 = part
	weld.C0 = offset
	weld.Parent = part
	return part
end

function MonsterRig.make(def: Types.EnemyDef, color: Color3, cframe: CFrame): Model
	local shape = Look.shapes[def.role or "wolf"] or Look.shapes.wolf
	local size = Vector3.new(shape.body[1], shape.body[2], shape.body[3])
	local headSize = Vector3.new(shape.head[1], shape.head[2], shape.head[3])
	local model = Instance.new("Model")
	model.Name = def.id

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(math.min(size.X, 2) * 0.9, size.Y * 0.9, size.Z * 0.85)
	root.Transparency = 1
	root.CanTouch = false
	root.Parent = model
	model.PrimaryPart = root

	local body = block(model, "Body", size, color, true)
	joint("Waist", root, body, CFrame.new(), CFrame.new())
	local head = block(model, "Head", headSize, color, true)
	joint("Neck", body, head, CFrame.new(0, shape.headUp, -size.Z / 2 + 0.1), CFrame.new(0, 0, headSize.Z / 2))
	local legSize = Vector3.new(shape.legWidth, shape.leg + 0.3, shape.legWidth)
	for name, side in LEGS do
		local leg = block(model, name, legSize, color:Lerp(Color3.new(0, 0, 0), 0.2), true)
		joint(
			name,
			body,
			leg,
			CFrame.new(
				side[1] * (size.X / 2 - shape.legWidth / 2),
				-size.Y / 2 + 0.3,
				side[2] * (size.Z / 2 - shape.legWidth)
			),
			CFrame.new(0, legSize.Y / 2, 0)
		)
	end
	local tail = block(model, "Tail", Vector3.new(0.3, 0.3, shape.tail), color, false)
	joint(
		"Tail",
		body,
		tail,
		CFrame.new(0, size.Y / 2 - 0.25, size.Z / 2) * CFrame.Angles(math.rad(-35), 0, 0),
		CFrame.new(0, 0, -shape.tail / 2)
	)

	for side = -1, 1, 2 do
		decorate(
			model,
			"Ear",
			head,
			Vector3.new(0.2, shape.ears, 0.15),
			color,
			CFrame.new(side * headSize.X * 0.35, headSize.Y / 2 + shape.ears / 2, headSize.Z * 0.25)
		)
		decorate(
			model,
			"Eye",
			head,
			Vector3.new(0.16, 0.14, 0.1),
			rgb(Look.eyeColor),
			CFrame.new(side * headSize.X * 0.3, headSize.Y * 0.18, -headSize.Z / 2)
		)
		if shape.tusks then
			decorate(
				model,
				"Tusk",
				head,
				Vector3.new(0.18, 0.18, 0.8),
				rgb(Look.boneColor),
				CFrame.new(side * headSize.X * 0.5, -headSize.Y * 0.25, -headSize.Z / 2)
					* CFrame.Angles(math.rad(35), 0, 0)
			)
		end
	end
	for i = 1, shape.spikes do
		local along = -size.Z * 0.4 + size.Z * 0.8 * (i - 1) / math.max(1, shape.spikes - 1)
		decorate(
			model,
			"Spike",
			body,
			Vector3.new(0.18, shape.spike, 0.25),
			rgb(Look.boneColor),
			CFrame.new(0, size.Y / 2 + shape.spike * 0.4, along) * CFrame.Angles(math.rad(25), 0, 0)
		)
	end
	if shape.plates then
		decorate(
			model,
			"Plate",
			body,
			Vector3.new(size.X * 1.08, size.Y * 0.45, size.Z * 0.55),
			rgb(Look.hornColor),
			CFrame.new(0, size.Y * 0.3, -size.Z * 0.12)
		)
		decorate(
			model,
			"Brow",
			head,
			Vector3.new(headSize.X * 1.06, headSize.Y * 0.3, headSize.Z * 0.5),
			rgb(Look.hornColor),
			CFrame.new(0, headSize.Y * 0.42, -headSize.Z * 0.1)
		)
	end

	local humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R15
	humanoid.AutomaticScalingEnabled = false
	humanoid.RequiresNeck = false
	humanoid.BreakJointsOnDeath = false
	humanoid.HipHeight = shape.leg + size.Y / 2 - root.Size.Y / 2
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	-- Như lính (Rig): không nhảy, không leo, không đi lên mặt đá dốc.
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
	humanoid.MaxSlopeAngle = Movement.ground.maxSlope
	humanoid.Parent = model

	model:PivotTo(cframe)
	CollectionService:AddTag(model, "VisionTarget")
	return model
end

return MonsterRig
