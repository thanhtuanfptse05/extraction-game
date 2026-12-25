--!strict
-- Không cho nhân vật của mình leo lên đồ vật (Tuán 25/12). Ba lớp:
--   1. Tắt trạng thái Climbing của Humanoid (Roblox tự leo các gờ xếp như bậc thang: rào, thùng, góc tường) và không cho
--      đi lên dốc hơn Config.maxSlope (mặc định của Roblox là 89 độ nên đá vát cũng đi lên được).
--   2. Ở trận: một khối chặn vô hình dưới khối gốc. Chân R15 không va chạm nên Humanoid bước lên được mọi vật thấp hơn
--      hông (khoảng 2 stud); có khối này thì vật cao hơn Config.step chặn lại như tường, vẫn trượt dọc theo vật được.
--   Lăn né dừng trước vật chắn: MovementController.clearAhead.
--   3. Ở trận: map chỉ có một mặt phẳng (RaidLayout.floorY). Vẫn bị đẩy lên cao hơn Config.limit thì đưa về chỗ đứng
--      đúng gần nhất.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Movement).ground
local Ground = require(ReplicatedStorage.Shared.Util.Ground)
local Place = require(ReplicatedStorage.Shared.Util.Place)
local RaidMap = require(ReplicatedStorage.Shared.Util.RaidMap)

local GroundController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

type Body = {
	model: Model,
	humanoid: Humanoid,
	root: BasePart,
	skirt: Part,
	weld: Weld,
	hip: number, -- HipHeight lúc tính khối chặn lần cuối
	good: Vector3?, -- chỗ đứng hẳn trên sàn gần nhất
	trail: Ground.Trail, -- dấu chân, để lùi ra khi chỗ gần nhất nằm sát mép vật
}

local floorY: number? = nil
local body: Body? = nil

local function makeSkirt(model: Model, root: BasePart): (Part, Weld)
	local skirt = Instance.new("Part")
	skirt.Name = "GroundSkirt"
	skirt.Transparency = 1
	skirt.CanQuery = false
	skirt.CanTouch = false
	skirt.CanCollide = false
	skirt.CastShadow = false
	skirt.Massless = true
	skirt.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0, 0, 100, 1) -- không ma sát, trượt dọc theo vật
	local weld = Instance.new("Weld")
	weld.Part0 = root
	weld.Part1 = skirt
	weld.Parent = skirt
	skirt.CFrame = root.CFrame
	skirt.Parent = model
	return skirt, weld
end

local function fit(b: Body)
	b.hip = b.humanoid.HipHeight
	local height, offset = Ground.skirt(b.root.Size.Y, b.hip, Config.step)
	if height then
		b.skirt.Size = Vector3.new(b.root.Size.X, height, b.root.Size.Z)
		b.weld.C0 = CFrame.new(0, offset, 0)
	end
	b.skirt.CanCollide = height ~= nil
end

local function onCharacter(model: Model)
	body = nil
	local humanoid = model:WaitForChild("Humanoid", 10)
	local root = model:WaitForChild("HumanoidRootPart", 10)
	if humanoid == nil or root == nil or not humanoid:IsA("Humanoid") or not root:IsA("BasePart") then
		return
	end
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
	humanoid.MaxSlopeAngle = Config.maxSlope
	if floorY == nil then
		return
	end
	local skirt, weld = makeSkirt(model, root)
	local b: Body = {
		model = model,
		humanoid = humanoid,
		root = root,
		skirt = skirt,
		weld = weld,
		hip = 0,
		good = nil,
		trail = Ground.trail(),
	}
	fit(b)
	body = b
end

local function step(dt: number)
	local b, floor = body, floorY
	if b == nil or floor == nil or b.root.Parent == nil then
		return
	end
	if b.humanoid.Health <= 0 or b.model:GetAttribute(Attributes.Downed) == true then
		b.skirt.CanCollide = false
		b.hip = -1 -- đứng dậy thì tính lại
		b.good = nil
		b.trail = Ground.trail()
		return
	end
	if b.humanoid.HipHeight ~= b.hip then
		fit(b)
	end
	local root = b.root
	local at = root.Position
	local feet = Ground.feet(at.Y, root.Size.Y, b.humanoid.HipHeight, floor)
	local good = b.good
	local distance = if good then (Vector3.new(at.X, 0, at.Z) - Vector3.new(good.X, 0, good.Z)).Magnitude else nil
	local verdict = Ground.judge(feet, distance, Config)
	-- Lăn hay ép người vào mép vật đẩy thân lên: đã cao hơn mức bước thì không cho lên thêm.
	local velocity = root.AssemblyLinearVelocity
	if good and feet > Config.step and velocity.Y > 0 then
		root.AssemblyLinearVelocity = Vector3.new(velocity.X, 0, velocity.Z)
	end
	if verdict == "ok" then
		-- Chân ở giữa `step` và `limit` là đang tì lên mép vật: chưa bị kéo về nhưng cũng không nhớ làm chỗ đứng đúng.
		if feet <= Config.step then
			b.good = at
			Ground.stood(b.trail, { x = at.X, y = at.Y, z = at.Z })
		end
	elseif verdict == "back" and good then
		local out = Ground.pulled(b.trail, dt, Config.patience)
		local target = if out then Vector3.new(out.x, out.y, out.z) else good
		b.good = target
		root.CFrame = root.CFrame.Rotation + target
		root.AssemblyLinearVelocity = Vector3.zero
	else
		b.good = nil
		b.trail = Ground.trail()
	end
end

function GroundController:Start()
	local player = Players.LocalPlayer :: Player
	if Place.role() ~= "base" then
		floorY = RaidMap.get().floorY
	end
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
	player.CharacterAdded:Connect(onCharacter)
	RunService.PreSimulation:Connect(step)
end

return GroundController
