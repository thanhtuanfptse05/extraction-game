--!strict
-- Dáng của khối tạm bốn chân (GĐ5.6): chân bước theo tốc độ, thân và đầu bẻ theo động tác server ghi ở thuộc tính
-- EnemyAct, mắt đỏ lên khi sắp ra đòn, vòng đỏ dưới đất khi gấu sắp dậm. Chỉ vẽ, không tính gì về đòn.
-- TẠM: có model và hoạt ảnh thật thì thay. Dáng ở Config/MonsterLook.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Look = require(ReplicatedStorage.Shared.Config.MonsterLook)
local Monsters = require(ReplicatedStorage.Shared.Config.Monsters)

local MonsterPoseController = { Places = { "raid" } }

local LEGS: { [string]: number } = { LegFL = 1, LegBR = 1, LegFR = -1, LegBL = -1 } -- hai chân chéo nhau bước cùng nhịp
local EYE = Color3.fromRGB(table.unpack(Look.eyeColor))
local EYE_READY = Color3.fromRGB(table.unpack(Look.eyeReady))
local RING = Color3.fromRGB(table.unpack(Look.stompColor))
local SETTLE = 12 -- tốc độ chuyển dáng

type Puppet = {
	model: Model,
	root: BasePart,
	humanoid: Humanoid,
	joints: { [string]: Motor6D },
	rest: { [string]: CFrame },
	eyes: { BasePart },
	pitch: number,
	roll: number,
	up: number,
	head: number,
	stride: number,
	ring: Part?,
}

local puppets: { [Model]: Puppet } = {}

local function drop(puppet: Puppet)
	if puppet.ring then
		puppet.ring:Destroy()
		puppet.ring = nil
	end
	puppets[puppet.model] = nil
end

local function attach(model: Model)
	local root = model:FindFirstChild("HumanoidRootPart")
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if puppets[model] or humanoid == nil or root == nil or not root:IsA("BasePart") then
		return
	end
	local joints: { [string]: Motor6D } = {}
	local rest: { [string]: CFrame } = {}
	local eyes: { BasePart } = {}
	for _, item in model:GetDescendants() do
		if item:IsA("Motor6D") then
			joints[item.Name] = item
			rest[item.Name] = item.C0
		elseif item:IsA("BasePart") and item.Name == "Eye" then
			table.insert(eyes, item)
		end
	end
	if not joints.Waist or not joints.Neck or not joints.LegBR or not joints.LegBL then
		return -- lính, hoặc chưa tải đủ khối: thử lại lượt sau
	end
	puppets[model] = {
		model = model,
		root = root,
		humanoid = humanoid,
		joints = joints,
		rest = rest,
		eyes = eyes,
		pitch = 0,
		roll = 0,
		up = 0,
		head = 0,
		stride = 0,
		ring = nil,
	}
end

-- Vòng đỏ báo chỗ cú dậm sẽ trúng.
local function stompRing(puppet: Puppet, on: boolean)
	local ring = puppet.ring
	if on and ring == nil then
		local part = Instance.new("Part")
		part.Name = "StompRing"
		part.Shape = Enum.PartType.Cylinder
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Material = Enum.Material.Neon
		part.Color = RING
		part.Transparency = 0.7
		part.Size = Vector3.new(0.12, Monsters.stomp.radius * 2, Monsters.stomp.radius * 2)
		local feet = puppet.root.Size.Y / 2 + puppet.humanoid.HipHeight - 0.1
		part.CFrame = CFrame.new(puppet.root.Position - Vector3.new(0, feet, 0)) * CFrame.Angles(0, 0, math.rad(90))
		part.Parent = workspace
		puppet.ring = part
	elseif not on and ring then
		ring:Destroy()
		puppet.ring = nil
	end
end

local function pose(puppet: Puppet, dt: number, now: number)
	local act = puppet.model:GetAttribute(Attributes.EnemyAct)
	local name = if type(act) == "string" then act else ""
	local want: Look.Pose = Look.poses[name] or {}
	local blend = 1 - math.exp(-SETTLE * dt)
	puppet.pitch += ((want.pitch or 0) - puppet.pitch) * blend
	puppet.roll += ((want.roll or 0) - puppet.roll) * blend
	puppet.up += ((want.up or 0) - puppet.up) * blend
	puppet.head += ((want.head or 0) - puppet.head) * blend
	local sway = (want.sway or 0) * math.sin(now * 9)

	local joints, rest = puppet.joints, puppet.rest
	joints.Waist.C0 = rest.Waist
		* CFrame.new(0, puppet.up, 0)
		* CFrame.Angles(math.rad(puppet.pitch), 0, math.rad(puppet.roll + sway))
	joints.Neck.C0 = rest.Neck * CFrame.Angles(math.rad(puppet.head), math.rad(sway), 0)

	local velocity = puppet.root.AssemblyLinearVelocity
	local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	puppet.stride += speed * dt * 1.4
	local swing = math.clamp(speed / 14, 0, 1) * 38
	for leg, sign in LEGS do
		local motor = joints[leg]
		if motor then
			motor.C0 = rest[leg] * CFrame.Angles(math.rad(math.sin(puppet.stride) * swing * sign), 0, 0)
		end
	end

	local ready = string.find(name, "_ready$") ~= nil or name == "warn"
	for _, eye in puppet.eyes do
		eye.Color = if ready then EYE_READY else EYE
		eye.Material = if ready then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
	stompRing(puppet, name == "stomp_ready")
end

function MonsterPoseController:Start()
	local scan = 0
	RunService.RenderStepped:Connect(function(dt: number)
		local now = os.clock()
		scan -= dt
		if scan <= 0 then
			scan = 0.5
			local folder = workspace:FindFirstChild("Enemies")
			if folder then
				for _, model in folder:GetChildren() do
					if model:IsA("Model") and puppets[model] == nil then
						attach(model)
					end
				end
			end
		end
		local camera = workspace.CurrentCamera
		local eye = if camera then camera.CFrame.Position else Vector3.zero
		for model, puppet in puppets do
			if model.Parent == nil or puppet.joints.Waist.Parent == nil then
				drop(puppet)
			elseif (puppet.root.Position - eye).Magnitude <= Look.poseRange then
				pose(puppet, dt, now)
			end
		end
	end)
end

return MonsterPoseController
